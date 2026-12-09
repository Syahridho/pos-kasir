CREATE TABLE store_settings (
    id          INT PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    store_name  TEXT NOT NULL DEFAULT 'Toko POS',
    address     TEXT NOT NULL DEFAULT '',
    phone       TEXT NOT NULL DEFAULT '',
    footer_text TEXT NOT NULL DEFAULT 'Terima kasih atas kunjungan Anda',
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO store_settings (id, store_name, address, phone, footer_text)
VALUES (1, 'Toko POS', '', '', 'Terima kasih atas kunjungan Anda')
ON CONFLICT (id) DO NOTHING;
