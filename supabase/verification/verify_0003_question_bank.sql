-- Read-only verification for TaxiPrep migration 0003 and optional demo seed.

-- A. Counts by course version and category.
SELECT
  cv.version_code,
  m.category_key,
  COUNT(q.id) AS published_questions,
  COUNT(q.id) FILTER (WHERE q.is_preview) AS preview_questions
FROM public.course_versions cv
JOIN public.modules m ON m.course_version_id = cv.id
LEFT JOIN public.questions q
  ON q.module_id = m.id AND q.status = 'published'
WHERE cv.municipality_id = (
  SELECT id FROM public.municipalities WHERE slug = 'malaga'
)
GROUP BY cv.version_code, m.category_key
ORDER BY cv.version_code, m.category_key;

-- B. No correct answer or explanation column exists in the public question tables.
SELECT table_schema, table_name, column_name
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('questions', 'question_options')
  AND column_name IN ('correct_option_id', 'explanation', 'is_correct', 'points_awarded');

-- C. Correct answer keys remain in the private schema.
SELECT
  has_schema_privilege('anon', 'private', 'USAGE') AS anon_can_use_private_schema,
  has_table_privilege('anon', 'private.question_keys', 'SELECT') AS anon_can_read_answer_keys,
  has_table_privilege('authenticated', 'private.question_keys', 'SELECT') AS authenticated_can_read_answer_keys,
  has_function_privilege('anon', 'public.grade_question_batch(jsonb)', 'EXECUTE') AS anon_can_call_grader,
  has_function_privilege('authenticated', 'public.grade_question_batch(jsonb)', 'EXECUTE') AS authenticated_can_call_grader;

-- D. Confirm function does not expose keys for unanswered questions by inspecting its definition.
SELECT pg_get_functiondef('public.grade_question_batch(jsonb)'::regprocedure) AS grader_definition;


-- E. Safe behavior check: an unanswered preview question must not return the key.
WITH sample_question AS (
  SELECT q.id
  FROM public.questions q
  JOIN public.course_versions cv ON cv.id = q.course_version_id
  WHERE cv.version_code = 'DEMO-ONLY-2026-01'
    AND q.status = 'published'
  ORDER BY q.created_at
  LIMIT 1
), graded AS (
  SELECT public.grade_question_batch(
    jsonb_build_array(
      jsonb_build_object('questionId', id, 'selectedOptionId', NULL)
    )
  ) AS result
  FROM sample_question
)
SELECT
  result -> 0 -> 'correctOption' AS correct_option_must_be_null,
  result -> 0 -> 'explanation' AS explanation_must_be_null
FROM graded;
