-- FRUTEM initial database schema for Supabase / PostgreSQL
-- Run this in the Supabase SQL Editor after creating a project.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text,
  role text not null default 'customer' check (role in ('customer', 'admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.collection_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  requester_type text not null check (requester_type in ('individual', 'factory')),
  requester_name text not null,
  phone text not null,
  city text not null,
  address text not null,
  quantity_kg numeric(12,2) not null check (quantity_kg > 0),
  status text not null default 'new'
    check (status in ('new', 'approved', 'scheduled', 'truck_dispatched', 'collected', 'cancelled')),
  scheduled_at timestamptz,
  truck_id uuid,
  admin_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.trucks (
  id uuid primary key default gen_random_uuid(),
  label text not null,
  driver_name text,
  driver_phone text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.collection_requests
  add constraint collection_requests_truck_fk
  foreign key (truck_id) references public.trucks(id) on delete set null;

create index if not exists collection_requests_user_id_idx
  on public.collection_requests(user_id);
create index if not exists collection_requests_status_idx
  on public.collection_requests(status);
create index if not exists collection_requests_created_at_idx
  on public.collection_requests(created_at desc);

create or replace function public.frutem_is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

alter table public.profiles enable row level security;
alter table public.collection_requests enable row level security;
alter table public.trucks enable row level security;

create policy "Users can read their own profile"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or public.frutem_is_admin());

create policy "Users can read their own requests"
  on public.collection_requests for select
  to authenticated
  using (user_id = auth.uid() or public.frutem_is_admin());

create policy "Users can create their own requests"
  on public.collection_requests for insert
  to authenticated
  with check (user_id = auth.uid());

create policy "Admins can update collection requests"
  on public.collection_requests for update
  to authenticated
  using (public.frutem_is_admin())
  with check (public.frutem_is_admin());

create policy "Admins can manage trucks"
  on public.trucks for all
  to authenticated
  using (public.frutem_is_admin())
  with check (public.frutem_is_admin());

-- Do not allow users to assign themselves the admin role.
-- Create the first admin profile manually in the SQL editor after the user
-- has registered, and only after verifying that user's auth.users UUID.
