-- Load raw CSV data into PostgreSQL tables
-- Execute this script using psql from the project root directory.
--
-- Tables are loaded in dependency order:
-- 1. Independent tables
-- 2. Accounts (references customers and branches)
-- 3. Transactions (references accounts, merchants and currencies)

\copy customers
FROM 'data/raw/customers.csv'
WITH (FORMAT csv, HEADER true);

\copy branches
FROM 'data/raw/branches.csv'
WITH (FORMAT csv, HEADER true);

\copy merchants
FROM 'data/raw/merchants.csv'
WITH (FORMAT csv, HEADER true);

\copy currencies
FROM 'data/raw/currencies.csv'
WITH (FORMAT csv, HEADER true);

\copy accounts
FROM 'data/raw/accounts.csv'
WITH (FORMAT csv, HEADER true);

\copy transactions
FROM 'data/raw/transactions.csv'
WITH (FORMAT csv, HEADER true);