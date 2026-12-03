create table if not exists public.word_game_progress (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  word_id text not null,
  box smallint not null default 0 check (box between 0 and 5),
  correct_count integer not null default 0 check (correct_count >= 0),
  wrong_count integer not null default 0 check (wrong_count >= 0),
  due_at timestamptz,
  last_seen_at timestamptz,
  mastered_at timestamptz,
  updated_at timestamptz not null default now(),
  primary key (user_id, word_id)
);

create index if not exists word_game_progress_user_due_idx
  on public.word_game_progress (user_id, due_at);

alter table public.word_game_progress enable row level security;

create policy word_game_progress_select_own on public.word_game_progress
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy word_game_progress_insert_own on public.word_game_progress
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy word_game_progress_update_own on public.word_game_progress
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy word_game_progress_delete_own on public.word_game_progress
  for delete to authenticated
  using ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.word_game_progress to authenticated;
