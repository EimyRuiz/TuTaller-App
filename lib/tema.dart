// ============================================================
//  tema.dart → colores, letras y estilo general de la app
//  Mismo estilo de la página: fondo negro, rojo #d31f2a,
//  azul holográfico y letra espaciada.
// ============================================================
import 'package:flutter/material.dart';

class Tema {
  Tema._();

  // ---------- Colores ----------
  static const Color negro = Color(0xFF050506);
  static const Color fondoTarjeta = Color(0xFF0C0C0E);
  static const Color rojo = Color(0xFFD31F2A); // rojo de la marca
  static const Color rojoClaro = Color(0xFFFF4D57); // rojo para texto sobre negro (se lee mejor)
  static const Color azul = Color(0xFF35B4FF); // azul holográfico (el mismo de la página)
  static const Color azulClaro = Color(0xFF7FD8FF);
  static const Color blanco = Color(0xFFF2F4F7);
  static const Color gris = Color(0xFFA7ADB5);
  static const Color grisOscuro = Color(0xFF2A2C31);
  static const Color verde = Color(0xFF3DDC84);

  // ---------- Letras ----------
  // Sin descargas: se usan las letras del celular.
  // 'serif' imita los títulos elegantes de la página.
  static const String letraTitulo = 'serif';

  /// Texto pequeño en mayúsculas con letra espaciada (el "kicker" de la página).
  static const TextStyle kicker = TextStyle(
    color: azulClaro,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 3,
  );

  static const TextStyle titulo = TextStyle(
    fontFamily: letraTitulo,
    color: blanco,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );

  static const TextStyle cuerpo = TextStyle(
    color: blanco,
    fontSize: 17,
    height: 1.45,
  );

  static const TextStyle nota = TextStyle(
    color: gris,
    fontSize: 13.5,
    height: 1.4,
  );

  /// Estilo de las palabras clave (**así**): negrilla y color de acento.
  static const TextStyle negrilla = TextStyle(
    fontWeight: FontWeight.w800,
    color: rojoClaro,
  );

  /// Borde fino de las tarjetas.
  static BoxDecoration tarjeta({Color color = azul, double opacidad = 0.35}) {
    return BoxDecoration(
      color: fondoTarjeta.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withValues(alpha: opacidad), width: 1),
      boxShadow: [
        // brillo suave (una sola sombra: no es costoso)
        BoxShadow(color: color.withValues(alpha: 0.10), blurRadius: 18),
      ],
    );
  }

  static ThemeData get tema {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: negro,
      colorScheme: base.colorScheme.copyWith(
        primary: rojo,
        secondary: azul,
        surface: fondoTarjeta,
      ),
      textTheme: base.textTheme.apply(bodyColor: blanco, displayColor: blanco),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: rojo,
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 4),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
      ),
    );
  }
}
