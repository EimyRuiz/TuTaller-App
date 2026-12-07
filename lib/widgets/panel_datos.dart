// ============================================================
//  panel_datos.dart → los paneles holográficos de cada tarjeta
//  (la versión nativa del "HUD" de la página, con widgets simples)
//    Qué es        → Sensores → MÓDULO → Actuadores
//    Qué lleva     → 4 piezas con su anillo
//    Cómo funciona → entradas (anillos), el módulo y las salidas
//    Cómo se daña  → los 3 códigos de falla (en rojo)
//    Cómo se repara→ lista de revisión y anillo "reparado"
// ============================================================
import 'package:flutter/material.dart';

import '../datos/modulos.dart';
import '../tema.dart';
import 'anillo.dart';

class PanelDatos extends StatelessWidget {
  const PanelDatos({super.key, required this.modulo, required this.tipo});

  final Modulo modulo;
  final TipoTarjeta tipo;

  bool get _calido => tipo == TipoTarjeta.comoSeDana;

  @override
  Widget build(BuildContext context) {
    final color = _calido ? Tema.rojo : Tema.azul;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: Tema.tarjeta(color: color, opacidad: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _encabezado(color),
          const SizedBox(height: 14),
          _contenido(),
          const SizedBox(height: 12),
          Text(_nota, style: Tema.nota),
        ],
      ),
    );
  }

  String get _nota {
    switch (tipo) {
      case TipoTarjeta.queEs:
      case TipoTarjeta.comoFunciona:
        return modulo.nota;
      case TipoTarjeta.comoSeDana:
        return notaCodigos;
      case TipoTarjeta.queLleva:
      case TipoTarjeta.comoSeRepara:
        return notaValores;
    }
  }

  Widget _encabezado(Color color) {
    final titulo = _calido ? '⚠ CÓDIGOS DE FALLA' : '${modulo.nombre} · ${_tituloTipo(tipo).toUpperCase()}';
    final sub = _calido ? '${modulo.nombre} · ${_tituloTipo(tipo)}' : modulo.nombreCompleto;
    return Row(
      children: [
        Container(width: 3, height: 34, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: TextStyle(
                  color: _calido ? Tema.rojoClaro : Tema.azulClaro,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 2.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(sub, style: const TextStyle(color: Tema.gris, fontSize: 13)),
            ],
          ),
        ),
        _BarrasActividad(color: color),
      ],
    );
  }

  Widget _contenido() {
    switch (tipo) {
      case TipoTarjeta.queEs:
        return _flujo();
      case TipoTarjeta.queLleva:
        return _piezas();
      case TipoTarjeta.comoFunciona:
        return _funciona();
      case TipoTarjeta.comoSeDana:
        return _codigos();
      case TipoTarjeta.comoSeRepara:
        return _reparacion();
    }
  }

  // Sensores → MÓDULO (decide) → Actuadores
  Widget _flujo() {
    return Row(
      children: [
        const Expanded(child: _Nodo(titulo: 'Sensores', sub: 'entradas')),
        const _Linea(),
        Anillo(nivel: 0.82, valor: modulo.nombre, etiqueta: 'decide', tamano: 100),
        const _Linea(),
        const Expanded(child: _Nodo(titulo: 'Actuadores', sub: 'salidas')),
      ],
    );
  }

  Widget _piezas() {
    final p = modulo.piezas;
    Widget celda(Pieza x) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: Tema.tarjeta(opacidad: 0.2),
            child: Row(
              children: [
                Anillo(nivel: x.nivel, valor: '${(x.nivel * 100).round()}%', tamano: 52),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(x.nombre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(x.descripcion, style: const TextStyle(color: Tema.gris, fontSize: 12.5, height: 1.25)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
    return Column(
      children: [
        for (var i = 0; i < p.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                celda(p[i]),
                const SizedBox(width: 10),
                if (i + 1 < p.length) celda(p[i + 1]) else const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _funciona() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Subtitulo('ENTRADAS'),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final e in modulo.entradas) Anillo(nivel: e.nivel, valor: e.valor, etiqueta: e.nombre, tamano: 72),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Anillo(nivel: 0.9, valor: modulo.nombre, etiqueta: 'calcula', tamano: 100),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Subtitulo('SALIDAS'),
                  const SizedBox(height: 8),
                  for (final s in modulo.salidas)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(color: Tema.azul, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(s, style: const TextStyle(fontSize: 15))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _codigos() {
    return Column(
      children: [
        for (final c in modulo.codigos)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: Tema.tarjeta(color: Tema.rojo, opacidad: 0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.codigo,
                  style: const TextStyle(
                    color: Tema.rojoClaro,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 4),
                Text(c.significado, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, height: 1.3)),
                const SizedBox(height: 4),
                Text('Causa: ${c.causa}', style: const TextStyle(color: Tema.gris, fontSize: 14, height: 1.3)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _reparacion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Subtitulo('REVISIÓN'),
        const SizedBox(height: 8),
        for (final r in modulo.revision)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: Tema.verde, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(r.que, style: const TextStyle(fontSize: 15))),
                Text(
                  r.resultado,
                  style: const TextStyle(color: Tema.azulClaro, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        const Center(child: Anillo(nivel: 1, valor: '100%', etiqueta: 'reparado', tamano: 100)),
      ],
    );
  }
}

String _tituloTipo(TipoTarjeta t) {
  switch (t) {
    case TipoTarjeta.queEs:
      return 'Qué es';
    case TipoTarjeta.queLleva:
      return 'Qué lleva';
    case TipoTarjeta.comoFunciona:
      return 'Cómo funciona';
    case TipoTarjeta.comoSeDana:
      return 'Cómo se daña';
    case TipoTarjeta.comoSeRepara:
      return 'Cómo se repara';
  }
}

class _Subtitulo extends StatelessWidget {
  const _Subtitulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(texto, style: const TextStyle(color: Tema.gris, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w600));
  }
}

class _Nodo extends StatelessWidget {
  const _Nodo({required this.titulo, required this.sub});
  final String titulo;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: Tema.tarjeta(opacidad: 0.3),
      child: Column(
        children: [
          FittedBox(child: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(color: Tema.gris, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea();

  @override
  Widget build(BuildContext context) {
    return Container(width: 14, height: 2, color: Tema.azul.withValues(alpha: 0.6));
  }
}

/// Barritas decorativas de "actividad" (fijas: no gastan batería).
class _BarrasActividad extends StatelessWidget {
  const _BarrasActividad({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 8; i++)
            Container(
              width: 3,
              margin: const EdgeInsets.only(left: 2),
              // mismas alturas que la página: 25 + (i·37 mod 70) %
              height: 22 * (25 + (i * 37) % 70) / 100,
              color: color.withValues(alpha: 0.7),
            ),
        ],
      ),
    );
  }
}
