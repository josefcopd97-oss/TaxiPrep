-- TaxiPrep migration 0003: database-backed question bank and secure grading RPC.
-- Apply after 0001_initial_schema.sql and 0002_security_hardening.sql.
-- Additive migration: preserves existing questions, demo routes and student data.

BEGIN;

ALTER TABLE public.modules
  ADD COLUMN IF NOT EXISTS category_key text;

ALTER TABLE public.questions
  ADD COLUMN IF NOT EXISTS reference_label text;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'modules_category_key_check'
      AND conrelid = 'public.modules'::regclass
  ) THEN
    ALTER TABLE public.modules
      ADD CONSTRAINT modules_category_key_check
      CHECK (
        category_key IS NULL OR category_key IN (
          'callejero-itinerarios',
          'normativa',
          'tarifas',
          'accesibilidad'
        )
      );
  END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS questions_published_course_module_idx
  ON public.questions (course_version_id, module_id, created_at)
  WHERE status = 'published';

COMMENT ON COLUMN public.modules.category_key IS
  'Taxiprep category identifier used by the question bank API.';
COMMENT ON COLUMN public.questions.reference_label IS
  'Optional editorial reference label shown when no linked content_sources row exists; it is not a substitute for an official source.';

-- One server-side RPC grades one or more submitted questions. Correct answers
-- remain in private.question_keys and are returned only for questions with a
-- submitted option. Unanswered questions never disclose the answer key.
-- Non-demo questions additionally require a recorded reviewer and an active,
-- rights-reviewed content source.
CREATE OR REPLACE FUNCTION public.grade_question_batch(p_submissions jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_item jsonb;
  v_question_id uuid;
  v_selected_option_id uuid;
  v_question record;
  v_selected_option_text text;
  v_correct_option_id uuid;
  v_correct_option_text text;
  v_explanation text;
  v_is_correct boolean;
  v_detail jsonb;
  v_results jsonb := '[]'::jsonb;
  v_seen_ids uuid[] := ARRAY[]::uuid[];
BEGIN
  IF p_submissions IS NULL OR jsonb_typeof(p_submissions) <> 'array' THEN
    RAISE EXCEPTION 'SUBMISSIONS_MUST_BE_ARRAY' USING ERRCODE = '22023';
  END IF;

  IF jsonb_array_length(p_submissions) < 1 OR jsonb_array_length(p_submissions) > 100 THEN
    RAISE EXCEPTION 'SUBMISSION_COUNT_OUT_OF_RANGE' USING ERRCODE = '22023';
  END IF;

  FOR v_item IN
    SELECT value FROM jsonb_array_elements(p_submissions) AS item(value)
  LOOP
    IF jsonb_typeof(v_item) <> 'object'
       OR COALESCE(v_item ->> 'questionId', '') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
    THEN
      RAISE EXCEPTION 'INVALID_QUESTION_ID' USING ERRCODE = '22023';
    END IF;

    v_question_id := (v_item ->> 'questionId')::uuid;

    IF v_question_id = ANY(v_seen_ids) THEN
      RAISE EXCEPTION 'DUPLICATE_QUESTION_ID' USING ERRCODE = '22023';
    END IF;
    v_seen_ids := array_append(v_seen_ids, v_question_id);

    IF v_item ? 'selectedOptionId'
       AND jsonb_typeof(v_item -> 'selectedOptionId') NOT IN ('string', 'null')
    THEN
      RAISE EXCEPTION 'INVALID_SELECTED_OPTION_ID' USING ERRCODE = '22023';
    END IF;

    IF NULLIF(v_item ->> 'selectedOptionId', '') IS NOT NULL THEN
      IF (v_item ->> 'selectedOptionId') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
        RAISE EXCEPTION 'INVALID_SELECTED_OPTION_ID' USING ERRCODE = '22023';
      END IF;
      v_selected_option_id := (v_item ->> 'selectedOptionId')::uuid;
    ELSE
      v_selected_option_id := NULL;
    END IF;

    -- This explicitly repeats the visibility rules because SECURITY DEFINER
    -- bypasses RLS. It is limited to published course data in active
    -- municipalities and preview questions or a valid entitlement.
    SELECT
      q.id,
      q.prompt,
      q.difficulty,
      q.course_version_id,
      m.category_key,
      CASE m.category_key
        WHEN 'callejero-itinerarios' THEN 'Callejero e itinerarios'
        WHEN 'normativa' THEN 'Normativa'
        WHEN 'tarifas' THEN 'Tarifas'
        WHEN 'accesibilidad' THEN 'Accesibilidad'
      END AS category_title,
      cv.version_code,
      COALESCE(
        NULLIF(btrim(concat_ws(' · ', cs.title, cs.issuing_body, cs.document_version)), ''),
        NULLIF(btrim(q.reference_label), ''),
        'Fuente no asociada en la ficha de la pregunta'
      ) AS source_label
    INTO v_question
    FROM public.questions q
    JOIN public.modules m
      ON m.id = q.module_id
     AND m.course_version_id = q.course_version_id
    JOIN public.course_versions cv
      ON cv.id = q.course_version_id
    JOIN public.municipalities mu
      ON mu.id = cv.municipality_id
    LEFT JOIN public.content_sources cs
      ON cs.id = q.source_id
     AND cs.course_version_id = q.course_version_id
     AND cs.status = 'active'
    WHERE q.id = v_question_id
      AND q.status = 'published'
      AND m.status = 'published'
      AND cv.status = 'published'
      AND mu.is_active = true
      AND m.category_key IS NOT NULL
      AND (q.valid_from IS NULL OR q.valid_from <= CURRENT_DATE)
      AND (q.valid_until IS NULL OR q.valid_until >= CURRENT_DATE)
      AND (
        q.is_preview = true
        OR private.has_course_access(q.course_version_id)
      )
      AND (
        cv.version_code LIKE 'DEMO-%'
        OR (
          q.reviewer_id IS NOT NULL
          AND q.reviewed_at IS NOT NULL
          AND q.source_id IS NOT NULL
          AND EXISTS (
            SELECT 1
            FROM public.content_sources verified_source
            WHERE verified_source.id = q.source_id
              AND verified_source.status = 'active'
              AND verified_source.rights_status IN (
                'public_reference_only', 'permission_confirmed', 'original_content'
              )
          )
        )
      );

    IF NOT FOUND THEN
      RAISE EXCEPTION 'QUESTION_NOT_AVAILABLE' USING ERRCODE = '42501';
    END IF;

    v_is_correct := NULL;

    IF v_selected_option_id IS NOT NULL THEN
      SELECT qo.option_text
      INTO v_selected_option_text
      FROM public.question_options qo
      WHERE qo.id = v_selected_option_id
        AND qo.question_id = v_question_id;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'OPTION_DOES_NOT_BELONG_TO_QUESTION' USING ERRCODE = '22023';
      END IF;

      SELECT
        qk.correct_option_id,
        correct_option.option_text,
        qk.explanation
      INTO v_correct_option_id, v_correct_option_text, v_explanation
      FROM private.question_keys qk
      JOIN public.question_options correct_option
        ON correct_option.id = qk.correct_option_id
       AND correct_option.question_id = qk.question_id
      WHERE qk.question_id = v_question_id;

      IF NOT FOUND THEN
        RAISE EXCEPTION 'QUESTION_KEY_NOT_CONFIGURED' USING ERRCODE = 'P0002';
      END IF;

      v_is_correct := (v_selected_option_id = v_correct_option_id);
    END IF;

    v_detail := jsonb_build_object(
      'questionId', v_question.id,
      'categoryId', v_question.category_key,
      'categoryLabel', v_question.category_title,
      'prompt', v_question.prompt,
      'selectedOption', CASE
        WHEN v_selected_option_id IS NULL THEN NULL
        ELSE jsonb_build_object('id', v_selected_option_id, 'text', v_selected_option_text)
      END,
      'correctOption', CASE
        WHEN v_selected_option_id IS NULL THEN NULL
        ELSE jsonb_build_object('id', v_correct_option_id, 'text', v_correct_option_text)
      END,
      'isAnswered', (v_selected_option_id IS NOT NULL),
      'isCorrect', v_is_correct,
      'explanation', CASE WHEN v_selected_option_id IS NULL THEN NULL ELSE v_explanation END,
      'sourceLabel', v_question.source_label,
      'notice', CASE
        WHEN v_question.version_code LIKE 'DEMO-%'
          THEN 'Pregunta sintética de demostración almacenada en Supabase. No es material oficial.'
        ELSE 'Pregunta publicada en TaxiPrep. Comprueba su fuente y vigencia antes de utilizarla en formación comercial.'
      END,
      'demo', (v_question.version_code LIKE 'DEMO-%')
    );

    v_results := v_results || jsonb_build_array(v_detail);
  END LOOP;

  RETURN v_results;
END;
$function$;

REVOKE ALL ON FUNCTION public.grade_question_batch(jsonb)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.grade_question_batch(jsonb)
  TO anon, authenticated;

COMMENT ON FUNCTION public.grade_question_batch(jsonb) IS
  'Grades submitted options for visible, published questions. Correct keys remain in private.question_keys; unanswered questions do not return the key.';

NOTIFY pgrst, 'reload schema';

COMMIT;
