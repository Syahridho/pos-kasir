ALTER TABLE store_settings
    DROP COLUMN IF EXISTS qris_proof_required,
    DROP COLUMN IF EXISTS qris_proof_default;

DROP TABLE IF EXISTS payment_proofs;
