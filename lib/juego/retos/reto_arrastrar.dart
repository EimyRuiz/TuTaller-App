// ============================================================
//  reto_arrastrar.dart → mini reto ARRASTRAR (U0101, U0100 y P0606)
//  Varias piezas (conectores o fusibles) y varios puntos de conexión.
//  Solo una combinación es correcta y se deduce de la pista visible:
//    · conector → la "ficha del manual" (color de la carcasa, número
//      de pines y color de la marca del pin 1 del enchufe)
//    · fusible  → la "tapa de la caja" (número, uso y amperaje)
//  Se arrastra la pieza con el dedo, o se toca la pieza y luego el destino.
//  Pieza o destino equivocado: −piezaMal (el reto sigue).
//  Las piezas y los destinos cambian de lugar en cada intento, y los
//  destinos se mueven un poco (todos, para no delatar el correcto).
// ============================================================
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../tema.dart';
import '../../widgets/texto_negrilla.dart';
import '../casos.dart';
import '../config_juego.dart';
import 'reto_base.dart';

/// Una pieza que se puede llevar.
class _Pieza {
  const _Pieza({required this.nombre, required this.color, this.pines = 0, this.amperios = 0, required this.correcta, required this.porQueNo});
  final String nombre;
  final Color color;
  final int pines; // conectores
  final int amperios; // fusibles
  final bool correcta;
  final String porQueNo;
}

/// Un punto de conexión (enchufe o espacio de la caja de fusibles).
class _Destino {
  const _Destino({required this.etiqueta, required this.marca, required this.correcto});
  final String etiqueta;
  final Color? marca; // color de la marca del pin 1 (solo enchufes)
  final bool correcto;
}

// ---------- Colores y opciones de la variación ----------
// REVISAR: colores de carcasa, número de pines y marcas del pin 1 son ilustrativos
// (inventados para el juego), no salen del manual real del vehículo.
const Map<String, Color> _carcasas = {'gris': Color(0xFF8A8F98), 'negra': Color(0xFF2A2B30), 'café': Color(0xFF7A4A2A)};
const List<int> _opcionesPines = [8, 12, 16];
const Map<String, Color> _marcas = {'amarillo': Color(0xFFFFC21F), 'blanco': Color(0xFFF2F4F7), 'azul': Color(0xFF35B4FF)};

// REVISAR: colores estándar de los fusibles tipo cuchilla (5 A café claro, 10 A rojo, 15 A azul, 20 A amarillo)
const Map<int, Color> _coloresFusible = {5: Color(0xFFC8A97E), 10: Color(0xFFD31F2A), 15: Color(0xFF2F6FE0), 20: Color(0xFFF2C21F)};

class TableroArrastrar extends StatefulWidget {
  const TableroArrastrar({super.key, required this.control, required this.caso});

  final ControlReto control;
  final Caso caso;

  @override
  State<TableroArrastrar> createState() => _TableroArrastrarState();
}

class _TableroArrastrarState extends State<TableroArrastrar> with SingleTickerProviderStateMixin {
  final _azar = math.Random();
  late final AnimationController _vaiven = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  late final bool _esFusible = widget.caso.reto.pieza == 'fusible';
  late final List<_Pieza> _piezas;
  late final List<_Destino> _destinos;
  late final String _ficha; // texto de la pista visible
  late final List<String> _tapa; // líneas de la tapa de fusibles

  int? _elegida; // pieza tocada (modo tocar-tocar)
  bool _listo = false;
  int? _destinoListo;
  String? _mensaje;

  String get _destino => widget.caso.reto.destino ?? widget.caso.modulo;

  @override
  void initState() {
    super.initState();
    if (_esFusible) {
      _armarFusibles();
    } else {
      _armarConectores();
    }
  }

  @override
  void dispose() {
    _vaiven.dispose();
    super.dispose();
  }

  void _armarConectores() {
    final colores = _carcasas.keys.toList()..shuffle(_azar);
    final pines = [..._opcionesPines]..shuffle(_azar);
    final marcas = _marcas.keys.toList()..shuffle(_azar);
    final colorOk = colores[0], colorOtro = colores[1];
    final pinesOk = pines[0], pinesOtro = pines[1];
    final marcaOk = marcas[0];

    _ficha = 'Conector del **$_destino**: carcasa **$colorOk** de **$pinesOk pines**. '
        'Va en el enchufe que tiene el pin 1 marcado en **$marcaOk**.';
    _tapa = const [];
    _piezas = [
      _Pieza(nombre: 'Carcasa $colorOk · $pinesOk pines', color: _carcasas[colorOk]!, pines: pinesOk, correcta: true, porQueNo: ''),
      _Pieza(
        nombre: 'Carcasa $colorOk · $pinesOtro pines',
        color: _carcasas[colorOk]!,
        pines: pinesOtro,
        correcta: false,
        porQueNo: 'El color coincide, pero la ficha pide **$pinesOk pines** y este tiene $pinesOtro.',
      ),
      _Pieza(
        nombre: 'Carcasa $colorOtro · $pinesOk pines',
        color: _carcasas[colorOtro]!,
        pines: pinesOk,
        correcta: false,
        porQueNo: 'Tiene $pinesOk pines, pero la ficha pide carcasa **$colorOk** y esta es $colorOtro.',
      ),
    ]..shuffle(_azar);
    _destinos = [
      for (var i = 0; i < marcas.length; i++) _Destino(etiqueta: 'Enchufe ${i + 1}', marca: _marcas[marcas[i]], correcto: marcas[i] == marcaOk),
    ];
  }

  void _armarFusibles() {
    final fusibles = widget.caso.medidas.fusibles;
    final objetivo = fusibles.firstWhere((f) => f.uso == _destino, orElse: () => fusibles.first);
    // la tapa: número, uso y amperaje de cada espacio (en otro orden cada vez)
    final lineas = [...fusibles]..shuffle(_azar);
    _tapa = [for (final f in lineas) '${f.numero} · ${f.uso} · ${f.amperios} A'];
    _ficha = 'Lee la tapa: busca el espacio del **$_destino** y su **amperaje**.';
    final amperajes = _coloresFusible.keys.toList()..shuffle(_azar);
    final opciones = {objetivo.amperios, ...amperajes.where((a) => a != objetivo.amperios).take(2)}.toList()..shuffle(_azar);
    _piezas = [
      for (final a in opciones)
        _Pieza(
          nombre: 'Fusible $a A',
          color: _coloresFusible[a] ?? Tema.gris,
          amperios: a,
          correcta: a == objetivo.amperios,
          porQueNo: a > objetivo.amperios
              ? 'Ese es de $a A y la tapa pide **${objetivo.amperios} A**. Uno más grande no protege el circuito y puede quemar el cableado.'
              : 'Ese es de $a A y la tapa pide **${objetivo.amperios} A**: se quemaría enseguida.',
        ),
    ];
    final espacios = [...fusibles]..shuffle(_azar);
    _destinos = [for (final f in espacios) _Destino(etiqueta: f.numero, marca: null, correcto: f.numero == objetivo.numero)];
  }

  void _tocarPieza(int i) {
    if (_listo) return;
    widget.control.empezar();
    setState(() {
      _elegida = _elegida == i ? null : i;
      _mensaje = null;
    });
  }

  void _tocarDestino(int d) {
    if (_listo) return;
    if (_elegida == null) {
      widget.control.empezar();
      setState(() => _mensaje = 'Primero toca una pieza (o arrástrala hasta aquí).');
      return;
    }
    _probar(_elegida!, d);
  }

  void _probar(int i, int d) {
    final pieza = _piezas[i];
    final destino = _destinos[d];
    widget.control.empezar();
    if (pieza.correcta && destino.correcto) {
      HapticFeedback.lightImpact();
      setState(() {
        _listo = true;
        _destinoListo = d;
        _mensaje = null;
      });
      widget.control.superado();
      return;
    }
    widget.control.penalizar(_esFusible ? 'Fusible equivocado' : 'Conector equivocado', Puntos.piezaMal);
    HapticFeedback.mediumImpact();
    final porQue = !pieza.correcta
        ? pieza.porQueNo
        : (_esFusible
            ? 'La pieza es la correcta, pero ese no es el espacio del **$_destino**: revisa la tapa.'
            : 'El conector es el correcto, pero ese no es el enchufe: busca la marca del pin 1 que dice la ficha.');
    setState(() {
      _elegida = null;
      _mensaje = 'Pieza equivocada (−${Puntos.piezaMal}). $porQue';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ---------- pista visible ----------
        Container(
          padding: const EdgeInsets.all(12),
          decoration: Tema.tarjeta(color: const Color(0xFFFFB21F), opacidad: 0.6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_esFusible ? 'TAPA DE LA CAJA DE FUSIBLES' : 'FICHA DEL MANUAL',
                  style: const TextStyle(color: Color(0xFFFFB21F), letterSpacing: 2, fontWeight: FontWeight.w800, fontSize: 12.5)),
              const SizedBox(height: 6),
              TextoNegrilla(_ficha, estilo: Tema.cuerpo.copyWith(fontSize: 15)),
              for (final l in _tapa)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(l, style: const TextStyle(fontFamily: 'monospace', fontSize: 14.5, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // ---------- destinos ----------
        Text(_esFusible ? 'Espacios de la caja' : 'Enchufes', style: const TextStyle(color: Tema.gris, letterSpacing: 2, fontSize: 12)),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _vaiven,
          builder: (context, _) => Row(
            children: [
              for (var d = 0; d < _destinos.length; d++)
                Expanded(
                  child: Transform.translate(
                    // todos se mueven un poco, cada uno a su ritmo
                    offset: Offset(0, math.sin((_vaiven.value + d / _destinos.length) * 2 * math.pi) * 3),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _vistaDestino(d),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // ---------- piezas ----------
        Text(_esFusible ? 'Fusibles' : 'Conectores', style: const TextStyle(color: Tema.gris, letterSpacing: 2, fontSize: 12)),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < _piezas.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _vistaPieza(i),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Arrastra una pieza hasta su lugar, o tócala y luego toca el destino.',
          textAlign: TextAlign.center,
          style: Tema.nota.copyWith(fontSize: 13),
        ),
        if (_mensaje != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: Tema.tarjeta(color: Tema.rojo, opacidad: 0.6),
            child: TextoNegrilla(_mensaje!, estilo: Tema.cuerpo.copyWith(fontSize: 14.5)),
          ),
        ],
      ],
    );
  }

  Widget _vistaDestino(int d) {
    final dest = _destinos[d];
    final lleno = _destinoListo == d;
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) => !_listo,
      onAcceptWithDetails: (det) => _probar(det.data, d),
      builder: (context, candidatos, _) {
        final encima = candidatos.isNotEmpty;
        return Semantics(
          button: true,
          label: dest.etiqueta,
          child: GestureDetector(
            onTap: () => _tocarDestino(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 104,
              decoration: BoxDecoration(
                color: const Color(0xFF0A0B0D),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: lleno ? Tema.verde : (encima || _elegida != null ? Tema.azulClaro : Tema.gris.withValues(alpha: 0.5)),
                  width: encima ? 2.5 : 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (lleno)
                    SizedBox(height: 50, child: _dibujoPieza(_piezas.firstWhere((p) => p.correcta), compacto: true))
                  else
                    SizedBox(
                      width: 56,
                      height: 50,
                      child: CustomPaint(painter: _PintorHueco(marca: dest.marca, fusible: _esFusible)),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    dest.etiqueta,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: _esFusible ? 15 : 13, fontFamily: _esFusible ? 'monospace' : null),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _vistaPieza(int i) {
    final p = _piezas[i];
    final colocada = _listo && p.correcta;
    final elegida = _elegida == i;
    final tarjeta = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 112,
      padding: const EdgeInsets.all(6),
      decoration: Tema.tarjeta(color: elegida ? Tema.azulClaro : Tema.azul, opacidad: elegida ? 1 : 0.3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 56, child: _dibujoPieza(p)),
          const SizedBox(height: 6),
          Text(p.nombre, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 12, height: 1.15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
    if (colocada) return Opacity(opacity: 0.25, child: tarjeta);
    return Semantics(
      button: true,
      label: p.nombre,
      child: Draggable<int>(
        data: i,
        onDragStarted: () {
          widget.control.empezar();
          setState(() => _elegida = i);
        },
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(width: 90, height: 70, child: _dibujoPieza(p)),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: tarjeta),
        child: GestureDetector(onTap: () => _tocarPieza(i), child: tarjeta),
      ),
    );
  }

  Widget _dibujoPieza(_Pieza p, {bool compacto = false}) {
    return CustomPaint(
      size: Size.infinite,
      painter: _esFusible ? _PintorFusible(color: p.color, amperios: p.amperios) : _PintorConector(color: p.color, pines: p.pines),
    );
  }
}

/// Fusible tipo cuchilla: cuerpo de color con el amperaje y dos patas.
class _PintorFusible extends CustomPainter {
  _PintorFusible({required this.color, required this.amperios});
  final Color color;
  final int amperios;

  @override
  void paint(Canvas canvas, Size size) {
    final w = math.min(size.width, 44.0), h = math.min(size.height, 56.0);
    final x = (size.width - w) / 2, y = (size.height - h) / 2;
    final patas = Paint()..color = const Color(0xFFCFD4DB);
    canvas.drawRect(Rect.fromLTWH(x + w * 0.18, y + h * 0.55, w * 0.18, h * 0.45), patas);
    canvas.drawRect(Rect.fromLTWH(x + w * 0.64, y + h * 0.55, w * 0.18, h * 0.45), patas);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h * 0.6), const Radius.circular(5)), Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: '$amperios',
        style: TextStyle(color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white, fontWeight: FontWeight.w900, fontSize: 15),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x + w / 2 - tp.width / 2, y + h * 0.3 - tp.height / 2));
  }

  @override
  bool shouldRepaint(_PintorFusible old) => old.color != color || old.amperios != amperios;
}

/// Conector: carcasa de color con sus pines en dos filas.
class _PintorConector extends CustomPainter {
  _PintorConector({required this.color, required this.pines});
  final Color color;
  final int pines;

  @override
  void paint(Canvas canvas, Size size) {
    final w = math.min(size.width, 74.0), h = math.min(size.height, 46.0);
    final x = (size.width - w) / 2, y = (size.height - h) / 2;
    final cuerpo = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(6));
    canvas.drawRRect(cuerpo, Paint()..color = color);
    canvas.drawRRect(
      cuerpo,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.white24,
    );
    // traba de arriba
    canvas.drawRect(Rect.fromLTWH(x + w * 0.35, y - 5, w * 0.3, 6), Paint()..color = color);
    final porFila = (pines / 2).ceil();
    final paso = (w - 12) / porFila;
    final pin = Paint()..color = const Color(0xFFE3C46A);
    for (var f = 0; f < 2; f++) {
      for (var k = 0; k < porFila; k++) {
        canvas.drawCircle(Offset(x + 6 + paso * (k + 0.5), y + h * (f == 0 ? 0.36 : 0.68)), math.min(2.6, paso * 0.3), pin);
      }
    }
  }

  @override
  bool shouldRepaint(_PintorConector old) => old.color != color || old.pines != pines;
}

/// Hueco vacío: enchufe (con la marca del pin 1) o espacio de fusible.
class _PintorHueco extends CustomPainter {
  _PintorHueco({required this.marca, required this.fusible});
  final Color? marca;
  final bool fusible;

  @override
  void paint(Canvas canvas, Size size) {
    final borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Tema.gris;
    if (fusible) {
      // dos ranuras para las patas
      final r1 = Rect.fromLTWH(size.width * 0.25, size.height * 0.25, size.width * 0.14, size.height * 0.5);
      final r2 = Rect.fromLTWH(size.width * 0.61, size.height * 0.25, size.width * 0.14, size.height * 0.5);
      canvas.drawRect(r1, Paint()..color = Colors.black);
      canvas.drawRect(r2, Paint()..color = Colors.black);
      canvas.drawRect(r1, borde);
      canvas.drawRect(r2, borde);
      return;
    }
    final cuerpo = RRect.fromRectAndRadius(Rect.fromLTWH(2, 6, size.width - 4, size.height - 12), const Radius.circular(5));
    canvas.drawRRect(cuerpo, Paint()..color = Colors.black);
    canvas.drawRRect(cuerpo, borde);
    // marca del pin 1 (la pista)
    if (marca != null) canvas.drawCircle(Offset(10, 14), 5, Paint()..color = marca!);
  }

  @override
  bool shouldRepaint(_PintorHueco old) => old.marca != marca;
}
