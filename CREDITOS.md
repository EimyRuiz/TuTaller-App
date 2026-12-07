# Créditos

## Autora
Hecho por **Eimy Ruiz**, aprendiz del **SENA**, programa **ADSO** (Análisis y Desarrollo de Software).

## Contenido
- Los textos y datos vienen de la página web **TuTaller** (sobre el TCM y el ECM), hecha por la misma autora.
- Los **códigos de falla** son de **referencia educativa** y pueden variar según el modelo y el año del vehículo.
- Los datos técnicos son **valores típicos de referencia**, no medidas de un carro en particular.
- Los procedimientos son generales: sigue siempre el manual del fabricante.

## Gráficos
- El dibujo del carro, su contorno y los íconos son **dibujos originales** hechos con código (SVG).
- El ícono de la app (engranaje y módulo TCM ECM) es una **imagen propia de la autora**.
- La app no usa imágenes de internet.

## Modelo 3D del carro (portada)
- "2024 Audi RS6 Avant GT" por **Ddiaz Design** (Sketchfab): https://sketchfab.com/3d-models/2024-audi-rs6-avant-gt-e74dce0d5b294381a979627513ca9f30
- Licencia **CC BY-NC-SA** (Atribución-NoComercial-CompartirIgual).
- Cambios: **simplificado y recoloreado** (de unos 225 000 a unos 70 000 triángulos y carrocería roja #d31f2a).
- El autor indica que su modelo está basado en un modelo de CSR2, con créditos a ZD 3D Modelling and Design.
- **Solo uso no comercial.** Si se comparte el modelo modificado, va con la misma licencia CC BY-NC-SA.

## Librerías
- Flutter y Dart — licencia BSD-3
- flutter_svg — licencia MIT
- shared_preferences — licencia BSD-3
- flutter_3d_controller — licencia MIT
- flutter_inappwebview — licencia Apache 2.0
  - **Copia modificada:** `third_party/flutter_inappwebview_android/` es una copia del paquete original **flutter_inappwebview_android 1.1.3** (de Lorenzo Pichilli, pub.dev), con su archivo LICENSE (Apache 2.0) dentro.
  - Qué se cambió: solo 2 líneas de `android/build.gradle`, `proguard-android.txt` → `proguard-android-optimize.txt`.
  - Por qué: Android Gradle Plugin 9 ya no acepta `proguard-android.txt` y la app no compilaba. Lo demás queda igual al original.
- model-viewer (Google, incluido en flutter_3d_controller) — licencia Apache 2.0
- Letras: las del sistema del celular (no se descargan)

## Marcas
Audi, sus logos y los nombres de modelo son marcas de sus dueños. El modelo 3D conserva los aros y el emblema RS 6, igual que en la página web. TuTaller es un **proyecto educativo, sin fines comerciales y sin relación con Audi**.
