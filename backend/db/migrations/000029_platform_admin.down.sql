DROP TABLE IF EXISTS platform_audit_logs;
DROP TABLE IF EXISTS platform_settings;
DROP TABLE IF EXISTS platform_admins;

ALTER TABLE stores
    DROP COLUMN IF EXISTS suspended_reason,
    DROP COLUMN IF EXISTS suspended_at;
