-- Player roster — reusable identities across casual rounds and Gav v Phil.
-- A roster player id of 'gav' / 'phil' ties casual rounds to the main-game
-- scores (which use player='gav'/'phil'), so their histories combine.
-- Run once in Supabase. Safe to re-run.
create table if not exists public.players (
  id text primary key,            -- 'gav','phil', or 'p-<random>' for others
  name text not null,
  created_at timestamptz default now()
);
alter table public.players enable row level security;
drop policy if exists "players read"  on public.players;
drop policy if exists "players write" on public.players;
create policy "players read"  on public.players for select using (true);
create policy "players write" on public.players for all using (true) with check (true);
do $$ begin
  alter publication supabase_realtime add table public.players;
exception when duplicate_object then null; end $$;

-- seed the two main-game identities (idempotent)
insert into public.players (id, name) values ('gav','Gav'), ('phil','Phil')
  on conflict (id) do nothing;

-- casual_rounds.players already stores [{name,hcap}] — ensure it can also carry id & index.
-- (jsonb column is schemaless; entries become {id,name,hcap,hindex}. No migration needed.)
