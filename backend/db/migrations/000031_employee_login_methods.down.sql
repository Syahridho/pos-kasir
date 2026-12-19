DROP INDEX IF EXISTS employees_google_id_active_uidx;

ALTER TABLE employees
    DROP COLUMN IF EXISTS invite_method,
    DROP COLUMN IF EXISTS google_linked_at,
    DROP COLUMN IF EXISTS google_id;
