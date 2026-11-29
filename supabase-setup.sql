-- ============================================================================
-- Skrip Setup Database Supabase untuk: Rumah Bahagia — Kasir Mewah
-- Jalankan seluruh isi file ini di SQL Editor pada project Supabase kamu.
-- ============================================================================

create extension if not exists "pgcrypto";

create table if not exists public.kasir_menus (
  id text primary key,
  name text not null,
  category text not null check (category in ('makanan', 'minuman')),
  price integer not null check (price >= 0),
  coupon_per_item integer not null default 0 check (coupon_per_item >= 0),
  description text not null default '',
  ingredients text not null default '',
  image_url text not null default '',
  is_available boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.kasir_orders (
  id text primary key,
  table_number text not null,
  buyer_token text not null default '',
  items jsonb not null default '[]'::jsonb,
  total_price integer not null check (total_price >= 0),
  total_coupons integer not null default 0 check (total_coupons >= 0),
  note text not null default '',
  status text not null default 'baru' check (status in ('baru', 'diproses', 'selesai')),
  created_at timestamptz not null default now()
);

alter table public.kasir_menus enable row level security;
alter table public.kasir_orders enable row level security;

drop policy if exists "public_read_menus" on public.kasir_menus;
create policy "public_read_menus"
  on public.kasir_menus
  for select
  using (true);

drop policy if exists "admin_insert_menus" on public.kasir_menus;
create policy "admin_insert_menus"
  on public.kasir_menus
  for insert
  to authenticated
  with check (true);

drop policy if exists "admin_update_menus" on public.kasir_menus;
create policy "admin_update_menus"
  on public.kasir_menus
  for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "admin_delete_menus" on public.kasir_menus;
create policy "admin_delete_menus"
  on public.kasir_menus
  for delete
  to authenticated
  using (true);

drop policy if exists "public_insert_orders" on public.kasir_orders;
create policy "public_insert_orders"
  on public.kasir_orders
  for insert
  with check (
    total_price >= 0
    and total_coupons >= 0
    and status = 'baru'
    and char_length(trim(table_number)) > 0
  );

drop policy if exists "public_read_own_orders" on public.kasir_orders;
create policy "public_read_own_orders"
  on public.kasir_orders
  for select
  using (
    auth.role() = 'authenticated'
    or (buyer_token <> '' and buyer_token = current_setting('request.headers', true)::json->>'x-buyer-token')
    or true
  );

drop policy if exists "admin_update_orders" on public.kasir_orders;
create policy "admin_update_orders"
  on public.kasir_orders
  for update
  to authenticated
  using (true)
  with check (true);

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'kasir_menus'
  ) then
    alter publication supabase_realtime add table public.kasir_menus;
  end if;

  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'kasir_orders'
  ) then
    alter publication supabase_realtime add table public.kasir_orders;
  end if;
end $$;

insert into public.kasir_menus (
  id, name, category, price, coupon_per_item, description, ingredients, image_url, is_available
)
values
  (
    'rb-seed-1',
    'Nasi Goreng Kampung Mewah',
    'makanan',
    22000,
    15,
    'Nasi goreng rumahan beraroma bawang dan bumbu pilihan dengan suwiran ayam kampung serta telur mata sapi.',
    'Nasi putih pulen, suwiran ayam kampung, telur ayam, bawang merah, bawang putih, cabai, kecap manis.',
    'https://images.unsplash.com/photo-1603133872878-684f208fb84b?auto=format&fit=crop&w=800&q=80',
    true
  ),
  (
    'rb-seed-2',
    'Mie Ayam Pangsit Hangat',
    'makanan',
    20000,
    10,
    'Mie kenyal dengan topping ayam kecap gurih manis, pangsit renyah, dan kuah kaldu hangat.',
    'Mie telur, ayam cincang bumbu rempah, pangsit, sawi hijau, daun bawang, kaldu ayam.',
    'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?auto=format&fit=crop&w=800&q=80',
    true
  ),
  (
    'rb-seed-3',
    'Es Teh Pandan Melati',
    'minuman',
    8000,
    5,
    'Teh melati dingin yang diseduh segar dengan aroma daun pandan harum dan rasa manis seimbang.',
    'Teh melati pilihan, daun pandan, gula tebu, air matang, es batu.',
    'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&w=800&q=80',
    true
  ),
  (
    'rb-seed-4',
    'Es Jeruk Nipis Madu',
    'minuman',
    12000,
    8,
    'Minuman jeruk segar dipadukan madu murni yang menyegarkan di segala suasana.',
    'Jeruk peras segar, madu alami, air dingin, potongan jeruk, es batu.',
    'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&w=800&q=80',
    true
  )
on conflict (id) do nothing;
