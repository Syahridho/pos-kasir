CREATE TABLE sales (
    id         UUID PRIMARY KEY,
    receipt_no TEXT NOT NULL UNIQUE,
    total      BIGINT NOT NULL CHECK (total >= 0),
    status     TEXT NOT NULL DEFAULT 'completed',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE sale_items (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sale_id        UUID NOT NULL REFERENCES sales(id),
    product_id     UUID NOT NULL REFERENCES products(id),
    name_snapshot  TEXT NOT NULL,
    price_snapshot BIGINT NOT NULL,
    qty            BIGINT NOT NULL CHECK (qty > 0),
    subtotal       BIGINT NOT NULL
);

CREATE TABLE payments (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sale_id       UUID NOT NULL REFERENCES sales(id),
    method        TEXT NOT NULL DEFAULT 'cash',
    amount        BIGINT NOT NULL,
    cash_received BIGINT NOT NULL,
    change_amount BIGINT NOT NULL,
    status        TEXT NOT NULL DEFAULT 'paid',
    paid_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);