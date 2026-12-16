ALTER TABLE stores
    ADD COLUMN IF NOT EXISTS suspended_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS suspended_reason TEXT NOT NULL DEFAULT '';

CREATE TABLE IF NOT EXISTS platform_admins (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT NOT NULL,
    name TEXT NOT NULL DEFAULT 'Admin Platform',
    password_hash TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS platform_admins_email_uidx
    ON platform_admins (lower(email));

CREATE TABLE IF NOT EXISTS platform_settings (
    id INTEGER PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    registration_enabled BOOLEAN NOT NULL DEFAULT false,
    registration_allowlist TEXT NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by UUID REFERENCES platform_admins(id) ON DELETE SET NULL
);

INSERT INTO platform_settings (id, registration_enabled, registration_allowlist)
VALUES (1, false, '')
ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS platform_audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    admin_id UUID NOT NULL REFERENCES platform_admins(id) ON DELETE RESTRICT,
    action TEXT NOT NULL,
    target_store_id INTEGER REFERENCES stores(id) ON DELETE SET NULL,
    reason TEXT NOT NULL DEFAULT '',
    metadata_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    ip TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS platform_audit_logs_created_at_idx
    ON platform_audit_logs (created_at DESC);

CREATE INDEX IF NOT EXISTS platform_audit_logs_target_store_idx
    ON platform_audit_logs (target_store_id)
    WHERE target_store_id IS NOT NULL;
