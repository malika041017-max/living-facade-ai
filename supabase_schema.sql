-- LIVING FACADE AI: private workspace tables.
-- Safe to run more than once in Supabase SQL Editor.

create table if not exists public.user_projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null default 'Жаңа жоба' check (char_length(name) between 1 and 80),
  project_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.user_activity (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('ai_chat', 'project_saved')),
  title text not null default '',
  content jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists user_projects_user_created_idx
  on public.user_projects (user_id, created_at desc);
create index if not exists user_activity_user_created_idx
  on public.user_activity (user_id, created_at desc);

alter table public.user_projects enable row level security;
alter table public.user_activity enable row level security;

revoke all on table public.user_projects from anon, public;
revoke all on table public.user_activity from anon, public;
grant select, insert, update, delete on table public.user_projects to authenticated;
grant select, insert on table public.user_activity to authenticated;

-- Remove policies from both earlier schema variants. Policies are permissive by default,
-- so stale policies must be dropped before the owner-only policies are created.
drop policy if exists "Users can read own projects" on public.user_projects;
drop policy if exists "Users can insert own projects" on public.user_projects;
drop policy if exists "Users can update own projects" on public.user_projects;
drop policy if exists "Users can delete own projects" on public.user_projects;
drop policy if exists "Users can view their own projects" on public.user_projects;
drop policy if exists "Users can create their own projects" on public.user_projects;
drop policy if exists "Users can update their own projects" on public.user_projects;
drop policy if exists "Users can delete their own projects" on public.user_projects;
drop policy if exists "Verified users can read own projects" on public.user_projects;
drop policy if exists "Verified users can insert own projects" on public.user_projects;
drop policy if exists "Verified users can update own projects" on public.user_projects;
drop policy if exists "Verified users can delete own projects" on public.user_projects;

drop policy if exists "Users can read own activity" on public.user_activity;
drop policy if exists "Users can insert own activity" on public.user_activity;
drop policy if exists "Users can view their own activity" on public.user_activity;
drop policy if exists "Users can create their own activity" on public.user_activity;
drop policy if exists "Verified users can read own activity" on public.user_activity;
drop policy if exists "Verified users can insert own activity" on public.user_activity;

create policy "LFA owners can select projects"
  on public.user_projects for select to authenticated
  using (auth.uid() = user_id);
create policy "LFA owners can insert projects"
  on public.user_projects for insert to authenticated
  with check (auth.uid() = user_id);
create policy "LFA owners can update projects"
  on public.user_projects for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
create policy "LFA owners can delete projects"
  on public.user_projects for delete to authenticated
  using (auth.uid() = user_id);

create policy "LFA owners can select activity"
  on public.user_activity for select to authenticated
  using (auth.uid() = user_id);
create policy "LFA owners can insert activity"
  on public.user_activity for insert to authenticated
  with check (auth.uid() = user_id);
