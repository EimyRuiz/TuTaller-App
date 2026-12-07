// ============================================================
//  config_juego.dart → puntos, vidas, pistas, tiempos y rangos
//  Valores EXACTOS de referencia/config.js (el juego web).
// ============================================================

// ---------- Puntaje ----------
// Los puntos de cada paso solo se ganan si se acierta A LA PRIMERA. Cada paso suma además
// un bonus de rapidez (hasta 30). Los errores cuestan vidas o puntos.
class Puntos {
  Puntos._();
  static const int modulo = 100; // elegir bien TCM o ECM
  static const int diagnostico = 150; // elegir bien la causa
  static const int acciones = 120; // reparación A: elegir las 2 acciones correctas
  static const int orden = 80; // reparación B: ordenar la secuencia de taller
  static const int reto = 100; // mini reto superado en el primer intento
  static const int retoSegundo = 50; // mini reto superado en el reintento
  static const int bonusMax = 30; // bonus máximo por rapidez (en cada uno de los 5 pasos)
  static const int bonusSeg = 20; // segundos que dura el bonus, desde el PRIMER TOQUE del paso
  static const int pista = 50; // lo que cuesta cada pista
  static const int maxPistas = 2; // pistas por partida
  static const int errorOrden = 30; // tocar un paso fuera de orden en la secuencia de taller
  static const int trampa = 25; // tocar un paso trampa en el mini reto "pasos en orden"
  static const int fueraDeOrden = 10; // tocar un paso correcto pero antes de tiempo en el mini reto
  static const int piezaMal = 15; // poner una pieza en el lugar equivocado
  static const int derrame = 20; // pasarse de la zona al llenar el ATF
}

const int vidasIniciales = 3;

/// Tiempo de cada intento del mini reto, en segundos
/// (empieza a correr con el primer toque, no al abrir la pantalla).
class TiemposReto {
  TiemposReto._();
  static const int llenar = 25;
  static const int arrastrar = 25;
  static const int orden = 30;
}

// ---------- Rangos ----------
// Puntaje máximo: 100 + 150 + 120 + 80 + 100 = 550 de base + 5 bonus de 30 = 700.
class Rango {
  const Rango(this.nombre, this.minimo, this.estrellas, this.frase);
  final String nombre;
  final int minimo;
  final int estrellas;
  final String frase;
}

const List<Rango> rangos = [
  Rango('Aprendiz', 0, 1, 'Vas por buen camino. Repasa la página y vuelve a intentarlo.'),
  Rango('Técnico', 380, 2, 'Buen diagnóstico. Ya sabes interpretar las lecturas.'),
  Rango('Maestro', 620, 3, '¡Diagnóstico de experto! Todo a la primera y sin adivinar.'),
];

Rango rangoPara(int puntos) => rangos.lastWhere((r) => puntos >= r.minimo, orElse: () => rangos.first);

/// Pasos que se ven arriba en la barra del juego
const List<String> pasosBarra = ['Escáner', 'Módulo', 'Revisión', 'Diagnóstico', 'Reparación'];
