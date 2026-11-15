-- TaxiPrep: initial schema (foundation, not production-certified)
-- Apply only to a fresh Supabase project after review.

create extension if not exists pgcrypto;
create schema if not exists private;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', new.email))
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

create table if not exists public.municipalities (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name text not null,
  region text not null,
  country_code char(2) not null default 'ES',
  is_active boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.course_versions (
  id uuid primary key default gen_random_uuid(),
  municipality_id uuid not null references public.municipalities(id),
  version_code text not null,
  title text not null,
  status text not null default 'draft' check (status in ('draft','review','published','retired')),
  effective_from date,
  effective_until date,
  notes text,
  created_at timestamptz not null default now(),
  published_at timestamptz,
  unique (municipality_id, version_code),
  check (effective_until is null or effective_from is null or effective_until >= effective_from)
);

create table if not exists public.content_sources (
  id uuid primary key default gen_random_uuid(),
  course_version_id uuid not null references public.course_versions(id) on delete cascade,
  title text not null,
  issuing_body text not null,
  source_url text not null,
  document_version text,
  published_on date,
  updated_on date,
  retrieved_at timestamptz not null default now(),
  sha256 text,
  rights_status text not null default 'pending' check (rights_status in ('pending','public_reference_only','permission_confirmed','original_content','restricted','unknown')),
  status text not null default 'active' check (status in ('active','superseded','withdrawn')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.modules (
  id uuid primary key default gen_random_uuid(),
  course_version_id uuid not null references public.course_versions(id) on delete cascade,
  slug text not null,
  title text not null,
  description text,
  sort_order integer not null default 0,
  is_preview boolean not null default false,
  status text not null default 'draft' check (status in ('draft','review','published','retired')),
  created_at timestamptz not null default now(),
  unique (course_version_id, slug)
);

create table if not exists public.lessons (
  id uuid primary key default gen_random_uuid(),
  module_id uuid not null references public.modules(id) on delete cascade,
  slug text not null,
  title text not null,
  content_markdown text not null default '',
  estimated_minutes integer not null default 5 check (estimated_minutes > 0),
  sort_order integer not null default 0,
  is_preview boolean not null default false,
  status text not null default 'draft' check (status in ('draft','review','published','retired')),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (module_id, slug)
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  course_version_id uuid not null references public.course_versions(id) on delete cascade,
  module_id uuid not null references public.modules(id) on delete cascade,
  source_id uuid references public.content_sources(id) on delete set null,
  question_type text not null default 'single_choice' check (question_type in ('single_choice')),
  prompt text not null,
  difficulty smallint not null default 2 check (difficulty between 1 and 5),
  is_preview boolean not null default false,
  status text not null default 'draft' check (status in ('draft','review','approved','published','retired')),
  author_id uuid references auth.users(id) on delete set null,
  reviewer_id uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  valid_from date,
  valid_until date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (valid_until is null or valid_from is null or valid_until >= valid_from)
);

create table if not exists public.question_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  option_key char(1) not null check (option_key in ('A','B','C','D')),
  option_text text not null,
  sort_order smallint not null,
  unique (question_id, option_key),
  unique (question_id, sort_order)
);

-- Correct answers and explanations are deliberately outside the exposed public schema.
create table if not exists private.question_keys (
  question_id uuid primary key references public.questions(id) on delete cascade,
  correct_option_id uuid not null references public.question_options(id) on delete cascade,
  explanation text not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.exam_templates (
  id uuid primary key default gen_random_uuid(),
  course_version_id uuid not null references public.course_versions(id) on delete cascade,
  slug text not null,
  title text not null,
  exam_kind text not null check (exam_kind in ('diagnostic','practice','mock','historical_reference')),
  duration_seconds integer check (duration_seconds is null or duration_seconds > 0),
  question_count integer check (question_count is null or question_count > 0),
  scoring_config jsonb not null default '{}'::jsonb,
  selection_config jsonb not null default '{}'::jsonb,
  status text not null default 'draft' check (status in ('draft','review','published','retired')),
  created_at timestamptz not null default now(),
  unique (course_version_id, slug)
);

create table if not exists public.exam_template_modules (
  id uuid primary key default gen_random_uuid(),
  exam_template_id uuid not null references public.exam_templates(id) on delete cascade,
  module_id uuid not null references public.modules(id) on delete cascade,
  question_count integer not null check (question_count > 0),
  unique (exam_template_id, module_id)
);

create table if not exists public.entitlements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  course_version_id uuid not null references public.course_versions(id),
  status text not null default 'active' check (status in ('pending','active','expired','revoked','refunded')),
  starts_at timestamptz not null default now(),
  expires_at timestamptz,
  source_order_id uuid,
  created_at timestamptz not null default now(),
  check (expires_at is null or expires_at > starts_at)
);
create index if not exists entitlements_user_course_idx on public.entitlements(user_id, course_version_id, status);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  provider text not null check (provider in ('stripe','apple','google','manual')),
  provider_order_id text,
  status text not null check (status in ('pending','paid','failed','refunded','partially_refunded','cancelled')),
  currency char(3) not null default 'EUR',
  total_minor integer not null check (total_minor >= 0),
  created_at timestamptz not null default now(),
  paid_at timestamptz,
  unique (provider, provider_order_id)
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  course_version_id uuid not null references public.course_versions(id),
  description text not null,
  amount_minor integer not null check (amount_minor >= 0),
  access_days integer check (access_days is null or access_days > 0)
);

alter table public.entitlements
  add constraint entitlements_source_order_fk
  foreign key (source_order_id) references public.orders(id) on delete set null;

create table if not exists public.lesson_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  status text not null default 'not_started' check (status in ('not_started','in_progress','completed')),
  progress_percent smallint not null default 0 check (progress_percent between 0 and 100),
  completed_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (user_id, lesson_id)
);

create table if not exists public.exam_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  exam_template_id uuid not null references public.exam_templates(id),
  status text not null default 'in_progress' check (status in ('in_progress','submitted','graded','abandoned')),
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  score numeric(8,3),
  passed boolean,
  question_snapshot jsonb not null default '[]'::jsonb,
  scoring_snapshot jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists exam_attempts_user_date_idx on public.exam_attempts(user_id, created_at desc);

create table if not exists public.exam_attempt_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.exam_attempts(id) on delete cascade,
  question_id uuid not null references public.questions(id),
  selected_option_id uuid references public.question_options(id),
  is_correct boolean,
  points_awarded numeric(8,3),
  answered_at timestamptz,
  unique (attempt_id, question_id)
);

create table if not exists public.support_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  request_type text not null check (request_type in ('technical','content_error','refund','guarantee_review','other')),
  status text not null default 'open' check (status in ('open','in_review','resolved','rejected')),
  subject text not null,
  message text not null,
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create table if not exists private.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','editor','support')),
  created_at timestamptz not null default now()
);

create table if not exists private.webhook_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  provider_event_id text not null,
  event_type text not null,
  processed_at timestamptz,
  payload_hash text,
  created_at timestamptz not null default now(),
  unique (provider, provider_event_id)
);

-- Entitlement helper. Runs server-side as the function owner and always scopes to auth.uid().
create or replace function private.has_course_access(target_course_version_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.entitlements e
    where e.user_id = (select auth.uid())
      and e.course_version_id = target_course_version_id
      and e.status = 'active'
      and e.starts_at <= now()
      and (e.expires_at is null or e.expires_at > now())
  );
$$;

grant usage on schema private to anon, authenticated;
grant execute on function private.has_course_access(uuid) to anon, authenticated;
grant usage on schema private to service_role;
grant all on all tables in schema private to service_role;

-- Enable RLS on all public tables exposed through Supabase Data API.
do $$
declare t text;
begin
  foreach t in array array[
    'profiles','municipalities','course_versions','content_sources','modules','lessons',
    'questions','question_options','exam_templates','exam_template_modules','entitlements',
    'orders','order_items','lesson_progress','exam_attempts','exam_attempt_answers','support_requests'
  ] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Profiles: user can only read/update their own profile; creation should happen via trusted trigger/service.
create policy profiles_select_own on public.profiles
  for select to authenticated using (id = (select auth.uid()));
create policy profiles_update_own on public.profiles
  for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy municipalities_read_active on public.municipalities
  for select to anon, authenticated using (is_active = true);
create policy course_versions_read_published on public.course_versions
  for select to anon, authenticated using (status = 'published');

create policy modules_read_preview_or_entitled on public.modules
  for select to anon, authenticated using (
    status = 'published' and (
      is_preview = true or (select private.has_course_access(course_version_id))
    )
  );
create policy lessons_read_preview_or_entitled on public.lessons
  for select to anon, authenticated using (
    status = 'published' and exists (
      select 1 from public.modules m
      where m.id = module_id and m.status = 'published'
        and (
          is_preview = true or m.is_preview = true
          or (select private.has_course_access(m.course_version_id))
        )
    )
  );
create policy content_sources_read_visible_questions on public.content_sources
  for select to anon, authenticated using (
    exists (
      select 1 from public.questions q
      where q.source_id = id and q.status = 'published'
        and (q.is_preview = true or (select private.has_course_access(q.course_version_id)))
    )
  );
create policy questions_read_preview_or_entitled on public.questions
  for select to anon, authenticated using (
    status = 'published' and (
      is_preview = true or (select private.has_course_access(course_version_id))
    )
  );
create policy options_read_preview_or_entitled on public.question_options
  for select to anon, authenticated using (
    exists (
      select 1 from public.questions q
      where q.id = question_id and q.status = 'published'
        and (q.is_preview = true or (select private.has_course_access(q.course_version_id)))
    )
  );

-- Exam templates are not exposed to anonymous clients. Entitled students may see published templates.
create policy exam_templates_read_entitled on public.exam_templates
  for select to authenticated using (
    status = 'published' and (select private.has_course_access(course_version_id))
  );
create policy exam_template_modules_read_entitled on public.exam_template_modules
  for select to authenticated using (
    exists (
      select 1 from public.exam_templates e
      where e.id = exam_template_id and e.status = 'published'
        and (select private.has_course_access(e.course_version_id))
    )
  );

create policy entitlements_read_own on public.entitlements
  for select to authenticated using (user_id = (select auth.uid()));
create policy orders_read_own on public.orders
  for select to authenticated using (user_id = (select auth.uid()));
create policy order_items_read_own on public.order_items
  for select to authenticated using (
    exists (select 1 from public.orders o where o.id = order_id and o.user_id = (select auth.uid()))
  );

create policy lesson_progress_read_own on public.lesson_progress
  for select to authenticated using (user_id = (select auth.uid()));
create policy lesson_progress_insert_own on public.lesson_progress
  for insert to authenticated with check (
    user_id = (select auth.uid()) and exists (
      select 1 from public.lessons l join public.modules m on m.id = l.module_id
      where l.id = lesson_id and l.status = 'published'
        and (l.is_preview = true or m.is_preview = true or (select private.has_course_access(m.course_version_id)))
    )
  );
create policy lesson_progress_update_own on public.lesson_progress
  for update to authenticated using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid()) and exists (
      select 1 from public.lessons l join public.modules m on m.id = l.module_id
      where l.id = lesson_id and l.status = 'published'
        and (l.is_preview = true or m.is_preview = true or (select private.has_course_access(m.course_version_id)))
    )
  );

create policy exam_attempts_read_own on public.exam_attempts
  for select to authenticated using (user_id = (select auth.uid()));
create policy exam_attempt_answers_read_own on public.exam_attempt_answers
  for select to authenticated using (
    exists (select 1 from public.exam_attempts a where a.id = attempt_id and a.user_id = (select auth.uid()))
  );
create policy support_requests_read_own on public.support_requests
  for select to authenticated using (user_id = (select auth.uid()));
create policy support_requests_insert_own on public.support_requests
  for insert to authenticated with check (user_id = (select auth.uid()));

-- Deliberately no client-side INSERT/UPDATE policies for orders, entitlements, exam attempts,
-- answer keys, published content or webhook events. Trusted server functions own those operations.
-- IMPORTANT: review/restrict default grants for public tables in Supabase before exposing Data API.
-- The client may read a question and its public options, but must submit answers through a
-- trusted Edge Function. That function reads private.question_keys and returns grading/explanation.
