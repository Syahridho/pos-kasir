CREATE TABLE discounts (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name                TEXT NOT NULL,
    description         TEXT NOT NULL DEFAULT '',
    is_active           BOOLEAN NOT NULL DEFAULT true,
    type                TEXT NOT NULL CHECK (type IN ('percent', 'fixed')),
    value               BIGINT NOT NULL CHECK (value > 0),
    max_discount_amount BIGINT CHECK (max_discount_amount IS NULL OR max_discount_amount > 0),
    min_purchase_amount BIGINT CHECK (min_purchase_amount IS NULL OR min_purchase_amount >= 0),
    scope               TEXT NOT NULL CHECK (scope IN ('all', 'categories', 'products')),
    trigger             TEXT NOT NULL CHECK (trigger IN ('auto', 'coupon')),
    coupon_code         TEXT,
    usage_limit         INT CHECK (usage_limit IS NULL OR usage_limit > 0),
    used_count          INT NOT NULL DEFAULT 0 CHECK (used_count >= 0),
    starts_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    ends_at             TIMESTAMPTZ,
    days_of_week        SMALLINT NOT NULL DEFAULT 0,
    time_start          TEXT NOT NULL DEFAULT '',
    time_end            TEXT NOT NULL DEFAULT '',
    created_by          UUID REFERENCES employees(id),
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at          TIMESTAMPTZ,
    CHECK (ends_at IS NULL OR ends_at > starts_at),
    CHECK (type <> 'percent' OR (value >= 1 AND value <= 100))
);

CREATE UNIQUE INDEX discounts_coupon_upper_idx
    ON discounts (upper(coupon_code))
    WHERE coupon_code IS NOT NULL AND deleted_at IS NULL;

CREATE INDEX discounts_active_schedule_idx
    ON discounts (is_active, starts_at, ends_at)
    WHERE deleted_at IS NULL;

CREATE TABLE discount_categories (
    discount_id UUID NOT NULL REFERENCES discounts(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES product_categories(id) ON DELETE CASCADE,
    PRIMARY KEY (discount_id, category_id)
);

CREATE TABLE discount_products (
    discount_id UUID NOT NULL REFERENCES discounts(id) ON DELETE CASCADE,
    product_id  UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    PRIMARY KEY (discount_id, product_id)
);

ALTER TABLE sales
    ADD COLUMN subtotal_amount BIGINT NOT NULL DEFAULT 0,
    ADD COLUMN discount_amount BIGINT NOT NULL DEFAULT 0 CHECK (discount_amount >= 0),
    ADD COLUMN discount_id     UUID REFERENCES discounts(id) ON DELETE SET NULL,
    ADD COLUMN discount_name   TEXT NOT NULL DEFAULT '',
    ADD COLUMN coupon_code     TEXT NOT NULL DEFAULT '';

UPDATE sales
SET subtotal_amount = total
WHERE subtotal_amount = 0 AND total > 0;
