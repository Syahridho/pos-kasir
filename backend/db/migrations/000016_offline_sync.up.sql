ALTER TABLE sales
    ADD COLUMN client_sale_id    UUID,
    ADD COLUMN device_id         TEXT NOT NULL DEFAULT '',
    ADD COLUMN client_receipt_no TEXT NOT NULL DEFAULT '',
    ADD COLUMN occurred_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    ADD COLUMN source            TEXT NOT NULL DEFAULT 'online' CHECK (source IN ('online', 'offline')),
    ADD COLUMN needs_review      BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN review_reason     TEXT NOT NULL DEFAULT '',
    ADD COLUMN reviewed_by       UUID REFERENCES employees(id),
    ADD COLUMN reviewed_at       TIMESTAMPTZ;

UPDATE sales
SET occurred_at = created_at;

CREATE UNIQUE INDEX sales_client_sale_id_uidx
    ON sales (client_sale_id)
    WHERE client_sale_id IS NOT NULL;

CREATE INDEX sales_occurred_at_idx
    ON sales (occurred_at DESC, id DESC);

CREATE INDEX sales_needs_review_idx
    ON sales (needs_review)
    WHERE needs_review = true;
