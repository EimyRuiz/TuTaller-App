// ============================================================
//  intro.dart → cinemática corta (14,3 s), igual a referencia/intro.js
//
//  Línea de tiempo (la misma de style.css, sección "INTRO"):
//    0.0 s  el carro avanza por la avenida de noche
//    2.4 s  aparece el tablero: se enciende la luz "check engine"
//    5.6 s  el carro se detiene, prenden las estacionarias y sale humo del capó
//    7.3 s  llega la grúa en reversa
//    9.9 s  engancha el carro y lo levanta
//   10.9 s  la grúa se lo lleva al taller
//   13.4 s  fundido a negro → 14,3 s pasa sola al escáner (o antes, con SALTAR)
//
//  La escena de la web mide 1200 × 600. En el celular parado se muestra
//  la parte donde pasa la acción, a todo lo ancho, y el cielo y la calle
//  se alargan hacia arriba y hacia abajo para llenar la pantalla.
//  Con la pausa del juego la intro se congela (como en motor.js).
// ============================================================
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tema.dart';
import '../widgets/iconos.dart';
import 'dibujos.dart';
import 'estado_juego.dart';

/// Milisegundos hasta pasar al escáner (DURACION_INTRO de intro.js).
const int duracionIntro = 14300;

/// Parte de la escena (en x) que se ve a lo ancho del celular.
const double _verDesde = 260, _verHasta = 1110;

// curvas de style.css (cubic-bezier)
const _arranca = Cubic(.15, .55, .35, 1);
const _llegaGrua = Cubic(.2, .65, .35, 1);
const _seVan = Cubic(.55, 0, .85, .5);
const _aguja = Cubic(.4, 0, .3, 1);
const _entra = Cubic(.2, .8, .2, 1);

class IntroJuego extends StatefulWidget {
  const IntroJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<IntroJuego> createState() => _IntroJuegoState();
}

class _IntroJuegoState extends State<IntroJuego> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: duracionIntro));
  final _escena = _Escena();
  bool _salio = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) _seguir();
    });
    widget.estado.addListener(_alCambiarEstado);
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

  /// Pausa del juego → la intro se congela; al continuar sigue donde iba.
  void _alCambiarEstado() {
    if (_salio) return;
    if (widget.estado.suspendido) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating && !_ctrl.isCompleted) {
      _ctrl.forward();
    }
  }

  void _seguir() {
    if (_salio || !mounted) return;
    _salio = true;
    widget.estado.siguiente();
  }

  @override
  void dispose() {
    widget.estado.removeListener(_alCambiarEstado);
    _ctrl.dispose();
    _escena.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arriba = MediaQuery.paddingOf(context).top;
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth, h = c.maxHeight;
        final franja = h * 0.06; // franjas de cine (6vh)
        final ancho = w;
        return AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value * duracionIntro / 1000;
            return Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _PintorEscena(_escena, t))),
                // franjas de cine
                Positioned(left: 0, right: 0, top: 0, height: franja, child: const ColoredBox(color: Colors.black)),
                Positioned(left: 0, right: 0, bottom: 0, height: franja, child: const ColoredBox(color: Colors.black)),
                // tablero con la luz de falla
                Positioned(top: franja + 10 + arriba, right: math.min(80, math.max(16, ancho * 0.05)), width: 150, child: _Tablero(t: t)),
                // textos
                Positioned(left: 16, right: 16, bottom: franja + 96, child: _Leyendas(t: t)),
                // fundido a negro al final
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(color: Colors.black.withValues(alpha: Curves.ease.transform(((t - 13.4) / 0.9).clamp(0.0, 1.0)))),
                  ),
                ),
                Positioned(right: 16, bottom: franja + 16, child: _BotonSaltar(alTocar: _seguir)),
              ],
            );
          },
        );
      },
    );
  }
}

// ======================= escena (cielo, ciudad, carro, grúa) =======================

class _Estrella {
  _Estrella(this.p, this.r, this.op, this.titila);
  final Offset p;
  final double r, op;
  final double? titila; // retraso del titileo (null = fija)
}

class _Ventana {
  _Ventana(this.rect, this.color, this.op, this.parpadea);
  final Rect rect;
  final Color color;
  final double op;
  final double? parpadea; // retraso del parpadeo (null = fija)
}

/// Datos fijos de la escena (siempre iguales: semilla fija, como azarFijo de la web).
class _Escena {
  _Escena() {
    // estrellas del cielo (80, una de cada 3 titila)
    final r = math.Random(77);
    for (var i = 0; i < 80; i++) {
      final p = Offset(r.nextDouble() * 1200, r.nextDouble() * 230);
      estrellas.add(_Estrella(p, 0.6 + r.nextDouble() * 1.2, 0.3 + r.nextDouble() * 0.6, i % 3 == 0 ? r.nextDouble() * 4 : null));
    }
    // más estrellas para el cielo alargado de la pantalla vertical
    for (var i = 0; i < 70; i++) {
      final p = Offset(r.nextDouble() * 1200, -r.nextDouble() * 700);
      estrellas.add(_Estrella(p, 0.6 + r.nextDouble() * 1.2, 0.3 + r.nextDouble() * 0.6, i % 3 == 0 ? r.nextDouble() * 4 : null));
    }
    // ciudad: edificios altos con ventanas y edificios bajos
    final a = math.Random(20240611);
    for (double x = -20; x < 1220;) {
      final an = 60 + a.nextDouble() * 90, al = 150 + a.nextDouble() * 230, y = 470 - al;
      lejos.add(Rect.fromLTWH(x, y, an, al));
      if (a.nextDouble() < 0.3) lejos.add(Rect.fromLTWH(x + an / 2 - 1, y - 26, 2, 26)); // antena
      for (var vy = y + 14; vy < 452; vy += 22) {
        for (var vx = x + 9; vx < x + an - 12; vx += 15) {
          if (a.nextDouble() > 0.32) continue;
          final tibia = a.nextDouble() < 0.78;
          final parpadea = a.nextDouble() < 0.07 ? a.nextDouble() * 6 : null;
          ventanas.add(_Ventana(Rect.fromLTWH(vx, vy, 7, 10), tibia ? const Color(0xFFFFCF7A) : const Color(0xFF8FD6FF), 0.3 + a.nextDouble() * 0.55, parpadea));
        }
      }
      x += an + 4 + a.nextDouble() * 12;
    }
    for (double x = -40; x < 1240;) {
      final an = 90 + a.nextDouble() * 120, al = 60 + a.nextDouble() * 110;
      cerca.add(Rect.fromLTWH(x, 470 - al, an, al));
      x += an + a.nextDouble() * 30;
    }
  }

  final estrellas = <_Estrella>[];
  final lejos = <Rect>[];
  final cerca = <Rect>[];
  final ventanas = <_Ventana>[];

  ui.Picture? _capaLejos, _capaCerca;

  /// Luna, edificios altos y ventanas fijas (se dibujan una sola vez).
  ui.Picture get capaLejos => _capaLejos ??= _grabar((c) {
        c.drawCircle(
          const Offset(985, 92),
          120,
          Paint()..shader = ui.Gradient.radial(const Offset(985, 92), 120, [const Color(0x80DFE9FF), const Color(0x00DFE9FF)]),
        );
        c.drawCircle(const Offset(985, 92), 30, Paint()..color = const Color(0xFFE8EEFF));
        c.drawCircle(const Offset(975, 84), 6, Paint()..color = const Color(0xFFCFD8EE));
        c.drawCircle(const Offset(995, 102), 4, Paint()..color = const Color(0xFFCFD8EE));
        for (final e in lejos) {
          c.drawRect(
            e,
            Paint()..shader = ui.Gradient.linear(e.topCenter, e.bottomCenter, [const Color(0xFF121628), const Color(0xFF0A0C16)]),
          );
        }
        for (final v in ventanas) {
          if (v.parpadea == null) c.drawRect(v.rect, Paint()..color = v.color.withValues(alpha: v.op));
        }
      });

  /// Edificios bajos, andén, calle y postes de luz.
  ui.Picture get capaCerca => _capaCerca ??= _grabar((c) {
        final oscuro = Paint()..color = const Color(0xFF07080D);
        for (final e in cerca) {
          c.drawRect(e, oscuro);
        }
        c.drawRect(const Rect.fromLTWH(-200, 462, 1600, 10), Paint()..color = const Color(0xFF17171D));
        c.drawRect(const Rect.fromLTWH(-200, 472, 1600, 128), Paint()..color = const Color(0xFF0B0B0F));
        final linea = Paint()
          ..color = const Color(0xFFD8D8D8).withValues(alpha: 0.45)
          ..strokeWidth = 4;
        for (double x = 0; x < 1200; x += 78) {
          c.drawLine(Offset(x, 562), Offset(x + 44, 562), linea);
        }
        for (final x in const [90.0, 450.0, 810.0, 1170.0]) {
          final poste = Paint()..color = const Color(0xFF1A1B20);
          c.drawRect(Rect.fromLTWH(x - 3, 330, 6, 140), poste);
          c.drawPath(
            Path()
              ..moveTo(x, 334)
              ..quadraticBezierTo(x, 324, x + 12, 324)
              ..lineTo(x + 34, 324),
            Paint()
              ..color = const Color(0xFF1A1B20)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5,
          );
          c.drawRRect(RRect.fromLTRBR(x + 26, 322, x + 48, 328, const Radius.circular(2)), Paint()..color = const Color(0xFFFFF4D6));
          c.drawCircle(
            Offset(x + 37, 328),
            70,
            Paint()..shader = ui.Gradient.radial(Offset(x + 37, 328), 70, [const Color(0x73FFF1C9), const Color(0x00FFF1C9)]),
          );
          c.drawPath(
            Path()
              ..moveTo(x + 28, 328)
              ..lineTo(x + 46, 328)
              ..lineTo(x + 110, 520)
              ..lineTo(x - 36, 520)
              ..close(),
            Paint()..shader = ui.Gradient.linear(const Offset(0, 328), const Offset(0, 520), [const Color(0x2EFFF1C9), const Color(0x00FFF1C9)]),
          );
          c.drawOval(Rect.fromCenter(center: Offset(x + 37, 528), width: 140, height: 18), Paint()..color = const Color(0xFFFFF4D6).withValues(alpha: 0.08));
        }
      });

  ui.Picture _grabar(void Function(Canvas c) dibujar) {
    final rec = ui.PictureRecorder();
    dibujar(Canvas(rec));
    return rec.endRecording();
  }

  void dispose() {
    _capaLejos?.dispose();
    _capaCerca?.dispose();
  }
}

class _PintorEscena extends CustomPainter {
  _PintorEscena(this.e, this.t);
  final _Escena e;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / (_verHasta - _verDesde);
    final oy = size.height * 0.57 - 472 * k; // el andén queda al 57 % de la pantalla
    canvas.save();
    canvas.translate(-_verDesde * k, oy);
    canvas.scale(k);
    final arriba = -oy / k - 2, abajo = (size.height - oy) / k + 2;

    // cielo (y su prolongación hacia arriba)
    canvas.drawRect(Rect.fromLTRB(-200, arriba, 1400, 0), Paint()..color = const Color(0xFF03040A));
    canvas.drawRect(
      const Rect.fromLTWH(-200, 0, 1600, 600),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 600), [const Color(0xFF03040A), const Color(0xFF0B0B18), const Color(0xFF2A0B14)], [0, 0.65, 1]),
    );
    // estrellas (algunas titilan)
    final blanco = Paint();
    for (final s in e.estrellas) {
      if (s.p.dy < arriba) continue;
      blanco.color = Colors.white.withValues(alpha: _titila(s));
      canvas.drawCircle(s.p, s.r, blanco);
    }
    canvas.drawPicture(e.capaLejos);
    // ventanas que parpadean
    for (final v in e.ventanas) {
      if (v.parpadea == null) continue;
      canvas.drawRect(v.rect, Paint()..color = v.color.withValues(alpha: _parpadeo(v)));
    }
    canvas.drawPicture(e.capaCerca);
    // calle prolongada hacia abajo
    canvas.drawRect(Rect.fromLTRB(-200, 600, 1400, abajo), Paint()..color = const Color(0xFF0B0B0F));

    // ---- el carro ----
    canvas.save();
    canvas.translate(_xCarro(t), 0);
    canvas.translate(0, 377);
    canvas.scale(1.2);
    // se levanta de adelante girando sobre la llanta de atrás (80, 90)
    canvas.translate(80, 90);
    canvas.rotate(_alza(t) * math.pi / 180);
    canvas.translate(-80, -90);
    pintarCarro(
      canvas,
      PoseCarro(
        giroLlantas: _giroCarro(t),
        freno: t < 4.4 ? 0.25 : 0.25 + 0.75 * Curves.ease.transform(((t - 4.4) / 1.2).clamp(0.0, 1.0)),
        intermitentes: t < 5.8 ? 0 : (((t - 5.8) % 0.9) < 0.45 ? 1 : 0),
        humo: _humo(t),
      ),
    );
    canvas.restore();

    // ---- la grúa ----
    canvas.save();
    canvas.translate(_xGrua(t) + 700, 370);
    pintarGrua(canvas, PoseGrua(giroLlantas: _giroGrua(t), baliza: (t % 0.7) < 0.35 ? 1 : 0.25));
    canvas.restore();

    canvas.restore();
  }

  double _titila(_Estrella s) {
    final d = s.titila;
    if (d == null || t < d) return s.op;
    final fase = (t - d) / 2.6;
    var f = fase - fase.floor();
    if (fase.floor().isOdd) f = 1 - f; // alternate
    return s.op + (0.12 - s.op) * Curves.easeInOut.transform(f);
  }

  double _parpadeo(_Ventana v) {
    final d = v.parpadea!;
    if (t < d) return v.op;
    final f = ((t - d) % 4) / 4;
    if (f < 0.40) return v.op;
    if (f < 0.46) return 0.08;
    if (f < 0.70) return 0.8;
    if (f < 0.74) return 0.1;
    return 0.8;
  }

  @override
  bool shouldRepaint(_PintorEscena old) => old.t != t;
}

// ---- movimientos (mismos keyframes de style.css, sobre 14 s) ----

double _xCarro(double t) {
  if (t < 5.6) return -560 + 820 * _arranca.transform(t / 5.6);
  if (t < 10.92) return 260;
  return 260 + 1240 * _seVan.transform(((t - 10.92) / 3.08).clamp(0.0, 1.0));
}

double _xGrua(double t) {
  if (t < 7.28) return 900;
  if (t < 9.52) return 900 * (1 - _llegaGrua.transform((t - 7.28) / 2.24));
  if (t < 10.92) return 0;
  return 1240 * _seVan.transform(((t - 10.92) / 3.08).clamp(0.0, 1.0));
}

double _alza(double t) {
  if (t < 9.94) return 0;
  if (t < 10.64) return -4 * (t - 9.94) / 0.7;
  return -4;
}

/// Llantas del carro: giran mientras anda (0–5,7 s) y cuando se lo llevan (desde 10,92 s).
double _giroCarro(double t) {
  if (t < 5.7) return t / 0.38 * 2 * math.pi;
  if (t < 10.92) return 0;
  return (t - 10.92) / 0.38 * 2 * math.pi;
}

/// Llantas de la grúa: hacia atrás al llegar en reversa y hacia adelante al irse.
double _giroGrua(double t) {
  if (t >= 7.28 && t < 9.68) return -(t - 7.28) / 0.4 * 2 * math.pi;
  if (t < 10.92) return 0;
  return (t - 10.92) / 0.4 * 2 * math.pi;
}

/// 7 nubes de humo desde los 5,8 s (cada una sale 0,34 s después de la anterior).
List<(Offset, double, double)> _humo(double t) {
  final nubes = <(Offset, double, double)>[];
  for (var i = 0; i < 7; i++) {
    final inicio = 5.8 + i * 0.34;
    if (t < inicio) continue;
    final p = ((t - inicio) % 2.4) / 2.4;
    final e = Curves.easeOut.transform(p);
    final op = p < 0.15 ? 0.5 * Curves.easeOut.transform(p / 0.15) : 0.5 * (1 - Curves.easeOut.transform((p - 0.15) / 0.85));
    final escala = 0.4 + 2.2 * e;
    nubes.add((Offset(300.0 + (i % 3) * 8 - 36 * e, 40 - 120 * e), (10.0 + (i % 3) * 3) * escala, op));
  }
  return nubes;
}

// ======================= tablero con la luz de falla =======================

class _Tablero extends StatelessWidget {
  const _Tablero({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    // aparece a los 2,4 s y dura 5,2 s
    final p = (t - 2.4) / 5.2;
    double op = 0, dy = -16, escala = 0.92;
    if (p >= 0 && p < 1) {
      if (p < 0.08) {
        final e = Curves.ease.transform(p / 0.08);
        op = e;
        dy = -16 * (1 - e);
        escala = 0.92 + 0.08 * e;
      } else if (p < 0.88) {
        op = 1;
        dy = 0;
        escala = 1;
      } else {
        final e = Curves.ease.transform((p - 0.88) / 0.12);
        op = 1 - e;
        dy = -10 * e;
        escala = 1;
      }
    }
    if (op <= 0) return const SizedBox.shrink();
    final angulo = 38 - 126 * _aguja.transform(((t - 2.4) / 3.4).clamp(0.0, 1.0));
    final check = (t % 0.5) < 0.25 ? 1.0 : 0.25;
    return Opacity(
      opacity: op,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Transform.scale(
          scale: escala,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const RadialGradient(
                center: Alignment.bottomCenter,
                radius: 1.2,
                colors: [Color(0xFF102035), Color(0xFF06090F)],
              ),
              border: Border.all(color: Tema.azul.withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(color: Tema.azul.withValues(alpha: 0.35), blurRadius: 22),
                BoxShadow(color: Colors.black.withValues(alpha: 0.7), blurRadius: 50, offset: const Offset(0, 20)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(aspectRatio: 200 / 116, child: CustomPaint(painter: _PintorVelocimetro(angulo))),
                const SizedBox(height: 4),
                Opacity(
                  opacity: check,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 30,
                        height: 30,
                        child: Stack(
                          children: [
                            // resplandor ámbar del ícono
                            ImageFiltered(
                              imageFilter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                              child: const Icono(TipoIcono.motor, color: ambar, tamano: 30),
                            ),
                            const Icono(TipoIcono.motor, color: ambar, tamano: 30),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('CHECK', style: TextStyle(color: ambar, fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 3.9)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Velocímetro (viewBox 200 × 116) con la aguja que baja de velocidad a 0.
class _PintorVelocimetro extends CustomPainter {
  _PintorVelocimetro(this.angulo);
  final double angulo; // grados (38 = rápido, −88 = detenido)

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final arco = Path()..addArc(Rect.fromCircle(center: const Offset(100, 100), radius: 80), math.pi, math.pi);
    canvas.drawPath(
      arco,
      Paint()
        ..color = const Color(0xFF1D2A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );
    canvas.drawPath(
      punteado(arco, 2, 10),
      Paint()
        ..color = Tema.azul
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final kmh = TextPainter(
      text: const TextSpan(text: 'km/h', style: TextStyle(color: Color(0xFF9AA6B6), fontSize: 11, letterSpacing: 2.2)),
      textDirection: TextDirection.ltr,
    )..layout();
    kmh.paint(canvas, Offset(100 - kmh.width / 2, 80 - kmh.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
    canvas.save();
    canvas.translate(100, 100);
    canvas.rotate(angulo * math.pi / 180);
    canvas.drawLine(
      Offset.zero,
      const Offset(0, -66),
      Paint()
        ..color = const Color(0xFFFF3B47)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    canvas.drawCircle(const Offset(100, 100), 6, Paint()..color = const Color(0xFFDDDDDD));
  }

  @override
  bool shouldRepaint(_PintorVelocimetro old) => old.angulo != angulo;
}

// ======================= textos =======================

class _Leyenda {
  const _Leyenda(this.rotulo, this.texto, this.desde, this.dura);
  final String rotulo, texto;
  final double desde;
  final double? dura; // null = se queda visible (la última)
}

// los mismos textos y tiempos de intro.js
const _leyendas = [
  _Leyenda('23:48 · Avenida principal', 'Un familiar deportivo vuelve a casa…', 0.2, 2.2),
  _Leyenda('Tablero', '¡Se encendió la luz del motor!', 2.5, 3.1),
  _Leyenda('Avería', 'Pierde potencia y se apaga. Sale humo.', 5.7, 1.6),
  _Leyenda('Asistencia', 'Llega la grúa…', 7.4, 3.4),
  _Leyenda('Rumbo al taller', 'Ahora te toca a ti: ¡diagnostícalo!', 10.9, null),
];

class _Leyendas extends StatelessWidget {
  const _Leyendas({required this.t});
  final double t;

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    final tam = (ancho * 0.062).clamp(20.0, 26.0);
    return Stack(
      alignment: Alignment.bottomLeft,
      children: [
        for (final l in _leyendas) _una(l, tam),
      ],
    );
  }

  Widget _una(_Leyenda l, double tam) {
    double op = 0, dy = 14;
    final dura = l.dura;
    if (dura == null) {
      // la última entra (.8 s) y se queda
      final e = _entra.transform(((t - l.desde) / 0.8).clamp(0.0, 1.0));
      op = t < l.desde ? 0 : e;
      dy = 16 * (1 - e);
    } else {
      final p = (t - l.desde) / dura;
      if (p >= 0 && p < 1) {
        if (p < 0.12) {
          final e = Curves.ease.transform(p / 0.12);
          op = e;
          dy = 14 * (1 - e);
        } else if (p < 0.82) {
          op = 1;
          dy = 0;
        } else {
          final e = Curves.ease.transform((p - 0.82) / 0.18);
          op = 1 - e;
          dy = -8 * e;
        }
      }
    }
    if (op <= 0) return const SizedBox.shrink();
    const sombra = [Shadow(color: Color(0xE6000000), offset: Offset(0, 3), blurRadius: 24)];
    return Opacity(
      opacity: op,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.rotulo.toUpperCase(),
              style: const TextStyle(color: Color(0xFFFF5A66), fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 3.3, height: 1, shadows: sombra),
            ),
            const SizedBox(height: 10),
            Text(
              l.texto,
              style: TextStyle(fontFamily: Tema.letraTitulo, fontSize: tam, height: 1.15, color: Colors.white, shadows: sombra),
            ),
          ],
        ),
      ),
    );
  }
}

class _BotonSaltar extends StatelessWidget {
  const _BotonSaltar({required this.alTocar});
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(96, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const StadiumBorder(),
        backgroundColor: const Color(0xBF050506),
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.8), width: 2),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 4),
      ),
      onPressed: alTocar,
      child: const Text('SALTAR'),
    );
  }
}
