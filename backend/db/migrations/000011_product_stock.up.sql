ALTER TABLE products
    ADD COLUMN track_stock BOOLEAN NOT NULL DEFAULT false,
    ADD COLUMN stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    ADD COLUMN low_stock_threshold INT NOT NULL DEFAULT 5 CHECK (low_stock_threshold >= 0);

CREATE TABLE stock_movements (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id     UUID NOT NULL REFERENCES products(id),
    type           TEXT NOT NULL CHECK (type IN ('restock', 'sale', 'adjustment', 'initial')),
    quantity_delta INT NOT NULL,
    quantity_after INT NOT NULL CHECK (quantity_after >= 0),
    note           TEXT NOT NULL DEFAULT '',
    reference_id   UUID,
    created_by     UUID REFERENCES employees(id),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX stock_movements_product_created_idx
    ON stock_movements (product_id, created_at DESC);
