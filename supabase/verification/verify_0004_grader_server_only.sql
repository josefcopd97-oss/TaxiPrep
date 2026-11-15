-- Read-only verification for migration 0004.
SELECT
  'old_public_grader_removed' AS check_name,
  to_regprocedure('public.grade_question_batch(jsonb)') IS NULL AS passed
UNION ALL
SELECT
  'anon_cannot_execute_grader',
  NOT has_function_privilege('anon', 'public.grade_question_batch(jsonb,uuid)', 'EXECUTE')
UNION ALL
SELECT
  'authenticated_cannot_execute_grader',
  NOT has_function_privilege('authenticated', 'public.grade_question_batch(jsonb,uuid)', 'EXECUTE')
UNION ALL
SELECT
  'service_role_can_execute_grader',
  has_function_privilege('service_role', 'public.grade_question_batch(jsonb,uuid)', 'EXECUTE')
UNION ALL
SELECT
  'helper_still_usable_by_rls_roles',
  has_function_privilege('anon', 'private.has_course_access(uuid)', 'EXECUTE')
  AND has_function_privilege('authenticated', 'private.has_course_access(uuid)', 'EXECUTE')
UNION ALL
SELECT
  'answer_keys_not_directly_readable',
  NOT has_table_privilege('anon', 'private.question_keys', 'SELECT')
  AND NOT has_table_privilege('authenticated', 'private.question_keys', 'SELECT');

-- Inspect the new function's execution settings.
SELECT
  p.prosecdef AS security_definer,
  p.proconfig AS function_config,
  pg_get_function_identity_arguments(p.oid) AS arguments
FROM pg_proc p
WHERE p.oid = 'public.grade_question_batch(jsonb,uuid)'::regprocedure;
