-- LIVING FACADE AI: email OTP + Telegram phone verification + private workspace.
-- Safe to run more than once. Existing user projects and activity are preserved.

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

-- Only the server (service role) can create/update this trusted verification record.
create table if not exists public.user_phone_verifications (
  user_id uuid primary key references auth.users(id) on delete cascade,
  phone text not null unique check (phone ~ '^\+[1-9][0-9]{7,14}$'),
  verified_at timestamptz not null default now(),
  telegram_user_id text
);

-- Make the verification table upgrade-safe if an earlier test created it partially.
alter table public.user_phone_verifications
  add column if not exists verified_at timestamptz not null default now();
alter table public.user_phone_verifications
  add column if not exists telegram_user_id text;
create unique index if not exists user_phone_verifications_user_id_uidx
  on public.user_phone_verifications (user_id);
create unique index if not exists user_phone_verifications_phone_uidx
  on public.user_phone_verifications (phone);

create index if not exists user_projects_user_created_idx
  on public.user_projects (user_id, created_at desc);
create index if not exists user_activity_user_created_idx
  on public.user_activity (user_id, created_at desc);

alter table public.user_projects enable row level security;
alter table public.user_activity enable row level security;
alter table public.user_phone_verifications enable row level security;

revoke all on table public.user_projects from anon, public;
revoke all on table public.user_activity from anon, public;
revoke all on table public.user_phone_verifications from anon, public, authenticated;
grant select, insert, update, delete on table public.user_projects to authenticated;
grant select, insert on table public.user_activity to authenticated;
grant select on table public.user_phone_verifications to authenticated;
grant select, insert, update, delete on table public.user_phone_verifications to service_role;

-- Remove earlier policies so no permissive policy can bypass phone verification.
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
drop policy if exists "LFA owners can select projects" on public.user_projects;
drop policy if exists "LFA owners can insert projects" on public.user_projects;
drop policy if exists "LFA owners can update projects" on public.user_projects;
drop policy if exists "LFA owners can delete projects" on public.user_projects;

drop policy if exists "Users can read own activity" on public.user_activity;
drop policy if exists "Users can insert own activity" on public.user_activity;
drop policy if exists "Users can view their own activity" on public.user_activity;
drop policy if exists "Users can create their own activity" on public.user_activity;
drop policy if exists "Verified users can read own activity" on public.user_activity;
drop policy if exists "Verified users can insert own activity" on public.user_activity;
drop policy if exists "LFA owners can select activity" on public.user_activity;
drop policy if exists "LFA owners can insert activity" on public.user_activity;

drop policy if exists "Users can read own phone verification" on public.user_phone_verifications;
drop policy if exists "LFA users can read own verified phone" on public.user_phone_verifications;

create policy "LFA users can read own verified phone"
  on public.user_phone_verifications for select to authenticated
  using (auth.uid() = user_id);

create policy "LFA verified owners can select projects"
  on public.user_projects for select to authenticated
  using (
    auth.uid() = user_id
    and exists (select 1 from public.user_phone_verifications v where v.user_id = auth.uid())
  );
create policy "LFA verified owners can insert projects"
  on public.user_projects for insert to authenticated
  with check (
    auth.uid() = user_id
    and exists (select 1 from public.user_phone_verifications v where v.user_id = auth.uid())
  );
create policy "LFA verified owners can update projects"
  on public.user_projects for update to authenticated
  using (
    auth.uid() = user_id
    and exists (select 1 from public.user_phone_verifications v where v.user_id = auth.uid())
  )
  with check (
    auth.uid() = user_id
    and exists (select 1 from public.user_phone_verifications v where v.user_id = auth.uid())
  );
create policy "LFA verified owners can delete projects"
  on public.user_projects for delete to authenticated
  using (
    auth.uid() = user_id
    and exists (select 1 from public.user_phone_verifications v where v.user_id = auth.uid())
  );

create policy "LFA verified owners can select activity"
  on public.user_activity for select to authenticated
  using (
    auth.uid() = user_id
    and exists (select 1 from public.user_phone_verifications v where v.user_id = auth.uid())
  );
create policy "LFA verified owners can insert activity"
  on public.user_activity for insert to authenticated
  with check (
    auth.uid() = user_id
    and exists (select 1 from public.user_phone_verifications v where v.user_id = auth.uid())
  );

-- No client-side INSERT/UPDATE/DELETE policy exists for phone verifications.
-- The Render server writes the row only after a successful Telegram contact/code check.
