-- Supabase SQL: run this in Supabase SQL Editor
create table if not exists public.students (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  points integer not null default 0 check (points >= 0),
  created_at timestamptz not null default now()
);
create table if not exists public.point_codes (
  code text primary key,
  sender uuid not null references public.students(id) on delete cascade,
  amount integer not null check (amount > 0),
  used_by uuid references public.students(id),
  expires_at timestamptz not null default now() + interval '24 hours'
);
create table if not exists public.study_groups (
  code text primary key,
  name text not null,
  owner uuid not null references public.students(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.group_members (
  group_code text references public.study_groups(code) on delete cascade,
  student_id uuid references public.students(id) on delete cascade,
  primary key(group_code, student_id)
);
alter table public.students enable row level security;
alter table public.point_codes enable row level security;
alter table public.study_groups enable row level security;
alter table public.group_members enable row level security;
-- Policies and secure RPC functions must be configured before public deployment.
-- Never expose the service_role key in browser code.