// ============================================================
//  texto_negrilla.dart → convierte "**palabra**" en negrilla
//  Ejemplo: 'Revisa la **batería**' → "Revisa la " + batería (negrilla, color de acento)
// ============================================================
import 'package:flutter/material.dart';

import '../tema.dart';

/// Parte un texto con **marcas** en una lista de [TextSpan].
/// Lo que está entre dobles asteriscos sale con [estiloNegrilla].
List<TextSpan> spansConNegrilla(String texto, {TextStyle estiloNegrilla = Tema.negrilla}) {
  final partes = texto.split('**');
  final spans = <TextSpan>[];
  for (var i = 0; i < partes.length; i++) {
    if (partes[i].isEmpty) continue;
    // las posiciones impares quedaron entre dos "**"
    spans.add(TextSpan(text: partes[i], style: i.isOdd ? estiloNegrilla : null));
  }
  return spans;
}

/// Widget de texto que entiende las **marcas** de negrilla.
class TextoNegrilla extends StatelessWidget {
  const TextoNegrilla(this.texto, {super.key, this.estilo = Tema.cuerpo, this.alineacion = TextAlign.start});

  final String texto;
  final TextStyle estilo;
  final TextAlign alineacion;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(style: estilo, children: spansConNegrilla(texto)),
      textAlign: alineacion,
    );
  }
}
