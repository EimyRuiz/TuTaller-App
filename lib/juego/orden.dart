// ============================================================
//  orden.dart → paso 7: ordena la secuencia de taller
//  Pasos: inicio → acción 1 → acción 2 → final (de casos.js).
//  Se toca el paso que va después (o se arrastra hasta el
//  espacio "Siguiente paso", manteniéndolo presionado).
//  Cada paso fuera de orden resta puntos (config: errorOrden).
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema.dart';
import '../widgets/texto_negrilla.dart';
import 'config_juego.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';

class OrdenJuego extends StatefulWidget {
  const OrdenJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<OrdenJuego> createState() => _OrdenJuegoState();
}

class _OrdenJuegoState extends State<OrdenJuego> {
  late final List<String> _correcto = widget.estado.caso.secuencia;
  late final List<String> _sueltos = _mezclar();
  final List<String> _ordenados = [];
  int _errores = 0;
  String? _ultimoError;
  bool _terminado = false;
  int _bonus = 0;

  /// Mezcla los pasos, cuidando que no queden ya en orden.
  List<String> _mezclar() {
    final l = [..._correcto];
    final azar = math.Random();
    do {
      l.shuffle(azar);
    } while (_iguales(l, _correcto));
    return l;
  }

  bool _iguales(List<String> a, List<String> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _poner(String paso) {
    if (_terminado || !_sueltos.contains(paso)) return;
    final e = widget.estado;
    e.primerToque();
    final esperado = _correcto[_ordenados.length];
    setState(() {
      if (paso == esperado) {
        _ordenados.add(paso);
        _sueltos.remove(paso);
        _ultimoError = null;
        if (_sueltos.isEmpty) {
          _terminado = true;
          _bonus = e.acierto('Orden de taller', Puntos.orden);
        }
      } else {
        _errores++;
        _ultimoError = paso;
        e.sumar('Paso fuera de orden', -Puntos.errorOrden);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    return MarcoJuego(
      estado: e,
      titulo: 'Orden de taller',
      instruccion:
          'Toca los pasos en el orden en que se hacen en el taller (o mantén presionado uno y arrástralo al espacio de abajo). Cada paso fuera de orden resta ${Puntos.errorOrden} puntos.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          // ---------- pasos ya ordenados ----------
          for (var i = 0; i < _ordenados.length; i++) _PasoOrdenado(numero: i + 1, texto: _ordenados[i]),
          // ---------- espacio del siguiente paso (recibe el arrastre) ----------
          if (!_terminado)
            DragTarget<String>(
              onWillAcceptWithDetails: (d) => _sueltos.contains(d.data),
              onAcceptWithDetails: (d) => _poner(d.data),
              builder: (context, candidatos, _) => AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 56,
                margin: const EdgeInsets.only(bottom: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: candidatos.isNotEmpty ? Tema.azul.withValues(alpha: 0.15) : Colors.transparent,
                  border: Border.all(color: Tema.azul.withValues(alpha: candidatos.isNotEmpty ? 0.9 : 0.4), width: 1.5),
                ),
                child: Text(
                  'Paso ${_ordenados.length + 1}: toca o arrastra aquí',
                  style: const TextStyle(color: Tema.azulClaro, letterSpacing: 1),
                ),
              ),
            ),
          // ---------- pasos sin ordenar ----------
          for (final p in _sueltos)
            LongPressDraggable<String>(
              data: p,
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: MediaQuery.sizeOf(context).width - 48,
                  child: Opacity(opacity: 0.9, child: BotonOpcion(texto: p, estado: EstadoOpcion.elegida)),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.3, child: BotonOpcion(texto: p, estado: EstadoOpcion.normal)),
              child: BotonOpcion(
                texto: p,
                estado: p == _ultimoError ? EstadoOpcion.incorrecta : EstadoOpcion.normal,
                onTap: () => _poner(p),
              ),
            ),
          if (_ultimoError != null && !_terminado)
            PanelMensaje(
              tipo: TipoMensaje.error,
              titulo: 'Ese no va ahora · −${Puntos.errorOrden}',
              texto: 'Piensa qué se hace primero en el taller: confirmar, reparar y por último probar.',
            ),
          if (_terminado) ...[
            const SizedBox(height: 4),
            PanelMensaje(
              tipo: TipoMensaje.acierto,
              titulo: 'Secuencia completa · +${Puntos.orden}${_bonus > 0 ? ' · rapidez +$_bonus' : ''}',
              texto: _errores == 0
                  ? '¡Todo en orden a la primera!'
                  : 'Pasos fuera de orden: $_errores (−${_errores * Puntos.errorOrden} puntos).',
            ),
            const SizedBox(height: 14),
            BotonContinuar(estado: e),
          ],
        ],
      ),
    );
  }
}

class _PasoOrdenado extends StatelessWidget {
  const _PasoOrdenado({required this.numero, required this.texto});
  final int numero;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      constraints: const BoxConstraints(minHeight: 56),
      decoration: Tema.tarjeta(color: Tema.verde, opacidad: 0.6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: Tema.verde.withValues(alpha: 0.2),
            child: Text('$numero', style: const TextStyle(color: Tema.verde, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(child: TextoNegrilla(texto, estilo: Tema.cuerpo.copyWith(fontSize: 15.5))),
        ],
      ),
    );
  }
}
