// ============================================================
//  juego.dart → una partida completa
//  Muestra el paso actual del EstadoJuego con una transición suave:
//  intro → escáner → módulo → revisión → diagnóstico → acciones
//  → orden → mini reto → resultado.
//  El botón "atrás" del celular abre la pausa.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tema.dart';
import '../widgets/fondo_animado.dart';
import 'acciones.dart';
import 'diagnostico.dart';
import 'escaner.dart';
import 'estado_juego.dart';
import 'intro.dart';
import 'marco_juego.dart';
import 'modulo.dart';
import 'orden.dart';
import 'resultado.dart';
import 'reto.dart';
import 'revision.dart';

const String claveUltimoCaso = 'juego_ultimo_caso';

/// Elige un caso al azar, distinto del de la partida anterior, y lo recuerda.
Future<EstadoJuego> nuevaPartida() async {
  final prefs = await SharedPreferences.getInstance();
  final caso = EstadoJuego.elegirCaso(math.Random(), anterior: prefs.getString(claveUltimoCaso));
  await prefs.setString(claveUltimoCaso, caso.codigo);
  return EstadoJuego(caso);
}

/// Abre una partida y espera a que el jugador vuelva al menú.
Future<void> abrirPartida(BuildContext context) async {
  final estado = await nuevaPartida();
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PantallaJuego(estadoInicial: estado)));
}

class PantallaJuego extends StatefulWidget {
  const PantallaJuego({super.key, required this.estadoInicial});
  final EstadoJuego estadoInicial;

  @override
  State<PantallaJuego> createState() => _PantallaJuegoState();
}

class _PantallaJuegoState extends State<PantallaJuego> {
  late EstadoJuego e = widget.estadoInicial;

  /// "Jugar otra vez": nuevo caso en la misma pantalla.
  Future<void> _otraVez() async {
    final nuevo = await nuevaPartida();
    if (!mounted) {
      nuevo.dispose();
      return;
    }
    final viejo = e;
    setState(() => e = nuevo);
    // se libera después de la transición (la pantalla vieja aún se ve un momento)
    Future.delayed(const Duration(seconds: 1), viejo.dispose);
  }

  @override
  void dispose() {
    e.dispose();
    super.dispose();
  }

  Widget _paso(BuildContext context) {
    switch (e.paso) {
      case PasoJuego.intro:
        return IntroJuego(estado: e);
      case PasoJuego.escaner:
        return EscanerJuego(estado: e);
      case PasoJuego.modulo:
        return ModuloJuego(estado: e);
      case PasoJuego.revision:
        return RevisionJuego(estado: e);
      case PasoJuego.diagnostico:
        return DiagnosticoJuego(estado: e);
      case PasoJuego.acciones:
        return AccionesJuego(estado: e);
      case PasoJuego.orden:
        return OrdenJuego(estado: e);
      case PasoJuego.reto:
        return RetoJuego(estado: e);
      case PasoJuego.resultado:
        return ResultadoJuego(estado: e, alJugarOtraVez: _otraVez);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: e,
      builder: (context, _) {
        final enResultado = e.paso == PasoJuego.resultado;
        return PopScope(
          // en el resultado, "atrás" vuelve al menú; en los demás pasos abre la pausa
          canPop: enResultado,
          onPopInvokedWithResult: (salio, _) {
            if (!salio && !e.suspendido) mostrarPausa(context, e);
          },
          child: Scaffold(
            // fondo animado de la web (fondo.js); quieto en pausa y detrás de la intro
            body: FondoAnimado(
              pausado: e.suspendido || e.paso == PasoJuego.intro,
              color: e.paso == PasoJuego.intro ? Colors.transparent : Tema.azul,
              alineacion: const Alignment(0.8, -1),
              child: SafeArea(
                top: e.paso != PasoJuego.intro,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                  child: KeyedSubtree(key: ValueKey((e, e.paso)), child: _paso(context)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
