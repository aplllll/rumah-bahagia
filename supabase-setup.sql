-- Jalankan SQL ini di SQL Editor project Supabase Rumah Bahagia (v3)

create table if not exists public.kasir_menus (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  category text not null check (category in ('makanan', 'minuman')),
  price integer not null check (price >= 0),
  coupon_per_item integer default 0 not null check (coupon_per_item >= 0),
  description text default '' not null,
  ingredients text default '' not null,
  image_url text default '' not null,
  is_available boolean default true not null,
  created_at timestamptz default now() not null
);

alter table public.kasir_menus add column if not exists coupon_per_item integer default 0 not null;
alter table public.kasir_menus add column if not exists description text default '' not null;
alter table public.kasir_menus add column if not exists ingredients text default '' not null;
alter table public.kasir_menus add column if not exists image_url text default '' not null;

create table if not exists public.kasir_orders (
  id uuid default gen_random_uuid() primary key,
  table_number text not null,
  buyer_token text default '' not null,
  items jsonb not null,
  total_price integer not null check (total_price >= 0),
  total_coupons integer default 0 not null check (total_coupons >= 0),
  note text default '',
  status text default 'baru' not null check (status in ('baru', 'diproses', 'selesai')),
  created_at timestamptz default now() not null
);

alter table public.kasir_orders add column if not exists buyer_token text default '' not null;
alter table public.kasir_orders add column if not exists total_coupons integer default 0 not null;

-- Aktifkan Realtime untuk tabel pesanan
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime' and tablename = 'kasir_orders'
  ) then
    alter publication supabase_realtime add table public.kasir_orders;
  end if;
end $$;

-- Row Level Security (RLS)
alter table public.kasir_menus enable row level security;
alter table public.kasir_orders enable row level security;

-- Pembeli (anon) bisa membaca menu & membuat pesanan, sedangkan ubah/hapus menu & status order hanya untuk user terautentikasi (admin)
drop policy if exists "public_read_menus" on public.kasir_menus;
create policy "public_read_menus" on public.kasir_menus
  for select using (true);

drop policy if exists "auth_manage_menus" on public.kasir_menus;
create policy "auth_manage_menus" on public.kasir_menus
  for all to authenticated using (true) with check (true);

drop policy if exists "public_insert_orders" on public.kasir_orders;
create policy "public_insert_orders" on public.kasir_orders
  for insert with check (true);

drop policy if exists "public_read_orders" on public.kasir_orders;
create policy "public_read_orders" on public.kasir_orders
  for select using (true);

drop policy if exists "auth_update_orders" on public.kasir_orders;
create policy "auth_update_orders" on public.kasir_orders
  for update to authenticated using (true) with check (true);

drop policy if exists "auth_delete_orders" on public.kasir_orders;
create policy "auth_delete_orders" on public.kasir_orders
  for delete to authenticated using (true);

-- Data contoh awal (1 kupon = Rp 10)
insert into public.kasir_menus (name, category, price, coupon_per_item, description, ingredients, image_url, is_available)
select * from (values
  (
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
    'Es Jeruk Nipis Madu',
    'minuman',
    12000,
    8,
    'Minuman jeruk segar dipadukan madu murni yang menyegarkan di segala suasana.',
    'Jeruk peras segar, madu alami, air dingin, potongan jeruk, es batu.',
    'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&w=800&q=80',
    true
  )
) as v(name, category, price, coupon_per_item, description, ingredients, image_url, is_available)
where not exists (select 1 from public.kasir_menus);
