-- Ubah unique index nama produk aktif dari global menjadi per toko (store_id).
DROP INDEX IF EXISTS products_name_lower_active_uidx;

CREATE UNIQUE INDEX products_store_name_lower_active_uidx
    ON products (store_id, lower(name))
    WHERE archived_at IS NULL;
