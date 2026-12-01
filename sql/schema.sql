DROP VIEW IF EXISTS transaction_detail;
DROP VIEW IF EXISTS account_transaction_summary;
DROP VIEW IF EXISTS merchant_transaction_summary;
DROP VIEW IF EXISTS customer_transaction_summary;

DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS merchants;
DROP TABLE IF EXISTS currencies;
DROP TABLE IF EXISTS branches;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers(
    customer_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    city VARCHAR(50) NOT NULL,
    postcode VARCHAR(10) NOT NULL,
    customer_since DATE NOT NULL,
    customer_status VARCHAR(20) NOT NULL
        CHECK (customer_status IN ('Active', 'Inactive', 'Closed'))
);

CREATE TABLE branches(
    branch_id INTEGER PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    postcode VARCHAR(10) NOT NULL,
    opening_date DATE NOT NULL,
    branch_status VARCHAR(20) NOT NULL
        CHECK (branch_status IN ('Open', 'Closed'))
);

CREATE TABLE merchants(
    merchant_id INTEGER PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    merchant_category VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL
);

CREATE TABLE currencies(
    currency_code CHAR(3) PRIMARY KEY,
    currency_name VARCHAR(50) NOT NULL
);

CREATE TABLE accounts(
    account_id VARCHAR(20) PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    branch_id INTEGER NOT NULL REFERENCES branches(branch_id),
    account_type VARCHAR(20) NOT NULL,
    open_date DATE NOT NULL,
    close_date DATE,
    account_status VARCHAR(20) NOT NULL
        CHECK (account_status IN ('Active', 'Closed')),
    CHECK (close_date IS NULL OR close_date >= open_date)
);

CREATE TABLE transactions(
    transaction_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL REFERENCES accounts(account_id),
    merchant_id INTEGER REFERENCES merchants(merchant_id),
    transaction_date TIMESTAMP NOT NULL,
    transaction_type VARCHAR(30) NOT NULL
        CHECK (transaction_type IN (
            'Purchase',
            'Deposit',
            'Transfer',
            'Withdrawal',
            'Direct Debit'
        )),
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    currency_code CHAR(3) NOT NULL REFERENCES currencies(currency_code),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('Completed', 'Pending', 'Failed')),
    CHECK (
        (transaction_type = 'Purchase' AND merchant_id IS NOT NULL)
        OR
        (transaction_type <> 'Purchase' AND merchant_id IS NULL)
    )
);