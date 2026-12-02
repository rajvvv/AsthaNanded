-- Run this in Supabase SQL Editor (supabase.com → your project → SQL Editor)
-- Safe to re-run: tables, columns, policies and indexes are only created if missing.

-- Gym settings (one row per user)
create table if not exists gym_settings (
  user_id uuid references auth.users(id) on delete cascade primary key,
  gym_name text default 'Astha Fitness Nanded',
  gym_address text default '',
  gym_phone text default '',
  gym_footer text default 'Train hard. Stay consistent.',
  fin_pin text,
  seq integer default 1,
  updated_at timestamptz default now()
);

-- Members
create table if not exists members (
  id text primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  phone text default '',
  gender text default 'M',
  age integer,
  height real,
  plan text default '',
  batch text default '',
  joined text default '',
  notes text default '',
  created_at bigint
);

-- Payments
create table if not exists payments (
  id text primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  member_id text not null,
  no text default '',
  plan text default '',
  amount real default 0,
  mode text default 'Cash',
  date text default '',
  from_date text default '',
  till_date text default '',
  created_at bigint
);

-- Assessments (body reports)
create table if not exists assessments (
  id text primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  member_id text not null,
  date text default '',
  age integer,
  height real,
  vals jsonb default '{}',
  created_at bigint
);

-- Deletion tombstones: lets every device learn about deletes instead of re-uploading them
create table if not exists deletions (
  user_id uuid references auth.users(id) on delete cascade not null,
  tbl text not null,
  record_id text not null,
  deleted_at bigint default 0,
  primary key (user_id, tbl, record_id)
);

-- Enable Row Level Security
alter table gym_settings enable row level security;
alter table members enable row level security;
alter table payments enable row level security;
alter table assessments enable row level security;
alter table deletions enable row level security;

-- RLS policies: each user can only access their own data
drop policy if exists "Own settings" on gym_settings;
create policy "Own settings" on gym_settings for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Own members" on members;
create policy "Own members" on members for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Own payments" on payments;
create policy "Own payments" on payments for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Own assessments" on assessments;
create policy "Own assessments" on assessments for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Own deletions" on deletions;
create policy "Own deletions" on deletions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Helpful indexes for sync queries
create index if not exists members_user_id_idx on members(user_id);
create index if not exists payments_user_id_idx on payments(user_id);
create index if not exists payments_member_id_idx on payments(member_id);
create index if not exists assessments_user_id_idx on assessments(user_id);
create index if not exists assessments_member_id_idx on assessments(member_id);
create index if not exists deletions_user_id_idx on deletions(user_id);

-- Sync: stop wiping data on sync, update the existing records instead
alter table members add column if not exists updated_at bigint default 0;
