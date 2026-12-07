// ============================================================
//  menu.dart → menú principal con las 4 opciones
//  "Jugar" está desactivado hasta la siguiente fase.
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../datos/modulos.dart';
import '../tema.dart';
import '../widgets/fondo.dart';
import '../widgets/iconos.dart';
import 'creditos.dart';
import 'pantalla_modulo.dart';

class Menu extends StatelessWidget {
  const Menu({super.key});

  void _abrir(BuildContext context, Widget pantalla) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Fondo(
        color: Tema.azul,
        alineacion: const Alignment(0, -1),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              const Text('TU TALLER', style: Tema.kicker),
              const SizedBox(height: 6),
              const Text('RS 6 Avant GT', style: Tema.titulo),
              const SizedBox(height: 14),
              // contorno holográfico del carro: rojo = zona del TCM, azul = zona del ECM
              SvgPicture.asset(
                'assets/svg/carro_contorno.svg',
                height: 110,
                semanticsLabel: 'Contorno del carro con la zona del TCM y del ECM',
              ),
              const SizedBox(height: 20),
              _BotonMenu(
                titulo: tcm.tituloMenu,
                sub: 'El computador de la caja automática',
                icono: TipoIcono.engranaje,
                color: Tema.rojo,
                onTap: () => _abrir(context, const PantallaModulo(modulo: tcm)),
              ),
              _BotonMenu(
                titulo: ecm.tituloMenu,
                sub: 'El computador del motor',
                icono: TipoIcono.motor,
                color: Tema.azul,
                onTap: () => _abrir(context, const PantallaModulo(modulo: ecm)),
              ),
              const _BotonMenu(
                titulo: 'Jugar',
                sub: 'Diagnostica fallas como en el taller',
                icono: TipoIcono.jugar,
                color: Tema.gris,
                etiqueta: 'Próximamente',
                onTap: null, // desactivado (fase 2)
              ),
              _BotonMenu(
                titulo: 'Créditos',
                sub: 'Autora, fuentes y licencias',
                icono: TipoIcono.estrella,
                color: Tema.azulClaro,
                onTap: () => _abrir(context, const Creditos()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonMenu extends StatelessWidget {
  const _BotonMenu({
    required this.titulo,
    required this.sub,
    required this.icono,
    required this.color,
    required this.onTap,
    this.etiqueta,
  });

  final String titulo;
  final String sub;
  final TipoIcono icono;
  final Color color;
  final VoidCallback? onTap;
  final String? etiqueta;

  @override
  Widget build(BuildContext context) {
    final activo = onTap != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Opacity(
        opacity: activo ? 1 : 0.5,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              decoration: Tema.tarjeta(color: color, opacidad: activo ? 0.5 : 0.25),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 76),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Icono(icono, color: color, tamano: 34),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titulo,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 0.5),
                            ),
                            const SizedBox(height: 3),
                            Text(sub, style: const TextStyle(color: Tema.gris, fontSize: 14)),
                          ],
                        ),
                      ),
                      if (etiqueta != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Tema.gris),
                          ),
                          child: Text(
                            etiqueta!,
                            style: const TextStyle(fontSize: 12, letterSpacing: 1, color: Tema.gris),
                          ),
                        )
                      else
                        Icon(Icons.chevron_right, color: color),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
