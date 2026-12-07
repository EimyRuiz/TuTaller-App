// ============================================================
//  modulo.dart → paso 3: ¿qué módulo revisas, TCM o ECM?
//  El jugador toca una de dos zonas del carro: la caja o el motor.
//  Error: pierde una vida y se explica en una frase (porQueModulo).
//  Se ve como en la web (style.css, "módulo"): carro holográfico con
//  brillo y dos etiquetas con borde ámbar punteado sobre los rectángulos
//  del dibujo (TCM y ECM). Acierto: borde verde; error: borde rojo.
// ============================================================
import 'package:flutter/material.dart';

import '../tema.dart';
import '../widgets/iconos.dart';
import '../widgets/texto_negrilla.dart';
import 'casos.dart';
import 'config_juego.dart';
import 'dibujos.dart';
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
          // carro con sus dos zonas (padding del .mod-carro en celular)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 16, 6, 10),
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final h = w / CarroHolografico.proporcion;
                return SizedBox(
                  width: w,
                  height: h,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Positioned.fill(child: CarroHolografico()),
                      // centros de los rectángulos del dibujo: TCM (172, 78) y ECM (311, 59)
                      _zona(Offset(w * 0.465, h * 0.60), 'TCM', 'Caja', const Icono(TipoIcono.engranaje, color: Tema.azul, tamano: 22)),
                      _zona(Offset(w * 0.84, h * 0.45), 'ECM', 'Motor', const IconoChip(color: Tema.azul, tamano: 22)),
                    ],
                  ),
                );
              },
            ),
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

  /// Etiqueta táctil centrada en [centro] (como .zona-mod de la web).
  Widget _zona(Offset centro, String modulo, String nombre, Widget icono) {
    final correcto = modulo == widget.estado.caso.modulo;
    var borde = ambar.withValues(alpha: 0.7);
    var solido = false;
    var opacidad = 1.0;
    List<BoxShadow> brillo = const [];
    if (_respondido) {
      if (correcto) {
        borde = Tema.verde;
        solido = true;
        brillo = [BoxShadow(color: Tema.verde.withValues(alpha: 0.4), blurRadius: 22)];
      } else if (_elegido == modulo) {
        borde = Tema.rojo;
        solido = true;
        brillo = [BoxShadow(color: Tema.rojo.withValues(alpha: 0.45), blurRadius: 22)];
      } else {
        opacidad = 0.6;
      }
    }
    return Positioned(
      left: centro.dx,
      top: centro.dy,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: Opacity(
          opacity: opacidad,
          child: Semantics(
            button: true,
            label: '$nombre ($modulo)',
            child: GestureDetector(
              onTap: _respondido ? null : () => _elegir(modulo),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                decoration: BoxDecoration(
                  color: const Color(0xE0080C14),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: brillo,
                ),
                child: CustomPaint(
                  foregroundPainter: BordePunteado(color: borde, solido: solido),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icono,
                        const SizedBox(width: 6),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(modulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.9, height: 1)),
                            const SizedBox(height: 3),
                            Text(nombre.toUpperCase(), style: const TextStyle(fontSize: 10, letterSpacing: 1.2, color: Color(0xFF8FDCFF), height: 1)),
                          ],
                        ),
                      ],
                    ),
                  ),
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
