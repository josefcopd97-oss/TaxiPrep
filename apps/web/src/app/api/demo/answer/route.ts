import { NextResponse } from "next/server";
import { getDemoQuestion } from "@/lib/demo-question-bank";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

type AnswerRequest = {
  questionId?: unknown;
  selectedOptionId?: unknown;
};

const UUID_PATTERN = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Practice correction. Local legacy demo IDs use the original bank; UUIDs use PostgreSQL. */
export async function POST(request: Request) {
  let body: AnswerRequest;

  try {
    body = (await request.json()) as AnswerRequest;
  } catch {
    return NextResponse.json({ error: "El cuerpo de la petición no es JSON válido." }, { status: 400 });
  }

  if (typeof body.questionId !== "string" || typeof body.selectedOptionId !== "string") {
    return NextResponse.json({ error: "Faltan los identificadores de pregunta o respuesta." }, { status: 400 });
  }

  // Preserve the original local demonstration path exactly.
  if (body.questionId.startsWith("demo-")) {
    const question = getDemoQuestion(body.questionId);
    if (!question) {
      return NextResponse.json({ error: "La pregunta no existe en el banco de demostración." }, { status: 404 });
    }

    const selectedOption = question.options.find((option) => option.id === body.selectedOptionId);
    if (!selectedOption) {
      return NextResponse.json({ error: "La opción seleccionada no pertenece a esta pregunta." }, { status: 400 });
    }

    const correctOption = question.options.find((option) => option.id === question.correctOptionId);
    if (!correctOption) {
      return NextResponse.json({ error: "La pregunta de demostración está mal configurada." }, { status: 500 });
    }

    return NextResponse.json({
      demo: true,
      dataSource: "demo",
      questionId: question.id,
      selectedOptionId: selectedOption.id,
      isCorrect: selectedOption.id === question.correctOptionId,
      correctOption: { id: correctOption.id, text: correctOption.text },
      explanation: question.explanation,
      sourceLabel: question.sourceLabel,
      notice: question.notice,
    });
  }

  if (!UUID_PATTERN.test(body.questionId) || !UUID_PATTERN.test(body.selectedOptionId)) {
    return NextResponse.json({ error: "Los identificadores de la pregunta o respuesta no son válidos." }, { status: 400 });
  }

  try {
    // Validate the cookie session with Supabase Auth. Never accept a user id
    // from the request body; the server derives it from this verified session.
    const sessionClient = await createClient();
    const { data: authData } = await sessionClient.auth.getUser();
    const verifiedUserId = authData.user?.id ?? null;

    // This separate client uses a server-only secret key. It must not share the
    // user's cookie session, otherwise its Authorization header could change.
    const admin = createAdminClient();
    const { data, error } = await admin.rpc("grade_question_batch", {
      p_submissions: [{ questionId: body.questionId, selectedOptionId: body.selectedOptionId }],
      p_verified_user_id: verifiedUserId,
    });

    if (error) {
      console.error("[TaxiPrep] Database grading rejected:", error.code, error.message);
      const status = error.code === "42501" ? 403 : error.code === "22023" ? 400 : 500;
      return NextResponse.json(
        { error: status === 403 ? "No tienes acceso a esta pregunta." : "No se ha podido corregir la respuesta." },
        { status },
      );
    }

    const detail = Array.isArray(data) ? data[0] : null;
    if (!detail || detail.isAnswered !== true || !detail.correctOption) {
      return NextResponse.json({ error: "La respuesta no ha podido verificarse." }, { status: 500 });
    }

    return NextResponse.json({
      demo: Boolean(detail.demo),
      dataSource: "database",
      questionId: detail.questionId,
      selectedOptionId: detail.selectedOption.id,
      isCorrect: detail.isCorrect,
      correctOption: detail.correctOption,
      explanation: detail.explanation,
      sourceLabel: detail.sourceLabel,
      notice: detail.notice,
    });
  } catch (error) {
    console.error("[TaxiPrep] Unexpected database grading error:", error);
    return NextResponse.json({ error: "No se ha podido corregir la respuesta. Comprueba la configuración segura del servidor." }, { status: 503 });
  }
}
