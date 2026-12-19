ALTER TABLE employees
    DROP COLUMN IF EXISTS pin_reset_by,
    DROP COLUMN IF EXISTS pin_reset_at,
    DROP COLUMN IF EXISTS pin_updated_at,
    DROP COLUMN IF EXISTS pin_hash;
