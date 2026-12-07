// ============================================================
//  resultado.dart → paso 9: puntaje, vidas, rango y récord
//  Si perdió las 3 vidas: "El carro se quedó en el taller" y se
//  muestra la solución completa.
//  El récord se guarda con shared_preferences.
// ============================================================
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tema.dart';
import '../widgets/texto_negrilla.dart';
import 'config_juego.dart';
import 'estado_juego.dart';

const String claveRecord = 'juego_record';

class ResultadoJuego extends StatefulWidget {
  const ResultadoJuego({super.key, required this.estado, required this.alJugarOtraVez});

  final EstadoJuego estado;
  final VoidCallback alJugarOtraVez;

  @override
  State<ResultadoJuego> createState() => _ResultadoJuegoState();
}

class _ResultadoJuegoState extends State<ResultadoJuego> {
  int? _record;
  bool _nuevoRecord = false;

  bool get _perdio => widget.estado.sinVidas;

  /// Terminó, pero el mini reto quedó sin hacer.
  bool get _aMedias => !_perdio && widget.estado.aMedias;

  @override
  void initState() {
    super.initState();
    _guardarRecord();
  }

  Future<void> _guardarRecord() async {
    final prefs = await SharedPreferences.getInstance();
    final anterior = prefs.getInt(claveRecord) ?? 0;
    final puntos = widget.estado.puntos;
    var record = anterior;
    var nuevo = false;
    if (puntos > anterior) {
      record = puntos;
      nuevo = true;
      await prefs.setInt(claveRecord, puntos);
    }
    if (!mounted) return;
    setState(() {
      _record = record;
      _nuevoRecord = nuevo;
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    final c = e.caso;
    final rango = rangoPara(e.puntos);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Text(_perdio ? 'FIN DE LA PARTIDA' : (_aMedias ? 'CASO CASI RESUELTO' : 'CASO RESUELTO'), style: Tema.kicker),
        const SizedBox(height: 6),
        Text(
          _perdio ? 'El carro se quedó en el taller' : (_aMedias ? 'Carro reparado a medias' : '¡Carro reparado!'),
          style: Tema.titulo,
        ),
        const SizedBox(height: 6),
        Text('${c.codigo} · ${c.significado}', style: Tema.nota.copyWith(fontSize: 14)),
        const SizedBox(height: 18),
        // ---------- puntaje ----------
        Container(
          padding: const EdgeInsets.all(18),
          decoration: Tema.tarjeta(color: _perdio ? Tema.rojo : Tema.azul, opacidad: 0.6),
          child: Column(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: e.puntos.toDouble()),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  '${v.round()}',
                  style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w800, letterSpacing: 2),
                ),
              ),
              const Text('PUNTOS', style: TextStyle(color: Tema.gris, letterSpacing: 4)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < vidasIniciales; i++)
                    Icon(i < e.vidas ? Icons.favorite : Icons.favorite_border, color: i < e.vidas ? Tema.rojo : Tema.grisOscuro),
                  const SizedBox(width: 8),
                  Text('${e.vidas} ${e.vidas == 1 ? 'vida' : 'vidas'}', style: const TextStyle(color: Tema.gris)),
                ],
              ),
              if (!_perdio) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(i < rango.estrellas ? Icons.star : Icons.star_border, color: const Color(0xFFFFB21F), size: 30),
                  ],
                ),
                const SizedBox(height: 6),
                Text(rango.nombre.toUpperCase(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 5)),
                const SizedBox(height: 6),
                Text(rango.frase, textAlign: TextAlign.center, style: Tema.cuerpo.copyWith(fontSize: 15)),
              ],
              const SizedBox(height: 12),
              if (_record != null)
                Text(
                  _nuevoRecord ? '¡Nuevo récord!' : 'Récord: $_record puntos',
                  style: TextStyle(color: _nuevoRecord ? const Color(0xFFFFB21F) : Tema.gris, fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // ---------- detalle del puntaje ----------
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('Detalle del puntaje', style: TextStyle(fontWeight: FontWeight.w700)),
          children: [
            if (e.desglose.isEmpty) const Align(alignment: Alignment.centerLeft, child: Text('Sin puntos en esta partida.', style: Tema.nota)),
            for (final l in e.desglose)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(child: Text(l.concepto, style: const TextStyle(fontSize: 14.5))),
                    Text(
                      '${l.puntos > 0 ? '+' : ''}${l.puntos}',
                      style: TextStyle(fontWeight: FontWeight.w700, color: l.puntos < 0 ? Tema.rojoClaro : Tema.azulClaro),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        // ---------- solución ----------
        if (_perdio || _aMedias) ...[
          const Text('LA SOLUCIÓN COMPLETA', style: Tema.kicker),
          const SizedBox(height: 10),
          _bloque('Módulo', '**${c.modulo}**. ${c.porQueModulo}'),
          _bloque('Causa', '${c.causaCorrecta.texto}. ${c.causaCorrecta.porque}'),
          _bloque('Acciones', '1. ${c.accionesCorrectas[0].texto}\n2. ${c.accionesCorrectas[1].texto}'),
          _bloque('Orden de taller', [for (var i = 0; i < c.secuencia.length; i++) '${i + 1}. ${c.secuencia[i]}'].join('\n')),
        ],
        _bloque('Qué pasó', c.explicacion),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: widget.alJugarOtraVez, child: const Text('JUGAR OTRA VEZ')),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52), foregroundColor: Tema.blanco),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('VOLVER AL MENÚ', style: TextStyle(letterSpacing: 3, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _bloque(String titulo, String texto) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: Tema.tarjeta(opacidad: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo.toUpperCase(), style: const TextStyle(color: Tema.azulClaro, letterSpacing: 2, fontSize: 12.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          TextoNegrilla(texto, estilo: Tema.cuerpo.copyWith(fontSize: 15)),
        ],
      ),
    );
  }
}
