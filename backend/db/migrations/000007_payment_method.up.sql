ALTER TABLE sales
    ADD COLUMN payment_method TEXT NOT NULL DEFAULT 'cash' CHECK (payment_method IN ('cash', 'qris'));

ALTER TABLE payments
    ADD COLUMN payment_reference TEXT;
