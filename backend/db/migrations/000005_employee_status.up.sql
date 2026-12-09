ALTER TABLE employees
    ADD COLUMN status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('pending', 'active', 'inactive')),
    ADD COLUMN avatar_url TEXT NOT NULL DEFAULT '',
    ADD COLUMN invited_by UUID REFERENCES employees(id),
    ADD COLUMN deleted_at TIMESTAMPTZ;

UPDATE employees
SET status = CASE WHEN is_active THEN 'active' ELSE 'inactive' END;

CREATE INDEX employees_status_idx ON employees (status) WHERE deleted_at IS NULL;
