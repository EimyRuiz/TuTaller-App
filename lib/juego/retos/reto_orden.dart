// ============================================================
//  reto_orden.dart → mini reto ORDEN (casos P0218 y P0601)
//  Pasos correctos (los de casos.js: 4) más 2 pasos trampa.
//  Se toca cada paso en el orden correcto.
//    · trampa              → −trampa y se explica por qué
//    · paso antes de tiempo → −fueraDeOrden y se explica
//  Los errores restan puntos pero no terminan el reto.
//  La lista se baraja en cada intento.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../tema.dart';
import '../../widgets/texto_negrilla.dart';
import '../casos.dart';
import '../config_juego.dart';
import '../marco_juego.dart';
import 'reto_base.dart';

class TableroOrden extends StatefulWidget {
  const TableroOrden({super.key, required this.control, required this.reto});

  final ControlReto control;
  final DatosReto reto;

  @override
  State<TableroOrden> createState() => _TableroOrdenState();
}

/// Una pieza de la lista: paso correcto (con su número) o trampa.
class _Pieza {
  const _Pieza(this.texto, {this.puesto, this.porque});
  final String texto;
  final int? puesto; // 0, 1, 2… si es un paso correcto
  final String? porque; // solo en las trampas
  bool get esTrampa => puesto == null;
}

class _TableroOrdenState extends State<TableroOrden> {
  late final List<_Pieza> _piezas;
  int _siguiente = 0; // puesto que toca ahora
  final Set<_Pieza> _trampasTocadas = {};
  _Pieza? _ultimoError;
  String? _explicacion;

  int get _total => widget.reto.pasos.length;

  @override
  void initState() {
    super.initState();
    final r = widget.reto;
    _piezas = [
      for (var i = 0; i < r.pasos.length; i++) _Pieza(r.pasos[i], puesto: i),
      for (final t in r.trampas) _Pieza(t.texto, porque: t.porque),
    ]..shuffle(math.Random());
  }

  void _tocar(_Pieza p) {
    final c = widget.control;
    c.empezar();
    if (p.esTrampa) {
      if (_trampasTocadas.contains(p)) return;
      c.penalizar('Paso trampa en el reto', Puntos.trampa);
      setState(() {
        _trampasTocadas.add(p);
        _ultimoError = p;
        _explicacion = '¡Paso trampa! (−${Puntos.trampa}) ${p.porque}';
      });
      return;
    }
    if (p.puesto! < _siguiente) return; // ya está hecho
    if (p.puesto == _siguiente) {
      setState(() {
        _siguiente++;
        _ultimoError = null;
        _explicacion = null;
      });
      if (_siguiente == _total) c.superado();
      return;
    }
    // paso correcto, pero todavía no le toca
    c.penalizar('Paso antes de tiempo en el reto', Puntos.fueraDeOrden);
    final falta = _piezas.firstWhere((x) => x.puesto == _siguiente).texto;
    setState(() {
      _ultimoError = p;
      _explicacion = 'Ese paso es correcto, pero va de **${p.puesto! + 1}.º** (−${Puntos.fueraDeOrden}). Antes falta: $falta';
    });
  }

  EstadoOpcion _estadoDe(_Pieza p) {
    if (!p.esTrampa && p.puesto! < _siguiente) return EstadoOpcion.correcta;
    if (_trampasTocadas.contains(p) || p == _ultimoError) return EstadoOpcion.incorrecta;
    return EstadoOpcion.normal;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pasos en orden: $_siguiente de $_total', style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        for (final p in _piezas)
          BotonOpcion(
            texto: p.texto,
            estado: _estadoDe(p),
            prefijo: !p.esTrampa && p.puesto! < _siguiente
                ? CircleAvatar(
                    radius: 13,
                    backgroundColor: Tema.verde.withValues(alpha: 0.2),
                    child: Text('${p.puesto! + 1}', style: const TextStyle(color: Tema.verde, fontWeight: FontWeight.w800, fontSize: 13)),
                  )
                : null,
            onTap: (!p.esTrampa && p.puesto! < _siguiente) || _trampasTocadas.contains(p) ? null : () => _tocar(p),
          ),
        if (_explicacion != null) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: Tema.tarjeta(color: Tema.rojo, opacidad: 0.6),
            child: TextoNegrilla(_explicacion!, estilo: Tema.cuerpo.copyWith(fontSize: 14.5)),
          ),
        ],
      ],
    );
  }
}
