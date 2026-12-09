ALTER TABLE payments
    DROP COLUMN IF EXISTS payment_reference;

ALTER TABLE sales
    DROP COLUMN IF EXISTS payment_method;
