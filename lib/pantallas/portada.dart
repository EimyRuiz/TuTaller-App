// ============================================================
//  portada.dart → pantalla de entrada animada
//  Aparecen el nombre y el modelo, el carro entra desde la
//  izquierda (con un brillo rojo detrás) y luego el botón "Entrar".
//  El carro es el modelo 3D de la página (widgets/carro_3d.dart), girando
//  suave; mientras carga, o si falla, se ve el dibujo SVG.
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema.dart';
import '../widgets/carro_3d.dart';
import '../widgets/fondo.dart';
import 'menu.dart';

/// Proporción del dibujo del carro (viewBox 370 × 130 de carro.svg).
const double _proporcionCarro = 370 / 130;

class Portada extends StatefulWidget {
  const Portada({super.key});

  @override
  State<Portada> createState() => _PortadaState();
}

class _PortadaState extends State<Portada> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  // Cada parte aparece en su propio tramo de la animación
  late final Animation<double> _titulo = CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.35, curve: Curves.easeOut));
  late final Animation<double> _modelo = CurvedAnimation(parent: _ctrl, curve: const Interval(0.2, 0.55, curve: Curves.easeOut));
  late final Animation<double> _carro = CurvedAnimation(parent: _ctrl, curve: const Interval(0.35, 0.85, curve: Curves.easeOutCubic));
  late final Animation<double> _boton = CurvedAnimation(parent: _ctrl, curve: const Interval(0.7, 1.0, curve: Curves.easeOut));

  @override
  void initState() {
    super.initState();
    _ctrl.forward();
    // Seguro: si por cualquier motivo la animación no llega al final
    // (por ejemplo, el celular tiene las animaciones apagadas),
    // a los 3 segundos todo queda visible igual.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _ctrl.value < 1) _ctrl.value = 1;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Si el celular pide "quitar animaciones", se muestra todo de una vez.
    if (MediaQuery.of(context).disableAnimations) _ctrl.value = 1;
  }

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
    // En celulares bajitos se reducen un poco las letras y los espacios.
    final bajo = MediaQuery.sizeOf(context).height < 640;
    return Scaffold(
      body: Fondo(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                SizedBox(height: bajo ? 20 : 48),
                // ---------- Nombre ----------
                FadeTransition(
                  opacity: _titulo,
                  child: Column(
                    children: [
                      const Text('CAJA AUTOMÁTICA · TCM · ECM', style: Tema.kicker, textAlign: TextAlign.center),
                      SizedBox(height: bajo ? 8 : 14),
                      Text(
                        'TuTaller',
                        style: Tema.titulo.copyWith(fontSize: bajo ? 42 : 52, letterSpacing: 2),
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
                SizedBox(height: bajo ? 16 : 28),
                // ---------- Modelo ----------
                FadeTransition(
                  opacity: _modelo,
                  child: Column(
                    children: [
                      Text(
                        'RS 6 AVANT GT',
                        style: TextStyle(
                          color: Tema.blanco,
                          fontSize: bajo ? 19 : 22,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 8,
                        ),
                      ),
                      SizedBox(height: bajo ? 8 : 12),
                      const Text(
                        'El cerebro de tu caja automática',
                        style: TextStyle(fontFamily: Tema.letraTitulo, color: Tema.gris, fontSize: 18),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                // ---------- Carro: ocupa todo el espacio libre y se centra ahí ----------
                Expanded(child: _CarroAnimado(animacion: _carro)),
                // ---------- Botón ----------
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

/// El carro con su brillo rojo. Mide el espacio que le queda (LayoutBuilder)
/// y calcula un ancho y un alto FIJOS, para que el SVG nunca reciba
/// un tamaño infinito ni cero.
class _CarroAnimado extends StatelessWidget {
  const _CarroAnimado({required this.animacion});

  final Animation<double> animacion;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // margen arriba y abajo para no pegarse al texto ni al botón
        final altoLibre = (c.maxHeight - 32).clamp(0.0, double.infinity);
        // el carro usa todo el ancho, salvo que no quepa de alto
        var ancho = c.maxWidth;
        if (ancho / _proporcionCarro > altoLibre) ancho = altoLibre * _proporcionCarro;
        final alto = ancho / _proporcionCarro;
        if (alto < 20) return const SizedBox.shrink(); // pantalla demasiado baja: mejor no dibujarlo

        return Center(
          child: AnimatedBuilder(
            animation: animacion,
            builder: (context, child) {
              final v = animacion.value;
              return Opacity(
                opacity: v,
                child: Transform.translate(
                  offset: Offset(-0.5 * ancho * (1 - v), 0),
                  child: child,
                ),
              );
            },
            child: SizedBox(
              width: ancho,
              height: alto * 1.5, // espacio para el brillo debajo del carro
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // brillo rojo suave detrás (un degradado, no un desenfoque: es liviano)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          radius: 0.62,
                          colors: [Tema.rojo.withValues(alpha: 0.35), Tema.rojo.withValues(alpha: 0)],
                        ),
                      ),
                    ),
                  ),
                  // carro 3D girando; el SVG es el respaldo (mientras carga o si falla)
                  Positioned.fill(
                    child: Carro3D(
                      respaldo: Center(
                        child: SvgPicture.asset(
                          'assets/svg/carro.svg',
                          width: ancho,
                          height: alto,
                          semanticsLabel: 'Dibujo de un carro familiar deportivo rojo',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
