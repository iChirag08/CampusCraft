-- RLS policies for StudentVerification (Supabase)
-- Table definition (if not already present)
create table if not exists public."StudentVerification" (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references "User"(id) on delete cascade,
  id_card_path text,
  status text not null default 'PENDING', -- PENDING, VERIFIED, REJECTED
  rejection_reason text,
  reviewer_id uuid references "User"(id),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Enable RLS
alter table public."StudentVerification" enable row level security;

-- Admin can SELECT any row
create policy "admin_select_all"
  on public."StudentVerification"
  for select
  using (exists (select 1 from "User" u where u.id = auth.uid() and u.role = 'ADMIN'));

-- Users can INSERT their own row (status forced to PENDING)
create policy "user_insert_own"
  on public."StudentVerification"
  for insert
  with check (user_id = auth.uid() and status = 'PENDING');

-- Users can UPDATE their own row only while status is PENDING or REJECTED
create policy "user_update_own"
  on public."StudentVerification"
  for update
  using (user_id = auth.uid() and status in ('PENDING','REJECTED'))
  with check (user_id = auth.uid() and status in ('PENDING','REJECTED'));

-- Admins can UPDATE any row (to change status, set reviewer)
create policy "admin_update_status"
  on public."StudentVerification"
  for update
  using (exists (select 1 from "User" u where u.id = auth.uid() and u.role = 'ADMIN'));
