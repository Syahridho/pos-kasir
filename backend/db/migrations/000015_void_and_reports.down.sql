ALTER TABLE store_settings
    DROP COLUMN IF EXISTS employee_void_window_minutes,
    DROP COLUMN IF EXISTS void_pin_hash;

DROP TABLE IF EXISTS audit_logs;

DROP INDEX IF EXISTS stock_movements_reference_id_idx;
DROP INDEX IF EXISTS sales_status_created_idx;
DROP INDEX IF EXISTS sales_payment_method_created_idx;

ALTER TABLE sales
    DROP CONSTRAINT IF EXISTS sales_void_fields_check,
    DROP CONSTRAINT IF EXISTS sales_status_check,
    DROP COLUMN IF EXISTS refund_method,
    DROP COLUMN IF EXISTS refund_amount,
    DROP COLUMN IF EXISTS void_note,
    DROP COLUMN IF EXISTS void_reason_code,
    DROP COLUMN IF EXISTS authorized_by,
    DROP COLUMN IF EXISTS voided_by,
    DROP COLUMN IF EXISTS voided_at,
    ALTER COLUMN status SET DEFAULT 'completed';

UPDATE sales
SET status = 'completed'
WHERE status = 'paid';
