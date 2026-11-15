-- Run after 0002_security_hardening.sql. Read-only verification.

-- A. Table-level grants for anon/authenticated.
SELECT
  table_name,
  grantee,
  STRING_AGG(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.table_privileges
WHERE table_schema = 'public'
  AND grantee IN ('anon', 'authenticated')
GROUP BY table_name, grantee
ORDER BY table_name, grantee;

-- B. Column-level grants intentionally used by profiles/progress/support.
SELECT
  table_name,
  grantee,
  column_name,
  STRING_AGG(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.column_privileges
WHERE table_schema = 'public'
  AND grantee IN ('anon', 'authenticated')
GROUP BY table_name, grantee, column_name
ORDER BY table_name, grantee, column_name;

-- C. Check answer-review policy.
SELECT tablename, policyname, roles, cmd, qual
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename = 'exam_attempt_answers'
ORDER BY policyname;

-- D. Check default privileges for anon/authenticated in public/private.
SELECT
  n.nspname AS schema_name,
  CASE d.defaclobjtype
    WHEN 'r' THEN 'tables'
    WHEN 'S' THEN 'sequences'
    WHEN 'f' THEN 'functions'
  END AS object_type,
  CASE WHEN a.grantee = 0 THEN 'PUBLIC'
       ELSE (SELECT rolname FROM pg_roles WHERE oid = a.grantee)
  END AS grantee,
  a.privilege_type
FROM pg_default_acl d
JOIN pg_namespace n ON n.oid = d.defaclnamespace
CROSS JOIN LATERAL aclexplode(d.defaclacl) a
WHERE n.nspname IN ('public', 'private')
  AND (
    a.grantee = 0
    OR a.grantee IN ('anon'::regrole, 'authenticated'::regrole)
  )
ORDER BY schema_name, object_type, grantee, privilege_type;

-- E. Check remaining direct execute grants on functions in public/private.
SELECT
  n.nspname AS schema_name,
  p.proname AS function_name,
  CASE WHEN a.grantee = 0 THEN 'PUBLIC'
       ELSE (SELECT rolname FROM pg_roles WHERE oid = a.grantee)
  END AS grantee,
  a.privilege_type
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
CROSS JOIN LATERAL aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) a
WHERE n.nspname IN ('public', 'private')
  AND a.privilege_type = 'EXECUTE'
  AND (
    a.grantee = 0
    OR a.grantee IN ('anon'::regrole, 'authenticated'::regrole)
  )
ORDER BY schema_name, function_name, grantee;
