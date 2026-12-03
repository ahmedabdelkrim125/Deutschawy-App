-- Ensure cross-device sync for user vocabulary entries and courses works reliably
-- across devices signed in with the same account.

create table if not exists public.vocab_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  client_entry_id text not null,
  text text not null,
  level text not null default 'A1',
  kind text not null default 'word',
  source_language text not null default 'de',
  translations jsonb not null default '{}'::jsonb,
  reminder_every_minutes integer not null default 0,
  next_reminder_at timestamptz,
  srs_repetitions integer not null default 0,
  srs_interval_minutes integer not null default 0,
  srs_ease_factor double precision not null default 2.5,
  srs_lapses integer not null default 0,
  correct_streak integer not null default 0,
  next_review_at timestamptz,
  last_reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, client_entry_id)
);

alter table public.vocab_entries enable row level security;

grant select, insert, update, delete on public.vocab_entries to authenticated;

drop policy if exists "vocab_entries_select_own" on public.vocab_entries;
create policy "vocab_entries_select_own"
on public.vocab_entries for select
to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "vocab_entries_insert_own" on public.vocab_entries;
create policy "vocab_entries_insert_own"
on public.vocab_entries for insert
to authenticated
with check ((select auth.uid()) = user_id);

drop policy if exists "vocab_entries_update_own" on public.vocab_entries;
create policy "vocab_entries_update_own"
on public.vocab_entries for update
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "vocab_entries_delete_own" on public.vocab_entries;
create policy "vocab_entries_delete_own"
on public.vocab_entries for delete
to authenticated
using ((select auth.uid()) = user_id);
