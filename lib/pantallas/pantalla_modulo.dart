// ============================================================
//  pantalla_modulo.dart → capítulo TCM o ECM
//  5 tarjetas deslizables (PageView) con indicador de página:
//  Qué es / Qué lleva / Cómo funciona / Cómo se daña / Cómo se repara
//  La app recuerda en qué tarjeta quedaste (shared_preferences).
// ============================================================
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../datos/modulos.dart';
import '../tema.dart';
import '../widgets/fondo.dart';
import '../widgets/panel_datos.dart';
import '../widgets/texto_negrilla.dart';

class PantallaModulo extends StatefulWidget {
  const PantallaModulo({super.key, required this.modulo});

  final Modulo modulo;

  @override
  State<PantallaModulo> createState() => _PantallaModuloState();
}

class _PantallaModuloState extends State<PantallaModulo> {
  final PageController _ctrl = PageController();
  int _pagina = 0;

  String get _clave => 'ultima_tarjeta_${widget.modulo.id}';
  int get _total => widget.modulo.tarjetas.length;

  @override
  void initState() {
    super.initState();
    _recuperarPagina();
  }

  Future<void> _recuperarPagina() async {
    final prefs = await SharedPreferences.getInstance();
    final guardada = (prefs.getInt(_clave) ?? 0).clamp(0, _total - 1);
    if (!mounted || guardada == 0) return;
    setState(() => _pagina = guardada);
    if (_ctrl.hasClients) _ctrl.jumpToPage(guardada);
  }

  Future<void> _guardarPagina(int p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_clave, p);
  }

  void _ir(int p) {
    if (p < 0 || p >= _total) return;
    _ctrl.animateToPage(p, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.modulo;
    final calido = m.tarjetas[_pagina].tipo == TipoTarjeta.comoSeDana;
    return Scaffold(
      body: Fondo(
        color: calido ? Tema.rojo : Tema.azul,
        alineacion: const Alignment(0.8, -1),
        child: SafeArea(
          child: Column(
            children: [
              // ---------- Barra de arriba ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Volver al menú',
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.etiqueta.toUpperCase(), style: Tema.kicker.copyWith(fontSize: 12)),
                          Text(
                            m.nombreCompleto,
                            style: const TextStyle(color: Tema.gris, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // "TCM · 1/5" cambia con una animación suave
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                      child: Text(
                        '${m.nombre} · ${_pagina + 1}/$_total',
                        key: ValueKey(_pagina),
                        style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 2),
                      ),
                    ),
                  ],
                ),
              ),
              // ---------- Tarjetas ----------
              Expanded(
                child: PageView.builder(
                  controller: _ctrl,
                  itemCount: _total,
                  onPageChanged: (p) {
                    setState(() => _pagina = p);
                    _guardarPagina(p);
                  },
                  itemBuilder: (context, i) => _TarjetaAnimada(
                    controlador: _ctrl,
                    indice: i,
                    child: _VistaTarjeta(modulo: m, tarjeta: m.tarjetas[i], numero: i + 1, total: _total),
                  ),
                ),
              ),
              // ---------- Indicador y flechas ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Anterior',
                      onPressed: _pagina > 0 ? () => _ir(_pagina - 1) : null,
                      icon: const Icon(Icons.chevron_left, size: 30),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _total; i++)
                            // cada punto es un área táctil de 48 px
                            Semantics(
                              button: true,
                              label: 'Ir a ${m.tarjetas[i].titulo}',
                              child: InkWell(
                                onTap: () => _ir(i),
                                customBorder: const CircleBorder(),
                                child: SizedBox(
                                  width: 36,
                                  height: 48,
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 300),
                                      curve: Curves.easeOut,
                                      width: i == _pagina ? 24 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        color: i == _pagina ? (calido ? Tema.rojo : Tema.azul) : Tema.grisOscuro,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Siguiente',
                      onPressed: _pagina < _total - 1 ? () => _ir(_pagina + 1) : null,
                      icon: const Icon(Icons.chevron_right, size: 30),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Las tarjetas que se están yendo se ven un poco más pequeñas y transparentes.
/// (Solo opacidad y escala: animación ligera.)
class _TarjetaAnimada extends StatelessWidget {
  const _TarjetaAnimada({required this.controlador, required this.indice, required this.child});

  final PageController controlador;
  final int indice;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controlador,
      child: child,
      builder: (context, child) {
        double distancia = 0;
        if (controlador.hasClients && controlador.position.haveDimensions) {
          distancia = ((controlador.page ?? 0) - indice).abs().clamp(0.0, 1.0);
        }
        return Opacity(
          opacity: 1 - distancia * 0.6,
          child: Transform.scale(scale: 1 - distancia * 0.06, child: child),
        );
      },
    );
  }
}

class _VistaTarjeta extends StatelessWidget {
  const _VistaTarjeta({required this.modulo, required this.tarjeta, required this.numero, required this.total});

  final Modulo modulo;
  final Tarjeta tarjeta;
  final int numero;
  final int total;

  @override
  Widget build(BuildContext context) {
    final calido = tarjeta.tipo == TipoTarjeta.comoSeDana;
    final colorAcento = calido ? Tema.rojo : Tema.azul;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: Tema.tarjeta(color: colorAcento, opacidad: 0.4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${modulo.nombre} · $numero/$total', style: Tema.kicker),
                const SizedBox(height: 8),
                Text(tarjeta.titulo, style: Tema.titulo),
                const SizedBox(height: 14),
                if (tarjeta.texto != null) TextoNegrilla(tarjeta.texto!),
                for (final p in tarjeta.puntos) _Punto(texto: p, color: colorAcento),
                if (tarjeta.termino != null) ...[
                  const SizedBox(height: 12),
                  Container(height: 1, color: Tema.grisOscuro),
                  const SizedBox(height: 10),
                  TextoNegrilla(tarjeta.termino!, estilo: Tema.nota.copyWith(fontSize: 14)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          PanelDatos(modulo: modulo, tipo: tarjeta.tipo),
        ],
      ),
    );
  }
}

class _Punto extends StatelessWidget {
  const _Punto({required this.texto, required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 9, right: 12),
            child: Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          ),
          Expanded(child: TextoNegrilla(texto)),
        ],
      ),
    );
  }
}
