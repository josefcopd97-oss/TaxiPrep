import { NextResponse } from "next/server";
import {
  DEMO_CATEGORIES,
  DEMO_EXAM_CONFIG,
  DEMO_QUESTIONS,
  toPublicDemoQuestion,
} from "@/lib/demo-question-bank";
import { createClient } from "@/lib/supabase/server";

export const dynamic = "force-dynamic";

const CATEGORY_LABELS = new Map<string, string>(
  DEMO_CATEGORIES.map((category) => [category.id, category.label]),
);

const DB_NOTICE =
  "Banco cargado desde PostgreSQL. Solo se muestran preguntas publicadas, revisadas y vinculadas a una fuente activa con derechos revisados.";
const DB_DEMO_NOTICE =
  "Banco sintético de demostración cargado desde PostgreSQL. No es material oficial ni debe utilizarse para preparar el examen real.";

type Relation<T> = T | T[] | null | undefined;

type DbModule = {
  id: string;
  title: string;
  category_key: string | null;
  status: string;
  course_version_id: string;
};
type DbMunicipality = { slug: string; name: string };
type DbCourseVersion = {
  id: string;
  version_code: string;
  municipality: Relation<DbMunicipality>;
};
type DbOption = {
  id: string;
  option_key: string;
  option_text: string;
  sort_order: number;
};
type DbSource = {
  title: string;
  issuing_body: string;
  document_version: string | null;
  updated_on: string | null;
  status: string;
  rights_status: string;
};
type DbQuestion = {
  id: string;
  prompt: string;
  difficulty: number;
  course_version_id: string;
  valid_from: string | null;
  valid_until: string | null;
  reference_label: string | null;
  reviewer_id: string | null;
  reviewed_at: string | null;
  module: Relation<DbModule>;
  course_version: Relation<DbCourseVersion>;
  options: DbOption[] | null;
  source: Relation<DbSource>;
};

function one<T>(relation: Relation<T>): T | null {
  if (Array.isArray(relation)) return relation[0] ?? null;
  return relation ?? null;
}

function sourceLabel(source: DbSource | null, referenceLabel: string | null): string {
  if (
    source &&
    source.status === "active" &&
    ["public_reference_only", "permission_confirmed", "original_content"].includes(source.rights_status)
  ) {
    return [source.title, source.issuing_body, source.document_version, source.updated_on]
      .filter(Boolean)
      .join(" · ");
  }
  return referenceLabel?.trim() || "Fuente documental pendiente de asociar";
}

function fallbackResponse(notice: string) {
  return NextResponse.json({
    demo: true,
    dataSource: "demo",
    notice,
    examConfig: DEMO_EXAM_CONFIG,
    categories: DEMO_CATEGORIES,
    questions: DEMO_QUESTIONS.map((question) => ({
      ...toPublicDemoQuestion(question),
      demo: true,
    })),
  });
}

export async function GET() {
  try {
    const supabase = await createClient();
    const { data, error } = await supabase
      .from("questions")
      .select(`
        id,
        prompt,
        difficulty,
        course_version_id,
        valid_from,
        valid_until,
        reference_label,
        reviewer_id,
        reviewed_at,
        module:modules!inner(id, title, category_key, status, course_version_id),
        course_version:course_versions!inner(
          id,
          version_code,
          municipality:municipalities!inner(slug, name)
        ),
        options:question_options(id, option_key, option_text, sort_order),
        source:content_sources(title, issuing_body, document_version, updated_on, status, rights_status)
      `)
      .eq("status", "published")
      .order("created_at", { ascending: true })
      .limit(200);

    if (error) {
      console.error("[TaxiPrep] Error loading database question bank:", error.code, error.message);
      return NextResponse.json(
        { error: "No se ha podido consultar el banco de preguntas de Supabase. Comprueba que la migración 0003 está aplicada." },
        { status: 503 },
      );
    }

    const rows = (data ?? []) as unknown as DbQuestion[];
    const mapped = rows.flatMap((row) => {
      const module = one(row.module);
      const courseVersion = one(row.course_version);
      const municipality = one(courseVersion?.municipality);
      const source = one(row.source);
      const categoryId = module?.category_key;
      const categoryLabel = categoryId ? CATEGORY_LABELS.get(categoryId) : undefined;
      const options = Array.isArray(row.options)
        ? [...row.options]
            .sort((a, b) => a.sort_order - b.sort_order)
            .map((option) => ({ id: option.id, text: option.option_text }))
        : [];

      if (
        !module ||
        module.status !== "published" ||
        !courseVersion ||
        module.course_version_id !== row.course_version_id ||
        courseVersion.id !== row.course_version_id ||
        municipality?.slug !== "malaga" ||
        (row.valid_from !== null && row.valid_from > new Date().toISOString().slice(0, 10)) ||
        (row.valid_until !== null && row.valid_until < new Date().toISOString().slice(0, 10)) ||
        !categoryId ||
        !categoryLabel ||
        options.length !== 4
      ) {
        return [];
      }

      const isDemo = courseVersion.version_code.startsWith("DEMO-");
      if (
        !isDemo &&
        (!row.reviewer_id || !row.reviewed_at || !source || source.status !== "active" ||
          !["public_reference_only", "permission_confirmed", "original_content"].includes(source.rights_status))
      ) {
        return [];
      }
      const difficulty = Number(row.difficulty);

      return [{
        id: row.id,
        categoryId,
        categoryLabel,
        difficulty: difficulty <= 2 ? "básica" : difficulty <= 4 ? "intermedia" : "avanzada",
        prompt: row.prompt,
        options,
        sourceLabel: sourceLabel(source, row.reference_label),
        notice: isDemo ? DB_DEMO_NOTICE : DB_NOTICE,
        demo: isDemo,
      }];
    });

    if (mapped.length === 0) {
      return fallbackResponse(
        "Supabase está conectado, pero todavía no hay preguntas publicadas y accesibles para Málaga. Se muestra el banco sintético local de demostración.",
      );
    }

    // Do not mix temporary demo questions with published course content.
    const publishedContent = mapped.filter((question) => !question.demo);
    const selectedQuestions = publishedContent.length > 0 ? publishedContent : mapped;
    const isDemo = publishedContent.length === 0;
    const categories = DEMO_CATEGORIES.filter((category) =>
      selectedQuestions.some((question) => question.categoryId === category.id),
    );

    return NextResponse.json({
      demo: isDemo,
      dataSource: "database",
      notice: isDemo ? DB_DEMO_NOTICE : DB_NOTICE,
      examConfig: {
        title: isDemo ? "Banco de demostración almacenado en Supabase" : "Sesión de práctica TaxiPrep",
        questionCount: selectedQuestions.length,
        durationSeconds: Math.min(60 * 60, Math.max(60, selectedQuestions.length * 60)),
        scoring: "Porcentaje de aciertos sobre las preguntas contestadas. No se aplica un baremo municipal.",
        isOfficial: false,
      },
      categories,
      questions: selectedQuestions,
    });
  } catch (error) {
    console.error("[TaxiPrep] Unexpected question-bank error:", error);
    return NextResponse.json(
      { error: "No se ha podido cargar el banco de preguntas. Revisa la configuración de Supabase y vuelve a intentarlo." },
      { status: 503 },
    );
  }
}
