ALTER TABLE store_settings
    DROP COLUMN IF EXISTS categories_seeded;

DROP INDEX IF EXISTS products_archived_at_idx;
DROP INDEX IF EXISTS products_name_lower_active_uidx;

ALTER TABLE products
    DROP COLUMN IF EXISTS updated_by,
    DROP COLUMN IF EXISTS archived_by,
    DROP COLUMN IF EXISTS archived_at;
