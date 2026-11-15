import { NextResponse } from "next/server";
import { DEMO_QUESTIONS, type DemoQuestion } from "@/lib/demo-question-bank";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

type SubmitRequest = {
  answers?: unknown;
  questionIds?: unknown;
};

type AnswerMap = Record<string, string>;
const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function isAnswerMap(value: unknown): value is AnswerMap {
  if (typeof value !== "object" || value === null || Array.isArray(value)) return false;
  return Object.entries(value).every(([questionId, optionId]) =>
    typeof questionId === "string" && typeof optionId === "string",
  );
}

function gradeDemoQuestion(question: DemoQuestion, selectedOptionId: string | undefined) {
  const selectedOption = question.options.find((option) => option.id === selectedOptionId);
  const correctOption = question.options.find((option) => option.id === question.correctOptionId);
  const isAnswered = Boolean(selectedOption);
  const isCorrect = selectedOption?.id === question.correctOptionId;

  return {
    questionId: question.id,
    categoryId: question.categoryId,
    categoryLabel: question.categoryLabel,
    prompt: question.prompt,
    selectedOption: selectedOption ? { id: selectedOption.id, text: selectedOption.text } : null,
    correctOption: correctOption ? { id: correctOption.id, text: correctOption.text } : null,
    isAnswered,
    isCorrect: isAnswered ? isCorrect : null,
    explanation: question.explanation,
    sourceLabel: question.sourceLabel,
    notice: question.notice,
    demo: true,
  };
}

function buildResult(details: any[], demo: boolean, dataSource: "demo" | "database") {
  const answeredCount = details.filter((item) => item.isAnswered).length;
  const correctCount = details.filter((item) => item.isCorrect === true).length;
  const incorrectCount = details.filter((item) => item.isAnswered && item.isCorrect === false).length;
  const unansweredCount = details.length - answeredCount;
  const accuracyPercent = answeredCount === 0 ? 0 : Math.round((correctCount / answeredCount) * 100);

  return {
    demo,
    dataSource,
    questionCount: details.length,
    answeredCount,
    correctCount,
    incorrectCount,
    unansweredCount,
    accuracyPercent,
    completionPercent: Math.round((answeredCount / details.length) * 100),
    scoringNotice: demo
      ? "Resultado didáctico de demostración: porcentaje de aciertos entre las preguntas contestadas. No reproduce ni anticipa el baremo oficial."
      : "Resultado calculado con preguntas publicadas en PostgreSQL. Se muestra el porcentaje de aciertos; todavía no se aplica un baremo oficial de convocatoria.",
    details,
  };
}

/** Final grading for the local demo bank or the PostgreSQL bank. */
export async function POST(request: Request) {
  let body: SubmitRequest;
  try {
    body = (await request.json()) as SubmitRequest;
  } catch {
    return NextResponse.json({ error: "El cuerpo de la petición no es JSON válido." }, { status: 400 });
  }

  const answers = body.answers;
  if (!isAnswerMap(answers)) {
    return NextResponse.json({ error: "El formato de respuestas no es válido." }, { status: 400 });
  }

  if (
    !Array.isArray(body.questionIds) ||
    body.questionIds.length === 0 ||
    body.questionIds.length > 100 ||
    !body.questionIds.every((id): id is string => typeof id === "string")
  ) {
    return NextResponse.json({ error: "La selección de preguntas no es válida." }, { status: 400 });
  }

  const requestedIds = body.questionIds as string[];
  if (new Set(requestedIds).size !== requestedIds.length) {
    return NextResponse.json({ error: "La selección contiene preguntas duplicadas." }, { status: 400 });
  }
  if (Object.keys(answers).some((questionId) => !requestedIds.includes(questionId))) {
    return NextResponse.json({ error: "Se han enviado respuestas fuera de la selección activa." }, { status: 400 });
  }

  const isDemoSelection = requestedIds.every((id) => id.startsWith("demo-"));
  const isDatabaseSelection = requestedIds.every((id) => UUID_PATTERN.test(id));

  if (!isDemoSelection && !isDatabaseSelection) {
    return NextResponse.json({ error: "No se pueden mezclar preguntas de distintas fuentes en una sesión." }, { status: 400 });
  }

  if (isDemoSelection) {
    const allowedQuestions = new Map(DEMO_QUESTIONS.map((question) => [question.id, question]));
    if (requestedIds.some((id) => !allowedQuestions.has(id))) {
      return NextResponse.json({ error: "La selección contiene preguntas desconocidas." }, { status: 400 });
    }

    const selectedQuestions = requestedIds.map((id) => allowedQuestions.get(id)!);
    const allowedSelectedIds = new Set(selectedQuestions.map((question) => question.id));
    if (Object.keys(answers).some((questionId) => !allowedSelectedIds.has(questionId))) {
      return NextResponse.json({ error: "Se han enviado respuestas fuera de la selección activa." }, { status: 400 });
    }

    const details = selectedQuestions.map((question) => gradeDemoQuestion(question, answers[question.id]));
    return NextResponse.json(buildResult(details, true, "demo"));
  }

  try {
    // Validate the cookie session with Supabase Auth. Never trust a user id in
    // the request body. Public preview questions may be graded with null user.
    const sessionClient = await createClient();
    const { data: authData } = await sessionClient.auth.getUser();
    const verifiedUserId = authData.user?.id ?? null;

    const admin = createAdminClient();
    const submissions = requestedIds.map((questionId) => ({
      questionId,
      selectedOptionId: answers[questionId] ?? null,
    }));

    const { data, error } = await admin.rpc("grade_question_batch", {
      p_submissions: submissions,
      p_verified_user_id: verifiedUserId,
    });

    if (error) {
      console.error("[TaxiPrep] Database exam grading rejected:", error.code, error.message);
      const status = error.code === "42501" ? 403 : error.code === "22023" ? 400 : 500;
      return NextResponse.json(
        { error: status === 403 ? "Una o más preguntas no están disponibles para esta cuenta." : "No se ha podido corregir el simulacro." },
        { status },
      );
    }

    if (!Array.isArray(data) || data.length !== requestedIds.length) {
      return NextResponse.json({ error: "El servidor devolvió un resultado incompleto." }, { status: 500 });
    }

    const details = data as any[];
    const isDemo = details.every((item) => item.demo === true);
    return NextResponse.json(buildResult(details, isDemo, "database"));
  } catch (error) {
    console.error("[TaxiPrep] Unexpected database submit error:", error);
    return NextResponse.json({ error: "No se ha podido corregir el simulacro. Comprueba la configuración segura del servidor." }, { status: 503 });
  }
}
