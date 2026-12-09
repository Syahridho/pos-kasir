CREATE TABLE product_categories (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name       TEXT NOT NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX product_categories_name_lower_idx ON product_categories (lower(name));

INSERT INTO product_categories (name, sort_order)
VALUES
    ('Makanan', 1),
    ('Minuman', 2),
    ('Camilan', 3)
ON CONFLICT DO NOTHING;

ALTER TABLE products
    ADD COLUMN category_id UUID REFERENCES product_categories(id) ON DELETE SET NULL;

CREATE INDEX products_category_id_idx ON products (category_id);
