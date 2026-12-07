// ============================================================
//  iconos.dart → íconos originales en SVG (de referencia/graficos.js)
//  Se pintan del color que se pida, igual que "currentColor" en la página.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum TipoIcono { engranaje, motor, jugar, estrella }

class Icono extends StatelessWidget {
  const Icono(this.tipo, {super.key, this.color = Colors.white, this.tamano = 32});

  final TipoIcono tipo;
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      _svg(tipo),
      width: tamano,
      height: tamano,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

String _svg(TipoIcono t) {
  switch (t) {
    case TipoIcono.engranaje:
      return _engranaje;
    case TipoIcono.motor:
      return '<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg"><path fill="#fff" d="M9 19h5v-4h5v-3h10v3h4l4 4h3v-3h4v16h-4v-3h-3l-5 6H17l-3-4H9z"/></svg>';
    case TipoIcono.jugar:
      return '<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg"><path fill="#fff" d="M16 10l24 14-24 14z"/></svg>';
    case TipoIcono.estrella:
      return '<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg"><path fill="#fff" d="M24 5l5.6 12.2 13.4 1.4-10 9 2.9 13.2L24 34l-11.9 6.8L15 27.6l-10-9 13.4-1.4z"/></svg>';
  }
}

// Engranaje de 9 dientes (misma fórmula que graficos.js)
final String _engranaje = () {
  const n = 9;
  const r1 = 15.0, r2 = 20.0;
  const w = math.pi / n * 0.55;
  final d = StringBuffer();
  for (var i = 0; i < n; i++) {
    final t = (i * 2 * math.pi) / n;
    final p = [
      [r1, t - w * 1.25],
      [r2, t - w * 0.7],
      [r2, t + w * 0.7],
      [r1, t + w * 1.25],
    ];
    for (var k = 0; k < p.length; k++) {
      final r = p[k][0], a = p[k][1];
      d.write(i == 0 && k == 0 ? 'M' : 'L');
      d.write('${(24 + r * math.cos(a)).toStringAsFixed(1)},${(24 + r * math.sin(a)).toStringAsFixed(1)}');
    }
  }
  return '<svg viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg" fill="none" stroke="#fff" '
      'stroke-width="2.2" stroke-linejoin="round"><path d="${d}Z"/><circle cx="24" cy="24" r="6"/></svg>';
}();
