// ============================================================
//  creditos.dart → muestra el archivo CREDITOS.md dentro de la app
//  Lee el mismo CREDITOS.md de la raíz del proyecto (está en assets),
//  así solo hay que actualizarlo en un lugar.
//  Entiende lo básico de Markdown: # títulos, - listas, > citas y **negrilla**.
// ============================================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../tema.dart';
import '../widgets/fondo.dart';
import '../widgets/texto_negrilla.dart';

class Creditos extends StatelessWidget {
  const Creditos({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('CRÉDITOS', style: TextStyle(letterSpacing: 4, fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      extendBodyBehindAppBar: true,
      body: Fondo(
        color: Tema.azul,
        alineacion: const Alignment(0, -1),
        child: SafeArea(
          child: FutureBuilder<String>(
            future: rootBundle.loadString('CREDITOS.md'),
            builder: (context, snap) {
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: _convertir(snap.data!),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Convierte las líneas del Markdown en widgets sencillos.
  List<Widget> _convertir(String md) {
    final widgets = <Widget>[];
    for (final linea in md.split('\n')) {
      final l = linea.trimRight();
      if (l.isEmpty) {
        widgets.add(const SizedBox(height: 8));
      } else if (l.startsWith('## ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(l.substring(3).toUpperCase(), style: Tema.kicker),
        ));
      } else if (l.startsWith('# ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(l.substring(2), style: Tema.titulo),
        ));
      } else if (l.startsWith('- ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1, right: 10),
                child: Text('•', style: TextStyle(color: Tema.rojoClaro, fontSize: 16)),
              ),
              Expanded(child: TextoNegrilla(l.substring(2), estilo: Tema.cuerpo.copyWith(fontSize: 15.5))),
            ],
          ),
        ));
      } else if (l.startsWith('> ')) {
        widgets.add(Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: const BoxDecoration(border: Border(left: BorderSide(color: Tema.azul, width: 3))),
          child: TextoNegrilla(l.substring(2), estilo: Tema.nota.copyWith(fontSize: 14.5)),
        ));
      } else {
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: TextoNegrilla(l, estilo: Tema.cuerpo.copyWith(fontSize: 15.5)),
        ));
      }
    }
    return widgets;
  }
}
