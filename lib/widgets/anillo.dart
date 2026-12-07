// ============================================================
//  anillo.dart → el anillo holográfico de los paneles
//  (círculo de fondo + arco de avance + valor en el centro)
//  El arco se llena con una animación corta cuando aparece.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema.dart';

class Anillo extends StatelessWidget {
  const Anillo({
    super.key,
    required this.nivel,
    required this.valor,
    this.etiqueta,
    this.tamano = 76,
    this.color = Tema.azul,
  });

  /// Cuánto se llena el arco (0 a 1).
  final double nivel;
  final String valor;
  final String? etiqueta;
  final double tamano;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final grande = tamano >= 100;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: tamano,
          height: tamano,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: nivel.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) => CustomPaint(
              painter: _PintorAnillo(v, color),
              child: child,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: FittedBox(
                  child: Text(
                    valor,
                    style: TextStyle(
                      color: Tema.blanco,
                      fontWeight: FontWeight.w700,
                      fontSize: grande ? 22 : 15,
                      letterSpacing: grande ? 2 : 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (etiqueta != null) ...[
          const SizedBox(height: 6),
          SizedBox(
            width: tamano + 18,
            child: Text(
              etiqueta!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Tema.gris, fontSize: 12.5, height: 1.2),
            ),
          ),
        ],
      ],
    );
  }
}

class _PintorAnillo extends CustomPainter {
  _PintorAnillo(this.nivel, this.color);

  final double nivel;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final radio = size.shortestSide / 2 - 4;
    final fondo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = color.withValues(alpha: 0.15);
    canvas.drawCircle(centro, radio, fondo);

    final arco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio),
      -math.pi / 2,
      2 * math.pi * nivel,
      false,
      arco,
    );
  }

  @override
  bool shouldRepaint(_PintorAnillo old) => old.nivel != nivel || old.color != color;
}
