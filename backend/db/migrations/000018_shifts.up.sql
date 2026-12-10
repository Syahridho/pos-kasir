CREATE TABLE shifts (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id      INT NOT NULL DEFAULT 1,
    cashier_id    UUID NOT NULL REFERENCES employees(id),
    opened_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    closed_at     TIMESTAMPTZ,
    opening_cash  BIGINT NOT NULL CHECK (opening_cash >= 0),
    closing_cash  BIGINT CHECK (closing_cash >= 0),
    expected_cash BIGINT,
    difference    BIGINT,
    status        TEXT NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'closed')),
    note_open     TEXT NOT NULL DEFAULT '',
    note_close    TEXT NOT NULL DEFAULT ''
);

-- Satu kasir hanya boleh memiliki 1 shift berstatus open per toko pada satu waktu.
CREATE UNIQUE INDEX shifts_one_open_per_cashier_uidx
    ON shifts (store_id, cashier_id)
    WHERE status = 'open';

CREATE INDEX shifts_store_opened_idx
    ON shifts (store_id, opened_at DESC);

CREATE INDEX shifts_cashier_opened_idx
    ON shifts (cashier_id, opened_at DESC);

CREATE TABLE cash_movements (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shift_id   UUID NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
    type       TEXT NOT NULL CHECK (type IN ('in', 'out')),
    amount     BIGINT NOT NULL CHECK (amount > 0),
    reason     TEXT NOT NULL DEFAULT '',
    created_by UUID NOT NULL REFERENCES employees(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX cash_movements_shift_created_idx
    ON cash_movements (shift_id, created_at ASC);

ALTER TABLE sales
    ADD COLUMN shift_id UUID REFERENCES shifts(id);

CREATE INDEX sales_shift_id_idx
    ON sales (shift_id)
    WHERE shift_id IS NOT NULL;
