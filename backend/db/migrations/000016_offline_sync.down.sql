DROP INDEX IF EXISTS sales_needs_review_idx;
DROP INDEX IF EXISTS sales_occurred_at_idx;
DROP INDEX IF EXISTS sales_client_sale_id_uidx;

ALTER TABLE sales
    DROP COLUMN IF EXISTS reviewed_at,
    DROP COLUMN IF EXISTS reviewed_by,
    DROP COLUMN IF EXISTS review_reason,
    DROP COLUMN IF EXISTS needs_review,
    DROP COLUMN IF EXISTS source,
    DROP COLUMN IF EXISTS occurred_at,
    DROP COLUMN IF EXISTS client_receipt_no,
    DROP COLUMN IF EXISTS device_id,
    DROP COLUMN IF EXISTS client_sale_id;
