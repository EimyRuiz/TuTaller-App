// ============================================================
//  reloj_aguja.dart → reloj de aguja dibujado con CustomPainter
//  SIN colores verde/rojo ni zonas "buena/mala": solo números.
//  El jugador interpreta la lectura.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema.dart';

class RelojAguja extends StatelessWidget {
  const RelojAguja({
    super.key,
    required this.minimo,
    required this.maximo,
    required this.valor,
    required this.marcas,
    required this.unidad,
    this.tamano = 132,
    this.activo = false,
  });

  final double minimo;
  final double maximo;

  /// Dónde apunta la aguja ahora (ya con temblor si lo hay).
  final double valor;

  /// Números grandes de la escala.
  final List<double> marcas;
  final String unidad;
  final double tamano;

  /// Brillo azul cuando se está midiendo.
  final bool activo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamano,
      height: tamano * 0.86,
      child: CustomPaint(
        painter: _PintorReloj(minimo: minimo, maximo: maximo, valor: valor, marcas: marcas, unidad: unidad, activo: activo),
      ),
    );
  }
}

class _PintorReloj extends CustomPainter {
  _PintorReloj({
    required this.minimo,
    required this.maximo,
    required this.valor,
    required this.marcas,
    required this.unidad,
    required this.activo,
  });

  final double minimo, maximo, valor;
  final List<double> marcas;
  final String unidad;
  final bool activo;

  // El arco va de 150° a 390° (240° en total), como un reloj de tablero.
  static const double _inicio = 150 * math.pi / 180;
  static const double _barrido = 240 * math.pi / 180;

  double _angulo(double v) => _inicio + _barrido * ((v - minimo) / (maximo - minimo)).clamp(-0.02, 1.02);

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.width / 2);
    final radio = size.width / 2 - 6;

    // esfera
    canvas.drawCircle(centro, radio + 4, Paint()..color = const Color(0xFF08090B));
    canvas.drawCircle(
      centro,
      radio + 4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = (activo ? Tema.azul : Tema.gris).withValues(alpha: activo ? 0.9 : 0.35),
    );

    // arco de la escala (un solo color neutro)
    canvas.drawArc(
      Rect.fromCircle(center: centro, radius: radio - 2),
      _inicio,
      _barrido,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Tema.gris.withValues(alpha: 0.5),
    );

    // rayitas pequeñas: 4 entre cada número
    final rayaFina = Paint()
      ..color = Tema.gris.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    final rayaGruesa = Paint()
      ..color = Tema.blanco
      ..strokeWidth = 2;
    for (var i = 0; i < marcas.length; i++) {
      final a = _angulo(marcas[i]);
      canvas.drawLine(centro + _polar(a, radio - 12), centro + _polar(a, radio - 2), rayaGruesa);
      if (i < marcas.length - 1) {
        for (var k = 1; k < 5; k++) {
          final v = marcas[i] + (marcas[i + 1] - marcas[i]) * k / 5;
          final b = _angulo(v);
          canvas.drawLine(centro + _polar(b, radio - 7), centro + _polar(b, radio - 2), rayaFina);
        }
      }
      // número
      final tp = TextPainter(
        text: TextSpan(
          text: _formato(marcas[i]),
          style: TextStyle(color: Tema.blanco.withValues(alpha: 0.85), fontSize: size.width * 0.085, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final p = centro + _polar(a, radio - 24);
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }

    // unidad
    final tu = TextPainter(
      text: TextSpan(text: unidad, style: TextStyle(color: Tema.gris, fontSize: size.width * 0.09, letterSpacing: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    tu.paint(canvas, centro + Offset(-tu.width / 2, radio * 0.42));

    // aguja
    final a = _angulo(valor);
    final aguja = Paint()
      ..color = activo ? Tema.azulClaro : Tema.blanco
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(centro - _polar(a, 10), centro + _polar(a, radio - 10), aguja);
    canvas.drawCircle(centro, 6, Paint()..color = Tema.grisOscuro);
    canvas.drawCircle(centro, 3, Paint()..color = Tema.blanco);
  }

  Offset _polar(double a, double r) => Offset(math.cos(a) * r, math.sin(a) * r);

  String _formato(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1).replaceAll('.', ',');

  @override
  bool shouldRepaint(_PintorReloj old) => old.valor != valor || old.activo != activo || old.minimo != minimo || old.maximo != maximo;
}

/// Barra vertical de nivel (para el aceite), con marcas MIN y MAX.
class BarraNivel extends StatelessWidget {
  const BarraNivel({super.key, required this.nivel, required this.minimo, required this.maximo, this.alto = 100});

  /// Nivel en % (0 a 100). Si es null, la barra está vacía (sin medir).
  final double? nivel;
  final double minimo;
  final double maximo;
  final double alto;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: alto,
      child: CustomPaint(painter: _PintorNivel(nivel: nivel, minimo: minimo, maximo: maximo)),
    );
  }
}

class _PintorNivel extends CustomPainter {
  _PintorNivel({required this.nivel, required this.minimo, required this.maximo});
  final double? nivel;
  final double minimo, maximo;

  @override
  void paint(Canvas canvas, Size size) {
    const anchoTubo = 14.0;
    final tubo = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, anchoTubo, size.height), const Radius.circular(7));
    canvas.drawRRect(tubo, Paint()..color = const Color(0xFF08090B));
    if (nivel != null) {
      final h = size.height * (nivel!.clamp(0, 100) / 100);
      canvas.save();
      canvas.clipRRect(tubo);
      canvas.drawRect(Rect.fromLTWH(0, size.height - h, anchoTubo, h), Paint()..color = Tema.azul.withValues(alpha: 0.75));
      canvas.restore();
    }
    canvas.drawRRect(
      tubo,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Tema.gris.withValues(alpha: 0.5),
    );
    // marcas MIN y MAX (como en una varilla)
    for (final m in [(maximo, 'MAX'), (minimo, 'MIN')]) {
      final y = size.height * (1 - m.$1 / 100);
      canvas.drawLine(Offset(0, y), Offset(anchoTubo + 4, y), Paint()..color = Tema.blanco..strokeWidth = 1.5);
      final tp = TextPainter(
        text: TextSpan(text: m.$2, style: const TextStyle(color: Tema.gris, fontSize: 10, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(anchoTubo + 6, y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_PintorNivel old) => old.nivel != nivel;
}
