
CREATE TABLE IF NOT EXISTS customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) UNIQUE NOT NULL,
    balance NUMERIC(15,2) DEFAULT 0.00 CHECK (balance >= 0)
);


CREATE TABLE IF NOT EXISTS transactions (
    transaction_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    transaction_type VARCHAR(10) CHECK (transaction_type IN ('DEPOSIT','WITHDRAW')),
    amount NUMERIC(15,2) NOT NULL CHECK (amount > 0),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE OR REPLACE FUNCTION deposit_money(p_customer_id INT, p_amount NUMERIC)
RETURNS VOID AS $$
BEGIN
    -- Update balance
    UPDATE customers
    SET balance = balance + p_amount
    WHERE customer_id = p_customer_id;

    -- Insert into transaction history
    INSERT INTO transactions (customer_id, transaction_type, amount)
    VALUES (p_customer_id, 'DEPOSIT', p_amount);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION withdraw_money(p_customer_id INT, p_amount NUMERIC)
RETURNS VOID AS $$
DECLARE
    current_balance NUMERIC;
BEGIN
    -- Check current balance
    SELECT balance INTO current_balance
    FROM customers
    WHERE customer_id = p_customer_id;

    IF current_balance < p_amount THEN
        RAISE EXCEPTION 'Insufficient balance. Current balance: %', current_balance;
    ELSE
        -- Deduct balance
        UPDATE customers
        SET balance = balance - p_amount
        WHERE customer_id = p_customer_id;

        -- Insert into transaction history
        INSERT INTO transactions (customer_id, transaction_type, amount)
        VALUES (p_customer_id, 'WITHDRAW', p_amount);
    END IF;
END;
$$ LANGUAGE plpgsql;



-- Add a sample customer
INSERT INTO customers (full_name, phone_number, balance)
VALUES ('John Doe', '254700000001', 0.00)
ON CONFLICT (phone_number) DO NOTHING;  -- Avoid duplicate insert

-- Deposit 500
SELECT deposit_money(1, 500);

-- Withdraw 200
SELECT withdraw_money(1, 200);

-- View customer balance
SELECT * FROM customers;

-- View transaction history
SELECT * FROM transactions;
