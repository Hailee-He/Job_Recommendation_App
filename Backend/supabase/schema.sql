-- Latest JobRecApp Supabase schema
-- Safe to run on a fresh Supabase project or an existing project.
-- Functions/RPC are stored separately in functions.sql.
-- Seed jobs are stored separately in seed.sql.

create extension if not exists "pgcrypto";

-- =========================
-- profiles
-- =========================
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  skills text[] not null default '{}',
  preferred_categories text[] not null default '{}',
  location_preference text not null default 'remote',
  education_level text not null default 'Bachelor',
  years_experience int not null default 0,
  major text not null default 'Computer Science',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles
add column if not exists full_name text not null default '';

alter table public.profiles
add column if not exists skills text[] not null default '{}';

alter table public.profiles
add column if not exists preferred_categories text[] not null default '{}';

alter table public.profiles
add column if not exists location_preference text not null default 'remote';

alter table public.profiles
add column if not exists education_level text not null default 'Bachelor';

alter table public.profiles
add column if not exists years_experience int not null default 0;

alter table public.profiles
add column if not exists major text not null default 'Computer Science';

alter table public.profiles
add column if not exists created_at timestamptz not null default now();

alter table public.profiles
add column if not exists updated_at timestamptz not null default now();

update public.profiles
set
  education_level = coalesce(education_level, 'Bachelor'),
  years_experience = coalesce(years_experience, 0),
  major = coalesce(major, 'Computer Science');

-- =========================
-- jobs
-- =========================
create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  company text not null,
  location text not null,
  category text not null,
  description text,
  requirements text[] not null default '{}',
  skills text[] not null default '{}',
  key_requirements text[] not null default '{}',
  is_remote boolean not null default false,
  posted_at timestamptz not null default now(),
  job_url text,
  source text not null default 'manual',
  external_id text,
  created_at timestamptz not null default now()
);

alter table public.jobs
add column if not exists title text;

alter table public.jobs
add column if not exists company text;

alter table public.jobs
add column if not exists location text;

alter table public.jobs
add column if not exists category text;

alter table public.jobs
add column if not exists description text;

alter table public.jobs
add column if not exists requirements text[] not null default '{}';

alter table public.jobs
add column if not exists skills text[] not null default '{}';

alter table public.jobs
add column if not exists key_requirements text[] not null default '{}';

alter table public.jobs
add column if not exists is_remote boolean not null default false;

alter table public.jobs
add column if not exists posted_at timestamptz not null default now();

alter table public.jobs
add column if not exists job_url text;

alter table public.jobs
add column if not exists source text not null default 'manual';

alter table public.jobs
add column if not exists external_id text;

alter table public.jobs
add column if not exists created_at timestamptz not null default now();

-- Needed by Edge Function upsert(onConflict: "source,external_id")
drop index if exists jobs_source_external_id_unique;
create unique index jobs_source_external_id_unique
on public.jobs (source, external_id);

create index if not exists jobs_posted_at_idx
on public.jobs (posted_at desc);

create index if not exists jobs_source_idx
on public.jobs (source);

-- =========================
-- favorites
-- =========================
create table if not exists public.favorites (
  user_id uuid not null references auth.users(id) on delete cascade,
  job_id uuid not null references public.jobs(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, job_id)
);

create index if not exists favorites_user_id_idx
on public.favorites (user_id);

create index if not exists favorites_job_id_idx
on public.favorites (job_id);

-- =========================
-- updated_at helper
-- =========================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row
execute function public.set_updated_at();

-- =========================
-- create profile automatically after signup
-- =========================
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (
    id,
    full_name,
    skills,
    preferred_categories,
    location_preference,
    education_level,
    years_experience,
    major
  )
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    '{}',
    '{}',
    'remote',
    'Bachelor',
    0,
    'Computer Science'
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_user();

-- =========================
-- RLS
-- =========================
alter table public.profiles enable row level security;
alter table public.jobs enable row level security;
alter table public.favorites enable row level security;

-- profiles policies
drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
on public.profiles
for select
to authenticated
using (auth.uid() = id);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own"
on public.profiles
for insert
to authenticated
with check (auth.uid() = id);

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
on public.profiles
for update
to authenticated
using (auth.uid() = id)
with check (auth.uid() = id);

-- jobs policies: all authenticated users can read jobs.
-- Insert/update/delete are normally performed by seed SQL or the Edge Function
-- using the service role key.
drop policy if exists "jobs_select_authenticated" on public.jobs;
create policy "jobs_select_authenticated"
on public.jobs
for select
to authenticated
using (true);

-- favorites policies
drop policy if exists "favorites_select_own" on public.favorites;
create policy "favorites_select_own"
on public.favorites
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "favorites_insert_own" on public.favorites;
create policy "favorites_insert_own"
on public.favorites
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "favorites_delete_own" on public.favorites;
create policy "favorites_delete_own"
on public.favorites
for delete
to authenticated
using (auth.uid() = user_id);
