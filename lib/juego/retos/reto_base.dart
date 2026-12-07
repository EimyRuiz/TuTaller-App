// ============================================================
//  reto_base.dart → lo común a los 3 mini retos
//    · tarjeta de instrucciones con "Entendido" (el tiempo NO corre)
//    · botón "Instrucciones" para releerlas (el tiempo se detiene)
//    · aviso "Toca una pieza para empezar" y cuenta atrás visible
//    · si se acaba el tiempo: UN reintento con otra variación;
//      si falla de nuevo, el reto termina sin superarse
//
//  Cada reto (llenar, orden, arrastrar) solo dibuja su tablero y usa
//  el [ControlReto] para avisar: empezar, penalizar y superado.
//  El tablero se crea de nuevo en cada intento (variación al azar).
// ============================================================
import 'dart:async';

import 'package:flutter/material.dart';

import '../../tema.dart';
import '../../widgets/texto_negrilla.dart';
import '../estado_juego.dart';

/// Resultado de un mini reto.
class ResultadoReto {
  const ResultadoReto({required this.superado, required this.intento});

  /// true si lo logró.
  final bool superado;

  /// 1 = primer intento, 2 = reintento.
  final int intento;
}

/// Lo que dice la tarjeta de instrucciones.
class InstruccionesReto {
  const InstruccionesReto({required this.titulo, required this.hacer, required this.noTocar, required this.segundos});
  final String titulo;
  final String hacer;
  final String noTocar;
  final int segundos;
}

/// Lo que un tablero de reto puede pedirle al marco.
class ControlReto {
  ControlReto._(this._marco);
  final _MarcoRetoState _marco;

  /// 1 o 2.
  int get intento => _marco._intento;

  /// Primer toque a una pieza: desde aquí corre el tiempo.
  void empezar() => _marco._empezar();

  /// Error dentro del reto: resta puntos pero NO lo termina.
  void penalizar(String concepto, int puntos) => _marco.widget.estado.sumar(concepto, -puntos);

  /// El jugador lo logró.
  void superado() => _marco._superado();

  /// true mientras el juego está detenido (pausa, pista o instrucciones).
  bool get suspendido => _marco.widget.estado.suspendido;
}

typedef ConstructorTablero = Widget Function(BuildContext context, ControlReto control);

enum _Fase { instrucciones, esperando, jugando, tiempoAgotado, terminado }

class MarcoReto extends StatefulWidget {
  const MarcoReto({
    super.key,
    required this.estado,
    required this.instrucciones,
    required this.tablero,
    required this.alTerminar,
  });

  final EstadoJuego estado;
  final InstruccionesReto instrucciones;
  final ConstructorTablero tablero;
  final ValueChanged<ResultadoReto> alTerminar;

  @override
  State<MarcoReto> createState() => _MarcoRetoState();
}

class _MarcoRetoState extends State<MarcoReto> {
  late final ControlReto _control = ControlReto._(this);
  _Fase _fase = _Fase.instrucciones;
  int _intento = 1;
  Timer? _tic;

  EstadoJuego get _e => widget.estado;
  int get _limite => widget.instrucciones.segundos;

  @override
  void initState() {
    super.initState();
    // revisa el tiempo 10 veces por segundo
    _tic = Timer.periodic(const Duration(milliseconds: 100), (_) => _revisarTiempo());
  }

  @override
  void dispose() {
    _tic?.cancel();
    super.dispose();
  }

  int get _restantes {
    final c = _e.cronoReto;
    if (!c.iniciado) return _limite;
    return (_limite - c.segundos).ceil().clamp(0, _limite);
  }

  void _revisarTiempo() {
    if (!mounted || _fase != _Fase.jugando) return;
    if (_e.cronoReto.segundos >= _limite) {
      _e.cronoReto.detener();
      if (_intento >= 2) {
        setState(() => _fase = _Fase.terminado);
        widget.alTerminar(ResultadoReto(superado: false, intento: _intento));
      } else {
        setState(() => _fase = _Fase.tiempoAgotado);
      }
      return;
    }
    setState(() {}); // refresca la cuenta atrás
  }

  void _empezar() {
    if (_fase != _Fase.esperando) return;
    _e.primerToque(); // tiempo del bonus del paso
    _e.cronoReto.iniciar(); // tiempo del intento
    setState(() => _fase = _Fase.jugando);
  }

  void _superado() {
    if (_fase != _Fase.jugando && _fase != _Fase.esperando) return;
    _e.cronoReto.detener();
    setState(() => _fase = _Fase.terminado);
    widget.alTerminar(ResultadoReto(superado: true, intento: _intento));
  }

  void _reintentar() {
    _e.cronoReto.reiniciar();
    setState(() {
      _intento = 2;
      _fase = _Fase.esperando;
    });
  }

  Future<void> _verInstrucciones() async {
    _e.suspender();
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: _TarjetaInstrucciones(
          instrucciones: widget.instrucciones,
          boton: 'VOLVER AL RETO',
          alAceptar: () => Navigator.pop(context),
        ),
      ),
    );
    _e.continuar();
  }

  @override
  Widget build(BuildContext context) {
    if (_fase == _Fase.instrucciones) {
      return _TarjetaInstrucciones(
        instrucciones: widget.instrucciones,
        boton: 'ENTENDIDO',
        alAceptar: () => setState(() => _fase = _Fase.esperando),
      );
    }
    final activo = _fase == _Fase.esperando || _fase == _Fase.jugando;
    final restantes = _restantes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.instrucciones.titulo, style: Tema.titulo.copyWith(fontSize: 22)),
        const SizedBox(height: 8),
        Row(
          children: [
            Text('Intento $_intento de 2', style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            // cuenta atrás
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: (restantes <= 5 && _fase == _Fase.jugando ? Tema.rojoClaro : Tema.azul).withValues(alpha: 0.7)),
              ),
              child: Row(
                children: [
                  Icon(_fase == _Fase.jugando ? Icons.timer : Icons.timer_outlined, size: 18, color: Tema.azulClaro),
                  const SizedBox(width: 4),
                  Text('$restantes s', style: const TextStyle(color: Tema.azulClaro, fontWeight: FontWeight.w800, fontSize: 15)),
                ],
              ),
            ),
            const SizedBox(width: 4),
            TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: _verInstrucciones,
              icon: const Icon(Icons.help_outline, size: 20),
              label: const Text('Instrucciones'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _fase == _Fase.esperando
              ? Container(
                  key: const ValueKey('aviso'),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: Tema.tarjeta(opacidad: 0.6),
                  child: const Row(
                    children: [
                      Icon(Icons.touch_app, color: Tema.azulClaro),
                      SizedBox(width: 8),
                      Expanded(child: Text('Toca una pieza para empezar. El tiempo está quieto.', style: TextStyle(fontWeight: FontWeight.w600))),
                    ],
                  ),
                )
              : const SizedBox(key: ValueKey('nada'), height: 0),
        ),
        const SizedBox(height: 10),
        // el tablero se crea de nuevo en cada intento (otra variación)
        AbsorbPointer(
          absorbing: !activo,
          child: Opacity(
            opacity: activo || _fase == _Fase.terminado ? 1 : 0.4,
            child: KeyedSubtree(key: ValueKey(_intento), child: widget.tablero(context, _control)),
          ),
        ),
        if (_fase == _Fase.tiempoAgotado) ...[
          const SizedBox(height: 12),
          const Text(
            '¡Se acabó el tiempo! Tienes UN reintento, con otra variación.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Tema.rojoClaro, fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 10),
          FilledButton(onPressed: _reintentar, child: const Text('REINTENTAR')),
        ],
      ],
    );
  }
}

class _TarjetaInstrucciones extends StatelessWidget {
  const _TarjetaInstrucciones({required this.instrucciones, required this.boton, required this.alAceptar});

  final InstruccionesReto instrucciones;
  final String boton;
  final VoidCallback alAceptar;

  @override
  Widget build(BuildContext context) {
    final i = instrucciones;
    Widget fila(IconData icono, Color color, String titulo, String texto) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icono, color: color, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: TextStyle(color: color, fontWeight: FontWeight.w800, letterSpacing: 1.5, fontSize: 13)),
                    const SizedBox(height: 2),
                    TextoNegrilla(texto, estilo: Tema.cuerpo.copyWith(fontSize: 15)),
                  ],
                ),
              ),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: Tema.tarjeta(opacidad: 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('INSTRUCCIONES', style: Tema.kicker),
          const SizedBox(height: 6),
          Text(i.titulo, style: Tema.titulo.copyWith(fontSize: 22)),
          const SizedBox(height: 14),
          fila(Icons.check_circle_outline, Tema.azulClaro, 'QUÉ HACER', i.hacer),
          fila(Icons.block, Tema.rojoClaro, 'QUÉ NO TOCAR', i.noTocar),
          fila(Icons.timer_outlined, Tema.azulClaro, 'TIEMPO',
              '${i.segundos} segundos. Empiezan a contar con tu **primer toque**, no ahora. Se detienen con la pausa y las pistas.'),
          const SizedBox(height: 4),
          FilledButton(onPressed: alAceptar, child: Text(boton)),
        ],
      ),
    );
  }
}
