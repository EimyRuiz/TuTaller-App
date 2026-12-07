// ============================================================
//  marco_juego.dart → lo que se repite en los pasos 3 a 8
//    · barra de arriba: vidas, puntos, bonus de rapidez, pista y pausa
//    · barra de pasos (Escáner, Módulo, Revisión, Diagnóstico, Reparación)
//    · tarjeta fija con el código (al tocarla se abre el detalle)
//    · instrucciones del paso
//  y piezas comunes: mensaje de acierto/error y botón de opción.
// ============================================================
import 'dart:async';

import 'package:flutter/material.dart';

import '../tema.dart';
import '../widgets/texto_negrilla.dart';
import 'casos.dart';
import 'config_juego.dart';
import 'estado_juego.dart';

class MarcoJuego extends StatelessWidget {
  const MarcoJuego({
    super.key,
    required this.estado,
    required this.titulo,
    required this.instruccion,
    required this.child,
  });

  final EstadoJuego estado;
  final String titulo;
  final String instruccion;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BarraJuego(estado: estado),
        _BarraPasos(indice: estado.indiceBarra),
        TarjetaCodigo(estado: estado),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: Tema.titulo.copyWith(fontSize: 24)),
              const SizedBox(height: 4),
              TextoNegrilla(instruccion, estilo: Tema.nota.copyWith(fontSize: 14.5, color: Tema.blanco.withValues(alpha: 0.8))),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

// ============================================================
//  Barra de arriba
// ============================================================
class BarraJuego extends StatefulWidget {
  const BarraJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<BarraJuego> createState() => _BarraJuegoState();
}

class _BarraJuegoState extends State<BarraJuego> {
  Timer? _tic;

  @override
  void initState() {
    super.initState();
    // refresca el bonus mientras el tiempo corre (4 veces por segundo: liviano)
    _tic = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (widget.estado.cronoPaso.corriendo && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tic?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    final c = e.cronoPaso;
    final bonusTexto = c.detenido ? '—' : '+${e.bonusActual}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
      child: Row(
        children: [
          // vidas
          Semantics(
            label: '${e.vidas} vidas',
            child: Row(
              children: [
                for (var i = 0; i < vidasIniciales; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (w, a) => ScaleTransition(scale: a, child: w),
                      child: Icon(
                        i < e.vidas ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(i < e.vidas),
                        color: i < e.vidas ? Tema.rojo : Tema.grisOscuro,
                        size: 22,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // puntos
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              '${e.puntos} pts',
              key: ValueKey(e.puntos),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1),
            ),
          ),
          const SizedBox(width: 8),
          // bonus de rapidez (solo en los pasos que dan puntos)
          if (e.pasoConBonus)
          Tooltip(
            message: 'Bonus de rapidez: corre desde tu primer toque',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Tema.azul.withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(c.corriendo ? Icons.timer : Icons.timer_outlined, size: 14, color: Tema.azulClaro),
                  const SizedBox(width: 3),
                  Text(bonusTexto, style: const TextStyle(color: Tema.azulClaro, fontSize: 13, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          const Spacer(),
          // pista
          IconButton(
            tooltip: 'Pista (${e.pistasRestantes} de ${Puntos.maxPistas})',
            onPressed: () => mostrarPistas(context, e),
            icon: Badge(
              label: Text('${e.pistasRestantes}'),
              backgroundColor: e.pistasRestantes > 0 ? Tema.azul : Tema.grisOscuro,
              child: const Icon(Icons.lightbulb_outline),
            ),
          ),
          // pausa
          IconButton(
            tooltip: 'Pausa',
            onPressed: () => mostrarPausa(context, e),
            icon: const Icon(Icons.pause_circle_outline),
          ),
        ],
      ),
    );
  }
}

/// Ventana de pistas. El tiempo se detiene mientras está abierta.
Future<void> mostrarPistas(BuildContext context, EstadoJuego e) async {
  e.suspender();
  await showDialog<void>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setLocal) {
        final vistas = e.pistasVistas;
        return AlertDialog(
          backgroundColor: Tema.fondoTarjeta,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Tema.azul.withValues(alpha: 0.5)),
          ),
          title: const Text('PISTAS', style: TextStyle(letterSpacing: 4, fontSize: 16, fontWeight: FontWeight.w700)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (vistas.isEmpty)
                  const Text('Aún no has usado pistas.', style: Tema.nota)
                else
                  for (var i = 0; i < vistas.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextoNegrilla('${i + 1}. ${vistas[i]}'),
                    ),
                const SizedBox(height: 6),
                Text(
                  e.pistasRestantes > 0
                      ? 'Cada pista cuesta ${Puntos.pista} puntos. Te quedan ${e.pistasRestantes}. El tiempo está detenido.'
                      : 'Ya usaste las ${Puntos.maxPistas} pistas de esta partida.',
                  style: Tema.nota,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
            if (e.pistasRestantes > 0)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Tema.azul,
                  foregroundColor: Colors.black,
                  textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
                ),
                onPressed: () => setLocal(() => e.usarPista()),
                child: Text('Ver pista (−${Puntos.pista})'),
              ),
          ],
        );
      },
    ),
  );
  e.continuar();
}

/// Ventana de pausa: Reanudar o Salir al menú.
Future<void> mostrarPausa(BuildContext context, EstadoJuego e) async {
  e.suspender();
  final salir = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      backgroundColor: Tema.fondoTarjeta,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Tema.azul.withValues(alpha: 0.5)),
      ),
      title: const Text('PAUSA', style: TextStyle(letterSpacing: 4, fontSize: 16, fontWeight: FontWeight.w700)),
      content: const Text('El tiempo está detenido. Si sales, se pierde esta partida.', style: Tema.nota),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Salir al menú')),
        FilledButton(onPressed: () => Navigator.pop(context, false), child: const Text('Reanudar')),
      ],
    ),
  );
  e.continuar();
  if (salir == true && context.mounted) Navigator.of(context).pop();
}

// ============================================================
//  Barra de pasos
// ============================================================
class _BarraPasos extends StatelessWidget {
  const _BarraPasos({required this.indice});
  final int indice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < pasosBarra.length; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    color: i <= indice ? Tema.azul : Tema.grisOscuro,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${indice + 1}/${pasosBarra.length} · ${pasosBarra[indice].toUpperCase()}',
            style: const TextStyle(color: Tema.gris, fontSize: 11.5, letterSpacing: 2),
          ),
        ],
      ),
    );
  }
}

// ============================================================
//  Tarjeta fija del código
// ============================================================
class TarjetaCodigo extends StatelessWidget {
  const TarjetaCodigo({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  Widget build(BuildContext context) {
    final c = estado.caso;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _detalle(context),
          child: Ink(
            decoration: Tema.tarjeta(color: Tema.rojo, opacidad: 0.5),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      c.codigo,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: Tema.rojoClaro,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        c.significado,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13.5, height: 1.25),
                      ),
                    ),
                    const Icon(Icons.expand_more, color: Tema.gris),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _detalle(BuildContext context) {
    final c = estado.caso;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Tema.fondoTarjeta,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Text('CÓDIGO DEL ESCÁNER', style: Tema.kicker),
              const SizedBox(height: 8),
              Text(
                c.codigo,
                style: const TextStyle(fontFamily: 'monospace', color: Tema.rojoClaro, fontWeight: FontWeight.w800, fontSize: 30, letterSpacing: 3),
              ),
              const SizedBox(height: 6),
              Text(c.significado, style: Tema.cuerpo),
              if (estado.lecturasTomadas.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text('LECTURAS TOMADAS', style: Tema.kicker),
                const SizedBox(height: 8),
                for (final ind in indicadores)
                  if (estado.lecturasTomadas.contains(ind.id))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextoNegrilla('**${ind.nombre}:** ${c.lecturas[ind.id]}', estilo: Tema.cuerpo.copyWith(fontSize: 15)),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
//  Piezas comunes
// ============================================================
enum TipoMensaje { acierto, error, info }

/// Mensaje de resultado de una jugada (acierto, error o información).
class PanelMensaje extends StatelessWidget {
  const PanelMensaje({super.key, required this.tipo, required this.titulo, required this.texto});

  final TipoMensaje tipo;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final color = switch (tipo) {
      TipoMensaje.acierto => Tema.verde,
      TipoMensaje.error => Tema.rojoClaro,
      TipoMensaje.info => Tema.azul,
    };
    final icono = switch (tipo) {
      TipoMensaje.acierto => Icons.check_circle,
      TipoMensaje.error => Icons.cancel,
      TipoMensaje.info => Icons.info,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: Tema.tarjeta(color: color, opacidad: 0.6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15.5)),
                const SizedBox(height: 4),
                TextoNegrilla(texto, estilo: Tema.cuerpo.copyWith(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado visual de una opción.
enum EstadoOpcion { normal, elegida, correcta, incorrecta, desactivada }

/// Botón grande de opción (mínimo 56 px de alto).
class BotonOpcion extends StatelessWidget {
  const BotonOpcion({super.key, required this.texto, required this.estado, this.onTap, this.prefijo});

  final String texto;
  final EstadoOpcion estado;
  final VoidCallback? onTap;
  final Widget? prefijo;

  @override
  Widget build(BuildContext context) {
    final color = switch (estado) {
      EstadoOpcion.correcta => Tema.verde,
      EstadoOpcion.incorrecta => Tema.rojoClaro,
      EstadoOpcion.elegida => Tema.azul,
      _ => Tema.azul,
    };
    final opacidadBorde = estado == EstadoOpcion.normal ? 0.35 : 0.8;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: estado == EstadoOpcion.desactivada ? 0.45 : 1,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: Tema.tarjeta(color: color, opacidad: opacidadBorde),
              child: Row(
                children: [
                  if (prefijo != null) ...[prefijo!, const SizedBox(width: 12)],
                  Expanded(child: TextoNegrilla(texto, estilo: Tema.cuerpo.copyWith(fontSize: 15.5))),
                  if (estado == EstadoOpcion.correcta) const Icon(Icons.check_circle, color: Tema.verde),
                  if (estado == EstadoOpcion.incorrecta) const Icon(Icons.cancel, color: Tema.rojoClaro),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón ancho de "Continuar" al pie de cada paso.
class BotonContinuar extends StatelessWidget {
  const BotonContinuar({super.key, required this.estado, this.texto = 'CONTINUAR'});

  final EstadoJuego estado;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final fin = estado.sinVidas;
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: estado.siguiente,
        child: Text(fin ? 'VER RESULTADO' : texto),
      ),
    );
  }
}
