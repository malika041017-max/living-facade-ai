-- LIVING FACADE AI: verified-user workspace with strict row-level security.
-- Run in Supabase Dashboard -> SQL Editor. Safe to re-run.

create table if not exists public.user_projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null default 'Жаңа жоба',
  project_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.user_activity (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null,
  title text,
  content jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists user_projects_user_created_idx
  on public.user_projects (user_id, created_at desc);
create index if not exists user_activity_user_created_idx
  on public.user_activity (user_id, created_at desc);

alter table public.user_projects enable row level security;
alter table public.user_activity enable row level security;

-- Do not allow anonymous or unverified users to access private workspace tables.
revoke all on table public.user_projects from anon, public;
revoke all on table public.user_activity from anon, public;
grant select, insert, update, delete on table public.user_projects to authenticated;
grant select, insert on table public.user_activity to authenticated;

-- Remove the permissive policy names used by the earlier setup file.
-- PostgreSQL combines permissive policies with OR, so leaving these in place
-- would accidentally let unverified users through.
drop policy if exists "Users can read own projects" on public.user_projects;
drop policy if exists "Users can insert own projects" on public.user_projects;
drop policy if exists "Users can update own projects" on public.user_projects;
drop policy if exists "Users can delete own projects" on public.user_projects;
drop policy if exists "Users can read own activity" on public.user_activity;
drop policy if exists "Users can insert own activity" on public.user_activity;

-- Every policy checks BOTH ownership and the server-controlled app_metadata claim.
-- The browser cannot edit app_metadata. After Telegram verification the client
-- refreshes its Supabase session to receive the updated JWT claim.
drop policy if exists "Verified users can read own projects" on public.user_projects;
create policy "Verified users can read own projects"
  on public.user_projects for select to authenticated
  using (
    auth.uid() = user_id
    and coalesce(auth.jwt() -> 'app_metadata' ->> 'phone_verified_via', '') = 'telegram'
  );

drop policy if exists "Verified users can insert own projects" on public.user_projects;
create policy "Verified users can insert own projects"
  on public.user_projects for insert to authenticated
  with check (
    auth.uid() = user_id
    and coalesce(auth.jwt() -> 'app_metadata' ->> 'phone_verified_via', '') = 'telegram'
  );

drop policy if exists "Verified users can update own projects" on public.user_projects;
create policy "Verified users can update own projects"
  on public.user_projects for update to authenticated
  using (
    auth.uid() = user_id
    and coalesce(auth.jwt() -> 'app_metadata' ->> 'phone_verified_via', '') = 'telegram'
  )
  with check (
    auth.uid() = user_id
    and coalesce(auth.jwt() -> 'app_metadata' ->> 'phone_verified_via', '') = 'telegram'
  );

drop policy if exists "Verified users can delete own projects" on public.user_projects;
create policy "Verified users can delete own projects"
  on public.user_projects for delete to authenticated
  using (
    auth.uid() = user_id
    and coalesce(auth.jwt() -> 'app_metadata' ->> 'phone_verified_via', '') = 'telegram'
  );

drop policy if exists "Verified users can read own activity" on public.user_activity;
create policy "Verified users can read own activity"
  on public.user_activity for select to authenticated
  using (
    auth.uid() = user_id
    and coalesce(auth.jwt() -> 'app_metadata' ->> 'phone_verified_via', '') = 'telegram'
  );

drop policy if exists "Verified users can insert own activity" on public.user_activity;
create policy "Verified users can insert own activity"
  on public.user_activity for insert to authenticated
  with check (
    auth.uid() = user_id
    and coalesce(auth.jwt() -> 'app_metadata' ->> 'phone_verified_via', '') = 'telegram'
  );
