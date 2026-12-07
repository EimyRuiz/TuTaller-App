// ============================================================
//  modulo.dart → paso 3: ¿qué módulo revisas, TCM o ECM?
//  El jugador toca una de dos zonas del carro: la caja o el motor.
//  Error: pierde una vida y se explica en una frase (porQueModulo).
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../tema.dart';
import '../widgets/texto_negrilla.dart';
import 'casos.dart';
import 'config_juego.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';

class ModuloJuego extends StatefulWidget {
  const ModuloJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<ModuloJuego> createState() => _ModuloJuegoState();
}

class _ModuloJuegoState extends State<ModuloJuego> {
  String? _elegido;
  int _bonus = 0;

  bool get _respondido => _elegido != null;
  bool get _acerto => _elegido == widget.estado.caso.modulo;

  void _elegir(String modulo) {
    if (_respondido) return;
    final e = widget.estado;
    e.primerToque();
    setState(() => _elegido = modulo);
    if (modulo == e.caso.modulo) {
      _bonus = e.acierto('Módulo', Puntos.modulo);
    } else {
      e.terminarSinPuntos();
      e.perderVida();
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    return MarcoJuego(
      estado: e,
      titulo: '¿Qué módulo revisas?',
      instruccion: 'Lee el código y toca en el carro la zona del módulo que lo guardó: la **caja** (TCM) o el **motor** (ECM).',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final s = w / 370; // escala del viewBox del carro
              final h = 130 * s;
              return SizedBox(
                width: w,
                height: h,
                child: Stack(
                  children: [
                    Positioned.fill(child: SvgPicture.asset('assets/svg/carro_contorno.svg', width: w, height: h)),
                    _zona(s, const Rect.fromLTRB(112, 34, 230, 106), 'TCM', 'Caja'),
                    _zona(s, const Rect.fromLTRB(244, 26, 364, 98), 'ECM', 'Motor'),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          for (final id in ['TCM', 'ECM']) _tarjetaInfo(infoModulos[id]!),
          if (_respondido) ...[
            const SizedBox(height: 6),
            PanelMensaje(
              tipo: _acerto ? TipoMensaje.acierto : TipoMensaje.error,
              titulo: _acerto ? '¡Correcto! +${Puntos.modulo}${_bonus > 0 ? ' · rapidez +$_bonus' : ''}' : 'No es ese módulo · −1 vida',
              texto: e.caso.porQueModulo,
            ),
            const SizedBox(height: 14),
            BotonContinuar(estado: e),
          ],
        ],
      ),
    );
  }

  /// Zona táctil sobre el dibujo (en coordenadas del viewBox 370 × 130).
  Widget _zona(double s, Rect r, String modulo, String nombre) {
    final correcto = modulo == widget.estado.caso.modulo;
    Color color = Tema.azul;
    if (_respondido) {
      if (correcto) {
        color = Tema.verde;
      } else if (_elegido == modulo) {
        color = Tema.rojoClaro;
      } else {
        color = Tema.grisOscuro;
      }
    }
    return Positioned(
      left: r.left * s,
      top: r.top * s,
      width: r.width * s,
      height: r.height * s,
      child: Semantics(
        button: true,
        label: '$nombre ($modulo)',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _respondido ? null : () => _elegir(modulo),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.9), width: 1.5),
              ),
              alignment: Alignment.bottomCenter,
              padding: const EdgeInsets.only(bottom: 4),
              child: FittedBox(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(8)),
                  child: Text(nombre.toUpperCase(), style: TextStyle(color: color == Tema.grisOscuro ? Tema.gris : color, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 13)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tarjetaInfo(InfoModulo m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _respondido ? null : () => _elegir(m.nombre),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: Tema.tarjeta(opacidad: 0.3),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(m.nombre, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: 1.5, color: Tema.azulClaro)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.completo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 3),
                      TextoNegrilla(m.texto, estilo: Tema.nota.copyWith(fontSize: 14)),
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
