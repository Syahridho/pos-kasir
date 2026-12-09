ALTER TABLE discounts
    DROP CONSTRAINT IF EXISTS discounts_coupon_code_required_when_hidden;

ALTER TABLE discounts
    DROP COLUMN IF EXISTS show_in_pos;
