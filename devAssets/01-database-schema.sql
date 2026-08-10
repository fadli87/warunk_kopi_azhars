-- =====================================================================
-- WARUNK KOPI AZHARS - DATABASE SCHEMA (Supabase / PostgreSQL)
-- Modul: POS, Admin/Owner Dashboard, Store Front
-- Skala awal: 1 outlet, skema tetap siap untuk multi-outlet (outlet_id)
-- =====================================================================

-- ---------------------------------------------------------------------
-- EXTENSIONS
-- ---------------------------------------------------------------------
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------
-- ENUM TYPES
-- ---------------------------------------------------------------------
create type staff_role as enum ('owner', 'manager', 'cashier', 'barista');
create type order_source as enum ('pos_counter', 'dine_in_qr', 'pickup', 'delivery');
create type payment_timing as enum ('upfront', 'pending');
create type order_status as enum (
  'pending', 'confirmed', 'in_progress', 'ready',
  'completed', 'cancelled'
);
create type payment_method as enum ('cash', 'qris', 'card', 'ewallet');
create type payment_status as enum ('unpaid', 'paid', 'refunded', 'failed');

-- ---------------------------------------------------------------------
-- OUTLETS (siap multi-cabang, saat ini hanya 1 row)
-- ---------------------------------------------------------------------
create table outlets (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  address text,
  phone text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- STAFF (terhubung ke auth.users Supabase)
-- ---------------------------------------------------------------------
create table staff (
  id uuid primary key references auth.users(id) on delete cascade,
  outlet_id uuid not null references outlets(id),
  full_name text not null,
  role staff_role not null default 'cashier',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- TABLES (meja fisik untuk dine-in QR)
-- ---------------------------------------------------------------------
create table tables (
  id uuid primary key default uuid_generate_v4(),
  outlet_id uuid not null references outlets(id),
  table_number text not null,
  qr_code_token text not null unique default encode(gen_random_bytes(16), 'hex'),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (outlet_id, table_number)
);

-- ---------------------------------------------------------------------
-- MENU: kategori, item, varian
-- ---------------------------------------------------------------------
create table menu_categories (
  id uuid primary key default uuid_generate_v4(),
  outlet_id uuid not null references outlets(id),
  name text not null,
  sort_order int not null default 0,
  is_active boolean not null default true
);

create table menu_items (
  id uuid primary key default uuid_generate_v4(),
  outlet_id uuid not null references outlets(id),
  category_id uuid references menu_categories(id),
  name text not null,
  description text,
  base_price numeric(12,2) not null check (base_price >= 0),
  image_url text,
  is_available boolean not null default true,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Grup varian, misal "Size", "Sugar Level", "Milk Type"
create table variant_groups (
  id uuid primary key default uuid_generate_v4(),
  menu_item_id uuid not null references menu_items(id) on delete cascade,
  name text not null,               -- e.g. 'Size'
  is_required boolean not null default true,
  allow_multiple boolean not null default false,  -- true utk topping (bisa pilih >1)
  sort_order int not null default 0
);

create table variant_options (
  id uuid primary key default uuid_generate_v4(),
  variant_group_id uuid not null references variant_groups(id) on delete cascade,
  name text not null,               -- e.g. 'Large', 'Less Sugar'
  price_delta numeric(12,2) not null default 0,  -- tambahan harga dari base_price
  is_default boolean not null default false,
  sort_order int not null default 0
);

-- ---------------------------------------------------------------------
-- INVENTORY & RECIPE (untuk cost tracking & stock alert)
-- ---------------------------------------------------------------------
create table inventory_items (
  id uuid primary key default uuid_generate_v4(),
  outlet_id uuid not null references outlets(id),
  name text not null,               -- e.g. 'Susu UHT', 'Biji Kopi Arabica'
  unit text not null,               -- e.g. 'ml', 'gram', 'pcs'
  current_stock numeric(12,2) not null default 0,
  low_stock_threshold numeric(12,2) not null default 0,
  updated_at timestamptz not null default now()
);

create table recipes (
  id uuid primary key default uuid_generate_v4(),
  menu_item_id uuid not null references menu_items(id) on delete cascade,
  variant_option_id uuid references variant_options(id),  -- null = berlaku semua varian
  inventory_item_id uuid not null references inventory_items(id),
  quantity_used numeric(12,2) not null check (quantity_used > 0)
);

-- ---------------------------------------------------------------------
-- CUSTOMERS & LOYALTY
-- ---------------------------------------------------------------------
create table customers (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  loyalty_points int not null default 0,
  created_at timestamptz not null default now()
);

create table promotions (
  id uuid primary key default uuid_generate_v4(),
  outlet_id uuid not null references outlets(id),
  code text unique,
  description text,
  discount_type text not null check (discount_type in ('percentage','fixed')),
  discount_value numeric(12,2) not null,
  is_active boolean not null default true,
  starts_at timestamptz,
  ends_at timestamptz
);

-- ---------------------------------------------------------------------
-- ORDERS
-- ---------------------------------------------------------------------
create table orders (
  id uuid primary key default uuid_generate_v4(),
  outlet_id uuid not null references outlets(id),
  order_number text not null,              -- nomor tampilan, reset harian
  source order_source not null,
  table_id uuid references tables(id),     -- diisi jika dine_in_qr
  customer_id uuid references customers(id),
  staff_id uuid references staff(id),      -- kasir yg input (utk pos_counter)
  status order_status not null default 'pending',
  payment_timing payment_timing not null default 'upfront',
  queue_number int,
  subtotal numeric(12,2) not null default 0,
  discount_total numeric(12,2) not null default 0,
  tax_total numeric(12,2) not null default 0,
  grand_total numeric(12,2) not null default 0,
  promotion_id uuid references promotions(id),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table order_items (
  id uuid primary key default uuid_generate_v4(),
  order_id uuid not null references orders(id) on delete cascade,
  menu_item_id uuid not null references menu_items(id),
  qty int not null check (qty > 0),
  unit_price numeric(12,2) not null,       -- base_price + varian saat itu (snapshot)
  notes text,
  created_at timestamptz not null default now()
);

create table order_item_variants (
  id uuid primary key default uuid_generate_v4(),
  order_item_id uuid not null references order_items(id) on delete cascade,
  variant_option_id uuid not null references variant_options(id),
  price_delta numeric(12,2) not null default 0   -- snapshot harga saat order
);

create table order_status_history (
  id uuid primary key default uuid_generate_v4(),
  order_id uuid not null references orders(id) on delete cascade,
  status order_status not null,
  changed_by uuid references staff(id),
  changed_at timestamptz not null default now()
);

create table payments (
  id uuid primary key default uuid_generate_v4(),
  order_id uuid not null references orders(id) on delete cascade,
  method payment_method not null,
  amount numeric(12,2) not null,
  status payment_status not null default 'unpaid',
  gateway_reference text,             -- id transaksi dari Midtrans/Xendit
  paid_at timestamptz,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- SHIFT MANAGEMENT (buka/tutup kasir)
-- ---------------------------------------------------------------------
create table shifts (
  id uuid primary key default uuid_generate_v4(),
  outlet_id uuid not null references outlets(id),
  staff_id uuid not null references staff(id),
  opening_cash numeric(12,2) not null default 0,
  closing_cash numeric(12,2),
  expected_cash numeric(12,2),
  variance numeric(12,2),
  opened_at timestamptz not null default now(),
  closed_at timestamptz
);

-- ---------------------------------------------------------------------
-- INDEXES
-- ---------------------------------------------------------------------
create index idx_orders_outlet_status on orders(outlet_id, status);
create index idx_orders_created_at on orders(created_at desc);
create index idx_order_items_order_id on order_items(order_id);
create index idx_menu_items_outlet on menu_items(outlet_id, is_available);
create index idx_inventory_low_stock on inventory_items(outlet_id) where current_stock <= low_stock_threshold;

-- =====================================================================
-- ROW LEVEL SECURITY (RLS)
-- =====================================================================
alter table staff enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;
alter table order_item_variants enable row level security;
alter table order_status_history enable row level security;
alter table payments enable row level security;
alter table shifts enable row level security;
alter table menu_items enable row level security;
alter table menu_categories enable row level security;
alter table variant_groups enable row level security;
alter table variant_options enable row level security;
alter table inventory_items enable row level security;
alter table recipes enable row level security;
alter table customers enable row level security;
alter table promotions enable row level security;
alter table tables enable row level security;
alter table outlets enable row level security;

-- Helper function: cek role staff yang sedang login
create or replace function current_staff_role() returns staff_role as $$
  select role from staff where id = auth.uid();
$$ language sql stable security definer;

create or replace function current_staff_outlet() returns uuid as $$
  select outlet_id from staff where id = auth.uid();
$$ language sql stable security definer;

-- Staff: hanya bisa lihat staff di outlet yang sama; hanya owner/manager yang bisa edit
create policy "staff_select_same_outlet" on staff
  for select using (outlet_id = current_staff_outlet());
create policy "staff_manage_owner_manager" on staff
  for all using (current_staff_role() in ('owner','manager'));

-- Menu: publik bisa baca (untuk Storefront tanpa login), hanya staff yang bisa ubah
create policy "menu_items_public_read" on menu_items
  for select using (is_available = true);
create policy "menu_items_staff_write" on menu_items
  for all using (outlet_id = current_staff_outlet() and current_staff_role() in ('owner','manager'));

create policy "menu_categories_public_read" on menu_categories for select using (true);
create policy "variant_groups_public_read" on variant_groups for select using (true);
create policy "variant_options_public_read" on variant_options for select using (true);

-- Orders: staff lihat/kelola order outlet-nya; customer hanya lihat order miliknya sendiri
create policy "orders_staff_all" on orders
  for all using (outlet_id = current_staff_outlet());
create policy "orders_customer_own" on orders
  for select using (customer_id = auth.uid());
create policy "orders_customer_insert" on orders
  for insert with check (customer_id = auth.uid() or customer_id is null);

create policy "order_items_via_order" on order_items
  for all using (
    exists (select 1 from orders o where o.id = order_id and
      (o.outlet_id = current_staff_outlet() or o.customer_id = auth.uid()))
  );

-- Inventory & recipes: hanya staff outlet (owner/manager penuh, cashier/barista read-only)
create policy "inventory_staff_read" on inventory_items
  for select using (outlet_id = current_staff_outlet());
create policy "inventory_owner_manager_write" on inventory_items
  for insert with check (current_staff_role() in ('owner','manager'));
create policy "inventory_owner_manager_update" on inventory_items
  for update using (current_staff_role() in ('owner','manager'));

-- Payments: staff outlet saja
create policy "payments_staff_all" on payments
  for all using (
    exists (select 1 from orders o where o.id = order_id and o.outlet_id = current_staff_outlet())
  );

-- Customers: user hanya bisa lihat/ubah datanya sendiri
create policy "customers_own_row" on customers
  for all using (id = auth.uid());

-- Tables (meja) & outlets: publik bisa baca (perlu utk resolve QR code)
create policy "tables_public_read" on tables for select using (true);
create policy "outlets_public_read" on outlets for select using (true);

-- Promotions: publik bisa baca yang aktif
create policy "promotions_public_read" on promotions
  for select using (is_active = true);
create policy "promotions_owner_manager_write" on promotions
  for all using (current_staff_role() in ('owner','manager'));

-- =====================================================================
-- TRIGGER: auto-update updated_at
-- =====================================================================
create or replace function set_updated_at() returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger trg_orders_updated_at before update on orders
  for each row execute function set_updated_at();
create trigger trg_menu_items_updated_at before update on menu_items
  for each row execute function set_updated_at();
