-- IOTY cloud sync schema.
-- Run once in the Supabase SQL editor (or as a migration). Safe to re-run.
-- Every row belongs to the signed-in user; Row Level Security keeps users apart.

-- Saved versions (one row per version). Deleted versions keep a tombstone
-- (deleted_at) so other browsers know to remove them too.
create table if not exists public.ioty_versions (
  id          text primary key,
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name        text not null,
  created_at  timestamptz not null,
  cfg         jsonb,
  thumb       text,
  deleted_at  timestamptz,
  updated_at  timestamptz not null default now()
);
create index if not exists ioty_versions_user_idx on public.ioty_versions (user_id);

-- Per-user state: the configuration being edited and the CMYK ICC profile.
create table if not exists public.ioty_state (
  user_id     uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  current     jsonb,
  current_at  timestamptz,
  cmyk_name   text,
  cmyk_b64    text,
  updated_at  timestamptz not null default now()
);

alter table public.ioty_versions enable row level security;
alter table public.ioty_state enable row level security;

drop policy if exists "own versions select" on public.ioty_versions;
drop policy if exists "own versions insert" on public.ioty_versions;
drop policy if exists "own versions update" on public.ioty_versions;
drop policy if exists "own versions delete" on public.ioty_versions;
create policy "own versions select" on public.ioty_versions for select to authenticated using (user_id = (select auth.uid()));
create policy "own versions insert" on public.ioty_versions for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own versions update" on public.ioty_versions for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "own versions delete" on public.ioty_versions for delete to authenticated using (user_id = (select auth.uid()));

drop policy if exists "own state select" on public.ioty_state;
drop policy if exists "own state insert" on public.ioty_state;
drop policy if exists "own state update" on public.ioty_state;
create policy "own state select" on public.ioty_state for select to authenticated using (user_id = (select auth.uid()));
create policy "own state insert" on public.ioty_state for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own state update" on public.ioty_state for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- Only signed-in users can reach these tables through the API.
revoke all on public.ioty_versions, public.ioty_state from anon;
grant select, insert, update, delete on public.ioty_versions to authenticated;
grant select, insert, update on public.ioty_state to authenticated;

-- Only allow-listed emails can have an account (replaces the dashboard "disable signups" switch).
-- Add an address with: insert into private.allowed_emails values ('someone@example.com');
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists private.allowed_emails (
  email text primary key
);

create or replace function private.enforce_signup_allowlist()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (select 1 from private.allowed_emails a where lower(a.email) = lower(new.email)) then
    raise exception 'Registrazione non consentita per questo indirizzo email.';
  end if;
  return new;
end;
$$;

drop trigger if exists ioty_signup_allowlist on auth.users;
create trigger ioty_signup_allowlist
  before insert on auth.users
  for each row execute function private.enforce_signup_allowlist();

-- Realtime sync of the CMYK profile and export preferences, live updates to open browsers.
alter table public.ioty_state add column if not exists cmyk_at timestamptz;
alter table public.ioty_state add column if not exists prefs jsonb;
alter table public.ioty_state add column if not exists prefs_at timestamptz;
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'ioty_versions') then
    alter publication supabase_realtime add table public.ioty_versions;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'ioty_state') then
    alter publication supabase_realtime add table public.ioty_state;
  end if;
end $$;

-- Records are either saved versions or designs liked in the Scopri tab.
alter table public.ioty_versions add column if not exists kind text not null default 'version';

-- 6-character reference code shown in the tool for every saved version / liked design.
alter table public.ioty_versions add column if not exists code text;
