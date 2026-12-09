DROP INDEX IF EXISTS products_category_id_idx;

ALTER TABLE products
    DROP COLUMN IF EXISTS category_id;

DROP TABLE IF EXISTS product_categories;
