// ============================================================
//  reto_llenar.dart → mini reto "mantén presionado para llenar"
//  El nivel sube mientras se mantiene el dedo. Hay que soltar
//  cuando el nivel esté DENTRO de la zona objetivo.
//  Si se pasa de la zona: se derrama (resta puntos) y el intento falla.
//  Cada intento tiene su tiempo (config: tiempoRetoLlenar),
//  que empieza con el primer toque.
//
//  Es un widget SEPARADO y REEMPLAZABLE: recibe el caso y avisa
//  el resultado con [alTerminar]. La Fase 3 pondrá los 3 retos reales.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema.dart';
import '../widgets/texto_negrilla.dart';
import 'config_juego.dart';
import 'estado_juego.dart';

/// Resultado de un mini reto.
class ResultadoReto {
  const ResultadoReto({required this.superado, required this.intento});

  /// true si lo logró.
  final bool superado;

  /// 1 = primer intento, 2 = reintento.
  final int intento;
}

/// Velocidad de llenado (% por segundo).
const double _velocidad = 22;

/// Ancho de la zona objetivo (% de la barra).
const double _anchoZona = 12;

class RetoLlenar extends StatefulWidget {
  const RetoLlenar({
    super.key,
    required this.estado,
    required this.titulo,
    required this.ayuda,
    required this.etiqueta,
    required this.alTerminar,
  });

  final EstadoJuego estado;
  final String titulo;
  final String ayuda;
  final String etiqueta;
  final ValueChanged<ResultadoReto> alTerminar;

  @override
  State<RetoLlenar> createState() => _RetoLlenarState();
}

enum _Fase { listo, llenando, fallo, terminado }

class _RetoLlenarState extends State<RetoLlenar> with SingleTickerProviderStateMixin {
  late final AnimationController _tic = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  final _azar = math.Random();

  int _intento = 1;
  double _nivel = 0;
  late double _zonaMin = _nuevaZona();
  bool _presionado = false;
  _Fase _fase = _Fase.listo;
  String _mensaje = '';
  Duration _ultimo = Duration.zero;
  final Stopwatch _reloj = Stopwatch()..start();

  double get _zonaMax => _zonaMin + _anchoZona;

  double _nuevaZona() => 55 + _azar.nextDouble() * 15; // entre 55 % y 70 %

  @override
  void initState() {
    super.initState();
    _tic.addListener(_alTic);
    _tic.repeat();
  }

  @override
  void dispose() {
    _tic.dispose();
    super.dispose();
  }

  int get _segundosRestantes {
    final c = widget.estado.cronoReto;
    if (!c.iniciado) return tiempoRetoLlenar;
    return math.max(0, (tiempoRetoLlenar - c.segundos).ceil());
  }

  void _alTic() {
    final ahora = _reloj.elapsed;
    final dt = (ahora - _ultimo).inMicroseconds / 1e6;
    _ultimo = ahora;
    if (_fase != _Fase.llenando) return;
    final e = widget.estado;
    if (_presionado && !e.suspendido) {
      _nivel = math.min(100, _nivel + _velocidad * dt);
      if (_nivel > _zonaMax) {
        // se pasó: derrame
        e.sumar('Derrame de aceite', -Puntos.derrame);
        HapticFeedback.mediumImpact();
        _fallar('¡Se derramó! Te pasaste de la zona (−${Puntos.derrame}).');
        return;
      }
    }
    if (e.cronoReto.iniciado && e.cronoReto.segundos >= tiempoRetoLlenar) {
      _fallar('Se acabó el tiempo.');
      return;
    }
    setState(() {});
  }

  void _tocar() {
    if (_fase == _Fase.fallo || _fase == _Fase.terminado) return;
    final e = widget.estado;
    e.primerToque();
    e.cronoReto.iniciar();
    setState(() {
      _fase = _Fase.llenando;
      _presionado = true;
    });
  }

  void _soltar() {
    if (!_presionado) return;
    _presionado = false;
    if (_fase != _Fase.llenando) return;
    if (_nivel >= _zonaMin && _nivel <= _zonaMax) {
      setState(() => _fase = _Fase.terminado);
      HapticFeedback.lightImpact();
      widget.estado.cronoReto.detener();
      widget.alTerminar(ResultadoReto(superado: true, intento: _intento));
    } else {
      setState(() {}); // le falta: puede seguir llenando
    }
  }

  void _fallar(String motivo) {
    _presionado = false;
    widget.estado.cronoReto.detener();
    setState(() {
      _mensaje = motivo;
      if (_intento >= 2) {
        _fase = _Fase.terminado;
        widget.alTerminar(ResultadoReto(superado: false, intento: _intento));
      } else {
        _fase = _Fase.fallo;
      }
    });
  }

  void _reintentar() {
    widget.estado.cronoReto.reiniciar();
    setState(() {
      _intento = 2;
      _nivel = 0;
      _zonaMin = _nuevaZona();
      _fase = _Fase.listo;
      _mensaje = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final dentro = _nivel >= _zonaMin && _nivel <= _zonaMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.titulo, style: Tema.titulo.copyWith(fontSize: 22)),
        const SizedBox(height: 6),
        TextoNegrilla(widget.ayuda, estilo: Tema.nota.copyWith(fontSize: 14.5, color: Tema.blanco.withValues(alpha: 0.8))),
        const SizedBox(height: 12),
        Row(
          children: [
            Text('Intento $_intento de 2', style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            const Icon(Icons.timer_outlined, size: 18, color: Tema.azulClaro),
            const SizedBox(width: 4),
            Text('$_segundosRestantes s', style: const TextStyle(color: Tema.azulClaro, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 12),
        // ---------- tanque ----------
        Center(
          child: SizedBox(
            width: 130,
            height: 220,
            child: CustomPaint(painter: _PintorTanque(nivel: _nivel, zonaMin: _zonaMin, zonaMax: _zonaMax)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${widget.etiqueta}: ${_nivel.round()} %',
          textAlign: TextAlign.center,
          style: TextStyle(color: dentro ? Tema.verde : Tema.blanco, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        if (_fase == _Fase.fallo) ...[
          Text(_mensaje, textAlign: TextAlign.center, style: const TextStyle(color: Tema.rojoClaro, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
            onPressed: _reintentar,
            child: const Text('REINTENTAR (vale ${Puntos.retoSegundo} puntos)'),
          ),
        ] else if (_fase == _Fase.terminado) ...[
          if (_mensaje.isNotEmpty)
            Text(_mensaje, textAlign: TextAlign.center, style: const TextStyle(color: Tema.rojoClaro, fontWeight: FontWeight.w700)),
        ] else
          // ---------- botón de mantener ----------
          Semantics(
            button: true,
            label: 'Mantén presionado para llenar',
            child: Listener(
              onPointerDown: (_) => _tocar(),
              onPointerUp: (_) => _soltar(),
              onPointerCancel: (_) => _soltar(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                height: 72,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(36),
                  color: _presionado ? Tema.azul.withValues(alpha: 0.35) : const Color(0xFF111215),
                  border: Border.all(color: Tema.azul, width: 1.5),
                ),
                child: Text(
                  _presionado ? 'LLENANDO… SUELTA EN LA ZONA' : 'MANTÉN PARA LLENAR',
                  style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PintorTanque extends CustomPainter {
  _PintorTanque({required this.nivel, required this.zonaMin, required this.zonaMax});
  final double nivel, zonaMin, zonaMax;

  @override
  void paint(Canvas canvas, Size size) {
    const ancho = 70.0;
    final tanque = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, ancho, size.height), const Radius.circular(12));
    canvas.drawRRect(tanque, Paint()..color = const Color(0xFF08090B));
    double y(double p) => size.height * (1 - p / 100);

    canvas.save();
    canvas.clipRRect(tanque);
    // zona objetivo (verde, como dice la ayuda del reto)
    canvas.drawRect(Rect.fromLTRB(0, y(zonaMax), ancho, y(zonaMin)), Paint()..color = Tema.verde.withValues(alpha: 0.18));
    // líquido
    canvas.drawRect(Rect.fromLTRB(0, y(nivel), ancho, size.height), Paint()..color = const Color(0xFFC8102E).withValues(alpha: 0.75));
    canvas.restore();

    final borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Tema.gris.withValues(alpha: 0.6);
    canvas.drawRRect(tanque, borde);
    final linea = Paint()
      ..color = Tema.verde
      ..strokeWidth = 2;
    canvas.drawLine(Offset(0, y(zonaMax)), Offset(ancho + 8, y(zonaMax)), linea);
    canvas.drawLine(Offset(0, y(zonaMin)), Offset(ancho + 8, y(zonaMin)), linea);
    final tp = TextPainter(
      text: const TextSpan(text: 'ZONA', style: TextStyle(color: Tema.verde, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(ancho + 12, (y(zonaMax) + y(zonaMin)) / 2 - tp.height / 2));
  }

  @override
  bool shouldRepaint(_PintorTanque old) => old.nivel != nivel || old.zonaMin != zonaMin;
}
