// ============================================================
//  reto.dart → paso 8: mini reto técnico
//  En esta fase todos los casos usan el reto simple "mantén
//  presionado para llenar" (reto_llenar.dart).
//  Para cambiarlo en la Fase 3 basta con editar [construirReto]:
//  cada reto recibe el caso y avisa con un ResultadoReto.
// ============================================================
import 'package:flutter/material.dart';

import 'casos.dart';
import 'config_juego.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';
import 'reto_llenar.dart';

/// Elige el widget del mini reto para el caso.
/// FASE 3: aquí se elegirá según caso.reto.tipo ('llenar' | 'orden' | 'arrastrar').
Widget construirReto({required EstadoJuego estado, required ValueChanged<ResultadoReto> alTerminar}) {
  final DatosReto r = estado.caso.reto;
  if (r.tipo == 'llenar') {
    // el caso trae su propio reto de llenar: se usan sus textos exactos
    return RetoLlenar(
      estado: estado,
      titulo: r.titulo,
      ayuda: r.ayuda,
      etiqueta: r.etiqueta ?? 'Nivel',
      alTerminar: alTerminar,
    );
  }
  // reto provisional para los casos cuyo reto real es 'orden' o 'arrastrar'
  return RetoLlenar(
    estado: estado,
    titulo: 'Prueba de pulso: llena hasta la zona',
    ayuda: 'Mantén presionado y suelta cuando el nivel esté DENTRO de la zona verde. Si te pasas, se derrama.',
    etiqueta: 'Nivel',
    alTerminar: alTerminar,
  );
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

  void _alTerminar(ResultadoReto r) {
    final e = widget.estado;
    if (r.superado && r.intento == 1) {
      _bonus = e.acierto('Mini reto', Puntos.reto);
    } else if (r.superado) {
      e.terminarSinPuntos();
      e.sumar('Mini reto (reintento)', Puntos.retoSegundo);
    } else {
      e.terminarSinPuntos();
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
      instruccion: 'Último paso de la reparación. El tiempo del intento empieza con tu primer toque.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          construirReto(estado: e, alTerminar: _alTerminar),
          if (r != null) ...[
            const SizedBox(height: 14),
            PanelMensaje(
              tipo: r.superado ? TipoMensaje.acierto : TipoMensaje.error,
              titulo: r.superado
                  ? (r.intento == 1
                      ? '¡Reto superado! +${Puntos.reto}${_bonus > 0 ? ' · rapidez +$_bonus' : ''}'
                      : 'Reto superado en el reintento · +${Puntos.retoSegundo}')
                  : 'Reto no superado',
              texto: r.superado ? 'Buen pulso: trabajo limpio y preciso.' : 'No pasa nada: lo importante es el diagnóstico. Sigue practicando.',
            ),
            const SizedBox(height: 14),
            BotonContinuar(estado: e, texto: 'VER RESULTADO'),
          ],
        ],
      ),
    );
  }
}
