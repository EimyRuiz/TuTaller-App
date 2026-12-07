// ============================================================
//  acciones.dart → paso 6: elige las 2 acciones de reparación correctas
//  5 opciones: 2 correctas y 3 que no corresponden (una de ellas es
//  la tentadora "Reemplazar el módulo"). Cada acción equivocada
//  cuesta una vida y explica por qué no corresponde.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'casos.dart';
import 'config_juego.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';

class AccionesJuego extends StatefulWidget {
  const AccionesJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<AccionesJuego> createState() => _AccionesJuegoState();
}

class _AccionesJuegoState extends State<AccionesJuego> {
  late final List<Accion> _opciones = [...widget.estado.caso.acciones]..shuffle(math.Random());
  final Set<Accion> _elegidas = {};
  Accion? _ultima;
  bool _terminado = false;
  int _bonus = 0;

  int get _correctasElegidas => _elegidas.where((a) => a.correcta).length;
  bool get _huboError => _elegidas.any((a) => !a.correcta);

  void _elegir(Accion a) {
    if (_terminado || _elegidas.contains(a)) return;
    final e = widget.estado;
    e.primerToque();
    setState(() {
      _elegidas.add(a);
      _ultima = a;
      if (!a.correcta) e.perderVida();
      if (_correctasElegidas == 2 || e.sinVidas) {
        _terminado = true;
        if (!_huboError) {
          _bonus = e.acierto('Acciones', Puntos.acciones);
        } else {
          e.terminarSinPuntos();
        }
      }
    });
  }

  EstadoOpcion _estadoDe(Accion a) {
    if (_elegidas.contains(a)) return a.correcta ? EstadoOpcion.correcta : EstadoOpcion.incorrecta;
    if (_terminado) return a.correcta ? EstadoOpcion.correcta : EstadoOpcion.desactivada;
    return EstadoOpcion.normal;
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    return MarcoJuego(
      estado: e,
      titulo: '¿Cómo lo reparas?',
      instruccion: 'Elige las **2 acciones** que resuelven la falla. Cuidado: cada acción equivocada cuesta una vida.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('Correctas elegidas: $_correctasElegidas de 2', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          for (final a in _opciones)
            BotonOpcion(
              texto: a.texto,
              estado: _estadoDe(a),
              onTap: _terminado || _elegidas.contains(a) ? null : () => _elegir(a),
            ),
          const SizedBox(height: 4),
          if (_ultima != null && !_ultima!.correcta && !_terminado)
            PanelMensaje(tipo: TipoMensaje.error, titulo: 'Esa no corresponde · −1 vida', texto: _ultima!.porque!),
          if (_ultima != null && _ultima!.correcta && !_terminado)
            const PanelMensaje(tipo: TipoMensaje.acierto, titulo: '¡Bien! Esa sí corresponde', texto: 'Te falta una acción más.'),
          if (_terminado) ...[
            if (!_huboError)
              PanelMensaje(
                tipo: TipoMensaje.acierto,
                titulo: '¡Reparación correcta! +${Puntos.acciones}${_bonus > 0 ? ' · rapidez +$_bonus' : ''}',
                texto: 'Primero: ${e.caso.accionesCorrectas[0].texto}. Después: ${e.caso.accionesCorrectas[1].texto}.',
              )
            else ...[
              if (!_ultima!.correcta) ...[
                PanelMensaje(tipo: TipoMensaje.error, titulo: 'Esa no corresponde · −1 vida', texto: _ultima!.porque!),
                const SizedBox(height: 10),
              ],
              PanelMensaje(
                tipo: TipoMensaje.info,
                titulo: 'Las acciones correctas',
                texto: 'Primero: ${e.caso.accionesCorrectas[0].texto}. Después: ${e.caso.accionesCorrectas[1].texto}.',
              ),
            ],
            const SizedBox(height: 14),
            BotonContinuar(estado: e),
          ],
        ],
      ),
    );
  }
}
