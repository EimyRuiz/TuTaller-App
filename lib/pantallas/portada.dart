// ============================================================
//  portada.dart → pantalla de entrada animada
//  El carro entra desde la izquierda, aparecen el nombre y el
//  modelo, y luego el botón "Entrar".
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema.dart';
import '../widgets/fondo.dart';
import 'menu.dart';

class Portada extends StatefulWidget {
  const Portada({super.key});

  @override
  State<Portada> createState() => _PortadaState();
}

class _PortadaState extends State<Portada> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  // Cada parte aparece en su propio tramo de la animación
  late final Animation<double> _titulo = CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.4, curve: Curves.easeOut));
  late final Animation<double> _carro = CurvedAnimation(parent: _ctrl, curve: const Interval(0.2, 0.75, curve: Curves.easeOutCubic));
  late final Animation<double> _modelo = CurvedAnimation(parent: _ctrl, curve: const Interval(0.5, 0.85, curve: Curves.easeOut));
  late final Animation<double> _boton = CurvedAnimation(parent: _ctrl, curve: const Interval(0.7, 1.0, curve: Curves.easeOut));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _entrar() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => const Menu(),
        transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Fondo(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                FadeTransition(
                  opacity: _titulo,
                  child: Column(
                    children: [
                      const Text('CAJA AUTOMÁTICA · TCM · ECM', style: Tema.kicker, textAlign: TextAlign.center),
                      const SizedBox(height: 14),
                      Text(
                        'TuTaller',
                        style: Tema.titulo.copyWith(fontSize: 52, letterSpacing: 2),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 64,
                        height: 2,
                        decoration: BoxDecoration(
                          color: Tema.rojo,
                          boxShadow: [BoxShadow(color: Tema.rojo.withValues(alpha: 0.7), blurRadius: 10)],
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // el carro entra desde la izquierda
                AnimatedBuilder(
                  animation: _carro,
                  builder: (context, child) => Opacity(
                    opacity: _carro.value,
                    child: FractionalTranslation(
                      translation: Offset(-0.8 * (1 - _carro.value), 0),
                      child: child,
                    ),
                  ),
                  child: SvgPicture.asset(
                    'assets/svg/carro.svg',
                    width: double.infinity,
                    semanticsLabel: 'Dibujo de un carro familiar deportivo rojo',
                  ),
                ),
                const SizedBox(height: 20),
                FadeTransition(
                  opacity: _modelo,
                  child: const Column(
                    children: [
                      Text(
                        'RS 6 AVANT GT',
                        style: TextStyle(
                          color: Tema.blanco,
                          fontSize: 22,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 8,
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'El cerebro de tu caja automática',
                        style: TextStyle(fontFamily: Tema.letraTitulo, color: Tema.gris, fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
                FadeTransition(
                  opacity: _boton,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(_boton),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(onPressed: _entrar, child: const Text('ENTRAR')),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Ilustración educativa · no afiliada a ninguna marca',
                  style: TextStyle(color: Tema.gris, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
