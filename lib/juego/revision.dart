// ============================================================
//  revision.dart → paso 4: revisar BATERÍA, FUSIBLES, ACEITE y CABLEADO
//  Cada indicador es un reloj de aguja. Para medir, el jugador
//  mantiene el dedo sobre la sonda unos 1,5 s mientras la aguja se
//  estabiliza. Si suelta antes, la lectura queda inestable.
//  Las lecturas son neutrales (sin OK/FALLA ni verde/rojo):
//  el jugador las interpreta. Incluyen la pista falsa del caso.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';
import '../widgets/texto_negrilla.dart';
import 'casos.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';
import 'reloj_aguja.dart';

/// Tiempo que hay que mantener la sonda.
const Duration _tiempoSonda = Duration(milliseconds: 1500);

class RevisionJuego extends StatefulWidget {
  const RevisionJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<RevisionJuego> createState() => _RevisionJuegoState();
}

class _RevisionJuegoState extends State<RevisionJuego> {
  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    final todos = e.lecturasTomadas.length == indicadores.length;
    return MarcoJuego(
      estado: e,
      titulo: 'Revisa el carro',
      instruccion:
          'Mantén el dedo sobre la **sonda** de cada reloj hasta que la aguja se quede quieta (1,5 s). Si sueltas antes, la lectura queda inestable. Interpreta tú cada lectura.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          for (final ind in indicadores)
            _TarjetaIndicador(
              estado: e,
              indicador: ind,
              // la pista resalta el indicador clave
              resaltado: e.pistasUsadas > 0 && ind.id == e.caso.clave,
              alMedir: () => setState(() {}),
            ),
          const SizedBox(height: 6),
          if (!todos)
            Text(
              'Mide los ${indicadores.length} indicadores para continuar (${e.lecturasTomadas.length}/${indicadores.length}).',
              style: Tema.nota,
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: todos ? e.siguiente : null, child: const Text('IR AL DIAGNÓSTICO')),
          ),
        ],
      ),
    );
  }
}

enum _EstadoSonda { sinMedir, midiendo, inestable, medido }

class _TarjetaIndicador extends StatefulWidget {
  const _TarjetaIndicador({required this.estado, required this.indicador, required this.resaltado, required this.alMedir});

  final EstadoJuego estado;
  final Indicador indicador;
  final bool resaltado;
  final VoidCallback alMedir;

  @override
  State<_TarjetaIndicador> createState() => _TarjetaIndicadorState();
}

class _TarjetaIndicadorState extends State<_TarjetaIndicador> with SingleTickerProviderStateMixin {
  late final AnimationController _tic = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  _EstadoSonda _sonda = _EstadoSonda.sinMedir;
  Duration _inicioToque = Duration.zero;
  double _progreso = 0;
  double _t = 0; // segundos que lleva el reloj interno (para el temblor)
  final Stopwatch _reloj = Stopwatch()..start();

  Medidas get _m => widget.estado.caso.medidas;

  @override
  void initState() {
    super.initState();
    _sonda = widget.estado.lecturasTomadas.contains(widget.indicador.id) ? _EstadoSonda.medido : _EstadoSonda.sinMedir;
    _tic.addListener(_alTic);
    _ajustarTic();
  }

  @override
  void dispose() {
    _tic.dispose();
    super.dispose();
  }

  // ---------- Escala de cada reloj ----------
  ({double min, double max, List<double> marcas, String unidad, double valor}) get _escala {
    switch (widget.indicador.id) {
      case 'bateria':
        return (min: 8, max: 16, marcas: [8, 10, 12, 14, 16], unidad: 'V', valor: _m.bateriaReposo);
      case 'fusibles':
        // REVISAR: representación ilustrativa de la continuidad (0 Ω = hay paso de corriente)
        return (min: 0, max: 10, marcas: [0, 2, 4, 6, 8, 10], unidad: 'Ω', valor: 0.3);
      case 'aceite':
        return (min: 40, max: 140, marcas: [40, 60, 80, 100, 120, 140], unidad: '°C', valor: _m.aceiteTemp);
      default: // cableado: red CAN
        return (min: 0, max: 150, marcas: [0, 30, 60, 90, 120, 150], unidad: 'Ω', valor: _m.redCanOhm);
    }
  }

  /// Peor estado de los fusibles (decide si la aguja se mueve después de medir).
  EstadoFusible get _peorFusible {
    final estados = _m.fusibles.map((f) => f.estado);
    if (estados.contains(EstadoFusible.intermitente)) return EstadoFusible.intermitente;
    if (estados.contains(EstadoFusible.flojo)) return EstadoFusible.flojo;
    return EstadoFusible.ok;
  }

  bool get _tiembla =>
      _sonda == _EstadoSonda.midiendo ||
      _sonda == _EstadoSonda.inestable ||
      (_sonda == _EstadoSonda.medido && widget.indicador.id == 'fusibles' && _peorFusible != EstadoFusible.ok);

  void _ajustarTic() {
    if (_tiembla) {
      if (!_tic.isAnimating) _tic.repeat();
    } else {
      _tic.stop();
    }
  }

  void _alTic() {
    _t = _reloj.elapsedMilliseconds / 1000;
    if (_sonda == _EstadoSonda.midiendo) {
      _progreso = ((_reloj.elapsed - _inicioToque).inMilliseconds / _tiempoSonda.inMilliseconds).clamp(0.0, 1.0);
      if (_progreso >= 1) {
        _sonda = _EstadoSonda.medido;
        HapticFeedback.lightImpact();
        widget.estado.registrarLectura(widget.indicador.id);
        widget.alMedir();
        _ajustarTic();
      }
    }
    setState(() {});
  }

  void _tocar() {
    if (_sonda == _EstadoSonda.medido) return;
    widget.estado.primerToque();
    _inicioToque = _reloj.elapsed;
    _progreso = 0;
    setState(() => _sonda = _EstadoSonda.midiendo);
    _ajustarTic();
  }

  void _soltar() {
    if (_sonda != _EstadoSonda.midiendo) return;
    setState(() => _sonda = _EstadoSonda.inestable);
    _ajustarTic();
  }

  /// Dónde apunta la aguja ahora.
  double _valorAguja() {
    final e = _escala;
    final rango = e.max - e.min;
    final ruido = (math.sin(_t * 13) + 0.6 * math.sin(_t * 7.3 + 1)) / 1.6; // entre -1 y 1
    switch (_sonda) {
      case _EstadoSonda.sinMedir:
        return e.min;
      case _EstadoSonda.midiendo:
        final p = Curves.easeOut.transform(_progreso);
        return e.min + (e.valor - e.min) * p + ruido * rango * 0.14 * (1 - _progreso);
      case _EstadoSonda.inestable:
        return e.valor + ruido * rango * 0.12;
      case _EstadoSonda.medido:
        if (widget.indicador.id == 'fusibles') {
          switch (_peorFusible) {
            case EstadoFusible.intermitente:
              // la continuidad va y viene: la aguja salta
              return (_t * 1.7).floor().isEven ? e.valor : e.max * 0.95;
            case EstadoFusible.flojo:
              return e.valor + (ruido.abs()) * rango * 0.08;
            case EstadoFusible.ok:
              return e.valor;
          }
        }
        return e.valor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ind = widget.indicador;
    final esc = _escala;
    final medido = _sonda == _EstadoSonda.medido;
    final color = widget.resaltado ? Tema.azulClaro : Tema.azul;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: Tema.tarjeta(color: color, opacidad: widget.resaltado ? 0.95 : 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(ind.nombre.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 3, fontSize: 15)),
              const Spacer(),
              if (widget.resaltado)
                const Row(
                  children: [
                    Icon(Icons.lightbulb, size: 16, color: Tema.azulClaro),
                    SizedBox(width: 4),
                    Text('Fíjate aquí', style: TextStyle(color: Tema.azulClaro, fontSize: 12.5)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RelojAguja(
                minimo: esc.min,
                maximo: esc.max,
                valor: _valorAguja(),
                marcas: esc.marcas,
                unidad: esc.unidad,
                activo: _sonda == _EstadoSonda.midiendo,
                tamano: 120,
              ),
              if (ind.id == 'aceite') ...[
                const SizedBox(width: 6),
                BarraNivel(nivel: medido ? _m.aceiteNivel : null, minimo: nivelMin, maximo: nivelMax, alto: 96),
              ],
              const Spacer(),
              _Sonda(
                estado: _sonda,
                progreso: _progreso,
                alTocar: _tocar,
                alSoltar: _soltar,
              ),
            ],
          ),
          if (ind.id == 'fusibles') ...[
            const SizedBox(height: 8),
            // fila de fusibles: número, uso y amperaje (sin estado: eso se interpreta)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final f in _m.fusibles)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: Tema.grisOscuro)),
                    child: Text('${f.numero} · ${f.uso} · ${f.amperios} A', style: const TextStyle(fontSize: 12.5, color: Tema.gris)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: switch (_sonda) {
              _EstadoSonda.medido => TextoNegrilla(
                  widget.estado.caso.lecturas[ind.id]!,
                  key: const ValueKey('lectura'),
                  estilo: Tema.cuerpo.copyWith(fontSize: 15),
                ),
              _EstadoSonda.inestable => const Text(
                  'Lectura inestable: soltaste la sonda antes de tiempo. Vuelve a medir.',
                  key: ValueKey('inestable'),
                  style: TextStyle(color: Tema.gris, fontSize: 14, fontStyle: FontStyle.italic),
                ),
              _EstadoSonda.midiendo => const Text(
                  'Midiendo… no sueltes.',
                  key: ValueKey('midiendo'),
                  style: TextStyle(color: Tema.azulClaro, fontSize: 14),
                ),
              _EstadoSonda.sinMedir => const Text(
                  'Sin medir.',
                  key: ValueKey('sin'),
                  style: TextStyle(color: Tema.gris, fontSize: 14),
                ),
            },
          ),
        ],
      ),
    );
  }
}

/// Botón redondo de la sonda: se mantiene presionado.
class _Sonda extends StatelessWidget {
  const _Sonda({required this.estado, required this.progreso, required this.alTocar, required this.alSoltar});

  final _EstadoSonda estado;
  final double progreso;
  final VoidCallback alTocar;
  final VoidCallback alSoltar;

  @override
  Widget build(BuildContext context) {
    final medido = estado == _EstadoSonda.medido;
    return Semantics(
      button: true,
      label: medido ? 'Medido' : 'Sonda: mantén presionado para medir',
      child: Listener(
        onPointerDown: (_) => alTocar(),
        onPointerUp: (_) => alSoltar(),
        onPointerCancel: (_) => alSoltar(),
        child: SizedBox(
          width: 84,
          height: 84,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 78,
                height: 78,
                child: CircularProgressIndicator(
                  value: medido ? 1 : (estado == _EstadoSonda.midiendo ? progreso : 0),
                  strokeWidth: 4,
                  backgroundColor: Tema.grisOscuro,
                  color: Tema.azul,
                ),
              ),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: estado == _EstadoSonda.midiendo ? Tema.azul.withValues(alpha: 0.25) : const Color(0xFF111215),
                  border: Border.all(color: Tema.azul.withValues(alpha: 0.6)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(medido ? Icons.done : Icons.touch_app, size: 22, color: Tema.azulClaro),
                    Text(medido ? 'LISTO' : 'SONDA', style: const TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
