-- =====================================================================
-- SEED DATA - WARUNK KOPI AZHARS
-- Jalankan script ini di Supabase SQL Editor
-- =====================================================================

-- 1. OUTLET
do $$
declare
  v_outlet_id uuid := '00000000-0000-0000-0000-000000000001'::uuid;
begin
  insert into outlets (id, name, address, phone)
  values (v_outlet_id, 'Warunk Kopi Azhars', 'Jl. Merdeka No. 123, Bandung', '081234567890')
  on conflict (id) do nothing;
end $$;

-- 2. TABLES (Meja 1-5)
do $$
declare
  v_outlet_id uuid := '00000000-0000-0000-0000-000000000001'::uuid;
begin
  insert into tables (outlet_id, table_number) values
    (v_outlet_id, '1'),
    (v_outlet_id, '2'),
    (v_outlet_id, '3'),
    (v_outlet_id, '4'),
    (v_outlet_id, '5')
  on conflict (outlet_id, table_number) do nothing;
end $$;

-- 3. STAFF & AUTH USERS (owner, manager, cashier, barista)
-- Memasukkan 4 user ke auth.users
-- Password semua adalah: password123
do $$
declare
  v_outlet_id uuid := '00000000-0000-0000-0000-000000000001'::uuid;
  v_owner_id uuid := gen_random_uuid();
  v_manager_id uuid := gen_random_uuid();
  v_cashier_id uuid := gen_random_uuid();
  v_barista_id uuid := gen_random_uuid();
begin
  -- Hapus user lama jika ada (untuk development, opsional)
  delete from auth.users where email in ('owner@warunk.com', 'manager@warunk.com', 'cashier@warunk.com', 'barista@warunk.com');

  -- Insert auth.users
  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values 
    (v_owner_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'owner@warunk.com', crypt('password123', gen_salt('bf')), now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),
    (v_manager_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'manager@warunk.com', crypt('password123', gen_salt('bf')), now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),
    (v_cashier_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'cashier@warunk.com', crypt('password123', gen_salt('bf')), now(), '{"provider":"email","providers":["email"]}', '{}', now(), now()),
    (v_barista_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'barista@warunk.com', crypt('password123', gen_salt('bf')), now(), '{"provider":"email","providers":["email"]}', '{}', now(), now());

  -- Insert ke tabel staff di public schema
  insert into staff (id, outlet_id, full_name, role) values
    (v_owner_id, v_outlet_id, 'Budi Owner', 'owner'),
    (v_manager_id, v_outlet_id, 'Andi Manager', 'manager'),
    (v_cashier_id, v_outlet_id, 'Siti Cashier', 'cashier'),
    (v_barista_id, v_outlet_id, 'Reza Barista', 'barista');
end $$;

-- 4. MENU CATEGORIES & ITEMS
do $$
declare
  v_outlet_id uuid := '00000000-0000-0000-0000-000000000001'::uuid;
  c_minuman uuid := gen_random_uuid();
  c_makanan uuid := gen_random_uuid();
  c_snack uuid := gen_random_uuid();
  
  -- Item IDs
  i_aren uuid := gen_random_uuid();
  i_americano uuid := gen_random_uuid();
  i_latte uuid := gen_random_uuid();
  i_matcha uuid := gen_random_uuid();
  i_tea uuid := gen_random_uuid();
  
  i_indomie uuid := gen_random_uuid();
  i_nasgor uuid := gen_random_uuid();
  i_ricebowl uuid := gen_random_uuid();
  
  i_frenchfries uuid := gen_random_uuid();
  i_pisgor uuid := gen_random_uuid();
  
  -- Variant groups
  vg_size_aren uuid := gen_random_uuid();
  vg_sugar_aren uuid := gen_random_uuid();
  vg_topping_indomie uuid := gen_random_uuid();
begin
  -- Categories
  insert into menu_categories (id, outlet_id, name, sort_order) values
    (c_minuman, v_outlet_id, 'Minuman', 1),
    (c_makanan, v_outlet_id, 'Makanan Utama', 2),
    (c_snack, v_outlet_id, 'Cemilan', 3);

  -- Menu Items (Minuman)
  insert into menu_items (id, outlet_id, category_id, name, description, base_price, sort_order) values
    (i_aren, v_outlet_id, c_minuman, 'Kopi Susu Gula Aren', 'Signature kopi susu dengan gula aren asli', 18000, 1),
    (i_americano, v_outlet_id, c_minuman, 'Americano', 'Espresso shot dengan air', 15000, 2),
    (i_latte, v_outlet_id, c_minuman, 'Cafe Latte', 'Espresso dengan steamed milk', 20000, 3),
    (i_matcha, v_outlet_id, c_minuman, 'Matcha Latte', 'Premium matcha import', 22000, 4),
    (i_tea, v_outlet_id, c_minuman, 'Lemon Tea', 'Teh segar dengan perasan lemon', 12000, 5);

  -- Menu Items (Makanan)
  insert into menu_items (id, outlet_id, category_id, name, description, base_price, sort_order) values
    (i_indomie, v_outlet_id, c_makanan, 'Indomie Goreng Spesial', 'Indomie goreng dengan telur', 12000, 6),
    (i_nasgor, v_outlet_id, c_makanan, 'Nasi Goreng Gila', 'Nasi goreng pedas mantap', 25000, 7),
    (i_ricebowl, v_outlet_id, c_makanan, 'Rice Bowl Chicken Katsu', 'Nasi dengan chicken katsu saus teriyaki', 28000, 8);

  -- Menu Items (Cemilan)
  insert into menu_items (id, outlet_id, category_id, name, description, base_price, sort_order) values
    (i_frenchfries, v_outlet_id, c_snack, 'French Fries', 'Kentang goreng renyah', 15000, 9),
    (i_pisgor, v_outlet_id, c_snack, 'Pisang Goreng Keju', 'Pisang goreng manis dengan parutan keju', 18000, 10);

  -- Variants untuk Kopi Susu Aren
  insert into variant_groups (id, menu_item_id, name, is_required, allow_multiple, sort_order) values
    (vg_size_aren, i_aren, 'Ukuran', true, false, 1),
    (vg_sugar_aren, i_aren, 'Level Gula', true, false, 2);

  insert into variant_options (variant_group_id, name, price_delta, is_default, sort_order) values
    (vg_size_aren, 'Regular', 0, true, 1),
    (vg_size_aren, 'Large', 4000, false, 2),
    (vg_sugar_aren, 'Normal', 0, true, 1),
    (vg_sugar_aren, 'Less Sugar', 0, false, 2);

  -- Variants untuk Indomie
  insert into variant_groups (id, menu_item_id, name, is_required, allow_multiple, sort_order) values
    (vg_topping_indomie, i_indomie, 'Tambahan Topping', false, true, 1);

  insert into variant_options (variant_group_id, name, price_delta, is_default, sort_order) values
    (vg_topping_indomie, 'Telur Dadar', 4000, false, 1),
    (vg_topping_indomie, 'Kornet', 5000, false, 2),
    (vg_topping_indomie, 'Keju', 3000, false, 3);
end $$;
