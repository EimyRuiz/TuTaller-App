// ============================================================
//  diagnostico.dart → paso 5: ¿cuál es la causa?
//  4 opciones (una correcta) y 2 intentos.
//  Cada error cuesta una vida y explica por qué no es esa causa.
//  El segundo error revela la causa correcta y la explica.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'casos.dart';
import 'config_juego.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';

class DiagnosticoJuego extends StatefulWidget {
  const DiagnosticoJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<DiagnosticoJuego> createState() => _DiagnosticoJuegoState();
}

class _DiagnosticoJuegoState extends State<DiagnosticoJuego> {
  late final List<Causa> _opciones = [...widget.estado.caso.causas]..shuffle(math.Random());
  final List<Causa> _errores = [];
  Causa? _ultima;
  bool _terminado = false;
  int _bonus = 0;

  static const int _intentos = 2;

  void _elegir(Causa c) {
    if (_terminado || _errores.contains(c)) return;
    final e = widget.estado;
    e.primerToque();
    setState(() {
      _ultima = c;
      if (c.correcta) {
        _terminado = true;
        if (_errores.isEmpty) {
          _bonus = e.acierto('Diagnóstico', Puntos.diagnostico);
        } else {
          e.terminarSinPuntos();
        }
      } else {
        _errores.add(c);
        e.perderVida();
        // segundo error (o sin vidas): se revela la causa
        if (_errores.length >= _intentos || e.sinVidas) {
          _terminado = true;
          e.terminarSinPuntos();
        }
      }
    });
  }

  EstadoOpcion _estadoDe(Causa c) {
    if (_errores.contains(c)) return EstadoOpcion.incorrecta;
    if (_terminado && c.correcta) return EstadoOpcion.correcta;
    if (_terminado) return EstadoOpcion.desactivada;
    return EstadoOpcion.normal;
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    final correcta = e.caso.causaCorrecta;
    final quedan = _intentos - _errores.length;
    return MarcoJuego(
      estado: e,
      titulo: '¿Cuál es la causa?',
      instruccion: 'Con el código y las lecturas, elige la causa. Tienes $_intentos intentos y cada error cuesta una vida. Toca el código arriba para repasar las lecturas.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          for (final c in _opciones)
            BotonOpcion(
              texto: c.texto,
              estado: _estadoDe(c),
              onTap: _terminado || _errores.contains(c) ? null : () => _elegir(c),
            ),
          const SizedBox(height: 4),
          if (_ultima != null) ...[
            if (_terminado && _ultima!.correcta)
              PanelMensaje(
                tipo: TipoMensaje.acierto,
                titulo: _errores.isEmpty
                    ? '¡Diagnóstico correcto! +${Puntos.diagnostico}${_bonus > 0 ? ' · rapidez +$_bonus' : ''}'
                    : 'Correcto en el segundo intento',
                texto: correcta.porque,
              )
            else if (_terminado)
              Column(
                children: [
                  PanelMensaje(tipo: TipoMensaje.error, titulo: 'No es esa causa · −1 vida', texto: _ultima!.porque),
                  const SizedBox(height: 10),
                  PanelMensaje(tipo: TipoMensaje.info, titulo: 'La causa era: ${_sinMarcas(correcta.texto)}', texto: correcta.porque),
                ],
              )
            else
              PanelMensaje(
                tipo: TipoMensaje.error,
                titulo: 'No es esa causa · −1 vida · te queda $quedan intento',
                texto: _ultima!.porque,
              ),
          ],
          if (_terminado) ...[
            const SizedBox(height: 14),
            BotonContinuar(estado: e),
          ],
        ],
      ),
    );
  }
}

String _sinMarcas(String t) => t.replaceAll('**', '');
