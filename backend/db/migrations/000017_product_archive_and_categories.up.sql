ALTER TABLE products
    ADD COLUMN archived_at TIMESTAMPTZ,
    ADD COLUMN archived_by UUID REFERENCES employees(id),
    ADD COLUMN updated_by  UUID REFERENCES employees(id);

UPDATE products
SET archived_at = updated_at
WHERE is_active = false AND archived_at IS NULL;

-- Pastikan tidak ada nama duplikat case-insensitive pada produk aktif sebelum membuat unique index.
WITH dups AS (
    SELECT id, ROW_NUMBER() OVER (PARTITION BY lower(name) ORDER BY created_at ASC, id ASC) AS rn
    FROM products
    WHERE archived_at IS NULL
)
UPDATE products p
SET name = left(p.name, 90) || ' (' || dups.rn || ')'
FROM dups
WHERE p.id = dups.id AND dups.rn > 1;

CREATE UNIQUE INDEX products_name_lower_active_uidx
    ON products (lower(name))
    WHERE archived_at IS NULL;

CREATE INDEX IF NOT EXISTS products_archived_at_idx
    ON products (archived_at);

ALTER TABLE store_settings
    ADD COLUMN categories_seeded BOOLEAN NOT NULL DEFAULT true;
