ALTER TABLE employees
    ADD COLUMN IF NOT EXISTS google_id TEXT,
    ADD COLUMN IF NOT EXISTS google_linked_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS invite_method TEXT NOT NULL DEFAULT 'google'
        CHECK (invite_method IN ('google', 'email'));

CREATE UNIQUE INDEX IF NOT EXISTS employees_google_id_active_uidx
    ON employees (google_id)
    WHERE google_id IS NOT NULL AND deleted_at IS NULL;
