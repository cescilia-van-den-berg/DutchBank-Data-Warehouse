# DutchBank Data Dictionary

This document describes the fields, relationships and data rules used in the DutchBank data warehouse.

It distinguishes between database-enforced constraints and additional business rules used by the synthetic dataset.

## Data Dictionary

### Customers

| Field | Description |
|---|---|
| customer_id | Unique identifier for the customer |
| first_name | Customer's first name |
| last_name | Customer's last name |
| date_of_birth | Customer's date of birth |
| city | Customer's city |
| postcode | Customer's Dutch postcode |
| customer_since | Date the customer joined the bank |
| customer_status | Current status of the customer |

### Branches

| Field | Description |
|---|---|
| branch_id | Unique identifier for the branch |
| branch_name | Name of the branch |
| city | City where the branch is located |
| postcode | Branch postcode |
| opening_date | Date the branch opened |
| branch_status | Current status of the branch |

### Merchants

| Field | Description |
|---|---|
| merchant_id | Unique identifier for the merchant |
| merchant_name | Name of the merchant |
| merchant_category | Category of the merchant |
| city | City where the merchant is located |

### Currencies

| Field | Description |
|---|---|
| currency_code | Three-letter currency code |
| currency_name | Name of the currency |

### Accounts

| Field | Description |
|---|---|
| account_id | Unique identifier for the account |
| customer_id | Customer who owns the account |
| branch_id | Branch associated with the account |
| account_type | Type of bank account |
| open_date | Date the account was opened |
| close_date | Date the account was closed; can be empty |
| account_status | Current status of the account |

### Transactions

| Field | Description |
|---|---|
| transaction_id | Unique identifier for the transaction |
| account_id | Account associated with the transaction |
| merchant_id | Merchant associated with the transaction, when applicable |
| transaction_date | Date and time of the transaction |
| transaction_type | Type of transaction |
| amount | Transaction amount, stored as a positive value |
| currency_code | Currency used for the transaction |
| status | Current status of the transaction |

---

# DutchBank Data Rules

## Customer Rules

### customer_status

Allowed values:
- Active
- Inactive
- Closed

### Customer relationships

- Each customer must have a unique `customer_id`.
- A customer can have multiple accounts.
- A customer can have accounts at different branches.
- An account must belong to exactly one customer.
- The database does not require every customer to have an account.

## Branch Rules

### branch_status

Allowed values:
- Open
- Closed

### Branch relationships

- Each branch must have a unique `branch_id`.
- A branch can have multiple accounts.
- Each account must be associated with exactly one branch.

## Merchant Rules

### merchant_category

Categories used in the synthetic dataset:
- Supermarket
- Restaurant
- Fuel
- Clothing
- Electronics
- Travel
- Healthcare
- Entertainment
- Online Shopping
- Public Transport

### Merchant relationships

- Each merchant must have a unique `merchant_id`.
- A merchant can appear in multiple transactions.
- Purchase transactions must have an associated merchant.
- Non-purchase transactions must not have an associated merchant.

## Currency Rules

Supported currencies:
- EUR - Euro
- USD - US Dollar
- GBP - British Pound
- CHF - Swiss Franc

Rules:
- `currency_code` uses a three-character field.
- Each currency code must be unique.
- Each transaction must reference a valid currency code.

## Account Rules

### account_type

Allowed values in the synthetic dataset:
- Checking
- Savings

### account_status

Allowed values:
- Active
- Closed

### Account relationships

- Each account must have a unique `account_id`.
- Each account must belong to exactly one customer.
- Each account must be associated with exactly one branch.
- A customer can have multiple accounts.
- A branch can have multiple accounts.

### Date rules

- `open_date` cannot be after `close_date`.
- `close_date` can be empty for active accounts.
- An account marked Closed should have a `close_date`.
- An account marked Active should normally have no `close_date`.

The database enforces the date comparison between `open_date` and `close_date`. The relationship between account status and close date is a project data rule, not currently a database constraint.

## Transaction Rules

### transaction_type

Allowed values:
- Purchase
- Withdrawal
- Deposit
- Transfer
- Direct Debit

### status

Allowed values:
- Completed
- Pending
- Failed

### Transaction relationships

- Each transaction must have a unique `transaction_id`.
- Each transaction must belong to exactly one account.
- Each transaction must reference a valid currency.
- A merchant is required for Purchase transactions.
- A merchant is not permitted for other transaction types.

### Transaction amount rules

- `amount` must contain a numeric value.
- Amounts must be greater than zero.
- Amounts are stored with a maximum of two decimal places.
- Transaction type identifies the nature of the transaction.

### Transaction date rules

- `transaction_date` records the date and time of the transaction.
- A transaction should not occur before its associated account's opening date.

The transaction date rule is a project business rule and is not currently enforced by a database constraint.

## Database-Enforced Constraints

The PostgreSQL schema currently enforces:

- Primary key uniqueness.
- Foreign key relationships.
- Required values for designated `NOT NULL` columns.
- Allowed customer, branch, account and transaction statuses.
- Allowed transaction types.
- Positive transaction amounts.
- Account closing dates not preceding opening dates.
- Merchant requirements based on transaction type.

Some additional rules documented above describe the synthetic dataset rather than constraints enforced directly by PostgreSQL.