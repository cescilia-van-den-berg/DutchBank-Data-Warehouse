# DutchBank Data Warehouse

## Project Overview

DutchBank Data Warehouse is a portfolio data engineering project built using PostgreSQL, SQL and Python.

The project simulates a banking data environment containing customers, branches, merchants, accounts, currencies and financial transactions.

The goal of the project is to demonstrate practical data engineering skills, including:

- Relational database design
- Synthetic data generation
- SQL data loading
- Table relationships and foreign keys
- Data validation
- SQL joins and aggregations
- Data transformations
- Analytical views
- Data quality considerations
- Reproducible database workflows

## Technologies

- Python
- PostgreSQL
- pgAdmin 4
- SQL
- CSV
- Git / GitHub

## What This Project Demonstrates

This project demonstrates practical experience with:

- Designing a relational database structure
- Working with primary and foreign keys
- Generating synthetic source data using Python
- Loading CSV source data into PostgreSQL
- Writing SQL queries using joins, aggregations and conditional logic
- Creating analytical views for reporting and analysis
- Validating data relationships and transaction logic
- Organising a data engineering project using Git and GitHub

## Database Structure

The database contains six related tables:

| Table | Description |
|---|---|
| `customers` | Customer information |
| `branches` | Bank branch information |
| `merchants` | Merchant information and categories |
| `currencies` | Supported currencies |
| `accounts` | Customer bank accounts and account status |
| `transactions` | Financial transactions linked to accounts and, where applicable, merchants |

### Relationships

The main relationships between the tables are:

- One customer can have multiple accounts.
- Each account belongs to one customer.
- Each account belongs to one branch.
- Each account can have multiple transactions.
- A transaction can optionally be linked to a merchant.
- Transactions reference a currency through `currency_code`.

### Pipeline Overview

```mermaid
flowchart LR
    A[Python data generators] --> B[Raw CSV files]
    B --> C[PostgreSQL tables]
    C --> D[SQL transformations]
    D --> E[Analytical views]
```

## Data Pipeline

The project follows a repeatable data pipeline:

1. Python scripts generate synthetic banking data.
2. The generated CSV files are stored in the `data/raw/` directory.
3. CSV data is loaded into PostgreSQL tables.
4. Relationships and data integrity are maintained using primary keys, foreign keys and database constraints.
5. SQL transformations create analytical views for reporting and analysis.

### Analytical Views

The project currently includes four SQL views:

| View | Purpose |
|---|---|
| `customer_transaction_summary` | Summarises transactions and completed transaction amounts by customer and currency |
| `merchant_transaction_summary` | Summarises completed purchases by merchant and currency |
| `account_transaction_summary` | Summarises transactions and completed transaction amounts by account and currency |
| `transaction_detail` | Combines transaction, account, customer and merchant information into a detailed analytical dataset |

### Currency Handling

Financial amounts are stored in their original transaction currencies.

Summary views group financial results by `currency_code` to prevent amounts in different currencies from being combined incorrectly.

Currency conversion and consolidated EUR reporting are potential future enhancements.

## Example SQL Analysis

The project can be used to answer questions such as:

- Which transaction types have the highest total completed transaction value?
- Which merchants have the highest completed purchase amounts?
- How many transactions are associated with each customer or account?
- Which transactions do not have an associated merchant?
- How do transaction amounts differ across currencies?

Example query:

```sql
SELECT
    transaction_type,
    currency_code,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount
FROM transactions
WHERE status = 'Completed'
GROUP BY
    transaction_type,
    currency_code
ORDER BY total_amount DESC;
```

## Data Validation

The initial dataset was validated using SQL queries to check:

- Row counts for each table
- Relationships between customers, accounts and transactions
- Transaction types and statuses
- Transactions with and without associated merchants
- Aggregated transaction amounts
- Customers and accounts with no transactions

The initial dataset contains:

| Table | Rows |
|---|---:|
| `customers` | 10 |
| `branches` | 5 |
| `merchants` | 15 |
| `currencies` | 4 |
| `accounts` | 15 |
| `transactions` | 50 |

The validation process confirmed that transactions without a merchant are valid for transaction types such as deposits, transfers, withdrawals and direct debits, while purchases are associated with merchants.

## Project Structure

```text
DutchBank-Data-Warehouse/
│
├── data/
│   └── raw/
│       ├── accounts.csv
│       ├── branches.csv
│       ├── currencies.csv
│       ├── customers.csv
│       ├── merchants.csv
│       └── transactions.csv
│
├── python/
│   ├── generate_all.py
│   ├── generate_accounts.py
│   ├── generate_branches.py
│   ├── generate_currencies.py
│   ├── generate_customers.py
│   ├── generate_merchants.py
│   └── generate_transactions.py
│
├── sql/
│   ├── schema.sql
│   ├── load_data.sql
│   ├── create_views.sql
│   └── transformations/
│       ├── account_transaction_summary.sql
│       ├── customer_transaction_summary.sql
│       ├── merchant_transaction_summary.sql
│       └── transaction_detail.sql
│
├── data_dictionary.md
├── project_requirements.md
├── README.md
└── .gitignore
```

## How to Run the Project

### 1. Generate the source data

From the project root, run:

```powershell
py python/generate_all.py
```

This generates the six CSV files in `data/raw/`.

### 2. Create the PostgreSQL database

For a new setup, create a PostgreSQL database named `dutchbank`.

### 3. Create the database tables

From the project root, execute:

```powershell
psql -d dutchbank -f sql/schema.sql
```

This creates the database tables and their primary key, foreign key and check constraints.

**Important:** The schema script drops existing project views and tables before recreating them. Running it against an existing database deletes the existing table data. Back up any data you want to keep before proceeding.

### 4. Load the source data

From the project root, execute:

```powershell
psql -d dutchbank -f sql/load_data.sql
```

This loads the generated CSV files into the corresponding database tables.

The loading script uses PostgreSQL's `psql` command-line tool and expects the tables to be empty.

### 5. Create the analytical views

From the project root, execute:

```powershell
psql -d dutchbank -f sql/create_views.sql
```

This creates the project's four analytical views:

- `customer_transaction_summary`
- `merchant_transaction_summary`
- `account_transaction_summary`
- `transaction_detail`