ALTER TABLE store_settings
    ADD COLUMN qris_proof_enabled BOOLEAN NOT NULL DEFAULT false;

UPDATE store_settings
SET qris_proof_enabled = (qris_proof_default OR qris_proof_required);

ALTER TABLE store_settings
    DROP COLUMN qris_proof_default,
    DROP COLUMN qris_proof_required;
