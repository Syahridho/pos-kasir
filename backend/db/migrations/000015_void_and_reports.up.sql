UPDATE sales
SET status = 'paid'
WHERE status = 'completed';

ALTER TABLE sales
    ALTER COLUMN status SET DEFAULT 'paid',
    ADD COLUMN voided_at TIMESTAMPTZ,
    ADD COLUMN voided_by UUID REFERENCES employees(id),
    ADD COLUMN authorized_by UUID REFERENCES employees(id),
    ADD COLUMN void_reason_code TEXT NOT NULL DEFAULT '',
    ADD COLUMN void_note TEXT NOT NULL DEFAULT '',
    ADD COLUMN refund_amount BIGINT NOT NULL DEFAULT 0 CHECK (refund_amount >= 0),
    ADD COLUMN refund_method TEXT NOT NULL DEFAULT '',
    ADD CONSTRAINT sales_status_check CHECK (status IN ('pending', 'paid', 'voided')),
    ADD CONSTRAINT sales_void_fields_check CHECK (
        status <> 'voided'
        OR (
            voided_at IS NOT NULL
            AND voided_by IS NOT NULL
            AND authorized_by IS NOT NULL
            AND void_reason_code <> ''
        )
    );

CREATE INDEX IF NOT EXISTS sales_payment_method_created_idx ON sales (payment_method, created_at DESC);
CREATE INDEX IF NOT EXISTS sales_status_created_idx ON sales (status, created_at DESC);
CREATE INDEX IF NOT EXISTS stock_movements_reference_id_idx ON stock_movements (reference_id) WHERE reference_id IS NOT NULL;

CREATE TABLE audit_logs (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id    INT NOT NULL DEFAULT 1,
    actor_id    UUID NOT NULL REFERENCES employees(id),
    actor_role  TEXT NOT NULL,
    action      TEXT NOT NULL,
    entity_type TEXT NOT NULL,
    entity_id   UUID NOT NULL,
    before_data JSONB,
    after_data  JSONB,
    ip          TEXT NOT NULL DEFAULT '',
    user_agent  TEXT NOT NULL DEFAULT '',
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX audit_logs_store_created_idx ON audit_logs (store_id, created_at DESC);
CREATE INDEX audit_logs_entity_idx ON audit_logs (store_id, entity_type, entity_id);

ALTER TABLE store_settings
    ADD COLUMN void_pin_hash TEXT,
    ADD COLUMN employee_void_window_minutes INT NOT NULL DEFAULT 1440 CHECK (employee_void_window_minutes > 0);
