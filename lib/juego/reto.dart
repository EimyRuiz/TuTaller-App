// ============================================================
//  reto.dart → paso 8: mini reto técnico
//  Cada caso usa el reto que dice casos.js (caso.reto.tipo):
//    · 'llenar'    → retos/reto_llenar.dart    (P17F900)
//    · 'orden'     → retos/reto_orden.dart     (P0218, P0601)
//    · 'arrastrar' → retos/reto_arrastrar.dart (U0101, U0100, P0606)
//  Todos usan el marco común (retos/reto_base.dart): instrucciones,
//  cuenta atrás, un reintento y aviso del resultado.
//  Para cambiar un reto basta con editar [construirReto].
// ============================================================
import 'package:flutter/material.dart';

import 'casos.dart';
import 'config_juego.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';
import 'retos/reto_arrastrar.dart';
import 'retos/reto_base.dart';
import 'retos/reto_llenar.dart';
import 'retos/reto_orden.dart';

/// Elige el mini reto del caso.
Widget construirReto({required EstadoJuego estado, required ValueChanged<ResultadoReto> alTerminar}) {
  final DatosReto r = estado.caso.reto;
  switch (r.tipo) {
    case 'orden':
      return MarcoReto(
        estado: estado,
        alTerminar: alTerminar,
        instrucciones: InstruccionesReto(
          titulo: r.titulo,
          hacer: r.ayuda,
          noTocar:
              'Los **${r.trampas.length} pasos trampa** (−${Puntos.trampa} cada uno). Un paso correcto tocado **antes de tiempo** resta ${Puntos.fueraDeOrden}.',
          segundos: TiemposReto.orden,
        ),
        tablero: (context, control) => TableroOrden(control: control, reto: r),
      );
    case 'arrastrar':
      return MarcoReto(
        estado: estado,
        alTerminar: alTerminar,
        instrucciones: InstruccionesReto(
          titulo: r.titulo,
          // en el celular no hay "clic": se cambia por "toque"
          hacer: r.ayuda.replaceAll('con clic en la pieza', 'tocando la pieza'),
          noTocar: 'La pieza o el lugar equivocado: cada error resta **${Puntos.piezaMal}** puntos.',
          segundos: TiemposReto.arrastrar,
        ),
        tablero: (context, control) => TableroArrastrar(control: control, caso: estado.caso),
      );
    default: // 'llenar'
      return MarcoReto(
        estado: estado,
        alTerminar: alTerminar,
        instrucciones: InstruccionesReto(
          titulo: r.titulo,
          hacer: r.ayuda,
          noTocar:
              'No te pases de la zona: el aceite se **derrama** (−${Puntos.derrame}) y la zona cambia de altura. Si sueltas antes, el nivel se queda y puedes seguir.',
          segundos: TiemposReto.llenar,
        ),
        tablero: (context, control) => TableroLlenar(control: control, etiqueta: r.etiqueta ?? 'Nivel'),
      );
  }
}

class RetoJuego extends StatefulWidget {
  const RetoJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<RetoJuego> createState() => _RetoJuegoState();
}

class _RetoJuegoState extends State<RetoJuego> {
  ResultadoReto? _resultado;
  int _bonus = 0;
  late final Widget _reto = construirReto(estado: widget.estado, alTerminar: _alTerminar);

  void _alTerminar(ResultadoReto r) {
    final e = widget.estado;
    if (r.superado && r.intento == 1) {
      _bonus = e.acierto('Mini reto', Puntos.reto);
    } else if (r.superado) {
      e.terminarSinPuntos();
      e.sumar('Mini reto (reintento)', Puntos.retoSegundo);
    } else {
      // dos veces sin tiempo: pierde una vida y el carro queda reparado a medias
      e.terminarSinPuntos();
      e.retoFallido();
    }
    setState(() => _resultado = r);
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.estado;
    final r = _resultado;
    return MarcoJuego(
      estado: e,
      titulo: 'Mini reto técnico',
      instruccion: 'Último paso de la reparación. Lee las instrucciones: el tiempo empieza con tu primer toque.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          _reto,
          if (r != null) ...[
            const SizedBox(height: 14),
            PanelMensaje(
              tipo: r.superado ? TipoMensaje.acierto : TipoMensaje.error,
              titulo: r.superado
                  ? (r.intento == 1
                      ? '¡Reto superado! +${Puntos.reto}${_bonus > 0 ? ' · rapidez +$_bonus' : ''}'
                      : 'Reto superado en el reintento · +${Puntos.retoSegundo}')
                  : 'Reparado a medias · −1 vida',
              texto: r.superado
                  ? 'Buen pulso: trabajo limpio y preciso.'
                  : 'Se acabó el tiempo dos veces. El carro sale reparado a medias: en el resultado verás la explicación completa.',
            ),
            const SizedBox(height: 14),
            BotonContinuar(estado: e, texto: 'VER RESULTADO'),
          ],
        ],
      ),
    );
  }
}
