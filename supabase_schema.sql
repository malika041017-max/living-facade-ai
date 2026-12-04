-- LIVING FACADE AI: private user projects and activity history
-- Run this entire script in Supabase SQL Editor.
create table if not exists public.user_projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  project_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.user_activity (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('ai_chat','project_saved')),
  title text not null default '',
  content jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists user_projects_owner_created_idx
  on public.user_projects(user_id, created_at desc);
create index if not exists user_activity_owner_created_idx
  on public.user_activity(user_id, created_at desc);

alter table public.user_projects enable row level security;
alter table public.user_activity enable row level security;

drop policy if exists "Users can view their own projects" on public.user_projects;
create policy "Users can view their own projects"
  on public.user_projects for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can create their own projects" on public.user_projects;
create policy "Users can create their own projects"
  on public.user_projects for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own projects" on public.user_projects;
create policy "Users can update their own projects"
  on public.user_projects for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete their own projects" on public.user_projects;
create policy "Users can delete their own projects"
  on public.user_projects for delete to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can view their own activity" on public.user_activity;
create policy "Users can view their own activity"
  on public.user_activity for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can create their own activity" on public.user_activity;
create policy "Users can create their own activity"
  on public.user_activity for insert to authenticated
  with check (auth.uid() = user_id);

grant select, insert, update, delete on public.user_projects to authenticated;
grant select, insert on public.user_activity to authenticated;
