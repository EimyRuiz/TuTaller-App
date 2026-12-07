// ============================================================
//  carro_3d.dart → el carro 3D de la página web, girando suave
//
//  Modelo: assets/modelo/rs6_simple.glb ("2024 Audi RS6 Avant GT" de
//  Ddiaz Design, CC BY-NC-SA; simplificado y recoloreado).
//  Se muestra con flutter_3d_controller (model-viewer dentro de un
//  WebView). Funciona sin internet: el modelo se sirve desde el mismo
//  celular (localhost).
//
//  Respaldo: mientras carga se ve el dibujo SVG [respaldo]. Si el 3D
//  falla (onError), tarda demasiado o el celular no lo soporta, se queda
//  el SVG y la app sigue normal.
//  Batería: la rotación se pausa cuando la app no está en primer plano.
//  Toques: el 3D no recibe toques (IgnorePointer), así no roba ninguno.
// ============================================================
import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

const String _modelo = 'assets/modelo/rs6_simple.glb';

/// Segundos máximos de espera: si el 3D no carga en ese tiempo, se queda el SVG.
const int _esperaMaxima = 15;

/// Velocidad de giro (grados por segundo): suave.
const int _velocidadGiro = 12;

class Carro3D extends StatefulWidget {
  const Carro3D({super.key, required this.respaldo});

  /// Lo que se ve mientras carga o si el 3D falla (el carro SVG).
  final Widget respaldo;

  @override
  State<Carro3D> createState() => _Carro3DState();
}

class _Carro3DState extends State<Carro3D> with WidgetsBindingObserver {
  final _control = Flutter3DController();
  Timer? _espera;
  bool _cargado = false;
  bool _fallo = false;

  /// Solo en Android (y iOS) hay WebView para el 3D.
  bool get _soportado => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!_soportado) {
      _fallo = true;
      return;
    }
    _espera = Timer(const Duration(seconds: _esperaMaxima), () {
      if (!_cargado) _alFallar('tardó más de $_esperaMaxima s');
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _espera?.cancel();
    super.dispose();
  }

  /// App en segundo plano → se pausa el giro; al volver, sigue.
  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (!_cargado) return;
    if (estado == AppLifecycleState.resumed) {
      _girar();
    } else {
      _seguro(_control.pauseRotation);
    }
  }

  void _alCargar(String _) {
    if (!mounted || _fallo) return;
    _espera?.cancel();
    setState(() => _cargado = true);
    // vista de 3/4 desde el frente y un poco desde arriba
    _seguro(() => _control.setCameraOrbit(30, 75, 105));
    _girar();
  }

  void _alFallar(String error) {
    debugPrint('Carro 3D: no cargó ($error). Se usa el dibujo SVG.');
    _espera?.cancel();
    if (mounted) setState(() => _fallo = true);
  }

  void _girar() {
    // con "quitar animaciones" del celular, el carro se queda quieto
    if (MediaQuery.of(context).disableAnimations) return;
    _seguro(() => _control.startRotation(rotationSpeed: _velocidadGiro));
  }

  /// Los métodos del controlador lanzan excepción si el modelo no está listo.
  void _seguro(void Function() accion) {
    try {
      accion();
    } catch (e) {
      debugPrint('Carro 3D: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_fallo) return widget.respaldo;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: Semantics(
            label: 'Modelo 3D de un carro familiar deportivo rojo, girando',
            child: Flutter3DViewer(
              src: _modelo,
              controller: _control,
              enableTouch: false,
              activeGestureInterceptor: false,
              progressBarColor: Colors.transparent,
              onLoad: _alCargar,
              onError: _alFallar,
            ),
          ),
        ),
        // el SVG tapa el 3D mientras carga y se desvanece cuando está listo
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: _cargado ? 0 : 1,
            duration: const Duration(milliseconds: 700),
            child: widget.respaldo,
          ),
        ),
      ],
    );
  }
}
