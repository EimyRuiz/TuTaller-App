# TuTaller (app móvil)

App móvil para Android hecha con **Flutter (Dart)**. Es la versión nativa de la página web **TuTaller**: explica el **TCM** (módulo de control de la caja automática) y el **ECM** (módulo de control del motor) de un RS 6 Avant GT, con el mismo estilo de la página (fondo negro, rojo, azul holográfico).

Proyecto del SENA · programa ADSO. Funciona **sin internet**.

> **Sobre el permiso INTERNET:** la app lo pide **solo** para mostrar el carro 3D de la portada. El paquete `flutter_3d_controller` sirve el modelo (`assets/modelo/rs6_simple.glb`) desde un pequeño servidor **dentro del mismo celular** (`http://127.0.0.1`), y Android exige ese permiso aunque la conexión no salga del teléfono. El HTTP sin cifrar está permitido **solo** para `localhost` y `127.0.0.1` (`android/app/src/main/res/xml/network_security_config.xml`). **La app no se conecta a ningún servidor ni descarga nada.**

## Qué tiene
**Fase 1 – contenido**
- Portada animada con el botón **Entrar** y el **carro 3D** de la página girando suave (si el 3D no carga, se ve el dibujo SVG).
- Menú: **Caja automática (TCM)**, **Motor (ECM)**, **Jugar** y **Créditos**.
- TCM y ECM: 5 tarjetas deslizables cada uno (Qué es · Qué lleva · Cómo funciona · Cómo se daña · Cómo se repara), con paneles de datos y códigos de falla.
- La app recuerda en qué tarjeta quedaste.

**Fase 2 – juego de diagnóstico**
- 6 casos (3 del TCM y 3 del ECM), uno al azar por partida.
- Intro → escáner → módulo → revisión con relojes de aguja → diagnóstico → acciones → orden de taller → mini reto → resultado.
- 3 vidas, 2 pistas, bonus de rapidez, pausa, rangos (Aprendiz / Técnico / Maestro) y récord guardado.

**Fase 3 – mini retos reales**
- LLENAR (P17F900), ORDEN (P0218 y P0601) y ARRASTRAR (U0101, U0100 y P0606).
- Instrucciones antes de empezar, cuenta atrás desde el primer toque, un reintento con otra variación.

## Cómo ejecutarla
Con un celular Android conectado (modo depuración USB activado):

```bash
flutter pub get
flutter run
```

## Cómo generar el APK

```bash
flutter build apk --release
```

El APK queda en:

```
build/app/outputs/flutter-apk/app-release.apk
```

> Nota: por ahora el APK de release se firma con la llave de depuración (la que trae Flutter por defecto). Sirve para instalarlo desde el QR, pero no para publicarlo en Google Play.

## Estructura

```
lib/
  main.dart            → arranque de la app (solo vertical)
  tema.dart            → colores, letras y estilo de tarjetas
  datos/modulos.dart   → textos y datos del TCM y el ECM
  pantallas/           → portada, menú, capítulo (TCM/ECM) y créditos
  widgets/             → negrilla (**así**), anillos, paneles de datos, íconos, fondo, carro 3D
  juego/               → el juego (un archivo por pantalla)
    casos.dart         → los 6 casos (textos de referencia/casos.js)
    config_juego.dart  → puntos, vidas, pistas y rangos (de referencia/config.js)
    estado_juego.dart  → estado de la partida (sin widgets, fácil de probar)
    juego.dart         → une los pasos de una partida
    reto.dart          → elige el mini reto de cada caso
    retos/             → los 3 mini retos: llenar, orden y arrastrar (+ marco común)
assets/svg/            → dibujos originales del carro y la grúa
assets/modelo/         → carro 3D de la portada (Ddiaz Design, CC BY-NC-SA, simplificado y recoloreado; ver CREDITOS.md)
assets/icono/          → ícono de la app: imagen propia de la autora (se genera con `dart run flutter_launcher_icons`)
third_party/           → copia corregida de flutter_inappwebview_android 1.1.3 (ver abajo)
CREDITOS.md            → créditos (también se muestran dentro de la app)
referencia/            → archivos de la página web usados como fuente de los textos
```

### Sobre `third_party/flutter_inappwebview_android`
- Es una copia del paquete **flutter_inappwebview_android 1.1.3** (licencia Apache 2.0, con su LICENSE dentro). Lo usa `flutter_3d_controller` para el carro 3D.
- Se cambiaron **solo 2 líneas** de `android/build.gradle`: `getDefaultProguardFile('proguard-android.txt')` → `getDefaultProguardFile('proguard-android-optimize.txt')`.
- **Por qué:** el proyecto usa Android Gradle Plugin 9, que ya no acepta `proguard-android.txt`, y sin el cambio la app no compila.
- Se conecta con `dependency_overrides` en `pubspec.yaml`. Cuando salga una versión oficial compatible con AGP 9, se borra la carpeta y el override.

## Créditos
Ver [CREDITOS.md](CREDITOS.md).
