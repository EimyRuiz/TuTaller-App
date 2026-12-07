// ============================================================
//  modulos.dart → contenido de los capítulos TCM y ECM
//
//  Los textos son los mismos de la página:
//    · tarjetas  → referencia/scenes.js (capítulos TCM y ECM)
//    · paneles   → HOLO_DATA de referencia/main.js
//  Las palabras entre **dobles asteriscos** salen en negrilla.
//  Datos de los diagramas: valores típicos de referencia
//  (no son medidas de un carro en particular).
// ============================================================

/// Tipo de tarjeta: decide qué panel de datos se dibuja debajo del texto.
enum TipoTarjeta { queEs, queLleva, comoFunciona, comoSeDana, comoSeRepara }

/// Una entrada del panel "Cómo funciona": nombre, valor y nivel del anillo (0 a 1).
class Entrada {
  const Entrada(this.nombre, this.valor, this.nivel);
  final String nombre;
  final String valor;
  final double nivel;
}

/// Una pieza del panel "Qué lleva".
class Pieza {
  const Pieza(this.nombre, this.descripcion, this.nivel);
  final String nombre;
  final String descripcion;
  final double nivel;
}

/// Un código de falla: código, qué significa y causa común.
class CodigoFalla {
  const CodigoFalla(this.codigo, this.significado, this.causa);
  final String codigo;
  final String significado;
  final String causa;
}

/// Un punto de la lista de revisión: qué se revisa y el resultado.
class Revision {
  const Revision(this.que, this.resultado);
  final String que;
  final String resultado;
}

/// Una tarjeta del capítulo (una de las 5).
class Tarjeta {
  const Tarjeta({
    required this.tipo,
    required this.titulo,
    this.texto,
    this.puntos = const [],
    this.termino,
  });

  final TipoTarjeta tipo;
  final String titulo;

  /// Texto corrido (solo en "Qué es").
  final String? texto;

  /// Lista de puntos (el resto de tarjetas).
  final List<String> puntos;

  /// Línea pequeña de abajo (término, síntomas o aviso).
  final String? termino;
}

/// Todo lo de un módulo (TCM o ECM).
class Modulo {
  const Modulo({
    required this.id,
    required this.nombre,
    required this.nombreCompleto,
    required this.etiqueta,
    required this.tituloMenu,
    required this.intro,
    required this.tarjetas,
    required this.entradas,
    required this.salidas,
    required this.nota,
    required this.piezas,
    required this.codigos,
    required this.revision,
  });

  final String id;
  final String nombre;
  final String nombreCompleto;
  final String etiqueta;
  final String tituloMenu;
  final String intro;
  final List<Tarjeta> tarjetas;
  final List<Entrada> entradas;
  final List<String> salidas;
  final String nota;
  final List<Pieza> piezas;
  final List<CodigoFalla> codigos;
  final List<Revision> revision;
}

// Notas de la página para "Cómo se repara"
const String _notaTcm = 'Procedimiento general: depende del modelo y del manual del fabricante';
const String _notaEcm = 'Procedimiento general: sigue siempre el manual del fabricante';

/// Notas pequeñas de los paneles (las mismas de la página).
const String notaCodigos = 'Códigos de referencia: pueden variar según el modelo';
const String notaValores = 'Valores típicos de referencia';

// NOTA: en la página, "Qué lleva" y "Cómo funciona" tienen la línea
// "Resaltado: ..." que habla de las piezas iluminadas en el modelo 3D.
// En las tarjetas de la app no hay modelo 3D (solo en la portada), así que esa línea no se muestra.

const Modulo tcm = Modulo(
  id: 'tcm',
  nombre: 'TCM',
  nombreCompleto: 'Transmission Control Module',
  etiqueta: 'TCM · caja automática',
  tituloMenu: 'Caja automática (TCM)',
  intro: 'Vamos a encenderlo. Desliza.',
  tarjetas: [
    Tarjeta(
      tipo: TipoTarjeta.queEs,
      titulo: 'Qué es',
      texto: 'El computador de la caja automática. Decide cuándo y cómo cambia cada marcha.',
      termino: 'Transmission Control Module',
    ),
    Tarjeta(
      tipo: TipoTarjeta.queLleva,
      titulo: 'Qué lleva',
      puntos: [
        'Procesador y memoria',
        'Drivers: dan corriente a los solenoides',
        'Entradas de sensores y red CAN',
        'Conector sellado',
      ],
    ),
    Tarjeta(
      tipo: TipoTarjeta.comoFunciona,
      titulo: 'Cómo funciona',
      puntos: [
        'Lee los sensores y los datos del motor',
        'Decide la marcha con sus mapas',
        'Ordena a los solenoides mover el aceite',
      ],
    ),
    Tarjeta(
      tipo: TipoTarjeta.comoSeDana,
      titulo: 'Cómo se daña',
      puntos: [
        '**Aceite** bajo, caliente o sucio: pierde **presión**',
        '**Voltaje** bajo o picos de la **batería**',
        '**Cableado** y conector con humedad o falso contacto',
        'El **solenoide** o la mecatrónica fallan',
      ],
      termino: 'Síntomas: cambios bruscos · modo de emergencia · luz de caja',
    ),
    Tarjeta(
      tipo: TipoTarjeta.comoSeRepara,
      titulo: 'Cómo se repara',
      puntos: [
        'Escáner: lee el **código**',
        'Revisa **batería**, **fusibles**, **aceite** y **cableado**',
        'Si es mecánico: **solenoide** o cuerpo de válvulas',
        'Ajuste básico y prueba en ruta',
      ],
      termino: _notaTcm,
    ),
  ],
  entradas: [
    Entrada('Velocidad', '85 km/h', 0.55),
    Entrada('Giro del motor', '2 400 rpm', 0.4),
    Entrada('Temp. del aceite', '90 °C', 0.5),
  ],
  salidas: ['Solenoides', 'Presión de aceite', 'Marcha 4 → 5'],
  // REVISAR: rangos de temperatura del aceite (valores típicos de la página)
  nota: 'Aceite normal: 80–104 °C · el daño empieza cerca de 116 °C',
  // REVISAR: los porcentajes de los anillos son decorativos (los mismos de la página), no son una medida real
  piezas: [
    Pieza('MCU', 'procesador', 0.8),
    Pieza('Memoria', 'mapas de cambio', 0.55),
    Pieza('Drivers', 'dan corriente a solenoides', 0.9),
    Pieza('Conector', 'sensores y red CAN', 0.65),
  ],
  // REVISAR: códigos de referencia educativa; pueden variar según el modelo y el año
  codigos: [
    CodigoFalla('P17F900', 'Bloqueo de estacionamiento: falla mecánica', 'Presión de aceite baja o solenoide N486'),
    CodigoFalla('P0218', 'Aceite de la caja demasiado caliente', 'Aceite degradado o enfriador tapado'),
    CodigoFalla('U0101', 'Se perdió la comunicación con el TCM', 'Voltaje bajo, cableado o red CAN'),
  ],
  revision: [
    Revision('Batería (voltaje)', '12.6 V'),
    Revision('Fusibles', 'OK'),
    Revision('Aceite (nivel y estado)', 'OK'),
    Revision('Cableado y conector', 'OK'),
  ],
);

const Modulo ecm = Modulo(
  id: 'ecm',
  nombre: 'ECM',
  nombreCompleto: 'Engine Control Module',
  etiqueta: 'ECM · motor',
  tituloMenu: 'Motor (ECM)',
  intro: 'Ahora el del motor. Desliza.',
  tarjetas: [
    Tarjeta(
      tipo: TipoTarjeta.queEs,
      titulo: 'Qué es',
      texto: 'El computador del motor. Controla mezcla, encendido y turbo.',
      termino: 'Engine Control Module',
    ),
    Tarjeta(
      tipo: TipoTarjeta.queLleva,
      titulo: 'Qué lleva',
      puntos: [
        'Microprocesador y mapas del motor',
        'Drivers de inyectores y bobinas',
        'Entradas de sensores y red CAN',
        'Conectores sellados',
      ],
    ),
    Tarjeta(
      tipo: TipoTarjeta.comoFunciona,
      titulo: 'Cómo funciona',
      puntos: [
        'Lee los sensores al instante',
        'Calcula inyección y chispa',
        'Corrige con la sonda lambda',
      ],
    ),
    Tarjeta(
      tipo: TipoTarjeta.comoSeDana,
      titulo: 'Cómo se daña',
      puntos: [
        '**Voltaje** inestable o **batería** débil',
        '**Masas** y **cableado** en mal estado',
        '**Fusibles** o relés que fallan',
        'Picos de voltaje o programación mal hecha',
      ],
      termino: 'Síntomas: no arranca · falla · luz de motor',
    ),
    Tarjeta(
      tipo: TipoTarjeta.comoSeRepara,
      titulo: 'Cómo se repara',
      puntos: [
        'Escáner: lee el **código**',
        'Revisa **batería**, **fusibles**, **masas** y **red CAN**',
        'Solo si todo está bien: reparar o cambiar el **módulo**',
        'Programar al VIN y probar en ruta',
      ],
      termino: _notaEcm,
    ),
  ],
  entradas: [
    Entrada('Giro del motor', '850 rpm', 0.2),
    Entrada('Presión del múltiple', '35 kPa', 0.3),
    Entrada('Lambda', '1.00', 0.5),
  ],
  salidas: ['Inyectores', 'Bobinas (chispa)', 'Turbo'],
  // REVISAR: valores típicos en ralentí (los mismos de la página)
  nota: 'En ralentí: vacío ≈ 5 psi (35 kPa) · lambda 1.00 = mezcla ideal',
  piezas: [
    Pieza('MCU', 'procesador', 0.8),
    Pieza('Memoria', 'mapas del motor', 0.55),
    Pieza('Drivers', 'inyectores y bobinas', 0.9),
    Pieza('Conectores', 'sensores y red CAN', 0.65),
  ],
  // REVISAR: códigos de referencia educativa; pueden variar según el modelo y el año
  codigos: [
    CodigoFalla('P0606', 'Falla del procesador del módulo', 'Voltaje inestable, masas malas o daño interno'),
    CodigoFalla('P0601', 'Error de memoria (suma de verificación)', 'Picos de voltaje o programación mal hecha'),
    CodigoFalla('U0100', 'Se perdió la comunicación con el ECM', 'Batería débil, fusible o red CAN'),
  ],
  revision: [
    Revision('Batería (voltaje)', '12.6 V'),
    Revision('Fusibles', 'OK'),
    Revision('Masas y cableado', 'OK'),
    Revision('Red CAN', 'OK'),
  ],
);
