// ============================================================
//  menu_juego.dart → menú del juego
//  Muestra el récord, cómo se juega y el botón "Jugar".
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tema.dart';
import '../widgets/fondo.dart';
import '../widgets/texto_negrilla.dart';
import 'config_juego.dart';
import 'juego.dart';
import 'resultado.dart';

class MenuJuego extends StatefulWidget {
  const MenuJuego({super.key});

  @override
  State<MenuJuego> createState() => _MenuJuegoState();
}

class _MenuJuegoState extends State<MenuJuego> {
  int _record = 0;

  @override
  void initState() {
    super.initState();
    _leerRecord();
  }

  Future<void> _leerRecord() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _record = prefs.getInt(claveRecord) ?? 0);
  }

  Future<void> _jugar() async {
    await abrirPartida(context);
    _leerRecord(); // al volver, puede haber un récord nuevo
  }

  static const _reglas = [
    'Lee el **código** del escáner.',
    'Elige el **módulo**: la caja (TCM) o el motor (ECM).',
    'Mide **batería**, **fusibles**, **aceite** y **cableado** con la sonda.',
    'Elige la **causa**, las **2 acciones** y ordena los pasos de taller.',
    'Supera el **mini reto** y gana tu rango.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('JUGAR', style: TextStyle(letterSpacing: 4, fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      extendBodyBehindAppBar: true,
      body: Fondo(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const Text('DIAGNÓSTICO EN EL TALLER', style: Tema.kicker),
              const SizedBox(height: 6),
              const Text('Tú eres el técnico', style: Tema.titulo),
              const SizedBox(height: 16),
              SvgPicture.asset('assets/svg/grua.svg', height: 90, semanticsLabel: 'Dibujo de una grúa'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: Tema.tarjeta(opacidad: 0.35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CÓMO SE JUEGA', style: Tema.kicker),
                    const SizedBox(height: 10),
                    for (var i = 0; i < _reglas.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TextoNegrilla('${i + 1}. ${_reglas[i]}', estilo: Tema.cuerpo.copyWith(fontSize: 15)),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      'Tienes $vidasIniciales vidas y ${Puntos.maxPistas} pistas (cada una cuesta ${Puntos.pista} puntos). '
                      'El tiempo corre desde tu primer toque en cada paso: si eres rápido ganas un bonus.',
                      style: Tema.nota.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emoji_events_outlined, color: Color(0xFFFFB21F)),
                  const SizedBox(width: 8),
                  Text('Récord: $_record puntos', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _jugar,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('JUGAR'),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Códigos de referencia educativa: pueden variar según el modelo y el año.',
                textAlign: TextAlign.center,
                style: Tema.nota,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
