# TaxiPrep — Grader hardening patch 0004

This patch moves the answer-key grading RPC behind a server-only boundary.

## Why

The previous `public.grade_question_batch(jsonb)` was executable by `anon` and
`authenticated`. Because it returned the correct option for a submitted choice,
a direct caller could enumerate options without using the UI.

## Contents

- `supabase/migrations/0004_grader_server_only.sql`: drops the old public RPC
  and creates a two-argument RPC callable only by `service_role`.
- `apps/web/src/lib/supabase/admin.ts`: server-only Supabase client using
  `SUPABASE_SECRET_KEY`.
- Updated `/api/demo/answer` and `/api/demo/submit` handlers: verify the signed-in
  user via `auth.getUser()` and call the grader with a server-side secret client.
- `supabase/verification/verify_0004_grader_server_only.sql`: read-only checks.
- `PATCH-INSTRUCTIONS.txt`: Spanish installation guide.

## Key handling

`SUPABASE_SECRET_KEY` must be a new Supabase Secret API key (`sb_secret_...`) and
must exist only in `apps/web/.env.local` on the server. It must never be exposed
in a `NEXT_PUBLIC_` variable, browser bundle, mobile app, source control, or chat.

## Limitations

This patch does not persist attempts in `exam_attempts`. The practice grader still
returns feedback after each answer by design. Add rate limiting, durable exam
sessions, ownership checks and one-time finalization before using this as a
high-stakes exam assessment system.
