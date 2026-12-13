CREATE TABLE payment_proofs (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id       INT NOT NULL DEFAULT 1,
    transaction_id UUID REFERENCES sales(id),
    client_ref     UUID NOT NULL,
    storage_path   TEXT NOT NULL,
    mime_type      TEXT NOT NULL,
    size_bytes     BIGINT NOT NULL CHECK (size_bytes > 0),
    sha256         TEXT NOT NULL,
    uploaded_by    UUID NOT NULL REFERENCES employees(id),
    uploaded_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at     TIMESTAMPTZ,
    deleted_by     UUID REFERENCES employees(id)
);

CREATE UNIQUE INDEX payment_proofs_tx_active_uidx
    ON payment_proofs (transaction_id)
    WHERE transaction_id IS NOT NULL AND deleted_at IS NULL;

CREATE UNIQUE INDEX payment_proofs_store_client_ref_uidx
    ON payment_proofs (store_id, client_ref);

CREATE INDEX payment_proofs_tx_idx
    ON payment_proofs (transaction_id);

CREATE INDEX payment_proofs_uploaded_at_idx
    ON payment_proofs (uploaded_at);

CREATE INDEX payment_proofs_orphan_cleanup_idx
    ON payment_proofs (uploaded_at)
    WHERE transaction_id IS NULL AND deleted_at IS NULL;

CREATE INDEX payment_proofs_deleted_cleanup_idx
    ON payment_proofs (deleted_at)
    WHERE deleted_at IS NOT NULL;

ALTER TABLE store_settings
    ADD COLUMN qris_proof_default BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN qris_proof_required BOOLEAN NOT NULL DEFAULT false;
