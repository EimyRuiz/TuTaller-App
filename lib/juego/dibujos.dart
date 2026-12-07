// ============================================================
//  dibujos.dart → dibujos con Canvas copiados de referencia/graficos.js
//    · pintarCarro      carro familiar (con llantas que giran, freno,
//                       estacionarias, faro con haz y humo del capó)
//    · pintarGrua       grúa (llantas que giran y baliza)
//    · CarroHolografico contorno azul del escáner, con zonas TCM y ECM
//    · BordePunteado    borde punteado (CSS "dashed"), que Flutter no trae
//  Las medidas son las mismas del SVG de la web:
//    carro: 0 a 370 de ancho, llantas en el piso en y ≈ 119
//    grúa:  0 a 400 de ancho, llantas en el piso en y = 150
//  Dibujos originales: sin logos ni marcas.
// ============================================================
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tema.dart';

const Color ambar = Color(0xFFFFB21F);

// ---------------- trazos del carro (iguales a graficos.js) ----------------

/// CUERPO: M10,80 L10,60 Q11,48 24,44 … Z
Path cuerpoCarro() => Path()
  ..moveTo(10, 80)
  ..lineTo(10, 60)
  ..quadraticBezierTo(11, 48, 24, 44)
  ..lineTo(42, 24)
  ..quadraticBezierTo(48, 15, 62, 14)
  ..lineTo(214, 13)
  ..quadraticBezierTo(232, 13, 248, 23)
  ..lineTo(286, 43)
  ..quadraticBezierTo(330, 48, 348, 56)
  ..quadraticBezierTo(357, 60, 357, 72)
  ..lineTo(355, 86)
  ..quadraticBezierTo(353, 92, 345, 92)
  ..lineTo(314, 92)
  ..arcToPoint(const Offset(246, 92), radius: const Radius.circular(34), clockwise: false)
  ..lineTo(114, 92)
  ..arcToPoint(const Offset(46, 92), radius: const Radius.circular(34), clockwise: false)
  ..lineTo(20, 92)
  ..quadraticBezierTo(10, 92, 10, 84)
  ..close();

/// VIDRIO_ATRAS: M48,42 L63,22 Q67,19 75,19 L148,19 L148,42 Z
Path vidrioAtras() => Path()
  ..moveTo(48, 42)
  ..lineTo(63, 22)
  ..quadraticBezierTo(67, 19, 75, 19)
  ..lineTo(148, 19)
  ..lineTo(148, 42)
  ..close();

/// VIDRIO_FRENTE: M156,42 L156,19 L212,19 Q226,19 238,27 L262,42 Z
Path vidrioFrente() => Path()
  ..moveTo(156, 42)
  ..lineTo(156, 19)
  ..lineTo(212, 19)
  ..quadraticBezierTo(226, 19, 238, 27)
  ..lineTo(262, 42)
  ..close();

/// Líneas de puertas y la línea del costado.
Path lineasCarro() => Path()
  ..moveTo(152, 44)
  ..lineTo(152, 88)
  ..moveTo(236, 44)
  ..quadraticBezierTo(240, 68, 238, 88)
  ..moveTo(28, 58)
  ..quadraticBezierTo(140, 50, 330, 55);

Path _poligono(List<double> p) {
  final path = Path()..moveTo(p[0], p[1]);
  for (var i = 2; i < p.length; i += 2) {
    path.lineTo(p[i], p[i + 1]);
  }
  return path..close();
}

Paint _relleno(Color c) => Paint()..color = c;
Paint _trazo(Color c, double ancho, {StrokeCap cap = StrokeCap.butt}) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = cap;

/// Lo que cambia del carro en cada cuadro de la intro.
class PoseCarro {
  const PoseCarro({
    this.giroLlantas = 0,
    this.freno = 0.25,
    this.intermitentes = 0,
    this.humo = const [],
    this.haz = true,
  });

  /// Ángulo de las llantas (radianes).
  final double giroLlantas;

  /// Opacidad de la luz de freno (0,25 apagada → 1 encendida).
  final double freno;

  /// Opacidad de las estacionarias.
  final double intermitentes;

  /// Nubes de humo: (centro, radio, opacidad) en medidas del carro.
  final List<(Offset, double, double)> humo;

  /// Haz de luz del faro.
  final bool haz;
}

/// Carro completo (carroSVG de graficos.js). Dibuja en medidas del carro.
void pintarCarro(Canvas c, PoseCarro pose, {Color pintura = const Color(0xFFB3121C)}) {
  final cuerpo = cuerpoCarro();
  // sombra en el piso
  c.drawOval(Rect.fromCenter(center: const Offset(182, 120), width: 352, height: 14), _relleno(Colors.black.withValues(alpha: 0.65)));
  // haz del faro
  if (pose.haz) {
    c.drawPath(
      _poligono([352, 62, 560, 34, 560, 104]),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(352, 0), const Offset(560, 0), [
          const Color(0xFFEAF6FF).withValues(alpha: 0.55),
          const Color(0x00EAF6FF),
        ]),
    );
  }
  // humo del capó (detrás de la carrocería, desenfocado)
  for (final (centro, r, op) in pose.humo) {
    if (op <= 0) continue;
    c.drawCircle(
      centro,
      r,
      Paint()
        ..color = const Color(0xFF8A8F99).withValues(alpha: op)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }
  // carrocería
  c.drawPath(
    cuerpo,
    Paint()
      ..shader = ui.Gradient.linear(const Offset(0, 13), const Offset(0, 92), [const Color(0xFFEF4650), pintura, const Color(0xFF4A050A)], [0, 0.35, 1]),
  );
  c.drawPath(cuerpo, _trazo(const Color(0xFF2A0306), 1));
  c.drawPath(Path()..moveTo(28, 58)..quadraticBezierTo(140, 50, 330, 55), _trazo(Colors.white.withValues(alpha: 0.4), 2));
  c.drawLine(const Offset(62, 12), const Offset(210, 11), _trazo(const Color(0xFF1D1D21), 3, cap: StrokeCap.round));
  // vidrios
  for (final (v, caja) in [(vidrioAtras(), const Rect.fromLTRB(48, 19, 148, 42)), (vidrioFrente(), const Rect.fromLTRB(156, 19, 262, 42))]) {
    c.drawPath(
      v,
      Paint()
        ..shader = ui.Gradient.linear(caja.topLeft, caja.bottomRight, [const Color(0xFF3A5675), const Color(0xFF101A28), const Color(0xFF060A11)], [0, 0.5, 1]),
    );
  }
  c.drawPath(_poligono([70, 22, 60, 40, 74, 40, 86, 22]), _relleno(Colors.white.withValues(alpha: 0.12)));
  c.drawPath(_poligono([170, 22, 162, 40, 172, 40, 182, 22]), _relleno(Colors.white.withValues(alpha: 0.12)));
  c.drawPath(
    Path()
      ..moveTo(152, 44)
      ..lineTo(152, 88)
      ..moveTo(236, 44)
      ..quadraticBezierTo(240, 68, 238, 88),
    _trazo(Colors.black.withValues(alpha: 0.45), 1.4),
  );
  // manijas, espejo, estribo y rejilla
  c.drawRRect(RRect.fromLTRBR(126, 50, 141, 53, const Radius.circular(1.5)), _relleno(const Color(0xFF2A0306)));
  c.drawRRect(RRect.fromLTRBR(208, 50, 223, 53, const Radius.circular(1.5)), _relleno(const Color(0xFF2A0306)));
  final espejo = _poligono([248, 40, 263, 36, 265, 44, 252, 46]);
  c.drawPath(espejo, _relleno(pintura));
  c.drawPath(espejo, _trazo(const Color(0xFF2A0306), 0.8));
  c.drawLine(const Offset(114, 89), const Offset(246, 89), _trazo(const Color(0xFF141417), 5));
  c.drawPath(_poligono([338, 74, 356, 74, 355, 85, 342, 85]), _relleno(const Color(0xFF101012)));
  // faro con brillo
  final faro = _poligono([334, 56, 354, 61, 353, 67, 336, 64]);
  c.drawPath(faro, Paint()..color = const Color(0xFFBFE6FF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
  c.drawPath(faro, _relleno(const Color(0xFFEAF6FF)));
  c.drawLine(const Offset(336, 66), const Offset(352, 68), _trazo(const Color(0xFFBFE6FF), 1.5));
  // luz de freno
  final stop = _poligono([10, 51, 23, 49, 23, 60, 10, 62]);
  c.drawPath(stop, _relleno(const Color(0xFF7A0A12)));
  c.drawPath(stop, _relleno(const Color(0xFFFF2A3A).withValues(alpha: pose.freno.clamp(0, 1))));
  // escape
  final escape = Rect.fromCenter(center: const Offset(24, 90), width: 12, height: 6);
  c.drawOval(escape, _relleno(const Color(0xFF1B1B1E)));
  c.drawOval(escape, _trazo(const Color(0xFF777777), 1));
  // estacionarias
  if (pose.intermitentes > 0) {
    final p = _relleno(ambar.withValues(alpha: pose.intermitentes));
    c.drawCircle(const Offset(349, 60), 4, p);
    c.drawCircle(const Offset(13, 56), 4, p);
  }
  _rueda(c, 80, pose.giroLlantas);
  _rueda(c, 280, pose.giroLlantas);
}

/// Llanta con rin de 5 radios y la mordaza roja del freno.
void _rueda(Canvas c, double cx, double giro) {
  c.save();
  c.translate(cx, 90);
  c.drawCircle(Offset.zero, 29, _relleno(const Color(0xFF0C0C0E)));
  c.drawCircle(Offset.zero, 27, _trazo(const Color(0xFF222327), 2));
  c.save();
  c.rotate(giro);
  c.drawCircle(Offset.zero, 20, _relleno(const Color(0xFF26282D)));
  c.drawCircle(Offset.zero, 20, _trazo(const Color(0xFFA7ADB5), 1.6));
  final radio = _trazo(const Color(0xFFCFD4DB), 4, cap: StrokeCap.round);
  for (var i = 0; i < 5; i++) {
    final a = i * 72 * math.pi / 180;
    c.drawLine(Offset.zero, Offset(math.cos(a) * 18, math.sin(a) * 18), radio);
  }
  c.drawCircle(Offset.zero, 5, _relleno(const Color(0xFFE3E6EA)));
  c.restore();
  c.drawPath(
    Path()
      ..moveTo(-9, -16)
      ..arcToPoint(const Offset(9, -16), radius: const Radius.circular(18)),
    _trazo(Tema.rojo, 5, cap: StrokeCap.round),
  );
  c.restore();
}

// ---------------- grúa (gruaSVG de graficos.js) ----------------

/// Lo que cambia de la grúa en cada cuadro.
class PoseGrua {
  const PoseGrua({this.giroLlantas = 0, this.baliza = 1});
  final double giroLlantas;
  final double baliza; // opacidad de la baliza (parpadea)
}

void pintarGrua(Canvas c, PoseGrua pose) {
  c.drawOval(Rect.fromCenter(center: const Offset(200, 151), width: 420, height: 14), _relleno(Colors.black.withValues(alpha: 0.65)));
  // brazo, cable y gancho
  final brazo = _poligono([230, 70, 64, 26, 54, 36, 220, 82]);
  c.drawPath(brazo, _relleno(const Color(0xFFC98A12)));
  c.drawPath(brazo, _trazo(const Color(0xFF5B3D05), 1));
  c.drawLine(const Offset(58, 32), const Offset(-4, 94), _trazo(const Color(0xFF9AA0A8), 2.5));
  c.drawPath(
    Path()
      ..moveTo(-4, 94)
      ..quadraticBezierTo(-12, 94, -12, 102)
      ..quadraticBezierTo(-12, 110, -4, 110),
    _trazo(const Color(0xFFCFD4DB), 4),
  );
  c.drawRRect(RRect.fromLTRBR(-16, 104, 60, 112, const Radius.circular(2)), _relleno(const Color(0xFF2B2B2F)));
  c.drawRect(const Rect.fromLTWH(40, 96, 360, 16), _relleno(const Color(0xFF1E1E22)));
  // caja con franjas amarillas y negras (patrón rotado 45°)
  const caja = Rect.fromLTWH(40, 70, 232, 26);
  c.save();
  c.clipRect(caja);
  c.drawRect(caja, _relleno(const Color(0xFFE6A21A)));
  c.rotate(math.pi / 4);
  final negro = _relleno(const Color(0xFF1B1B1B));
  for (var k = -6; k < 30; k++) {
    c.drawRect(Rect.fromLTWH(k * 16.0, -400, 8, 800), negro);
  }
  c.restore();
  c.drawRect(caja, _trazo(const Color(0xFF5B3D05), 1));
  // cabina
  final cabina = Path()
    ..moveTo(270, 96)
    ..lineTo(270, 30)
    ..quadraticBezierTo(270, 22, 278, 22)
    ..lineTo(340, 22)
    ..quadraticBezierTo(350, 22, 356, 30)
    ..lineTo(384, 62)
    ..quadraticBezierTo(392, 66, 396, 72)
    ..lineTo(396, 96)
    ..close();
  c.drawPath(cabina, _relleno(const Color(0xFFE9E9EE)));
  c.drawPath(cabina, _trazo(const Color(0xFF9AA0A8), 1));
  c.drawPath(_poligono([282, 32, 338, 32, 360, 60, 282, 60]), _relleno(const Color(0xFF14212F)));
  c.drawPath(_poligono([290, 34, 304, 34, 296, 58, 286, 58]), _relleno(Colors.white.withValues(alpha: 0.15)));
  final texto = TextPainter(
    text: const TextSpan(
      text: 'GRÚA 24H',
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Tema.rojo, letterSpacing: 1),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  texto.paint(c, Offset(292, 84 - texto.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
  // baliza con su destello
  c.drawRRect(RRect.fromLTRBR(300, 13, 326, 22, const Radius.circular(3)), _relleno(ambar.withValues(alpha: pose.baliza)));
  c.drawCircle(
    const Offset(313, 17),
    26,
    Paint()
      ..shader = ui.Gradient.radial(const Offset(313, 17), 26, [ambar.withValues(alpha: 0.9 * pose.baliza), ambar.withValues(alpha: 0)]),
  );
  c.drawRect(const Rect.fromLTWH(390, 74, 8, 8), _relleno(const Color(0xFFEAF6FF)));
  c.drawRect(const Rect.fromLTWH(40, 76, 6, 12), _relleno(const Color(0xFFFF2A3A)));
  _ruedaGrua(c, 110, pose.giroLlantas);
  _ruedaGrua(c, 330, pose.giroLlantas);
}

void _ruedaGrua(Canvas c, double cx, double giro) {
  c.save();
  c.translate(cx, 120);
  c.drawCircle(Offset.zero, 30, _relleno(const Color(0xFF0C0C0E)));
  c.rotate(giro);
  c.drawCircle(Offset.zero, 18, _relleno(const Color(0xFF3A3C42)));
  c.drawCircle(Offset.zero, 18, _trazo(const Color(0xFF9AA0A8), 2));
  final cruz = _trazo(const Color(0xFFBFC4CB), 3);
  c.drawLine(const Offset(0, -17), const Offset(0, 17), cruz);
  c.drawLine(const Offset(-17, 0), const Offset(17, 0), cruz);
  c.drawCircle(Offset.zero, 5, _relleno(const Color(0xFFDDDDDD)));
  c.restore();
}

// ---------------- punteado ----------------

/// Recorre [fuente] y devuelve solo los trazos (guion, espacio, guion…).
Path punteado(Path fuente, double guion, double espacio) {
  final out = Path();
  for (final m in fuente.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      out.addPath(m.extractPath(d, math.min(d + guion, m.length)), Offset.zero);
      d += guion + espacio;
    }
  }
  return out;
}

/// Borde punteado redondeado (como "border: 2px dashed" en CSS).
class BordePunteado extends CustomPainter {
  BordePunteado({required this.color, this.ancho = 2, this.radio = 12, this.guion = 6, this.espacio = 4, this.solido = false});
  final Color color;
  final double ancho, radio, guion, espacio;
  final bool solido;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).deflate(ancho / 2), Radius.circular(radio));
    final p = Path()..addRRect(r);
    canvas.drawPath(solido ? p : punteado(p, guion, espacio), _trazo(color, ancho));
  }

  @override
  bool shouldRepaint(BordePunteado old) => old.color != color || old.solido != solido || old.ancho != ancho;
}

// ---------------- carro holográfico ----------------

/// Contorno azul del carro con brillo, como `.contorno` de style.css:
/// trazo azul de 2, resplandor azul y zonas TCM/ECM en ámbar punteado.
class CarroHolografico extends StatelessWidget {
  const CarroHolografico({super.key, this.zonas = true});

  /// Muestra los rectángulos ámbar del TCM y el ECM.
  final bool zonas;

  /// Proporción del dibujo (viewBox 370 × 130).
  static const double proporcion = 370 / 130;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: proporcion,
      child: CustomPaint(painter: _PintorContorno(zonas: zonas)),
    );
  }
}

class _PintorContorno extends CustomPainter {
  _PintorContorno({required this.zonas});
  final bool zonas;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 370;
    canvas.save();
    canvas.scale(s);
    final trazos = Path()
      ..addPath(cuerpoCarro(), Offset.zero)
      ..addPath(vidrioAtras(), Offset.zero)
      ..addPath(vidrioFrente(), Offset.zero)
      ..addPath(lineasCarro(), Offset.zero)
      ..addOval(Rect.fromCircle(center: const Offset(80, 90), radius: 27))
      ..addOval(Rect.fromCircle(center: const Offset(80, 90), radius: 16))
      ..addOval(Rect.fromCircle(center: const Offset(280, 90), radius: 27))
      ..addOval(Rect.fromCircle(center: const Offset(280, 90), radius: 16));
    // resplandor (drop-shadow 0 0 6px rgba(53,180,255,.8))
    canvas.drawPath(
      trazos,
      _trazo(Tema.azul.withValues(alpha: 0.8), 2.4)
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 / s),
    );
    canvas.drawPath(trazos, _trazo(Tema.azul, 2)..strokeJoin = StrokeJoin.round);
    if (zonas) {
      for (final r in const [Rect.fromLTWH(150, 70, 44, 16), Rect.fromLTWH(292, 50, 38, 18)]) {
        final rr = RRect.fromRectAndRadius(r, const Radius.circular(3));
        canvas.drawRRect(rr, _relleno(ambar.withValues(alpha: 0.12)));
        canvas.drawPath(punteado(Path()..addRRect(rr), 4, 3), _trazo(ambar, 1.5));
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorContorno old) => old.zonas != zonas;
}

/// Ícono "chip" de graficos.js (se usa para el ECM).
class IconoChip extends StatelessWidget {
  const IconoChip({super.key, this.color = Tema.azul, this.tamano = 24});
  final Color color;
  final double tamano;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: tamano, child: CustomPaint(painter: _PintorChip(color)));
}

class _PintorChip extends CustomPainter {
  _PintorChip(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final p = _trazo(color, 2.2, cap: StrokeCap.round);
    canvas.drawRRect(RRect.fromLTRBR(12, 12, 36, 36, const Radius.circular(3)), p);
    canvas.drawRRect(RRect.fromLTRBR(18, 18, 30, 30, const Radius.circular(1.5)), p);
    for (var i = 0; i < 3; i++) {
      final k = 17.0 + i * 7;
      canvas.drawLine(Offset(k, 6), Offset(k, 12), p);
      canvas.drawLine(Offset(k, 36), Offset(k, 42), p);
      canvas.drawLine(Offset(6, k), Offset(12, k), p);
      canvas.drawLine(Offset(36, k), Offset(42, k), p);
    }
  }

  @override
  bool shouldRepaint(_PintorChip old) => old.color != color;
}
