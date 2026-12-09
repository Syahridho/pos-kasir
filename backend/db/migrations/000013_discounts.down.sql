ALTER TABLE sales
    DROP COLUMN IF EXISTS coupon_code,
    DROP COLUMN IF EXISTS discount_name,
    DROP COLUMN IF EXISTS discount_id,
    DROP COLUMN IF EXISTS discount_amount,
    DROP COLUMN IF EXISTS subtotal_amount;

DROP TABLE IF EXISTS discount_products;
DROP TABLE IF EXISTS discount_categories;
DROP INDEX IF EXISTS discounts_active_schedule_idx;
DROP INDEX IF EXISTS discounts_coupon_upper_idx;
DROP TABLE IF EXISTS discounts;
