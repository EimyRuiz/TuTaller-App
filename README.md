# TuTaller (app móvil)

App móvil para Android hecha con **Flutter (Dart)**. Es la versión nativa de la página web **TuTaller**: explica el **TCM** (módulo de control de la caja automática) y el **ECM** (módulo de control del motor) de un RS 6 Avant GT, con el mismo estilo de la página (fondo negro, rojo, azul holográfico).

Proyecto del SENA · programa ADSO. Funciona **sin internet**.

## Qué tiene (fase 1)
- Portada animada con el botón **Entrar**.
- Menú: **Caja automática (TCM)**, **Motor (ECM)**, **Jugar** (próximamente) y **Créditos**.
- TCM y ECM: 5 tarjetas deslizables cada uno (Qué es · Qué lleva · Cómo funciona · Cómo se daña · Cómo se repara), con paneles de datos y códigos de falla.
- La app recuerda en qué tarjeta quedaste.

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
  widgets/             → negrilla (**así**), anillos, paneles de datos, íconos, fondo
  juego/               → (vacía) para la fase del juego
assets/svg/            → dibujos originales del carro
CREDITOS.md            → créditos (también se muestran dentro de la app)
referencia/            → archivos de la página web usados como fuente de los textos
```

## Créditos
Ver [CREDITOS.md](CREDITOS.md).
