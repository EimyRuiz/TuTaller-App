// ============================================================
//  fondo_animado.dart → fondo del juego, igual a referencia/fondo.js:
//  piso holográfico azul en perspectiva (las líneas avanzan) y chispas
//  rojas y azules que suben con un vaivén.
//
//  Se usan los valores que la web usa en el celular (modo LITE):
//  36 chispas, 12 + 7 líneas, sin resplandor y máximo ~30 cuadros por
//  segundo, para cuidar la batería.
//  En pausa se queda quieto. Con "quitar animaciones" del celular se
//  dibuja una sola vez, quieto.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../tema.dart';
import 'fondo.dart';

const int _chispas = 36;
const int _lineasV = 12;
const int _lineasH = 7;
const double _cuadroMin = 1 / 30; // segundos

class FondoAnimado extends StatefulWidget {
  const FondoAnimado({
    super.key,
    required this.child,
    this.pausado = false,
    this.color = Tema.azul,
    this.alineacion = const Alignment(0, -0.6),
  });

  final Widget child;
  final bool pausado;
  final Color color;
  final Alignment alineacion;

  @override
  State<FondoAnimado> createState() => _FondoAnimadoState();
}

class _Chispa {
  double x = 0, y = 0, r = 0, v = 0, a = 0, fase = 0;
  bool rojo = false;
}

class _FondoAnimadoState extends State<FondoAnimado> with SingleTickerProviderStateMixin {
  final _azar = math.Random();
  final _chispasLista = List.generate(_chispas, (_) => _Chispa());
  final _repintar = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_tic);
  Size _tam = Size.zero;
  bool _iniciado = false;
  bool _quieto = false; // "quitar animaciones" del celular
  double _desplaza = 0;
  double _acumulado = 0;
  Duration _ultimo = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repintar.dispose();
    super.dispose();
  }

  void _nueva(_Chispa p, bool alInicio) {
    p.x = _azar.nextDouble() * _tam.width;
    p.y = alInicio ? _azar.nextDouble() * _tam.height : _tam.height + 10;
    p.r = 0.5 + _azar.nextDouble() * 1.9;
    p.v = 10 + _azar.nextDouble() * 34;
    p.a = 0.25 + _azar.nextDouble() * 0.6;
    p.rojo = _azar.nextDouble() < 0.38;
    p.fase = _azar.nextDouble() * math.pi * 2;
  }

  void _tic(Duration ahora) {
    final dtReal = (ahora - _ultimo).inMicroseconds / 1e6;
    _ultimo = ahora;
    if (!_iniciado || widget.pausado) return;
    if (_quieto) return;
    _acumulado += dtReal;
    if (_acumulado < _cuadroMin) return;
    final s = math.min(_acumulado, 0.1);
    _acumulado = 0;
    _desplaza = (_desplaza + s * 0.35) % 1000;
    for (final p in _chispasLista) {
      p.y -= p.v * s;
      p.fase += s * 1.3;
      if (p.y < -10) _nueva(p, false);
    }
    _repintar.value++;
  }

  @override
  Widget build(BuildContext context) {
    _quieto = MediaQuery.disableAnimationsOf(context);
    return Fondo(
      color: widget.color,
      alineacion: widget.alineacion,
      child: LayoutBuilder(
        builder: (context, c) {
          final tam = Size(c.maxWidth, c.maxHeight);
          if (tam != _tam) {
            _tam = tam;
            for (final p in _chispasLista) {
              _nueva(p, true);
            }
            _iniciado = true;
          }
          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: _PintorFondo(this, _repintar)),
                  ),
                ),
              ),
              Positioned.fill(child: widget.child),
            ],
          );
        },
      ),
    );
  }
}

class _PintorFondo extends CustomPainter {
  _PintorFondo(this.s, Listenable repintar) : super(repaint: repintar);
  final _FondoAnimadoState s;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // rejilla en perspectiva
    final horizonte = h * 0.64;
    final fx = w / 2;
    final linea = Paint()
      ..color = Tema.azul.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (var i = -_lineasV; i <= _lineasV; i++) {
      canvas.drawLine(Offset(fx + i * 8, horizonte), Offset(fx + i * (w / _lineasV) * 1.6, h), linea);
    }
    for (var j = 0; j < _lineasH; j++) {
      final k = ((j + s._desplaza) % _lineasH) / _lineasH;
      final y = horizonte + (h - horizonte) * k * k;
      canvas.drawLine(Offset(0, y), Offset(w, y), linea);
    }
    // chispas
    final p = Paint();
    for (final c in s._chispasLista) {
      final x = c.x + math.sin(c.fase) * 8;
      p.color = c.rojo ? Color.fromRGBO(255, 70, 80, c.a) : Color.fromRGBO(90, 195, 255, c.a);
      canvas.drawCircle(Offset(x, c.y), c.r, p);
    }
  }

  @override
  bool shouldRepaint(_PintorFondo old) => false;
}
