// ============================================================
//  reto_llenar.dart → mini reto LLENAR (caso P17F900)
//  La barra se llena mientras se mantiene el dedo presionado.
//  Hay que soltar DENTRO de la zona objetivo.
//    · se pasa de la zona → se derrama (−derrame), el nivel baja
//      y la zona cambia de altura (el reto sigue)
//    · suelta por debajo → el nivel se queda y puede seguir llenando
//  La zona cambia de altura en cada intento (variación al azar).
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../tema.dart';
import '../config_juego.dart';
import 'reto_base.dart';

/// Velocidad de llenado (% de la barra por segundo).
const double _velocidad = 22;

/// Alto de la zona objetivo (% de la barra).
const double _altoZona = 12;

class TableroLlenar extends StatefulWidget {
  const TableroLlenar({super.key, required this.control, required this.etiqueta});

  final ControlReto control;
  final String etiqueta;

  @override
  State<TableroLlenar> createState() => _TableroLlenarState();
}

class _TableroLlenarState extends State<TableroLlenar> with SingleTickerProviderStateMixin {
  late final AnimationController _tic = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  final _azar = math.Random();
  final Stopwatch _reloj = Stopwatch()..start();
  Duration _ultimo = Duration.zero;

  double _nivel = 0;
  late double _zonaMin;
  bool _presionado = false;
  bool _listo = false;
  int _derrames = 0;
  String? _aviso;

  double get _zonaMax => _zonaMin + _altoZona;

  @override
  void initState() {
    super.initState();
    _zonaMin = _nuevaZona(desde: 0);
    _tic.addListener(_alTic);
    _tic.repeat();
  }

  @override
  void dispose() {
    _tic.dispose();
    super.dispose();
  }

  /// Zona al azar entre 40 % y 80 %, siempre por encima del nivel actual.
  double _nuevaZona({required double desde}) {
    final minimo = math.max(40.0, desde + 10);
    return minimo + _azar.nextDouble() * (80 - minimo).clamp(0, 40);
  }

  void _alTic() {
    final ahora = _reloj.elapsed;
    final dt = (ahora - _ultimo).inMicroseconds / 1e6;
    _ultimo = ahora;
    if (!_presionado || _listo || widget.control.suspendido) return;
    setState(() {
      _nivel = math.min(100, _nivel + _velocidad * dt);
      if (_nivel > _zonaMax) _derramar();
    });
  }

  void _derramar() {
    _presionado = false; // hay que volver a presionar
    _derrames++;
    widget.control.penalizar('Derrame de aceite', Puntos.derrame);
    HapticFeedback.mediumImpact();
    _nivel = 20 + _azar.nextDouble() * 10; // se pierde aceite al derramarse
    _zonaMin = _nuevaZona(desde: _nivel);
    _aviso = '¡Se derramó! (−${Puntos.derrame}). La zona cambió de altura.';
  }

  void _tocar() {
    if (_listo) return;
    widget.control.empezar();
    setState(() {
      _presionado = true;
      _aviso = null;
    });
  }

  void _soltar() {
    if (!_presionado) return;
    _presionado = false;
    if (_nivel >= _zonaMin && _nivel <= _zonaMax) {
      setState(() => _listo = true);
      HapticFeedback.lightImpact();
      widget.control.superado();
    } else {
      setState(() => _aviso = 'Te falta: sigue llenando.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final dentro = _nivel >= _zonaMin && _nivel <= _zonaMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: SizedBox(
            width: 140,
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
        if (_derrames > 0)
          Text('Derrames: $_derrames', textAlign: TextAlign.center, style: const TextStyle(color: Tema.gris, fontSize: 13)),
        const SizedBox(height: 8),
        SizedBox(
          height: 22,
          child: _aviso == null
              ? null
              : Text(
                  _aviso!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _aviso!.startsWith('¡Se') ? Tema.rojoClaro : Tema.gris, fontWeight: FontWeight.w600),
                ),
        ),
        const SizedBox(height: 8),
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
                _listo ? '¡NIVEL CORRECTO!' : (_presionado ? 'LLENANDO… SUELTA EN LA ZONA' : 'MANTÉN PARA LLENAR'),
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
    // zona objetivo (verde, como dice la ayuda del reto en casos.js)
    canvas.drawRect(Rect.fromLTRB(0, y(zonaMax), ancho, y(zonaMin)), Paint()..color = Tema.verde.withValues(alpha: 0.18));
    // aceite (ATF rojo)
    canvas.drawRect(Rect.fromLTRB(0, y(nivel), ancho, size.height), Paint()..color = const Color(0xFFC8102E).withValues(alpha: 0.75));
    canvas.restore();

    canvas.drawRRect(
      tanque,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Tema.gris.withValues(alpha: 0.6),
    );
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
