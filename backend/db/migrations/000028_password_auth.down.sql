DROP TABLE IF EXISTS auth_tokens;

ALTER TABLE employees
    DROP COLUMN IF EXISTS password_updated_at,
    DROP COLUMN IF EXISTS password_hash;
