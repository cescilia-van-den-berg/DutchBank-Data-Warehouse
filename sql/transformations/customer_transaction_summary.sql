-- Customer transaction summary grouped by currency.
-- Only completed transactions contribute to financial totals.

CREATE OR REPLACE VIEW customer_transaction_summary AS
SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    t.currency_code,

    COUNT(t.transaction_id) AS transaction_count,

    COUNT(t.transaction_id) FILTER (
        WHERE t.status = 'Completed'
    ) AS completed_transaction_count,

    COALESCE(SUM(
        CASE
            WHEN t.transaction_type = 'Deposit'
                 AND t.status = 'Completed'
            THEN t.amount
            ELSE 0
        END
    ), 0) AS total_deposits,

    COALESCE(SUM(
        CASE
            WHEN t.transaction_type = 'Purchase'
                 AND t.status = 'Completed'
            THEN t.amount
            ELSE 0
        END
    ), 0) AS total_purchases,

    COALESCE(SUM(
        CASE
            WHEN t.transaction_type = 'Withdrawal'
                 AND t.status = 'Completed'
            THEN t.amount
            ELSE 0
        END
    ), 0) AS total_withdrawals,

    COALESCE(SUM(
        CASE
            WHEN t.transaction_type = 'Transfer'
                 AND t.status = 'Completed'
            THEN t.amount
            ELSE 0
        END
    ), 0) AS total_transfers,

    COALESCE(SUM(
        CASE
            WHEN t.transaction_type = 'Direct Debit'
                 AND t.status = 'Completed'
            THEN t.amount
            ELSE 0
        END
    ), 0) AS total_direct_debits

FROM customers c
LEFT JOIN accounts a
    ON c.customer_id = a.customer_id
LEFT JOIN transactions t
    ON a.account_id = t.account_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    t.currency_code;