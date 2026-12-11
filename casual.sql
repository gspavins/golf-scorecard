-- Casual (ad-hoc) rounds — up to 4 named players, separate from Gav v Phil.
-- One row per round; players + scores stored as JSON. Run once in Supabase.
-- Safe to re-run.
create table if not exists public.casual_rounds (
  id text primary key,
  course_id text,
  course_name text,
  round_date date,
  players jsonb,          -- [{name, hcap}]
  scores jsonb,           -- { "0": {1:5,2:4,...}, "1": {...} }  (index = player position)
  final boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table public.casual_rounds enable row level security;
drop policy if exists "casual read"  on public.casual_rounds;
drop policy if exists "casual write" on public.casual_rounds;
create policy "casual read"  on public.casual_rounds for select using (true);
create policy "casual write" on public.casual_rounds for all using (true) with check (true);
do $$ begin
  alter publication supabase_realtime add table public.casual_rounds;
exception when duplicate_object then null; end $$;
