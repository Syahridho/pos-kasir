-- Kembalikan unique index global nama produk aktif (hanya aman sebelum ada produk bernama sama antar toko).
DROP INDEX IF EXISTS products_store_name_lower_active_uidx;

CREATE UNIQUE INDEX products_name_lower_active_uidx
    ON products (lower(name))
    WHERE archived_at IS NULL;
