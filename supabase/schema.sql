-- Run in Supabase Dashboard > SQL Editor.
create extension if not exists "pgcrypto";

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null check (char_length(title) >= 3),
  description text not null default '',
  subject text not null default 'General',
  due_date timestamptz not null,
  priority smallint not null default 1 check (priority between 0 and 2),
  is_done boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.study_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete set null,
  minutes integer not null check (minutes > 0),
  created_at timestamptz not null default now()
);

create index if not exists tasks_user_due_idx on public.tasks(user_id, due_date);
create index if not exists sessions_user_created_idx on public.study_sessions(user_id, created_at);

alter table public.tasks enable row level security;
alter table public.study_sessions enable row level security;

drop policy if exists "tasks_owner_all" on public.tasks;
create policy "tasks_authenticated_select" on public.tasks
  for select using (auth.role() = 'authenticated');
create policy "tasks_authenticated_insert" on public.tasks
  for insert with check (auth.uid() = user_id);
create policy "tasks_authenticated_update" on public.tasks
  for update using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "tasks_owner_delete" on public.tasks
  for delete using (auth.uid() = user_id);

drop policy if exists "sessions_owner_all" on public.study_sessions;
create policy "sessions_owner_all" on public.study_sessions
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
