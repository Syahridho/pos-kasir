ALTER TABLE store_settings
    ADD COLUMN qris_proof_default BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN qris_proof_required BOOLEAN NOT NULL DEFAULT false;

UPDATE store_settings
SET qris_proof_default = qris_proof_enabled,
    qris_proof_required = qris_proof_enabled;

ALTER TABLE store_settings
    DROP COLUMN qris_proof_enabled;
