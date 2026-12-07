// ============================================================
//  estado_juego.dart → todo el estado de una partida
//  (vidas, puntos, pistas, paso actual y cronómetros)
//
//  No tiene widgets: así es fácil de probar. Para pruebas se le
//  puede pasar un "reloj" falso y un Random con semilla.
// ============================================================
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'casos.dart';
import 'config_juego.dart';

/// Los pasos de una partida, en orden.
enum PasoJuego { intro, escaner, modulo, revision, diagnostico, acciones, orden, reto, resultado }

/// Cronómetro que se puede pausar. Empieza con [iniciar] (el primer toque),
/// se pausa con pistas o pausa, y se [detener] al terminar el paso.
class Cronometro {
  Cronometro({DateTime Function()? reloj}) : _reloj = reloj ?? DateTime.now;

  final DateTime Function() _reloj;
  Duration _acumulado = Duration.zero;
  DateTime? _desde;
  bool _iniciado = false;
  bool _detenido = false;
  bool _enPausa = false;

  bool get iniciado => _iniciado;
  bool get detenido => _detenido;
  bool get corriendo => _desde != null;

  /// Arranca la primera vez; las siguientes no hace nada.
  /// Si se llama durante una pausa, queda iniciado y corre al reanudar.
  void iniciar() {
    if (_iniciado || _detenido) return;
    _iniciado = true;
    if (!_enPausa) _desde = _reloj();
  }

  void pausar() {
    _enPausa = true;
    if (_desde == null) return;
    _acumulado += _reloj().difference(_desde!);
    _desde = null;
  }

  void reanudar() {
    _enPausa = false;
    if (!_iniciado || _detenido || _desde != null) return;
    _desde = _reloj();
  }

  /// Para del todo (fin del paso): ya no vuelve a correr.
  void detener() {
    pausar();
    _detenido = true;
  }

  void reiniciar() {
    _acumulado = Duration.zero;
    _desde = null;
    _iniciado = false;
    _detenido = false;
    // _enPausa se conserva: si el juego está en pausa, sigue en pausa
  }

  double get segundos {
    final extra = _desde == null ? Duration.zero : _reloj().difference(_desde!);
    return (_acumulado + extra).inMilliseconds / 1000;
  }
}

/// Una línea del puntaje (para mostrar el detalle al final).
class LineaPuntaje {
  const LineaPuntaje(this.concepto, this.puntos);
  final String concepto;
  final int puntos;
}

class EstadoJuego extends ChangeNotifier {
  EstadoJuego(this.caso, {DateTime Function()? reloj})
      : cronoPaso = Cronometro(reloj: reloj),
        cronoReto = Cronometro(reloj: reloj);

  final Caso caso;

  /// Tiempo del paso (para el bonus de rapidez).
  final Cronometro cronoPaso;

  /// Tiempo del intento del mini reto.
  final Cronometro cronoReto;

  PasoJuego _paso = PasoJuego.intro;
  int _vidas = vidasIniciales;
  int _pistasUsadas = 0;
  int _suspensiones = 0; // cuántas cosas tienen el juego detenido (pausa, pista)
  final List<LineaPuntaje> _desglose = [];

  /// Indicadores ya medidos en la revisión (para el detalle de la tarjeta del código).
  final Set<String> lecturasTomadas = {};

  PasoJuego get paso => _paso;
  int get vidas => _vidas;
  int get pistasUsadas => _pistasUsadas;
  int get pistasRestantes => Puntos.maxPistas - _pistasUsadas;
  List<LineaPuntaje> get desglose => List.unmodifiable(_desglose);
  bool get suspendido => _suspensiones > 0;
  bool get sinVidas => _vidas <= 0;

  /// Puntaje total (nunca menor que 0).
  int get puntos => math.max(0, _desglose.fold(0, (s, l) => s + l.puntos));

  /// Pistas ya vistas (para poder volver a leerlas sin pagar otra vez).
  List<String> get pistasVistas => caso.pistas.take(_pistasUsadas).toList();

  // ---------- Pasos ----------

  static const List<PasoJuego> _orden = PasoJuego.values;

  /// Pasa al siguiente paso. Si ya no quedan vidas, va directo al resultado.
  void siguiente() {
    if (sinVidas) {
      irA(PasoJuego.resultado);
      return;
    }
    final i = _orden.indexOf(_paso);
    irA(_orden[math.min(i + 1, _orden.length - 1)]);
  }

  void irA(PasoJuego p) {
    _paso = p;
    cronoPaso.reiniciar();
    cronoReto.reiniciar();
    notifyListeners();
  }

  /// Índice del paso en la barra de arriba (Escáner, Módulo, Revisión, Diagnóstico, Reparación).
  int get indiceBarra {
    switch (_paso) {
      case PasoJuego.intro:
      case PasoJuego.escaner:
        return 0;
      case PasoJuego.modulo:
        return 1;
      case PasoJuego.revision:
        return 2;
      case PasoJuego.diagnostico:
        return 3;
      case PasoJuego.acciones:
      case PasoJuego.orden:
      case PasoJuego.reto:
      case PasoJuego.resultado:
        return 4;
    }
  }

  // ---------- Tiempo y bonus ----------

  /// Pasos que dan puntos y bonus de rapidez (la revisión no da puntos).
  bool get pasoConBonus => const {
        PasoJuego.modulo,
        PasoJuego.diagnostico,
        PasoJuego.acciones,
        PasoJuego.orden,
        PasoJuego.reto,
      }.contains(_paso);

  /// Primer toque a una pieza del paso: desde aquí corre el tiempo.
  void primerToque() {
    if (cronoPaso.iniciado) return;
    cronoPaso.iniciar();
    notifyListeners();
  }

  /// Bonus de rapidez que se ganaría ahora mismo (baja de 30 a 0 en 20 s).
  int get bonusActual {
    if (!cronoPaso.iniciado) return Puntos.bonusMax;
    final resto = 1 - cronoPaso.segundos / Puntos.bonusSeg;
    return (Puntos.bonusMax * resto.clamp(0.0, 1.0)).round();
  }

  /// Detiene el juego (pausa o pista abierta): los cronómetros no corren.
  void suspender() {
    _suspensiones++;
    cronoPaso.pausar();
    cronoReto.pausar();
    notifyListeners();
  }

  void continuar() {
    if (_suspensiones == 0) return;
    _suspensiones--;
    if (_suspensiones == 0) {
      cronoPaso.reanudar();
      cronoReto.reanudar();
    }
    notifyListeners();
  }

  // ---------- Puntos y vidas ----------

  /// Paso acertado a la primera: suma la base y el bonus de rapidez.
  /// Devuelve el bonus ganado.
  int acierto(String concepto, int base) {
    final bonus = bonusActual;
    cronoPaso.detener();
    _desglose.add(LineaPuntaje(concepto, base));
    if (bonus > 0) _desglose.add(LineaPuntaje('Rapidez · $concepto', bonus));
    notifyListeners();
    return bonus;
  }

  /// Suma (o resta, con número negativo) puntos sin bonus.
  void sumar(String concepto, int puntos) {
    _desglose.add(LineaPuntaje(concepto, puntos));
    notifyListeners();
  }

  /// Termina el paso sin puntos (no se acertó a la primera).
  void terminarSinPuntos() {
    cronoPaso.detener();
    notifyListeners();
  }

  /// El mini reto falló dos veces: pierde una vida y el carro queda "reparado a medias".
  bool aMedias = false;

  void retoFallido() {
    aMedias = true;
    perderVida();
  }

  void perderVida() {
    if (_vidas > 0) _vidas--;
    notifyListeners();
  }

  /// Usa una pista: cuesta puntos y devuelve su texto (null si ya no quedan).
  String? usarPista() {
    if (pistasRestantes <= 0) return null;
    final texto = caso.pistas[_pistasUsadas];
    _pistasUsadas++;
    _desglose.add(LineaPuntaje('Pista $_pistasUsadas', -Puntos.pista));
    notifyListeners();
    return texto;
  }

  void registrarLectura(String indicador) {
    if (lecturasTomadas.add(indicador)) notifyListeners();
  }

  // ---------- Elegir caso ----------

  /// Elige un caso al azar, distinto del anterior si se puede.
  static Caso elegirCaso(math.Random azar, {String? anterior, List<Caso>? lista}) {
    final todos = lista ?? casos;
    final opciones = todos.where((c) => c.codigo != anterior).toList();
    final fuente = opciones.isEmpty ? todos : opciones;
    return fuente[azar.nextInt(fuente.length)];
  }
}
