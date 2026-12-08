-- =====================================================================
-- Dewali Real Estate  -  run ONCE in Supabase:  SQL Editor -> New query -> paste -> Run
-- It keeps your existing columns of `properties` and `contracts` and ADDS what the app needs.
-- Before running: create your login user (Authentication -> Users -> Add user) so the backfill below can find it.
-- =====================================================================

-- 0) Key-value table for everything that is not a property / contract
--    (customers, deals, requests, trash, settings)
create table if not exists public.records (
  user_id    uuid not null default auth.uid() references auth.users(id) on delete cascade,
  key        text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, key)
);
alter table public.records enable row level security;
drop policy if exists "records select own" on public.records;
drop policy if exists "records insert own" on public.records;
drop policy if exists "records update own" on public.records;
drop policy if exists "records delete own" on public.records;
create policy "records select own" on public.records for select to authenticated using (auth.uid() = user_id);
create policy "records insert own" on public.records for insert to authenticated with check (auth.uid() = user_id);
create policy "records update own" on public.records for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "records delete own" on public.records for delete to authenticated using (auth.uid() = user_id);

-- 1) properties: id, title, type, price, area, city, status, image_url  (kept)  + new columns
alter table public.properties add column if not exists user_id    uuid default auth.uid() references auth.users(id) on delete cascade;
alter table public.properties add column if not exists app_id     text;
alter table public.properties add column if not exists extra      jsonb not null default '{}'::jsonb;
alter table public.properties add column if not exists updated_at timestamptz not null default now();

update public.properties set app_id  = id::text where app_id is null;
update public.properties set user_id = (select id from auth.users order by created_at limit 1) where user_id is null;
create unique index if not exists properties_user_app_uidx on public.properties (user_id, app_id);

alter table public.properties enable row level security;
drop policy if exists "properties select own" on public.properties;
drop policy if exists "properties insert own" on public.properties;
drop policy if exists "properties update own" on public.properties;
drop policy if exists "properties delete own" on public.properties;
create policy "properties select own" on public.properties for select to authenticated using (auth.uid() = user_id);
create policy "properties insert own" on public.properties for insert to authenticated with check (auth.uid() = user_id);
create policy "properties update own" on public.properties for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "properties delete own" on public.properties for delete to authenticated using (auth.uid() = user_id);

-- 2) contracts: id, property_id, buyer_name, seller_name, agreed_price, contract_pdf_url  (kept)  + new columns
alter table public.contracts add column if not exists user_id    uuid default auth.uid() references auth.users(id) on delete cascade;
alter table public.contracts add column if not exists app_id     text;
alter table public.contracts add column if not exists app_data   jsonb;
alter table public.contracts add column if not exists updated_at timestamptz not null default now();
alter table public.contracts alter column property_id drop not null;   -- contracts made in the app are not tied to a property row

update public.contracts set app_id  = id::text where app_id is null;
update public.contracts set user_id = (select id from auth.users order by created_at limit 1) where user_id is null;
create unique index if not exists contracts_user_app_uidx on public.contracts (user_id, app_id);

alter table public.contracts enable row level security;
drop policy if exists "contracts select own" on public.contracts;
drop policy if exists "contracts insert own" on public.contracts;
drop policy if exists "contracts update own" on public.contracts;
drop policy if exists "contracts delete own" on public.contracts;
create policy "contracts select own" on public.contracts for select to authenticated using (auth.uid() = user_id);
create policy "contracts insert own" on public.contracts for insert to authenticated with check (auth.uid() = user_id);
create policy "contracts update own" on public.contracts for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "contracts delete own" on public.contracts for delete to authenticated using (auth.uid() = user_id);

-- 3) Private bucket for property videos (50 MB per file)
insert into storage.buckets (id, name, public, file_size_limit)
values ('media', 'media', false, 52428800)
on conflict (id) do nothing;
drop policy if exists "media select own" on storage.objects;
drop policy if exists "media insert own" on storage.objects;
drop policy if exists "media update own" on storage.objects;
drop policy if exists "media delete own" on storage.objects;
create policy "media select own" on storage.objects for select to authenticated using (bucket_id = 'media' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "media insert own" on storage.objects for insert to authenticated with check (bucket_id = 'media' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "media update own" on storage.objects for update to authenticated using (bucket_id = 'media' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "media delete own" on storage.objects for delete to authenticated using (bucket_id = 'media' and (storage.foldername(name))[1] = auth.uid()::text);

-- =====================================================================
-- IMPORTANT - CHECK OLD POLICIES.  Policies are OR-ed: if an old policy lets the `anon` role
-- read or write these tables, your data stays PUBLIC even with the policies above.
-- See what exists:
--   select tablename, policyname, roles, cmd from pg_policies where schemaname='public' and tablename in ('properties','contracts','records');
-- Remove every old policy on properties/contracts (keeps only the "... own" ones created above):
--   do $$ declare r record; begin
--     for r in select policyname, tablename from pg_policies where schemaname='public' and tablename in ('properties','contracts') and policyname not like '% own' loop
--       execute format('drop policy %I on public.%I', r.policyname, r.tablename); end loop; end $$;
-- =====================================================================
