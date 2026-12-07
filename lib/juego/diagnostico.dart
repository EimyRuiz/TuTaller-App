// ============================================================
//  diagnostico.dart → paso 5: ¿cuál es la causa?
//  4 opciones (una correcta) y 2 intentos.
//  Cada error cuesta una vida y explica por qué no es esa causa.
//  El segundo error revela la causa correcta y la explica.
//  Como en la web ("causas + tablero"): la causa tocada cae en el
//  tablero azul; si es correcta se pone verde, si no, tiembla en rojo.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema.dart';
import '../widgets/texto_negrilla.dart';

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
          const SizedBox(height: 6),
          _Tablero(ultima: _ultima, errores: _errores.length, quedan: _terminado ? 0 : quedan),
          const SizedBox(height: 12),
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

/// Tablero de la web: recibe la causa elegida.
class _Tablero extends StatelessWidget {
  const _Tablero({required this.ultima, required this.errores, required this.quedan});
  final Causa? ultima;
  final int errores;
  final int quedan;

  @override
  Widget build(BuildContext context) {
    final u = ultima;
    final lleno = u != null && u.correcta;
    final rechazo = u != null && !u.correcta;
    final borde = lleno ? Tema.verde : (rechazo ? Tema.rojo : Tema.azul.withValues(alpha: 0.5));
    final sombra = lleno ? Tema.verde.withValues(alpha: 0.4) : Tema.azul.withValues(alpha: 0.35);
    return TweenAnimationBuilder<double>(
      // tiembla en cada error (keyframes "tiembla" de style.css, 0,45 s)
      key: ValueKey(errores),
      tween: Tween(begin: rechazo ? 0 : 1, end: 1),
      duration: const Duration(milliseconds: 450),
      builder: (context, p, child) {
        const puntos = [0.0, -8.0, 7.0, -5.0, 3.0, 0.0];
        final x = p * 5;
        final i = x.floor().clamp(0, 4);
        final dx = puntos[i] + (puntos[i + 1] - puntos[i]) * Curves.ease.transform(x - i);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borde, width: 2),
          gradient: const LinearGradient(
            begin: Alignment(-0.2, -1),
            end: Alignment(0.2, 1),
            colors: [Color(0xFF0F2238), Color(0xFF060A12)],
          ),
          boxShadow: [BoxShadow(color: sombra, blurRadius: 22)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('TABLERO · CAUSA', style: TextStyle(fontSize: 12, letterSpacing: 3, color: Color(0xFF8FDCFF))),
            const SizedBox(height: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              constraints: const BoxConstraints(minHeight: 96),
              padding: const EdgeInsets.all(12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: lleno ? Tema.verde : (rechazo ? Tema.rojo.withValues(alpha: 0.8) : const Color(0x808FDCFF)),
                  width: 2,
                ),
              ),
              child: u == null
                  ? const Text('Toca una causa para ponerla aquí', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9AA6B6), fontSize: 14))
                  : TextoNegrilla(
                      u.texto,
                      estilo: TextStyle(color: lleno ? Colors.white : const Color(0xFFFF7A85), fontSize: 16, height: 1.45),
                    ),
            ),
            const SizedBox(height: 10),
            Text(lleno ? 'Causa confirmada' : 'Intentos que quedan: $quedan', style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF9AA6B6))),
          ],
        ),
      ),
    );
  }
}
