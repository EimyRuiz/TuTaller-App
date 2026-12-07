// ============================================================
//  fondo.dart → fondo negro con un brillo suave (rojo o azul)
//  Es un degradado fijo: no consume batería.
// ============================================================
import 'package:flutter/material.dart';

import '../tema.dart';

class Fondo extends StatelessWidget {
  const Fondo({super.key, required this.child, this.color = Tema.rojo, this.alineacion = const Alignment(0, -0.6)});

  final Widget child;
  final Color color;
  final Alignment alineacion;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Tema.negro,
        gradient: RadialGradient(
          center: alineacion,
          radius: 1.0,
          colors: [color.withValues(alpha: 0.22), Tema.negro],
          stops: const [0, 0.75],
        ),
      ),
      child: child,
    );
  }
}
