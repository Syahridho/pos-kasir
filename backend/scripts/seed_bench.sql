-- =============================================================================
-- SKRIP SEED DATA BESAR UNTUK UJI PERFORMA LOKAL (pos_bench)
-- PERINGATAN: JANGAN PERNAH DIJALANKAN DI DATABASE PRODUKSI!
-- Menghasilkan: 200 toko, 600 karyawan, 100.000 produk (500/toko),
--               200 shift terbuka, 100.000 transaksi + item + pembayaran.
-- =============================================================================

-- Pengaman keras: tolak eksekusi jika nama database tidak mengandung test/bench/verify.
DO $$
BEGIN
    IF current_database() !~* '(test|bench|verify)' THEN
        RAISE EXCEPTION 'DITOLAK: seed_bench.sql hanya boleh dijalankan di database uji (test/bench/verify), bukan "%".', current_database();
    END IF;
END $$;

BEGIN;

-- 1. Pastikan ada 200 toko (ID 1..200).
INSERT INTO stores (name, status)
SELECT 'Toko Bench #' || g, 'active'
FROM generate_series(1, 200) AS g
WHERE NOT EXISTS (SELECT 1 FROM stores WHERE name = 'Toko Bench #' || g);

-- Pastikan store_settings & work_schedule_settings ada untuk semua toko.
INSERT INTO store_settings (store_id, store_name, address, phone, footer_text, stock_feature_enabled)
SELECT s.id, s.name, 'Jl. Uji No. ' || s.id, '08120000' || lpad(s.id::text, 4, '0'), 'Terima kasih', true
FROM stores s
ON CONFLICT (store_id) DO NOTHING;

INSERT INTO work_schedule_settings (store_id, schedule_enabled)
SELECT s.id, true
FROM stores s
ON CONFLICT (store_id) DO NOTHING;

-- 2. Kategori default per toko (3 kategori x 200 = 600).
INSERT INTO product_categories (store_id, name, sort_order)
SELECT s.id, c.name, c.ord
FROM stores s
CROSS JOIN (VALUES ('Makanan', 1), ('Minuman', 2), ('Camilan', 3)) AS c(name, ord)
ON CONFLICT (store_id, lower(name)) DO NOTHING;

-- 3. Karyawan: 1 owner + 2 kasir per toko (600 karyawan).
INSERT INTO employees (store_id, name, email, role, status, is_active)
SELECT
    s.id,
    CASE WHEN k = 1 THEN 'Owner Toko ' || s.id ELSE 'Kasir ' || (k - 1) || ' Toko ' || s.id END,
    'bench-' || s.id || '-' || k || '@bench.local',
    CASE WHEN k = 1 THEN 'owner' ELSE 'cashier' END,
    'active',
    true
FROM stores s
CROSS JOIN generate_series(1, 3) AS k
ON CONFLICT DO NOTHING;

-- 4. Produk: 500 produk per toko (100.000 produk total).
WITH cats AS (
    SELECT store_id, id, row_number() OVER (PARTITION BY store_id ORDER BY sort_order) AS rn
    FROM product_categories
)
INSERT INTO products (store_id, name, price, category_id, is_active, track_stock, stock_quantity, low_stock_threshold)
SELECT
    s.id,
    'Produk ' || lpad(p::text, 3, '0') || ' Toko ' || s.id,
    ((p % 25) + 1) * 2000,
    c.id,
    true,
    (p % 2 = 0),
    100,
    10
FROM stores s
CROSS JOIN generate_series(1, 500) AS p
JOIN cats c ON c.store_id = s.id AND c.rn = ((p - 1) % 3) + 1;

-- 5. Shift terbuka: 1 shift aktif per toko (owner sebagai kasir).
INSERT INTO shifts (store_id, cashier_id, opening_cash, status)
SELECT e.store_id, e.id, 100000, 'open'
FROM employees e
WHERE e.role = 'owner'
ON CONFLICT DO NOTHING;

-- 6. Transaksi: 500 transaksi per toko = 100.000 transaksi selama 30 hari terakhir.
WITH store_actor AS (
    SELECT s.id AS store_id, e.id AS cashier_id, sh.id AS shift_id
    FROM stores s
    JOIN employees e ON e.store_id = s.id AND e.role = 'owner'
    JOIN shifts sh ON sh.store_id = s.id AND sh.cashier_id = e.id AND sh.status = 'open'
)
INSERT INTO sales (
    id, store_id, receipt_no, total, subtotal_amount, discount_amount,
    payment_method, status, cashier_id, shift_id, client_sale_id, created_at
)
SELECT
    gen_random_uuid(),
    sa.store_id,
    'KSR1-202612-' || lpad(n::text, 6, '0'),
    20000 + ((n % 10) * 5000),
    20000 + ((n % 10) * 5000),
    0,
    CASE WHEN n % 3 = 0 THEN 'qris' ELSE 'cash' END,
    'paid',
    sa.cashier_id,
    sa.shift_id,
    CASE WHEN n % 20 = 0 THEN gen_random_uuid() ELSE NULL END,
    now() - ((n % 30) || ' days')::interval - ((n % 720) || ' minutes')::interval
FROM store_actor sa
CROSS JOIN generate_series(1, 500) AS n;

-- 7. Jadwal kerja: 7 hari x 2 kasir x 200 toko = 2.800 baris.
INSERT INTO work_schedules (store_id, employee_id, date, kind, created_by)
SELECT
    e.store_id,
    e.id,
    CURRENT_DATE + d,
    'shift',
    e.id
FROM employees e
CROSS JOIN generate_series(0, 6) AS d
WHERE e.role = 'cashier'
ON CONFLICT DO NOTHING;

COMMIT;

ANALYZE;
