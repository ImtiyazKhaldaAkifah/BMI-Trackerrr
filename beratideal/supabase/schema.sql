create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 80),
  gender text not null check (gender in ('L', 'P')),
  age integer not null check (age between 1 and 120),
  height_cm numeric(5,2) not null check (height_cm between 100 and 250),
  initial_weight_kg numeric(5,2) not null check (initial_weight_kg between 20 and 300),
  created_at timestamptz not null default now()
);

create table if not exists public.weight_entries (
  id text not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  entry_date date not null,
  weight_kg numeric(5,2) not null check (weight_kg between 20 and 300),
  note text check (note is null or char_length(note) <= 80),
  created_at timestamptz not null default now(),
  primary key (user_id, id),
  unique (user_id, entry_date)
);

alter table public.profiles enable row level security;
alter table public.weight_entries enable row level security;

drop policy if exists "Users manage own profile" on public.profiles;
create policy "Users manage own profile"
on public.profiles
for all
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

drop policy if exists "Users manage own weight entries" on public.weight_entries;
create policy "Users manage own weight entries"
on public.weight_entries
for all
using (auth.uid() = user_id)
with check (auth.uid() = user_id);
