-- TaxiPrep migration 0002: least-privilege hardening for the initial schema.
-- Apply in the Supabase SQL Editor as postgres, after 0001_initial_schema.sql.
-- This migration preserves data and existing course-read policies.
-- It intentionally prevents direct client writes to orders, entitlements,
-- exam attempts, and answer records. Those operations must go through trusted
-- server-side code / RPCs that are designed and reviewed separately.

BEGIN;

DO $$
DECLARE
  required_tables text[] := ARRAY[
    'profiles', 'municipalities', 'course_versions', 'content_sources',
    'modules', 'lessons', 'questions', 'question_options',
    'exam_templates', 'exam_template_modules', 'entitlements', 'orders',
    'order_items', 'lesson_progress', 'exam_attempts',
    'exam_attempt_answers', 'support_requests'
  ];
  missing_tables text[];
  table_name text;
BEGIN
  IF current_user <> 'postgres' THEN
    RAISE EXCEPTION 'Run this migration as postgres. Current role: %', current_user;
  END IF;

  SELECT array_agg(t)
    INTO missing_tables
  FROM unnest(required_tables) AS t
  WHERE to_regclass(format('public.%I', t)) IS NULL;

  IF missing_tables IS NOT NULL THEN
    RAISE EXCEPTION 'Missing expected public tables: %', array_to_string(missing_tables, ', ');
  END IF;

  IF to_regprocedure('private.has_course_access(uuid)') IS NULL THEN
    RAISE EXCEPTION 'Required function private.has_course_access(uuid) was not found.';
  END IF;
END;
$$;

-- 1. Stop broad grants on existing objects.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA public
  FROM anon, authenticated;
REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public
  FROM anon, authenticated;
REVOKE ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA public
  FROM PUBLIC, anon, authenticated;

-- The private schema is not intended for direct client table access.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA private
  FROM PUBLIC, anon, authenticated;
REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA private
  FROM PUBLIC, anon, authenticated;
REVOKE ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA private
  FROM PUBLIC, anon, authenticated;

-- 2. Remove broad defaults for objects created by postgres in public/private.
-- PostgreSQL grants EXECUTE on new functions to PUBLIC by default globally;
-- remove that default for functions created by postgres. Explicit grants are
-- required for any future public RPC function.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL PRIVILEGES ON TABLES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL PRIVILEGES ON SEQUENCES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE EXECUTE ON FUNCTIONS FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres
  REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA private
  REVOKE ALL PRIVILEGES ON TABLES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA private
  REVOKE ALL PRIVILEGES ON SEQUENCES FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA private
  REVOKE EXECUTE ON FUNCTIONS FROM anon, authenticated;

-- 3. Public catalogue and published learning content.
-- RLS policies already restrict these reads to active/published/preview or
-- entitled rows. No client-side content writes are granted.
GRANT SELECT ON TABLE
  public.municipalities,
  public.course_versions,
  public.content_sources,
  public.modules,
  public.lessons,
  public.questions,
  public.question_options
TO anon, authenticated;

-- Published exam templates are available only to authenticated entitled users;
-- their existing RLS policies enforce the entitlement and publication checks.
GRANT SELECT ON TABLE
  public.exam_templates,
  public.exam_template_modules
TO authenticated;

-- 4. Student-owned data.
GRANT SELECT ON TABLE public.profiles TO authenticated;
GRANT UPDATE (display_name) ON TABLE public.profiles TO authenticated;

GRANT SELECT ON TABLE public.entitlements TO authenticated;
GRANT SELECT ON TABLE public.orders TO authenticated;
GRANT SELECT ON TABLE public.order_items TO authenticated;
GRANT SELECT ON TABLE public.exam_attempts TO authenticated;

-- Students can maintain only their own progress rows, subject to existing RLS.
-- The user_id and lesson_id fields cannot be changed after insertion.
GRANT SELECT ON TABLE public.lesson_progress TO authenticated;
GRANT INSERT (user_id, lesson_id, status, progress_percent, completed_at)
  ON TABLE public.lesson_progress TO authenticated;
GRANT UPDATE (status, progress_percent, completed_at)
  ON TABLE public.lesson_progress TO authenticated;

-- A student can create a support request, but cannot set its status/resolution.
GRANT SELECT ON TABLE public.support_requests TO authenticated;
GRANT INSERT (user_id, request_type, subject, message)
  ON TABLE public.support_requests TO authenticated;

-- 5. Answer review is only available after the trusted grader marks an attempt
-- as 'graded'. This prevents a student reading is_correct/points_awarded while
-- the attempt is still in progress or merely submitted.
DROP POLICY IF EXISTS exam_attempt_answers_read_own
  ON public.exam_attempt_answers;
DROP POLICY IF EXISTS exam_attempt_answers_read_after_graded
  ON public.exam_attempt_answers;
CREATE POLICY exam_attempt_answers_read_after_graded
  ON public.exam_attempt_answers
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.exam_attempts a
      WHERE a.id = exam_attempt_answers.attempt_id
        AND a.user_id = (SELECT auth.uid())
        AND a.status = 'graded'
    )
  );
GRANT SELECT ON TABLE public.exam_attempt_answers TO authenticated;

-- 6. Keep only the helper required by the existing RLS policies callable by
-- anon/authenticated. This SECURITY DEFINER function scopes access to auth.uid().
GRANT USAGE ON SCHEMA private TO anon, authenticated;
GRANT EXECUTE ON FUNCTION private.has_course_access(uuid)
  TO anon, authenticated;

COMMIT;

-- Expected behavior after commit:
-- * anon: SELECT only on public municipalities/course_versions/content_sources/
--   modules/lessons/questions/question_options, filtered by RLS.
-- * authenticated: same catalogue reads plus permitted own-data reads and
--   narrowly scoped progress/support/profile writes.
-- * no direct client writes to content, orders, entitlements, or exam results.
-- * exam_attempt_answers readable only after the owning attempt is graded.
-- * service_role privileges are not changed by this migration.
