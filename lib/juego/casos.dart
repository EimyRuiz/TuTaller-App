// ============================================================
//  casos.dart → los 6 casos del juego (3 del TCM y 3 del ECM)
//
//  Textos EXACTOS de referencia/casos.js (el juego web TuTaller-Juego).
//  Los códigos son de REFERENCIA EDUCATIVA: pueden variar según el modelo y el año.
//  Las palabras entre **dobles asteriscos** salen en negrilla.
//
//  Cada caso tiene:
//    codigo, modulo ('TCM' o 'ECM'), significado
//    porQueModulo → frase si el jugador elige el módulo equivocado
//    clave        → el indicador que SÍ explica la falla (lo resalta la pista)
//    falsa        → el indicador con una lectura un poco rara que NO explica el código
//    lecturas     → lo que se ve al revisar cada indicador (textos neutrales)
//    causas       → 4 diagnósticos (uno correcto)
//    acciones     → 5 acciones: las 2 correctas llevan "orden" (1 o 2)
//    inicio/final → primer y último paso de la secuencia de taller
//    reto         → mini reto (en esta fase todos usan "llenar"; la Fase 3 usará el tipo real)
//    explicacion  → texto final educativo
//    pistas       → 2 pistas
//    medidas      → números para los relojes de la revisión
// ============================================================

class Causa {
  const Causa(this.texto, this.porque, {this.correcta = false});
  final String texto;
  final String porque;
  final bool correcta;
}

class Accion {
  const Accion(this.texto, {this.orden, this.porque});
  final String texto;

  /// 1 o 2 si es una de las acciones correctas; null si no lo es.
  final int? orden;

  /// Por qué NO corresponde (solo en las incorrectas).
  final String? porque;

  bool get correcta => orden != null;
}

class Trampa {
  const Trampa(this.texto, this.porque);
  final String texto;
  final String porque;
}

/// Datos del mini reto real de cada caso (se usarán en la Fase 3).
class DatosReto {
  const DatosReto({
    required this.tipo,
    required this.titulo,
    required this.ayuda,
    this.etiqueta,
    this.pasos = const [],
    this.trampas = const [],
    this.pieza,
    this.destino,
  });

  /// 'llenar' | 'orden' | 'arrastrar'
  final String tipo;
  final String titulo;
  final String ayuda;
  final String? etiqueta;
  final List<String> pasos;
  final List<Trampa> trampas;
  final String? pieza;
  final String? destino;
}

/// Estado de un fusible al medir continuidad:
/// ok = continuidad estable · flojo = hay continuidad pero se mueve en la base
/// intermitente = la continuidad va y viene
enum EstadoFusible { ok, flojo, intermitente }

class Fusible {
  const Fusible(this.numero, this.uso, this.amperios, this.estado);
  final String numero;
  final String uso;
  final int amperios;
  final EstadoFusible estado;
}

/// Medidas para los relojes de la revisión (coinciden con las lecturas).
class Medidas {
  const Medidas({
    required this.bateriaReposo,
    required this.bateriaMotor,
    this.bateriaArranque,
    required this.aceiteTemp,
    required this.aceiteNivel,
    required this.fusibles,
    required this.redCanOhm,
  });

  final double bateriaReposo;
  final double bateriaMotor;
  final double? bateriaArranque;

  /// Temperatura en °C.
  final double aceiteTemp;

  /// Nivel en % de la barra (MIN = 35 %, MAX = 80 %).
  final double aceiteNivel;
  final List<Fusible> fusibles;

  /// Resistencia de la red CAN en ohmios (lo normal: unos 60 Ω).
  final double redCanOhm;
}

/// Marcas de la barra de nivel de aceite.
const double nivelMin = 35;
const double nivelMax = 80;

class Caso {
  const Caso({
    required this.codigo,
    required this.modulo,
    required this.significado,
    required this.porQueModulo,
    required this.clave,
    required this.falsa,
    required this.lecturas,
    required this.causas,
    required this.acciones,
    required this.inicio,
    required this.finalPaso,
    required this.reto,
    required this.explicacion,
    required this.pistas,
    required this.medidas,
  });

  final String codigo;
  final String modulo;
  final String significado;
  final String porQueModulo;
  final String clave;
  final String falsa;

  /// bateria, fusibles, aceite, cableado → texto neutral
  final Map<String, String> lecturas;
  final List<Causa> causas;
  final List<Accion> acciones;
  final String inicio;

  /// "final" es palabra reservada en Dart: aquí se llama finalPaso.
  final String finalPaso;
  final DatosReto reto;
  final String explicacion;
  final List<String> pistas;
  final Medidas medidas;

  Causa get causaCorrecta => causas.firstWhere((c) => c.correcta);

  /// Las 2 acciones correctas, en su orden (1 y 2).
  List<Accion> get accionesCorrectas => acciones.where((a) => a.correcta).toList()..sort((a, b) => a.orden!.compareTo(b.orden!));

  /// La secuencia de taller completa: inicio → acción 1 → acción 2 → final.
  List<String> get secuencia => [inicio, ...accionesCorrectas.map((a) => a.texto), finalPaso];
}

// nombres de los 4 indicadores de la revisión
class Indicador {
  const Indicador(this.id, this.nombre);
  final String id;
  final String nombre;
}

const List<Indicador> indicadores = [
  Indicador('bateria', 'Batería'),
  Indicador('fusibles', 'Fusibles'),
  Indicador('aceite', 'Aceite'),
  Indicador('cableado', 'Cableado'),
];

// información corta de cada módulo (pantalla "¿Qué módulo?")
class InfoModulo {
  const InfoModulo(this.nombre, this.completo, this.texto);
  final String nombre;
  final String completo;
  final String texto;
}

const Map<String, InfoModulo> infoModulos = {
  'TCM': InfoModulo('TCM', 'Módulo de la caja automática', 'Decide los cambios y controla la **presión de aceite** con los **solenoides**.'),
  'ECM': InfoModulo('ECM', 'Módulo del motor', 'Controla la inyección y el encendido. Necesita **voltaje** estable y buenas **masas**.'),
};

// REVISAR: números de fusible (F12, F23, F31) y amperajes son de ejemplo; cambian según el modelo
List<Fusible> _fus({EstadoFusible radio = EstadoFusible.ok, EstadoFusible ecm = EstadoFusible.ok, EstadoFusible tcm = EstadoFusible.ok}) => [
      Fusible('F12', 'TCM', 15, tcm),
      Fusible('F23', 'ECM', 15, ecm),
      Fusible('F31', 'Radio', 10, radio),
    ];

final List<Caso> casos = [
  // ---------------------------------------------------------- TCM 1 · clave: aceite · falsa: batería
  Caso(
    codigo: 'P17F900',
    modulo: 'TCM',
    significado: 'Bloqueo de estacionamiento (posición P): falla mecánica',
    porQueModulo: 'El bloqueo de estacionamiento es una parte de la caja automática, y la caja la controla el TCM.',
    clave: 'aceite',
    falsa: 'bateria',
    lecturas: {
      'bateria': '12,2 V en reposo y 13,9 V con el motor encendido.', // REVISAR: valores de ejemplo (12,2 V = algo baja pero aceptable)
      'fusibles': 'Fusibles de la caja y del motor revisados: continuidad normal.',
      'aceite': 'Nivel de **ATF** por debajo del tapón de llenado. Color oscuro.', // REVISAR: forma de medir el nivel en esta caja (tapón o varilla)
      'cableado': 'Conector de la **mecatrónica** firme y limpio. **Red CAN**: 60 Ω entre CAN-H y CAN-L.',
    },
    causas: const [
      Causa('Falta de **presión de aceite** para accionar el bloqueo',
          'Con el ATF bajo no se forma presión, y el **solenoide** del bloqueo necesita esa presión para moverlo.',
          correcta: true),
      Causa('Batería algo baja que no alcanza a mover el bloqueo',
          '12,2 V en reposo es aceptable, y con el motor encendido marca 13,9 V: carga normal. Eso no causa una falla mecánica de la caja.'),
      Causa('Sensor de velocidad de salida con señal errática',
          'Ese sensor daría códigos de velocidad o de relación de marchas, y ninguna lectura apunta a él.'),
      Causa('Bobina de encendido con fallas que hace vibrar el motor',
          'Las bobinas las vigila el ECM y darían códigos de fallo de encendido, no un problema del bloqueo de la caja.'),
    ],
    acciones: const [
      Accion('Completar el **ATF** con el aceite indicado', orden: 1),
      // REVISAR: número del solenoide del bloqueo (N486) según el manual de esta caja
      Accion('Medir la **presión de aceite** y probar el **solenoide** N486', orden: 2),
      Accion('Reemplazar el TCM', porque: 'Nada indica que el módulo falle: el problema es hidráulico (falta aceite).'),
      Accion('Cargar la batería y limpiar sus bornes', porque: 'La batería está en un rango aceptable; no explica la falla del bloqueo.'),
      Accion('Cambiar el sensor de velocidad de salida', porque: 'No hay lecturas ni códigos de ese sensor: sería cambiar una pieza sana.'),
    ],
    inicio: 'Confirmar el código y revisar el nivel de **ATF**',
    finalPaso: 'Borrar los códigos y probar P, R, N y D',
    reto: const DatosReto(
      tipo: 'llenar',
      titulo: 'Completa el nivel de ATF',
      ayuda: 'Mantén presionado y suelta cuando el nivel esté DENTRO de la zona verde. Si te pasas, se derrama.',
      etiqueta: 'Nivel de ATF',
    ),
    explicacion:
        'El código **P17F900** dice que el bloqueo de estacionamiento (la posición P) no funcionó bien. Ese bloqueo se mueve con aceite a presión que controla un **solenoide**. Con el ATF bajo no hay suficiente **presión de aceite**. La batería estaba un poco baja (12,2 V), pero dentro de lo aceptable: era una pista falsa. Primero se completa el aceite, luego se mide la presión y se prueba el **solenoide**. Cambiar el TCM no tenía sentido.',
    pistas: const [
      'Fíjate en lo que **mueve** las piezas dentro de la caja automática.',
      'Sin nivel de aceite no hay **presión de aceite**, y sin presión el bloqueo no se mueve.',
    ],
    // REVISAR: temperaturas de ATF / aceite de motor y niveles son valores de ejemplo
    medidas: Medidas(bateriaReposo: 12.2, bateriaMotor: 13.9, aceiteTemp: 92, aceiteNivel: 22, fusibles: _fus(), redCanOhm: 60),
  ),

  // ---------------------------------------------------------- TCM 2 · clave: aceite · falsa: cableado
  Caso(
    codigo: 'P0218',
    modulo: 'TCM',
    significado: 'Aceite de la caja demasiado caliente (sobretemperatura)',
    porQueModulo: 'P0218 habla de la temperatura del aceite de la caja (ATF), y eso lo vigila el TCM.',
    clave: 'aceite',
    falsa: 'cableado',
    lecturas: {
      'bateria': '12,6 V en reposo y 14,1 V con el motor encendido.',
      'fusibles': 'F23 y F31 revisados: continuidad normal.',
      // REVISAR: temperaturas tomadas de la página (normal 80–104 °C, daño cerca de 116 °C)
      'aceite': '**ATF** a 121 °C después de 15 minutos de manejo. Color café oscuro y olor a quemado.',
      'cableado': 'Un clip que sujeta el arnés de la caja está suelto. El conector está firme y limpio.',
    },
    causas: const [
      Causa('Aceite degradado y **enfriador** de la caja tapado',
          'El aceite quemado ya no protege, y con el **enfriador** tapado el calor no sale.',
          correcta: true),
      Causa('Arnés de la caja mal sujeto que corta la señal',
          'Solo hay un clip suelto y el conector está firme: la señal llega bien. Eso no calienta el aceite.'),
      Causa('Sensor de oxígeno lento en el escape del motor',
          'Ese sensor lo usa el ECM para la mezcla de combustible; no mide ni calienta el aceite de la caja.'),
      Causa('Solenoide de cambios trabado en una sola marcha',
          'Un solenoide trabado daría códigos de solenoide o de relación de marcha, y el carro no cambiaría. Aquí la queja es el calor y el olor del aceite.'),
    ],
    acciones: const [
      Accion('Limpiar o cambiar el **enfriador** de la caja', orden: 1),
      Accion('Cambiar el **ATF** y su filtro', orden: 2),
      Accion('Reemplazar el TCM', porque: 'El TCM solo está avisando del calor; cambiarlo no enfría el aceite.'),
      Accion('Asegurar el clip del arnés y entregar', porque: 'Conviene hacerlo, pero no resuelve el recalentamiento del aceite.'),
      Accion('Agregar aceite nuevo sobre el viejo', porque: 'El aceite quemado sigue ahí; hay que cambiarlo completo.'),
    ],
    inicio: 'Medir la temperatura del **ATF** con el escáner',
    finalPaso: 'Borrar los códigos y hacer una prueba de ruta vigilando la temperatura',
    reto: const DatosReto(
      tipo: 'orden',
      titulo: 'Cambio de ATF: pasos en orden',
      ayuda: 'Toca los 4 pasos correctos en orden. Hay 2 pasos trampa: ¡no los toques!',
      pasos: ['Drenar el **ATF** viejo', 'Limpiar el **enfriador**', 'Cambiar el filtro', 'Llenar con ATF nuevo y medir en caliente'],
      trampas: [
        Trampa('Echar un aditivo para bajar la temperatura', 'Un aditivo no limpia el enfriador ni cambia el aceite quemado.'),
        Trampa('Llenar por encima del nivel para que enfríe más', 'Con exceso de ATF el aceite hace espuma y se calienta más.'),
      ],
    ),
    explicacion:
        'El código **P0218** avisa que el aceite de la caja (**ATF**) está demasiado caliente. Lo normal es entre 80 y 104 °C; cerca de 116 °C el aceite se degrada. Las lecturas lo confirman: 121 °C, color oscuro y olor a quemado. El clip suelto del arnés era una pista falsa. Se limpia o cambia el **enfriador** y después se cambian el ATF y el filtro.',
    pistas: const [
      'El código habla de **temperatura**. Busca la lectura que tenga que ver con calor.',
      'El calor del aceite lo saca el **enfriador**: si está tapado, el aceite se recalienta y se quema.',
    ],
    medidas: Medidas(bateriaReposo: 12.6, bateriaMotor: 14.1, aceiteTemp: 121, aceiteNivel: 58, fusibles: _fus(), redCanOhm: 60),
  ),

  // ---------------------------------------------------------- TCM 3 · clave: cableado · falsa: fusibles
  Caso(
    codigo: 'U0101',
    modulo: 'TCM',
    significado: 'Se perdió la comunicación con el TCM',
    porQueModulo: 'U0101 dice que el TCM dejó de comunicarse: el módulo que "no contesta" es el de la caja.',
    clave: 'cableado',
    falsa: 'fusibles',
    lecturas: {
      'bateria': '12,6 V en reposo y 14,2 V con el motor encendido.',
      'fusibles': 'Los fusibles del TCM tienen continuidad. El fusible de la radio está algo flojo en su base.',
      'aceite': '**ATF** en el nivel correcto, color rojo claro, sin olor.',
      // 60 Ω es lo normal en una red CAN con sus dos resistencias de 120 Ω; 120 Ω indica un tramo abierto
      'cableado': 'Conector del TCM con residuo verdoso en 2 pines. Entre CAN-H y CAN-L se miden 120 Ω (lo normal son unos 60 Ω).',
    },
    causas: const [
      Causa('**Conector** sulfatado que interrumpe la **red CAN**',
          'La corrosión en los pines y los 120 Ω muestran que el camino de los mensajes está cortado.',
          correcta: true),
      Causa('TCM con daño interno que lo deja sin responder',
          'Antes de culpar al módulo hay que descartar el cableado, y el cableado muestra corrosión y una medida anormal.'),
      Causa('Sensor de velocidad de rueda con señal intermitente',
          'Ese sensor es del ABS: daría códigos de velocidad de rueda, no que el TCM deje de responder.'),
      Causa('Fusible de la radio flojo que corta la corriente',
          'Ese fusible no alimenta al TCM, y los fusibles del módulo tienen continuidad.'),
    ],
    acciones: const [
      Accion('Limpiar o cambiar el **conector** sulfatado', orden: 1),
      Accion('Volver a medir la **red CAN** (deben quedar unos 60 Ω)', orden: 2),
      Accion('Reemplazar el TCM', porque: 'Con el conector sulfatado, un TCM nuevo tampoco se comunicaría.'),
      Accion('Ajustar el fusible de la radio', porque: 'Está bien ajustarlo, pero ese fusible no tiene que ver con el TCM.'),
      Accion('Cambiar el sensor de velocidad de rueda', porque: 'No hay ninguna lectura de ese sensor; sería cambiar una pieza sana.'),
    ],
    inicio: 'Revisar el conector y medir la **red CAN**',
    finalPaso: 'Borrar los códigos y confirmar que el TCM responde',
    reto: const DatosReto(
      tipo: 'arrastrar',
      pieza: 'conector',
      titulo: 'Conecta el conector correcto al TCM',
      ayuda: 'Lee la ficha del manual y lleva el conector correcto al enchufe correcto (arrastrando, o con clic en la pieza y luego en el enchufe).',
      destino: 'TCM',
    ),
    explicacion:
        'El código **U0101** significa que los otros módulos dejaron de "escuchar" al TCM. Los códigos **U** son de comunicación y viajan por la **red CAN**. El conector tenía pines sulfatados y la red medía 120 Ω en vez de unos 60 Ω: un tramo estaba abierto. El fusible flojo de la radio era una pista falsa. Se limpia o cambia el **conector** y se vuelve a medir la red antes de borrar códigos.',
    pistas: const [
      'Los códigos **U** son de comunicación: busca dónde se puede cortar el "camino" de los mensajes.',
      'En una **red CAN** sana se miden unos 60 Ω entre CAN-H y CAN-L.',
    ],
    medidas: Medidas(
        bateriaReposo: 12.6, bateriaMotor: 14.2, aceiteTemp: 88, aceiteNivel: 60, fusibles: _fus(radio: EstadoFusible.flojo), redCanOhm: 120),
  ),

  // ---------------------------------------------------------- ECM 1 · clave: batería · falsa: aceite
  Caso(
    codigo: 'P0601',
    modulo: 'ECM',
    significado: 'Error de memoria interna del módulo (suma de verificación)',
    porQueModulo: 'P0601 es un error de la memoria interna del ECM, el computador del motor.',
    clave: 'bateria',
    falsa: 'aceite',
    lecturas: {
      // REVISAR: valores de ejemplo de una batería en mal estado
      'bateria': '11,9 V en reposo, 13,6 V con el motor encendido y baja a 9,2 V al dar arranque. Bornes con sulfato blanco.',
      'fusibles': 'Fusibles del motor revisados: continuidad normal.',
      'aceite': 'Aceite del motor un poco oscuro; nivel correcto.',
      'cableado': 'Conectores del ECM firmes. **Masas** apretadas. **Red CAN**: 60 Ω.',
    },
    causas: const [
      Causa('Caídas de **voltaje** que dañan los datos guardados',
          'Una batería que baja a 9,2 V al arrancar provoca caídas de **voltaje** que pueden corromper los datos del módulo.',
          correcta: true),
      Causa('Aceite del motor vencido que afecta a los sensores',
          'Un aceite algo oscuro con nivel correcto pide cambio pronto, pero no daña los datos internos de un módulo.'),
      Causa('Programación equivocada del TCM tras un servicio',
          'Eso afectaría al TCM, el módulo de la caja; el código apunta al módulo del motor.'),
      Causa('Sensor de posición del cigüeñal con señal débil',
          'Daría códigos de ese sensor o fallas de arranque, no un error interno del módulo.'),
    ],
    acciones: const [
      Accion('Cargar o cambiar la batería y limpiar bornes y **masas**', orden: 1),
      Accion('**Reprogramar** el ECM con el software correcto', orden: 2),
      Accion('Reemplazar el ECM de inmediato', porque: 'Solo se cambia si, después de arreglar el voltaje y reprogramar, la falla sigue.'),
      Accion('Cambiar el aceite del motor', porque: 'Conviene pronto, pero el aceite no tiene que ver con la memoria del módulo.'),
      Accion('Cambiar el sensor de posición del cigüeñal', porque: 'No hay lecturas ni códigos de ese sensor.'),
    ],
    inicio: 'Medir la batería en reposo y durante el arranque',
    finalPaso: 'Borrar los códigos y comprobar que no vuelven',
    reto: const DatosReto(
      tipo: 'orden',
      titulo: 'Reparación del ECM: pasos en orden',
      ayuda: 'Toca los 4 pasos correctos en orden. Hay 2 pasos trampa: ¡no los toques!',
      pasos: ['Medir el **voltaje** de la batería', 'Cargar o cambiar la batería', 'Limpiar bornes y revisar **masas**', '**Reprogramar** el ECM'],
      trampas: [
        Trampa('Reprogramar con la batería descargada', 'Si el voltaje cae mientras se programa, el módulo puede quedar inservible.'),
        Trampa('Cambiar el ECM antes de medir', 'Primero se mide y se arregla la alimentación; si no, el módulo nuevo se daña igual.'),
      ],
    ),
    explicacion:
        'El código **P0601** indica un error en la memoria interna del ECM (la "suma de verificación" no coincide). La batería bajaba a 9,2 V al arrancar y tenía los bornes sulfatados: esas caídas de **voltaje** pueden dañar los datos. El aceite oscuro era una pista falsa. Primero se arregla la alimentación (batería, bornes y **masas**) y después se **reprograma** el ECM. Solo si la falla sigue se reemplaza el módulo.',
    pistas: const [
      'Un módulo necesita alimentación estable. ¿Qué lectura habla de eso?',
      'Mira cuánto baja el **voltaje** al dar arranque.',
    ],
    medidas: Medidas(
        bateriaReposo: 11.9, bateriaMotor: 13.6, bateriaArranque: 9.2, aceiteTemp: 95, aceiteNivel: 62, fusibles: _fus(), redCanOhm: 60),
  ),

  // ---------------------------------------------------------- ECM 2 · clave: fusibles · falsa: cableado
  Caso(
    codigo: 'P0606',
    modulo: 'ECM',
    significado: 'Falla del procesador del módulo',
    porQueModulo: 'P0606 habla del procesador del ECM, el computador que maneja el motor.',
    clave: 'fusibles',
    falsa: 'cableado',
    lecturas: {
      'bateria': '12,5 V en reposo y 14,0 V con el motor encendido.',
      'fusibles': 'Fusible del ECM flojo en su base y con una pata oscurecida.',
      'aceite': 'Aceite del motor en nivel correcto, color normal.',
      'cableado': 'Funda del arnés del motor algo reseca. Conectores firmes y sin corrosión.',
    },
    causas: const [
      Causa('Corriente intermitente por un **fusible** flojo',
          'Si la corriente llega a ratos, el procesador se reinicia y marca falla.',
          correcta: true),
      Causa('Procesador del ECM averiado desde la fábrica',
          'Puede pasar, pero primero se descarta la alimentación, y hay una lectura que muestra un problema en ella.'),
      Causa('Arnés reseco con cables a punto de cortarse',
          'La funda está reseca, pero los conectores están firmes y sin corrosión: la corriente y la señal llegan.'),
      Causa('Solenoide de presión de la caja con resistencia alta',
          'Eso daría un código de la caja (TCM); este código es del módulo del motor.'),
    ],
    acciones: const [
      Accion('Cambiar el **fusible** por otro del mismo amperaje', orden: 1),
      Accion('Revisar las **masas** y medir la alimentación del ECM', orden: 2),
      Accion('Reemplazar el ECM de inmediato',
          porque: 'Primero se arregla la alimentación. Solo si la falla sigue se piensa en cambiar o reprogramar el módulo.'),
      Accion('Poner un fusible de más amperaje', porque: '¡Peligroso! El fusible protege el circuito; uno más grande puede quemar el cableado.'),
      Accion('Cambiar el arnés completo del motor', porque: 'Los conectores están bien; cambiar todo el arnés es caro e innecesario.'),
    ],
    inicio: 'Revisar los fusibles y la alimentación del ECM',
    finalPaso: 'Borrar los códigos y probar el carro con carga',
    reto: const DatosReto(
      tipo: 'arrastrar',
      pieza: 'fusible',
      titulo: 'Pon el fusible correcto en su lugar',
      ayuda: 'Lee la tapa de la caja: elige el fusible del amperaje correcto y ponlo en el espacio correcto.',
      destino: 'ECM',
    ),
    explicacion:
        'El código **P0606** indica una falla del procesador del ECM. Muchas veces el procesador no está dañado: se reinicia porque la corriente le llega a ratos. El **fusible** del ECM estaba flojo y con una pata oscurecida. El arnés reseco era una pista falsa (los conectores estaban bien). Se cambia el fusible por uno del mismo amperaje, se revisan las **masas** y la alimentación, y solo si la falla sigue se piensa en el módulo.',
    pistas: const [
      'Antes de culpar al procesador, revisa si le llega la corriente de forma estable.',
      'Un **fusible** flojo corta la alimentación a ratos.',
    ],
    medidas: Medidas(
        bateriaReposo: 12.5,
        bateriaMotor: 14.0,
        aceiteTemp: 96,
        aceiteNivel: 60,
        fusibles: _fus(ecm: EstadoFusible.intermitente),
        redCanOhm: 60),
  ),

  // ---------------------------------------------------------- ECM 3 · clave: cableado · falsa: batería
  Caso(
    codigo: 'U0100',
    modulo: 'ECM',
    significado: 'Se perdió la comunicación con el ECM',
    porQueModulo: 'U0100 dice que el ECM dejó de comunicarse: el módulo que "no contesta" es el del motor.',
    clave: 'cableado',
    falsa: 'bateria',
    lecturas: {
      'bateria': '12,3 V en reposo y 14,0 V con el motor encendido. Bornes limpios.', // REVISAR: valores de ejemplo (12,3 V = aceptable)
      'fusibles': 'Fusibles del ECM revisados: continuidad normal.',
      'aceite': 'Aceite del motor en nivel correcto, color normal.',
      // REVISAR: con el cable partido, en el conector de diagnóstico se medirían ~120 Ω (queda una sola resistencia de 120 Ω)
      'cableado':
          'Cable de la **red CAN** rozado y partido junto al soporte del motor, cerca del conector del ECM. Entre CAN-H y CAN-L se miden 120 Ω.',
    },
    causas: const [
      Causa('Cable de la **red CAN** partido cerca del ECM',
          'Con el cable partido, los mensajes del ECM no llegan a los otros módulos.',
          correcta: true),
      Causa('Batería débil que hace caer a los módulos de la red',
          'Una batería débil sí puede causar este código, pero 12,3 V en reposo y 14,0 V con el motor son lecturas aceptables.'),
      Causa('Sensor de temperatura del motor desconectado o dañado',
          'Daría un código de ese sensor, y el ECM seguiría comunicándose con los demás.'),
      Causa('Solenoide del bloqueo de parqueo sin presión',
          'Eso es de la caja (TCM) y daría un código P, no la pérdida del ECM en la red.'),
    ],
    acciones: const [
      Accion('Reparar el tramo de cable y protegerlo del roce', orden: 1),
      Accion('Medir la **red CAN** (deben quedar unos 60 Ω)', orden: 2),
      Accion('Reemplazar el ECM', porque: 'Con el cable partido, un ECM nuevo tampoco se comunicaría.'),
      Accion('Cambiar la batería', porque: 'La batería está en un rango aceptable; cambiarla no repara el cable.'),
      Accion('Cambiar el sensor de temperatura del motor', porque: 'No hay lecturas ni códigos de ese sensor.'),
    ],
    // REVISAR: en casos.js el inicio de U0100 es igual al de P0606 ("Revisar los fusibles y la alimentación del ECM")
    inicio: 'Revisar los fusibles y la alimentación del ECM',
    finalPaso: 'Borrar los códigos y confirmar que todos los módulos responden',
    reto: const DatosReto(
      tipo: 'arrastrar',
      pieza: 'conector',
      titulo: 'Reconecta la red CAN al ECM',
      ayuda: 'Lee la ficha del manual y lleva el conector correcto al enchufe correcto (arrastrando, o con clic en la pieza y luego en el enchufe).',
      destino: 'ECM',
    ),
    explicacion:
        'El código **U0100** significa que los otros módulos perdieron la comunicación con el ECM. Las causas comunes son una batería débil, un **fusible** o la **red CAN**. La batería (12,3 V) estaba un poco baja pero aceptable: era una pista falsa. Los fusibles estaban bien, y el cable de la **red CAN** estaba partido por el roce. Se repara el tramo, se protege y se vuelve a medir la red.',
    pistas: const [
      'Los códigos **U** son de comunicación. ¿Qué lectura muestra un "camino" dañado?',
      'Una batería de 12,3 V con 14,0 V al encender todavía es aceptable.',
    ],
    medidas: Medidas(bateriaReposo: 12.3, bateriaMotor: 14.0, aceiteTemp: 94, aceiteNivel: 58, fusibles: _fus(), redCanOhm: 120),
  ),
];
