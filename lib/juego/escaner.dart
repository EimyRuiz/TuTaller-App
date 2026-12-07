// ============================================================
//  escaner.dart → paso 2: el escáner lee el código de falla
//  Animación de lectura (unos 3 s) y luego muestra el código
//  y su significado.
// ============================================================
import 'package:flutter/material.dart';

import '../tema.dart';
import 'estado_juego.dart';
import 'marco_juego.dart';

class EscanerJuego extends StatefulWidget {
  const EscanerJuego({super.key, required this.estado});
  final EstadoJuego estado;

  @override
  State<EscanerJuego> createState() => _EscanerJuegoState();
}

class _EscanerJuegoState extends State<EscanerJuego> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..forward();

  static const _mensajes = ['Conectando al conector de diagnóstico…', 'Leyendo los módulos…', 'Buscando códigos guardados…'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) _ctrl.value = 1;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caso = widget.estado.caso;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('PASO 1 · ESCÁNER', style: Tema.kicker)),
              IconButton(
                tooltip: 'Pausa',
                onPressed: () => mostrarPausa(context, widget.estado),
                icon: const Icon(Icons.pause_circle_outline),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Conecta el escáner', style: Tema.titulo.copyWith(fontSize: 26)),
          const SizedBox(height: 20),
          Expanded(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final v = _ctrl.value;
                final listo = v >= 1;
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: Tema.tarjeta(color: listo ? Tema.rojo : Tema.azul, opacidad: 0.6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.settings_input_component, color: listo ? Tema.rojoClaro : Tema.azulClaro),
                          const SizedBox(width: 10),
                          Text(
                            listo ? 'LECTURA TERMINADA' : 'LEYENDO…',
                            style: TextStyle(
                              color: listo ? Tema.rojoClaro : Tema.azulClaro,
                              letterSpacing: 3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: v,
                          minHeight: 6,
                          backgroundColor: Tema.grisOscuro,
                          color: listo ? Tema.rojo : Tema.azul,
                        ),
                      ),
                      const SizedBox(height: 16),
                      for (var i = 0; i < _mensajes.length; i++)
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 300),
                          opacity: v > i / _mensajes.length ? 1 : 0,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              '> ${_mensajes[i]}',
                              style: const TextStyle(fontFamily: 'monospace', color: Tema.gris, fontSize: 13.5),
                            ),
                          ),
                        ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        transitionBuilder: (w, a) => FadeTransition(
                          opacity: a,
                          child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: w),
                        ),
                        child: listo
                            ? Column(
                                key: const ValueKey('codigo'),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('CÓDIGO ENCONTRADO', style: TextStyle(color: Tema.gris, letterSpacing: 3, fontSize: 12)),
                                  const SizedBox(height: 6),
                                  Text(
                                    caso.codigo,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      color: Tema.rojoClaro,
                                      fontSize: 42,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(caso.significado, style: Tema.cuerpo.copyWith(fontSize: 18)),
                                ],
                              )
                            : const SizedBox(key: ValueKey('vacio'), height: 0),
                      ),
                      const Spacer(),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _ctrl,
            builder: (context, _) => SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _ctrl.value >= 1 ? widget.estado.siguiente : null,
                child: const Text('CONTINUAR'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
