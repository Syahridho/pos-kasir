DROP INDEX IF EXISTS employees_status_idx;

ALTER TABLE employees
    DROP COLUMN IF EXISTS deleted_at,
    DROP COLUMN IF EXISTS invited_by,
    DROP COLUMN IF EXISTS avatar_url,
    DROP COLUMN IF EXISTS status;
