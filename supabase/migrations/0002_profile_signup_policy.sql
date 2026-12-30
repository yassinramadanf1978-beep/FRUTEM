-- Allow authenticated users to create their own customer profile only.
create policy "Users can create their own profile"
  on public.profiles for insert
  to authenticated
  with check (id = auth.uid() and role = 'customer');
