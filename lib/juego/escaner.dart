// ============================================================
//  escaner.dart → paso 2: el escáner lee el código de falla
//  Se ve como el escáner de la web (style.css, sección ESCÁNER):
//    · aparato con pantalla de líneas, LED que parpadea (verde → ámbar)
//    · carro holográfico con una línea de luz que lo barre
//    · barra azul con brillo y registro en letra de máquina
//    · tarjeta roja con el código, que entra con efecto "glitch"
//  La lectura dura unos 3 s.
// ============================================================
import 'package:flutter/material.dart';

import '../tema.dart';
import 'dibujos.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';

class EscanerJuego extends StatefulWidget {
  const EscanerJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<EscanerJuego> createState() => _EscanerJuegoState();
}

class _EscanerJuegoState extends State<EscanerJuego> with TickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..forward();
  // línea de barrido (1,5 s de ida y 1,5 s de vuelta) y LED (1 s)
  late final AnimationController _barrido = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..repeat(reverse: true);
  late final AnimationController _led = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();

  static const _mensajes = ['Conectando al conector de diagnóstico…', 'Leyendo los módulos…', 'Buscando códigos guardados…'];

  @override
  void initState() {
    super.initState();
    widget.estado.addListener(_alCambiarEstado);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _ctrl.value = 1;
      _barrido.stop();
      _led.stop();
    }
  }

  /// En pausa la lectura se detiene.
  void _alCambiarEstado() {
    if (widget.estado.suspendido) {
      _ctrl.stop();
    } else if (!_ctrl.isCompleted && !_ctrl.isAnimating) {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    widget.estado.removeListener(_alCambiarEstado);
    _ctrl.dispose();
    _barrido.dispose();
    _led.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caso = widget.estado.caso;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final v = _ctrl.value;
        final listo = v >= 1;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            Row(
              children: [
                const Expanded(child: Text('PASO 1 · ESCÁNER', style: Tema.kicker)),
                IconButton(
                  tooltip: 'Pausa',
                  onPressed: () => mostrarPausa(context, widget.estado),
                  icon: const Icon(Icons.pause_circle_outline),
                ),
              ],
            ),
            Text('Conecta el escáner', style: Tema.titulo.copyWith(fontSize: 28, height: 1.05)),
            const SizedBox(height: 14),
            _equipo(v, listo),
            const SizedBox(height: 12),
            _registro(v),
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: listo ? _resultado(caso.codigo, caso.significado) : const SizedBox(key: ValueKey('vacio'), height: 0),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: listo ? widget.estado.siguiente : null,
              child: const Text('CONTINUAR'),
            ),
          ],
        );
      },
    );
  }

  /// El aparato: marco, pantalla, LED, carro con barrido y barra.
  Widget _equipo(double v, bool listo) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment(-0.35, -1),
          end: Alignment(0.35, 1),
          colors: [Color(0xFF141C2C), Color(0xFF070A12)],
        ),
        border: Border.all(color: const Color(0xFF1F3550), width: 2),
        boxShadow: [
          BoxShadow(color: Tema.azul.withValues(alpha: 0.35), blurRadius: 22),
          BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 60, offset: const Offset(0, 30)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: _PintorPantalla(),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Tema.azul.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // cabecera: estado y LED
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        listo ? 'LECTURA TERMINADA' : 'LEYENDO…',
                        style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: 2.4, color: Color(0xFF8FDCFF)),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _led,
                      builder: (context, _) {
                        final color = listo ? ambar : Tema.verde;
                        final encendido = !_led.isAnimating || _led.value < 0.5;
                        return Opacity(
                          opacity: encendido ? 1 : 0.25,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 10)]),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // carro con la línea de barrido
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final w = c.maxWidth;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: w * 0.04),
                            child: const CarroHolografico(),
                          ),
                          if (!listo)
                            AnimatedBuilder(
                              animation: _barrido,
                              builder: (context, _) {
                                final x = w * (0.02 + 0.95 * Curves.easeInOut.transform(_barrido.value));
                                return Positioned(
                                  left: x,
                                  top: 0,
                                  bottom: 0,
                                  width: 3,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Tema.azul,
                                      boxShadow: [BoxShadow(color: Tema.azul.withValues(alpha: 0.55), blurRadius: 18, spreadRadius: 6)],
                                    ),
                                  ),
                                );
                              },
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                // barra de avance con brillo
                Container(
                  height: 6,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: v,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: const LinearGradient(colors: [Tema.azul, Color(0xFF8FDCFF)]),
                        boxShadow: [BoxShadow(color: Tema.azul.withValues(alpha: 0.7), blurRadius: 14)],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Registro en letra de máquina con borde azul a la izquierda.
  Widget _registro(double v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x99030A12),
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
        border: Border(left: BorderSide(color: Tema.azul.withValues(alpha: 0.5), width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _mensajes.length; i++)
            if (v > i / _mensajes.length)
              TweenAnimationBuilder<double>(
                key: ValueKey(i),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 300),
                curve: Curves.ease,
                builder: (context, a, child) => Opacity(opacity: a, child: Transform.translate(offset: Offset(0, 16 * (1 - a)), child: child)),
                child: Text(
                  '> ${_mensajes[i]}',
                  style: const TextStyle(fontFamily: 'monospace', color: Color(0xFF8FDCFF), fontSize: 12.5, height: 1.6),
                ),
              ),
        ],
      ),
    );
  }

  /// Tarjeta roja con el código (entra con "glitch").
  Widget _resultado(String codigo, String significado) {
    final ancho = MediaQuery.sizeOf(context).width;
    return Container(
      key: const ValueKey('codigo'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x99FF5A64)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x2ED31F2A), Color(0xE60B111B)],
        ),
        boxShadow: [BoxShadow(color: Tema.rojo.withValues(alpha: 0.45), blurRadius: 22)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('CÓDIGO ENCONTRADO', style: TextStyle(fontSize: 12, letterSpacing: 3.6, color: Color(0xFFFF5A66))),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            builder: (context, p, child) {
              // keyframes "glitch" con steps(2): saltos, no movimiento suave
              double op = 1, dx = 0, sesgo = 0;
              double paso(double a, double b) => ((p - a) / (b - a) * 2).floor() / 2;
              if (p < 0.3) {
                final k = paso(0, 0.3);
                op = k;
                dx = -10 + 16 * k;
                sesgo = 10 * (1 - k);
              } else if (p < 0.6) {
                final k = paso(0.3, 0.6);
                dx = 6 - 9 * k;
                sesgo = -6 * k;
              } else if (p < 1) {
                final k = paso(0.6, 1);
                dx = -3 + 3 * k;
                sesgo = -6 + 6 * k;
              }
              return Opacity(
                opacity: op.clamp(0, 1),
                child: Transform(
                  transform: Matrix4.translationValues(dx, 0, 0)..multiply(Matrix4.skewX(sesgo * 3.14159 / 180)),
                  child: child,
                ),
              );
            },
            child: Text(
              codigo,
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w700,
                fontSize: (ancho * 0.13).clamp(40.0, 56.0),
                height: 1,
                letterSpacing: 3,
                color: Colors.white,
                shadows: const [Shadow(color: Color(0xA6FF3C4B), blurRadius: 18)],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(significado, style: const TextStyle(fontSize: 16, color: Color(0xFFF2E9EA), height: 1.4)),
        ],
      ),
    );
  }
}

/// Fondo de la pantalla del escáner: degradado azul y líneas horizontales.
class _PintorPantalla extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.topCenter,
          radius: 1.2,
          colors: [Color(0xFF0B2238), Color(0xFF030A12)],
        ).createShader(r),
    );
    final linea = Paint()..color = Tema.azul.withValues(alpha: 0.05);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2), linea);
    }
  }

  @override
  bool shouldRepaint(_PintorPantalla old) => false;
}
