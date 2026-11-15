/**
 * TaxiPrep — banco de demostración.
 *
 * IMPORTANTE:
 * - Estas preguntas son contenido sintético creado para probar la interfaz.
 * - No son preguntas oficiales ni se han validado contra el temario municipal.
 * - No reutilizar ni publicar como contenido de formación comercial.
 * - Las respuestas correctas solo se importan desde rutas de servidor.
 */

export const DEMO_NOTICE =
  "Contenido demostrativo creado para probar TaxiPrep. No es material oficial ni está validado para el examen municipal.";

export const DEMO_EXAM_CONFIG = {
  title: "Simulacro de demostración",
  questionCount: 12,
  durationSeconds: 12 * 60,
  scoring: "Porcentaje de aciertos sobre las preguntas contestadas; sin penalización configurada.",
  isOfficial: false,
} as const;

export const DEMO_CATEGORIES = [
  { id: "callejero-itinerarios", label: "Callejero e itinerarios" },
  { id: "normativa", label: "Normativa" },
  { id: "tarifas", label: "Tarifas" },
  { id: "accesibilidad", label: "Accesibilidad" },
] as const;

export type DemoCategoryId = (typeof DEMO_CATEGORIES)[number]["id"];

export type DemoOption = {
  id: string;
  text: string;
};

export type DemoQuestion = {
  id: string;
  categoryId: DemoCategoryId;
  categoryLabel: string;
  difficulty: "básica" | "intermedia";
  prompt: string;
  options: DemoOption[];
  correctOptionId: string;
  explanation: string;
  sourceLabel: string;
  notice: string;
};

export type PublicDemoQuestion = Omit<DemoQuestion, "correctOptionId" | "explanation">;

export const DEMO_QUESTIONS: DemoQuestion[] = [
  {
    id: "demo-street-001",
    categoryId: "callejero-itinerarios",
    categoryLabel: "Callejero e itinerarios",
    difficulty: "básica",
    prompt: "Antes de iniciar un itinerario cuando el destino indicado puede ser ambiguo, ¿qué conviene hacer?",
    options: [
      { id: "a", text: "Confirmar la dirección o un punto de referencia con el usuario." },
      { id: "b", text: "Elegir siempre el destino que aparezca primero en el navegador." },
      { id: "c", text: "Suponer que se refiere al lugar más conocido con ese nombre." },
      { id: "d", text: "Iniciar la marcha y resolver la duda al llegar." },
    ],
    correctOptionId: "a",
    explanation: "Confirmar el destino evita confundir lugares con nombres similares y permite planificar el recorrido adecuado.",
    sourceLabel: "Criterio general de orientación · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-street-002",
    categoryId: "callejero-itinerarios",
    categoryLabel: "Callejero e itinerarios",
    difficulty: "básica",
    prompt: "¿Qué dato ayuda a distinguir dos vías con nombres parecidos?",
    options: [
      { id: "a", text: "El color del vehículo que suele circular por ellas." },
      { id: "b", text: "El distrito, código postal, número o una vía cercana." },
      { id: "c", text: "La distancia aproximada desde el centro, sin más comprobaciones." },
      { id: "d", text: "El nombre de una persona que viva en la zona." },
    ],
    correctOptionId: "b",
    explanation: "Los datos de localización complementarios ayudan a identificar la vía y el tramo correctos.",
    sourceLabel: "Criterio general de orientación · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-street-003",
    categoryId: "callejero-itinerarios",
    categoryLabel: "Callejero e itinerarios",
    difficulty: "intermedia",
    prompt: "Un navegador propone un recorrido, pero existe una restricción de circulación señalizada. ¿Qué debe prevalecer?",
    options: [
      { id: "a", text: "La ruta sugerida por el navegador, porque se actualiza automáticamente." },
      { id: "b", text: "La ruta más corta, aunque contradiga la señalización." },
      { id: "c", text: "La señalización y las normas de circulación aplicables." },
      { id: "d", text: "La ruta utilizada habitualmente por otros conductores." },
    ],
    correctOptionId: "c",
    explanation: "Los sistemas de navegación son ayudas. La señalización y las normas aplicables deben respetarse.",
    sourceLabel: "Criterio general de circulación · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-norm-001",
    categoryId: "normativa",
    categoryLabel: "Normativa",
    difficulty: "básica",
    prompt: "Un apunte de estudio cita una obligación municipal, pero no indica fecha ni versión. ¿Qué actuación es más fiable?",
    options: [
      { id: "a", text: "Dar por hecho que sigue vigente si el apunte parece reciente." },
      { id: "b", text: "Contrastar la obligación con la disposición oficial vigente y su fecha de aplicación." },
      { id: "c", text: "Preguntar en un foro y utilizar la primera respuesta." },
      { id: "d", text: "Ignorar todas las disposiciones municipales." },
    ],
    correctOptionId: "b",
    explanation: "La normativa debe comprobarse en una fuente oficial y atendiendo a su vigencia y ámbito de aplicación.",
    sourceLabel: "Metodología de verificación normativa · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-norm-002",
    categoryId: "normativa",
    categoryLabel: "Normativa",
    difficulty: "intermedia",
    prompt: "Dos materiales de estudio describen de forma distinta una misma obligación. ¿Qué debe hacerse antes de memorizarla?",
    options: [
      { id: "a", text: "Memorizar el texto más breve." },
      { id: "b", text: "Combinar ambos textos aunque sean contradictorios." },
      { id: "c", text: "Comprobar la disposición oficial aplicable y si alguno de los materiales está desactualizado." },
      { id: "d", text: "Elegir el texto que aparezca en más páginas web." },
    ],
    correctOptionId: "c",
    explanation: "Una discrepancia obliga a volver a la fuente normativa primaria y revisar su vigencia. No debe resolverse por popularidad o conveniencia.",
    sourceLabel: "Metodología de verificación normativa · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-norm-003",
    categoryId: "normativa",
    categoryLabel: "Normativa",
    difficulty: "básica",
    prompt: "En un material formativo, ¿cómo debe distinguirse una obligación legal de una recomendación de buena práctica?",
    options: [
      { id: "a", text: "Presentando ambas como obligaciones para simplificar." },
      { id: "b", text: "Indicando claramente cuál tiene respaldo normativo y cuál es una recomendación." },
      { id: "c", text: "Eliminando las referencias a las fuentes." },
      { id: "d", text: "Utilizando expresiones ambiguas para que el alumno decida." },
    ],
    correctOptionId: "b",
    explanation: "El alumno debe saber qué exige una norma y qué se propone como práctica recomendable. No son conceptos intercambiables.",
    sourceLabel: "Criterio editorial de TaxiPrep · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-fare-001",
    categoryId: "tarifas",
    categoryLabel: "Tarifas",
    difficulty: "básica",
    prompt: "¿Dónde debe comprobarse el importe de una tarifa municipal antes de incorporarlo al material de estudio?",
    options: [
      { id: "a", text: "En una publicación oficial vigente que corresponda al servicio y ámbito aplicables." },
      { id: "b", text: "En una captura antigua compartida en redes sociales." },
      { id: "c", text: "En una tabla sin fecha ni procedencia." },
      { id: "d", text: "En una estimación generada automáticamente." },
    ],
    correctOptionId: "a",
    explanation: "Los importes y condiciones tarifarias pueden cambiar. Debe identificarse la publicación oficial, el ámbito y su fecha de vigencia.",
    sourceLabel: "Metodología de verificación tarifaria · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-fare-002",
    categoryId: "tarifas",
    categoryLabel: "Tarifas",
    difficulty: "intermedia",
    prompt: "Una tabla de tarifas tiene una fecha de entrada en vigor anterior a la última actualización localizada. ¿Qué debe hacer el preparador?",
    options: [
      { id: "a", text: "Mantener la tabla antigua para no cambiar los apuntes." },
      { id: "b", text: "Actualizarla sin conservar el documento anterior ni registrar el cambio." },
      { id: "c", text: "Verificar qué publicación está vigente, registrar la versión y revisar las preguntas afectadas." },
      { id: "d", text: "Eliminar toda la materia de tarifas." },
    ],
    correctOptionId: "c",
    explanation: "El contenido debe tener versionado y trazabilidad. También hay que revisar las lecciones y preguntas dependientes de la tarifa modificada.",
    sourceLabel: "Control de versiones de contenidos · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-fare-003",
    categoryId: "tarifas",
    categoryLabel: "Tarifas",
    difficulty: "básica",
    prompt: "¿Qué información mínima debería acompañar a una cifra tarifaria en un material de estudio?",
    options: [
      { id: "a", text: "Solo la cifra, sin contexto." },
      { id: "b", text: "La fuente, el ámbito al que corresponde y la fecha de vigencia." },
      { id: "c", text: "El nombre de quien redactó el apunte." },
      { id: "d", text: "Una referencia genérica a internet." },
    ],
    correctOptionId: "b",
    explanation: "La fuente, el ámbito y la vigencia permiten verificar que la cifra se aplica al supuesto estudiado.",
    sourceLabel: "Criterio editorial de TaxiPrep · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-access-001",
    categoryId: "accesibilidad",
    categoryLabel: "Accesibilidad",
    difficulty: "básica",
    prompt: "Al ofrecer ayuda a una persona con movilidad reducida, ¿cuál es una actuación respetuosa?",
    options: [
      { id: "a", text: "Mover sus ayudas técnicas sin preguntar para ahorrar tiempo." },
      { id: "b", text: "Preguntar si necesita ayuda y cómo prefiere recibirla." },
      { id: "c", text: "Hablar siempre con la persona que la acompaña." },
      { id: "d", text: "Dar por hecho que todas las personas necesitan la misma asistencia." },
    ],
    correctOptionId: "b",
    explanation: "La ayuda debe ofrecerse sin imponerla. Preguntar permite respetar la autonomía y las preferencias de cada persona.",
    sourceLabel: "Principio general de atención accesible · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-access-002",
    categoryId: "accesibilidad",
    categoryLabel: "Accesibilidad",
    difficulty: "básica",
    prompt: "Para facilitar la comunicación con una persona que tiene dificultades auditivas, ¿qué es adecuado?",
    options: [
      { id: "a", text: "Gritar desde otra habitación." },
      { id: "b", text: "Evitar cualquier comunicación directa." },
      { id: "c", text: "Situarse de frente, vocalizar con naturalidad y confirmar qué forma de comunicación prefiere." },
      { id: "d", text: "Hablar exclusivamente con su acompañante." },
    ],
    correctOptionId: "c",
    explanation: "La comunicación debe adaptarse a la persona. Hablar de frente y preguntar por sus preferencias facilita la interacción sin presuponer necesidades.",
    sourceLabel: "Principio general de comunicación accesible · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
  {
    id: "demo-access-003",
    categoryId: "accesibilidad",
    categoryLabel: "Accesibilidad",
    difficulty: "intermedia",
    prompt: "¿Qué enfoque debe guiar la atención a pasajeros con distintas necesidades de accesibilidad?",
    options: [
      { id: "a", text: "Aplicar exactamente la misma ayuda a todas las personas." },
      { id: "b", text: "Evitar preguntar para no incomodar." },
      { id: "c", text: "Priorizar la rapidez aunque se ignore la preferencia del pasajero." },
      { id: "d", text: "Respetar la autonomía, preguntar y adaptar la asistencia a la necesidad concreta." },
    ],
    correctOptionId: "d",
    explanation: "La atención accesible parte de la persona, no de suposiciones. La asistencia debe ser adecuada y respetar su autonomía.",
    sourceLabel: "Principio general de atención accesible · pregunta sintética de demostración",
    notice: DEMO_NOTICE,
  },
];

export function toPublicDemoQuestion(question: DemoQuestion): PublicDemoQuestion {
  // Se construye explícitamente el objeto público para evitar filtrar la respuesta correcta.
  return {
    id: question.id,
    categoryId: question.categoryId,
    categoryLabel: question.categoryLabel,
    difficulty: question.difficulty,
    prompt: question.prompt,
    options: question.options,
    sourceLabel: question.sourceLabel,
    notice: question.notice,
  };
}

export function getDemoQuestion(questionId: string): DemoQuestion | undefined {
  return DEMO_QUESTIONS.find((question) => question.id === questionId);
}
