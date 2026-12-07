// ============================================================
//  main.dart → punto de entrada de la app TuTaller
//  App educativa sobre el TCM (caja automática) y el ECM (motor)
//  de un RS 6 Avant GT. Funciona sin internet.
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pantallas/portada.dart';
import 'tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Solo vertical
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Barras del sistema oscuras, como el fondo
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Tema.negro,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const AppTuTaller());
}

class AppTuTaller extends StatelessWidget {
  const AppTuTaller({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TuTaller',
      debugShowCheckedModeBanner: false,
      theme: Tema.tema,
      home: const Portada(),
    );
  }
}
