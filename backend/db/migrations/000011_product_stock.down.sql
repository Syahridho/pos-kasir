DROP INDEX IF EXISTS stock_movements_product_created_idx;
DROP TABLE IF EXISTS stock_movements;

ALTER TABLE products
    DROP COLUMN IF EXISTS low_stock_threshold,
    DROP COLUMN IF EXISTS stock_quantity,
    DROP COLUMN IF EXISTS track_stock;
