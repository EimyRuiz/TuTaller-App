export const CONFIG = {
  brand: 'TU TALLER',                        // ← cambia por el nombre real
  contact: 'Escríbenos para tu diagnóstico', // ← texto del cierre
  make: 'AUDI', model: 'RS 6 AVANT GT', // ← nombre y modelo que salen arriba en la historia
  logo: '',                               // ← ruta de TU archivo de logo (ej. 'logo.svg' en public/). Vacío = no se muestra
  gameUrl: 'https://eimyruiz.github.io/TuTaller-Juego/', // ← enlace del juego. Vacío = el botón "Jugar" dice "Próximamente…"  // REVISAR: funciona cuando GitHub Pages esté activado en el repositorio TuTaller-Juego
  note: 'Ilustración conceptual: la caja es un modelo de referencia; el ECM y el TCM están dibujados de forma esquemática.',
};

const B = { mode: 'tour', xray: 0, hide: 0, explode: 0, tcm: 0, black: 0, blur: 0, dim: 1, garage: 0, holo: 0, yaw: 1.5708, fit: 1, cover: 0, carsV: 0, carsH: 0 }; // valores base
//   holo   → 0 = solo el carro en el estudio; 1 = ya subió el destello azul con el panel y la pieza (TCM/ECM)
//   garage → 1 = ambiente de garaje (pared, luces rojas, encabezado con marca y modelo)
//   stats  → número de potencia o barras que salen a la derecha en la historia
//   cover  → 1 = la "cortina" negra con el título gigante tapa todo; 0 = cortina arriba (no se ve)
//   carsV  → avance (0 a 1) de los autos que cruzan hacia arriba sobre el título TCM
//   carsH  → avance (0 a 1) de los autos que cruzan de lado a lado sobre el título ECM

// El estudio de los capítulos TCM y ECM está lejos del recorrido: ahí hay otra copia del carro, abajo, y la pieza flota arriba.
const S = [0, 40, 0];
const at = (dx, dy, dz) => [S[0] + dx, S[1] + dy, S[2] + dz];
// Cámara del estudio: el carro queda abajo, la pieza arriba a la derecha y el texto a la izquierda.
// (Cada escena cambia un poquito para que la curva de cámara no sea una línea recta.)
// Cada tarjeta lleva la cámara a una parte distinta del carro (el carro NO gira: lo que se mueve es la cámara).
//   yaw  = hacia dónde mira el carro · p = punto del carro (x lateral, y alto, z hacia el frente, en metros del modelo)
//   off  = desde dónde lo vemos respecto al frente (0 frente, ±1.57 lados, 3.14 atrás) · dist = distancia · lift = sube la mira para que la pieza quede abajo
const CAR_SC = 0.8, CAR_CX = -0.3;
const partCam = (yaw, p, off, dist, h, lift) => {
  const c = Math.cos(yaw), s = Math.sin(yaw);
  const wx = CAR_CX + (p[0] * c + p[2] * s) * CAR_SC, wz = (-p[0] * s + p[2] * c) * CAR_SC, wy = p[1] * CAR_SC;
  const az = yaw + off;
  return { cam: at(wx + Math.sin(az) * dist, wy + h, wz + Math.cos(az) * dist), target: at(wx, wy + lift, wz) };
};
// vistas de cada capítulo: [punto, desde dónde, distancia, altura de cámara, subida de la mira, ajuste al ancho (fit)]
const VIEWS = {
  tcm: [ // 0 portada del capítulo, 1 qué es, 2 qué lleva, 3 cómo funciona, 4 cómo se daña, 5 cómo se repara
    [[0, 0.5, 0.3], -0.8, 5.8, 1.2, 0.8, 1],      // el carro completo
    [[0, 0.5, 0.3], -0.8, 5.8, 1.2, 0.8, 1],      // el carro completo
    [[0, 0.55, 1.0], 0.6, 3.9, 0.9, 0.55, 0.3],   // el frente (donde empieza la caja)
    [[0, 0.6, 0.3], 1.57, 4.6, 0.9, 0.6, 0.3],    // el costado, a la altura de la caja
    [[0, 0.55, -1.3], 2.6, 4.0, 0.8, 0.55, 0.3],  // la parte de atrás
    [[0, 0.55, 0.3], -1.9, 5.4, 1.4, 0.8, 0.8] ], // el otro costado, más lejos
  ecm: [
    [[0, 0.5, 0.3], -0.8, 5.8, 1.2, 0.8, 1],
    [[0, 0.5, 0.3], -0.8, 5.8, 1.2, 0.8, 1],
    [[0, 0.9, 1.4], -0.25, 3.5, 1.3, 0.5, 0.3],   // el motor visto de frente y desde arriba
    [[0.5, 0.6, 1.0], 1.2, 3.9, 0.9, 0.55, 0.3],  // el lado del motor (sensores)
    [[0, 0.9, 1.3], 0.6, 3.3, 1.0, 0.5, 0.3],     // el compartimiento del motor, otro ángulo (calor)
    [[0, 0.55, 0.3], -2.2, 5.4, 1.4, 0.8, 0.8] ],
};
const showCam = (chap, k, yaw) => { const v = VIEWS[chap][k]; return { ...partCam(yaw, v[0], v[1], v[2], v[3], v[4]), fit: v[5] }; };
const SHOW = { variant: 'show' };
const YAW_TCM = 0.8, YAW_ECM = 2.3;   // hacia dónde mira el carro en cada capítulo (no cambia dentro del capítulo)

const TCM_NOTE = 'Procedimiento general: depende del modelo y del manual del fabricante';
const ECM_NOTE = 'Procedimiento general: sigue siempre el manual del fabricante';

export const SCENES = [
  { // 0 — portada
    ...B, variant: 'hero', blur: 24, dim: 0.35,
    kicker: 'Caja automática · TCM · ECM',
    title: 'El cerebro de tu caja automática',
    text: 'Desliza para viajar por dentro del vehículo hasta llegar a los módulos que deciden cada cambio de marcha.',
    term: 'TCM = Transmission Control Module\nECM = Engine Control Module',
    cam: [5.2, 1.5, 6.2], target: [0, 0.6, 0.2], part: null,
  },
  // ───────── INTRO EN EL GARAJE: datos reales sobre el origen y los secretos del ECM y el TCM ─────────
  { ...B, garage: 1, variant: 'story', kicker: '1957', title: 'El abuelo del ECM',
    text: 'Un cerebro electrónico de 1957 falló con el calor y volvieron a los carburadores.',
    term: 'Bendix Electrojector · Chrysler 300D',
    cam: [1.7, 0.8, 4.4], target: [0, 0.62, 2.3], part: null },
  { ...B, garage: 1, variant: 'story', kicker: '1979', title: 'Llega Motronic',
    text: 'Bosch unió inyección y encendido en una sola computadora digital.',
    term: 'Fuente: Bosch / BMW Serie 7',
    cam: [3.6, 0.5, 2.7], target: [0.9, 0.36, 1.5], part: null },
  { ...B, garage: 1, variant: 'story', kicker: 'Años 80', title: 'Nace el TCM',
    text: 'Los solenoides y un computador reemplazaron las piezas mecánicas de la caja.',
    term: 'Hydra-Matic 1939 → electrónica',
    cam: [-1.5, 1.0, -4.7], target: [0, 0.85, -2.4], part: null },
  { ...B, garage: 1, variant: 'story', kicker: 'Aprende', title: 'Tu carro aprende cómo manejas',
    text: 'Si eres tranquilo, cambia suave. Si eres agresivo, retiene la marcha.',
    term: 'Memoria adaptativa',
    cam: [5.2, 0.7, 0.4], target: [0, 0.55, 0.2], part: null },
  { ...B, garage: 1, variant: 'story', kicker: 'Modo cojera', title: 'Un escudo, no una avería',
    text: 'Con una falla grave se queda en una marcha para que llegues al taller.',
    term: 'Modo cojera (limp mode)',
    cam: [1.2, 0.85, 3.9], target: [0.65, 0.66, 2.3], part: null },
  { ...B, garage: 1, variant: 'story', kicker: '+100 °C', title: 'Viven en un lugar extremo',
    text: 'En muchos carros, el TCM va dentro de la caja, en aceite caliente.',
    term: 'Más de 100 °C y vibración',
    cam: [1.9, 0.5, -4.3], target: [0.55, 0.4, -2.3], part: null },
  { ...B, garage: 1, variant: 'story', kicker: 'Milisegundos', title: 'Se hablan en fracciones de segundo',
    text: 'Al adelantar, el TCM le pide al ECM bajar el torque para un cambio sin golpe.',
    term: 'ECM + TCM · red CAN',
    cam: [3.9, 1.7, 1.8], target: [0, 0.9, 0.4], part: null },
  { ...B, garage: 1, variant: 'story', kicker: 'Más que el Apolo 11', title: 'Y a veces son uno solo',
    text: 'Calculan millones de operaciones por segundo, más que el computador del Apolo 11.',
    term: 'En muchos carros se unen en un PCM',
    cam: [-1.3, 2.0, 3.7], target: [0, 0.8, 1.7], part: null },
  { ...B, garage: 1, variant: 'story', kicker: 'Vamos', title: 'Veamos dónde viven',
    text: 'Entramos al RS 6 para encontrarlos.',
    term: 'Sigue bajando',
    cam: [-2.2, 0.9, 4.6], target: [0, 0.6, 2.1], part: null },

  { ...B, garage: 1, kicker: 'Exterior', title: 'Todo empieza por fuera',
    text: 'Por fuera no se ve nada. Vamos a entrar.',
    cam: [5.4, 1.5, 6.0], target: [0, 0.6, 0.2], part: null },
  { ...B, garage: 1, kicker: 'Perfil', title: 'Motor y caja',
    text: 'La caja va justo detrás del motor.',
    cam: [6.4, 1.0, 1.4], target: [0, 0.7, 0.0], part: null },
  { ...B, xray: 1, kicker: 'Rayos X', title: 'Lo que hay debajo',
    text: 'La carrocería se vuelve transparente.',
    cam: [3.4, 2.6, 4.6], target: [0, 0.6, 0.9], part: null },
  { // ECM
    ...B, xray: 1,
    kicker: 'Cerebro del motor', title: 'ECM',
    text: 'El computador del motor. Va fuera del motor, en el compartimento delantero.',
    cam: [2.4, 1.9, 3.7], target: [0.5, 0.8, 1.75], part: 'ecm',
    anchor: [0.56, 0.9, 1.78], sub: 'Engine Control Module',
  },
  { ...B, xray: 1, kicker: 'Potencia', title: 'Motor',
    text: 'Genera la fuerza. La caja la adapta.',
    cam: [-2.0, 1.5, 3.8], target: [0, 0.65, 1.6], part: 'engine',
    anchor: [0, 0.95, 1.7], sub: 'Fuente de fuerza' },
  { // la toma baja desde arriba: así la llanta no estorba
    ...B, xray: 1, kicker: 'Transmisión', title: 'La caja automática',
    text: 'Cambia de marcha sola.',
    cam: [-1.3, 2.4, -1.0], target: [0, 0.5, 0.55], part: 'gearbox',
    anchor: [0, 0.68, 0.3], sub: 'Entre el motor y las ruedas' },
  { // aquí aparece la flecha del TCM
    ...B, xray: 1, kicker: 'Una pista', title: 'Aquí está el TCM',
    text: 'Va dentro de la caja. Vamos a entrar.',
    cam: [-0.7, 1.6, -0.1], target: [0, 0.42, 0.75], part: [],   // la caja NO se ilumina: solo la flecha del TCM
    anchor: [0, 0.36, 0.8], marker: { label: 'TCM', sub: 'Dentro de la caja' } },
  { ...B, via: true, xray: 1, hide: 0.9, explode: 0.3,
    cam: [-0.3, 1.0, 0.4], target: [0, 0.45, 0.8], part: 'gearbox' },
  { ...B, xray: 1, hide: 1, explode: 0.6,
    kicker: 'Entramos', title: 'La caja, por dentro',
    text: 'Sus piezas, una por una.',
    cam: [1.9, 0.8, 2.2], target: [0, 0.5, 0.6], part: 'gearbox',
    anchor: [0, 0.68, 0.3], sub: 'Modelo de referencia' },
  { ...B, xray: 1, hide: 1, explode: 0.6,
    kicker: 'Estructura', title: 'Carcasa',
    text: 'Aloja los engranajes y sostiene todo.',
    cam: [1.1, 0.75, -0.55], target: [0, 0.5, 0.18], part: 'case',
    anchor: [0, 0.7, 0.2], sub: 'Aloja el mecanismo' },
  { ...B, xray: 1, hide: 1, explode: 0.6,
    kicker: 'Cambios de marcha', title: 'Embragues',
    text: 'Aplican cada marcha: discos que se aprietan con aceite a presión.',
    cam: [1.3, 0.75, 2.1], target: [0, 0.5, 0.85], part: 'clutch',
    anchor: [0, 0.66, 0.9], sub: 'Embragues' },
  { ...B, xray: 1, hide: 1, explode: 0.6,
    kicker: 'Hidráulica', title: 'Cuerpo de válvulas',
    text: 'Manda aceite a presión a cada embrague.',
    cam: [1.0, 0.3, 1.5], target: [0, 0.38, 0.8], part: 'valve',
    anchor: [0, 0.33, 0.8], sub: 'Mechatronic · solenoides' },
  { ...B, xray: 1, hide: 1, explode: 0.6, tcm: 1,
    kicker: 'Control', title: 'TCM',
    text: 'Lee los sensores y ordena cada cambio.',
    cam: [0.75, 0.3, 1.3], target: [0, 0.26, 0.8], part: 'tcm',
    anchor: [0, 0.25, 0.8], sub: 'Esquemático' },
  { // acercamiento al TCM hasta quedar todo oscuro (la flecha se desvanece con la pantalla)
    ...B, via: true, xray: 1, hide: 1, explode: 0.6, tcm: 1, black: 1,
    cam: [0.09, 0.24, 0.9], target: [0, 0.225, 0.8], part: 'tcm',
    anchor: [0, 0.25, 0.8], marker: { label: 'TCM', sub: 'Esquemático' } },

  // ───────── CAPÍTULO TCM ─────────
  // el carro queda abajo, completo, en un estudio; al avanzar sube un destello azul con el panel y la figura del TCM
  { ...B, ...SHOW, ...showCam('tcm', 0, YAW_TCM), mode: 'tcm', yaw: YAW_TCM, variant: 'story', holo: 0,
    kicker: 'TCM', title: 'Transmission Control Module',
    text: 'Vamos a encenderlo. Desliza.', part: [] },
  { ...B, ...SHOW, ...showCam('tcm', 1, YAW_TCM), mode: 'tcm', yaw: YAW_TCM, holo: 1, fx: 'intro',
    kicker: 'TCM · 1/5', title: 'Qué es',
    text: 'El computador de la caja automática. Decide cuándo y cómo cambia cada marcha.',
    term: 'Transmission Control Module', part: null },
  { ...B, ...SHOW, ...showCam('tcm', 2, YAW_TCM), mode: 'tcm', yaw: YAW_TCM, holo: 1, fx: 'parts',
    kicker: 'TCM · 2/5', title: 'Qué lleva',
    text: ['Procesador y memoria', 'Drivers: dan corriente a los solenoides', 'Entradas de sensores y red CAN', 'Conector sellado'],
    term: 'Resaltado: procesador, memoria, drivers y conector',
    part: ['tcm:mcu', 'tcm:mem', 'tcm:drv', 'tcm:conn'] },
  { ...B, ...SHOW, ...showCam('tcm', 3, YAW_TCM), mode: 'tcm', yaw: YAW_TCM, holo: 1, fx: 'signal',
    kicker: 'TCM · 3/5', title: 'Cómo funciona',
    text: ['Lee los sensores y los datos del motor', 'Decide la marcha con sus mapas', 'Ordena a los solenoides mover el aceite'],
    term: 'Resaltado: el procesador', part: ['tcm:mcu'] },
  { ...B, ...SHOW, ...showCam('tcm', 4, YAW_TCM), mode: 'tcm', yaw: YAW_TCM, holo: 1, fx: 'damage',
    kicker: 'TCM · 4/5', title: 'Cómo se daña',
    text: ['**Aceite** bajo, caliente o sucio: pierde **presión**', '**Voltaje** bajo o picos de la **batería**', '**Cableado** y conector con humedad o falso contacto', 'El **solenoide** o la mecatrónica fallan'],
    term: 'Síntomas: cambios bruscos · modo de emergencia · luz de caja', part: ['tcm:drv', 'tcm:cap'] },
  { ...B, ...SHOW, ...showCam('tcm', 5, YAW_TCM), mode: 'tcm', yaw: YAW_TCM, holo: 1, fx: 'repair',
    kicker: 'TCM · 5/5', title: 'Cómo se repara',
    text: ['Escáner: lee el **código**', 'Revisa **batería**, **fusibles**, **aceite** y **cableado**', 'Si es mecánico: **solenoide** o cuerpo de válvulas', 'Ajuste básico y prueba en ruta'],
    term: TCM_NOTE, part: [] },

  // ───────── CAPÍTULO ECM ─────────
  { ...B, ...SHOW, ...showCam('ecm', 0, YAW_ECM), mode: 'ecm', yaw: YAW_ECM, variant: 'story', holo: 0,
    kicker: 'ECM', title: 'Engine Control Module',
    text: 'Ahora el del motor. Desliza.', part: [] },
  { ...B, ...SHOW, ...showCam('ecm', 1, YAW_ECM), mode: 'ecm', yaw: YAW_ECM, holo: 1, fx: 'intro',
    kicker: 'ECM · 1/5', title: 'Qué es',
    text: 'El computador del motor. Controla mezcla, encendido y turbo.',
    term: 'Engine Control Module', part: null },
  { ...B, ...SHOW, ...showCam('ecm', 2, YAW_ECM), mode: 'ecm', yaw: YAW_ECM, holo: 1, fx: 'parts',
    kicker: 'ECM · 2/5', title: 'Qué lleva',
    text: ['Microprocesador y mapas del motor', 'Drivers de inyectores y bobinas', 'Entradas de sensores y red CAN', 'Conectores sellados'],
    term: 'Resaltado: microprocesador, memoria, drivers y conectores',
    part: ['ecm:mcu', 'ecm:mem', 'ecm:drv', 'ecm:conn'] },
  { ...B, ...SHOW, ...showCam('ecm', 3, YAW_ECM), mode: 'ecm', yaw: YAW_ECM, holo: 1, fx: 'signal',
    kicker: 'ECM · 3/5', title: 'Cómo funciona',
    text: ['Lee los sensores al instante', 'Calcula inyección y chispa', 'Corrige con la sonda lambda'],
    term: 'Resaltado: el microprocesador', part: ['ecm:mcu'] },
  { ...B, ...SHOW, ...showCam('ecm', 4, YAW_ECM), mode: 'ecm', yaw: YAW_ECM, holo: 1, fx: 'damage',
    kicker: 'ECM · 4/5', title: 'Cómo se daña',
    text: ['**Voltaje** inestable o **batería** débil', '**Masas** y **cableado** en mal estado', '**Fusibles** o relés que fallan', 'Picos de voltaje o programación mal hecha'],
    term: 'Síntomas: no arranca · falla · luz de motor', part: ['ecm:drv', 'ecm:cap'] },
  { ...B, ...SHOW, ...showCam('ecm', 5, YAW_ECM), mode: 'ecm', yaw: YAW_ECM, holo: 1, fx: 'repair',
    kicker: 'ECM · 5/5', title: 'Cómo se repara',
    text: ['Escáner: lee el **código**', 'Revisa **batería**, **fusibles**, **masas** y **red CAN**', 'Solo si todo está bien: reparar o cambiar el **módulo**', 'Programar al VIN y probar en ruta'],
    term: ECM_NOTE, part: [] },

  // ───────── FINAL: el panel se apaga y la cámara se acerca hasta quedar solo media trompa del carro ─────────
  { ...B, ...SHOW, mode: 'ecm', variant: 'end', holo: 0, play: true, yaw: 1.5708, fit: 0,
    cam: at(3.8, 0.95, 2.7), target: at(1.7, 0.62, 0.05),
    kicker: 'Diagnóstico', title: 'Entender cada pieza es diagnosticar mejor',
    text: 'Del exterior al módulo: cada parte cuenta una historia cuando sabes dónde mirar.',
    term: 'Antes de jugar: las **palabras clave** en negrita de la página te ayudan a diagnosticar y reparar.', part: [] },
];
