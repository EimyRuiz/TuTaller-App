// ============================================================
//  intro.dart → escena corta (unos 9 s) antes del caso
//  De noche: el carro llega, se enciende la luz de motor, sale
//  humo y llega la grúa. El botón SALTAR siempre está visible.
//  Dibujos: assets/svg/carro.svg y grua.svg (de graficos.js);
//  el cielo, la vía y el humo se pintan con CustomPainter.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema.dart';
import '../widgets/iconos.dart';
import 'estado_juego.dart';

const double _propCarro = 370 / 130; // viewBox de carro.svg
const double _propGrua = 425 / 170; // viewBox de grua.svg

class IntroJuego extends StatefulWidget {
  const IntroJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<IntroJuego> createState() => _IntroJuegoState();
}

class _IntroJuegoState extends State<IntroJuego> with SingleTickerProviderStateMixin {
  static const _duracion = Duration(milliseconds: 9000);
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: _duracion);
  bool _salio = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) _seguir();
    });
    _ctrl.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // sin animaciones en el celular: se salta la intro
    if (MediaQuery.of(context).disableAnimations) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _seguir());
    }
  }

  void _seguir() {
    if (_salio || !mounted) return;
    _salio = true;
    widget.estado.siguiente();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Avance (0 a 1) dentro de un tramo [desde, hasta] en segundos.
  double _tramo(double t, double desde, double hasta, [Curve curva = Curves.easeOut]) {
    final v = ((t - desde) / (hasta - desde)).clamp(0.0, 1.0);
    return curva.transform(v);
  }

  String _texto(double t) {
    if (t < 3) return 'De noche, en plena vía…';
    if (t < 5.5) return 'Se enciende la luz de motor y sale humo.';
    return 'La grúa lo lleva a TuTaller. ¡Tú haces el diagnóstico!';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth, h = c.maxHeight;
              final piso = h * 0.62; // línea del piso
              final anchoCarro = w * 0.58;
              final altoCarro = anchoCarro / _propCarro;
              final anchoGrua = w * 0.62;
              final altoGrua = anchoGrua / _propGrua;

              return AnimatedBuilder(
                animation: _ctrl,
                builder: (context, _) {
                  final t = _ctrl.value * _duracion.inMilliseconds / 1000;
                  // el carro entra (0–2,5 s) y se detiene
                  final xCarro = -anchoCarro + (w * 0.04 + anchoCarro) * _tramo(t, 0, 2.5, Curves.easeOutCubic);
                  // la grúa entra por la derecha (5,5–8 s) y queda frente al carro
                  final xFinalGrua = xCarro + anchoCarro + w * 0.02;
                  final xGrua = w + (xFinalGrua - w) * _tramo(t, 5.5, 8, Curves.easeOutCubic);
                  final luz = t > 2.8; // luz de motor encendida
                  final parpadeo = luz && (t * 2.5).floor().isEven;
                  final humo = _tramo(t, 3.2, 4.2);
                  return Stack(
                    children: [
                      Positioned.fill(child: CustomPaint(painter: _PintorNoche(piso: piso))),
                      // humo saliendo del capó (frente del carro = derecha)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _PintorHumo(
                            origen: Offset(xCarro + anchoCarro * 0.84, piso - altoCarro * 0.62),
                            tiempo: t,
                            intensidad: humo,
                          ),
                        ),
                      ),
                      Positioned(
                        left: xCarro,
                        top: piso - altoCarro * (119 / 130),
                        child: SvgPicture.asset('assets/svg/carro.svg', width: anchoCarro, height: altoCarro),
                      ),
                      // luz "check engine" sobre el carro
                      Positioned(
                        left: xCarro + anchoCarro * 0.5 - 26,
                        top: piso - altoCarro - 70,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 120),
                          opacity: luz ? (parpadeo ? 1 : 0.35) : 0,
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black,
                              border: Border.all(color: const Color(0xFFFFB21F), width: 2),
                              boxShadow: const [BoxShadow(color: Color(0x88FFB21F), blurRadius: 18)],
                            ),
                            child: const Center(child: Icono(TipoIcono.motor, color: Color(0xFFFFB21F), tamano: 34)),
                          ),
                        ),
                      ),
                      Positioned(
                        left: xGrua,
                        top: piso - altoGrua * (160 / 170),
                        child: SvgPicture.asset('assets/svg/grua.svg', width: anchoGrua, height: altoGrua),
                      ),
                      // texto de la escena
                      Positioned(
                        left: 24,
                        right: 24,
                        top: piso + 40,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          child: Text(
                            _texto(t),
                            key: ValueKey(_texto(t)),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontFamily: Tema.letraTitulo, fontSize: 21, color: Tema.blanco, height: 1.3),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
        // botón SALTAR, siempre visible
        Positioned(
          top: 8,
          right: 12,
          child: SafeArea(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(96, 48),
                foregroundColor: Tema.blanco,
                side: const BorderSide(color: Tema.gris),
                textStyle: const TextStyle(letterSpacing: 3, fontWeight: FontWeight.w700),
              ),
              onPressed: _seguir,
              child: const Text('SALTAR'),
            ),
          ),
        ),
      ],
    );
  }
}

/// Cielo de noche, estrellas fijas y la vía.
class _PintorNoche extends CustomPainter {
  _PintorNoche({required this.piso});
  final double piso;

  @override
  void paint(Canvas canvas, Size size) {
    final cielo = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF02040A), Color(0xFF0B1426)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, piso));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, piso), cielo);

    // estrellas (siempre las mismas: semilla fija)
    final azar = math.Random(7);
    final estrella = Paint()..color = Colors.white.withValues(alpha: 0.7);
    for (var i = 0; i < 40; i++) {
      canvas.drawCircle(Offset(azar.nextDouble() * size.width, azar.nextDouble() * piso * 0.7), azar.nextDouble() * 1.2 + 0.3, estrella);
    }

    // vía
    canvas.drawRect(Rect.fromLTWH(0, piso, size.width, size.height - piso), Paint()..color = const Color(0xFF0A0A0C));
    final linea = Paint()
      ..color = const Color(0xFF3A3C42)
      ..strokeWidth = 3;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, piso + 24), Offset(x + 20, piso + 24), linea);
    }
    canvas.drawLine(Offset(0, piso), Offset(size.width, piso), Paint()..color = const Color(0xFF1E1E22)..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_PintorNoche old) => old.piso != piso;
}

/// Nubes de humo que suben y se desvanecen.
class _PintorHumo extends CustomPainter {
  _PintorHumo({required this.origen, required this.tiempo, required this.intensidad});
  final Offset origen;
  final double tiempo;
  final double intensidad;

  @override
  void paint(Canvas canvas, Size size) {
    if (intensidad <= 0) return;
    const nubes = 6;
    for (var i = 0; i < nubes; i++) {
      final fase = ((tiempo * 0.45) + i / nubes) % 1; // 0 = recién sale, 1 = se disipa
      final r = 8 + fase * 26;
      final pos = origen + Offset(math.sin((fase + i) * 3) * 10 - fase * 20, -fase * 90);
      final p = Paint()..color = const Color(0xFF9AA0A8).withValues(alpha: (1 - fase) * 0.35 * intensidad);
      canvas.drawCircle(pos, r, p);
    }
  }

  @override
  bool shouldRepaint(_PintorHumo old) => old.tiempo != tiempo || old.intensidad != intensidad || old.origen != origen;
}
