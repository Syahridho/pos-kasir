-- PERHATIAN: migrate down hanya aman dijalankan sebelum ada toko selain store_id = 1.

-- 1. Hapus index bantu berbasis store_id
DROP INDEX IF EXISTS cash_movements_store_shift_idx;
DROP INDEX IF EXISTS payments_store_sale_idx;
DROP INDEX IF EXISTS sale_items_store_sale_idx;
DROP INDEX IF EXISTS sales_store_created_idx;
DROP INDEX IF EXISTS discounts_store_active_idx;
DROP INDEX IF EXISTS stock_movements_store_product_idx;
DROP INDEX IF EXISTS products_store_active_idx;
DROP INDEX IF EXISTS employees_store_status_idx;

-- 2. Kembalikan unique constraint global lama
DROP INDEX IF EXISTS sales_store_client_sale_id_uidx;
CREATE UNIQUE INDEX sales_client_sale_id_uidx
    ON sales (client_sale_id)
    WHERE client_sale_id IS NOT NULL;

DROP INDEX IF EXISTS sales_store_receipt_no_uidx;
ALTER TABLE sales
    ADD CONSTRAINT sales_receipt_no_key UNIQUE (receipt_no);

DROP INDEX IF EXISTS discounts_store_coupon_upper_uidx;
CREATE UNIQUE INDEX discounts_coupon_upper_idx
    ON discounts (upper(coupon_code))
    WHERE coupon_code IS NOT NULL AND deleted_at IS NULL;

DROP INDEX IF EXISTS product_categories_store_name_lower_uidx;
CREATE UNIQUE INDEX product_categories_name_lower_idx
    ON product_categories (lower(name));

DROP INDEX IF EXISTS employees_email_active_uidx;
CREATE UNIQUE INDEX employees_email_lower_idx
    ON employees (lower(email));

-- 3. Hapus FK store_id pada tabel yang sebelumnya sudah punya store_id
ALTER TABLE payment_proofs DROP CONSTRAINT IF EXISTS payment_proofs_store_id_fkey;
ALTER TABLE work_audit_logs DROP CONSTRAINT IF EXISTS work_audit_logs_store_id_fkey;
ALTER TABLE shift_swap_requests DROP CONSTRAINT IF EXISTS shift_swap_requests_store_id_fkey;
ALTER TABLE work_holidays DROP CONSTRAINT IF EXISTS work_holidays_store_id_fkey;
ALTER TABLE work_schedules DROP CONSTRAINT IF EXISTS work_schedules_store_id_fkey;
ALTER TABLE leave_requests DROP CONSTRAINT IF EXISTS leave_requests_store_id_fkey;
ALTER TABLE work_shift_templates DROP CONSTRAINT IF EXISTS work_shift_templates_store_id_fkey;
ALTER TABLE work_schedule_settings DROP CONSTRAINT IF EXISTS work_schedule_settings_store_id_fkey;
ALTER TABLE shifts DROP CONSTRAINT IF EXISTS shifts_store_id_fkey;
ALTER TABLE audit_logs DROP CONSTRAINT IF EXISTS audit_logs_store_id_fkey;

-- 4. Hapus kolom store_id yang ditambahkan di migrasi ini
ALTER TABLE cash_movements DROP COLUMN IF EXISTS store_id;
ALTER TABLE payments DROP COLUMN IF EXISTS store_id;
ALTER TABLE sale_items DROP COLUMN IF EXISTS store_id;
ALTER TABLE sales DROP COLUMN IF EXISTS store_id;
ALTER TABLE discount_products DROP COLUMN IF EXISTS store_id;
ALTER TABLE discount_categories DROP COLUMN IF EXISTS store_id;
ALTER TABLE discounts DROP COLUMN IF EXISTS store_id;
ALTER TABLE stock_movements DROP COLUMN IF EXISTS store_id;
ALTER TABLE product_categories DROP COLUMN IF EXISTS store_id;
ALTER TABLE products DROP COLUMN IF EXISTS store_id;
ALTER TABLE employees DROP COLUMN IF EXISTS store_id;

-- 5. Kembalikan store_settings ke singleton id = 1
ALTER TABLE store_settings
    DROP CONSTRAINT IF EXISTS store_settings_store_id_fkey;

ALTER TABLE store_settings
    RENAME COLUMN store_id TO id;

ALTER TABLE store_settings
    ALTER COLUMN id SET DEFAULT 1;

ALTER TABLE store_settings
    ADD CONSTRAINT store_settings_id_check CHECK (id = 1);

-- 6. Hapus tabel stores
DROP TABLE IF EXISTS stores;
