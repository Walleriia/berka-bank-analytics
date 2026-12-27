CREATE OR REPLACE TABLE fct_account_month AS
WITH account_months AS (
    SELECT
        da.account_id,
        CAST(m.month_start AS DATE) AS month
    FROM dim_account da,
         generate_series(
             date_trunc('month', da.opened_at),
             DATE '1998-12-01',
             INTERVAL 1 MONTH
         ) AS m(month_start)
),
monthly AS (
    SELECT
        account_id,
        trans_month  AS month,
        COUNT(*) AS n_transactions,
        COUNT(*) FILTER (WHERE NOT COALESCE(is_bank_generated, FALSE)) AS n_client_transactions,
        SUM(transaction_amount) FILTER (WHERE transaction_type = 'credit') AS total_in,
        SUM(transaction_amount) FILTER (WHERE transaction_type = 'debit')  AS total_out,
        SUM(signed_amount) AS net_flow,
        arg_max(account_balance, trans_date) AS end_balance
    FROM fct_transactions
    GROUP BY account_id, trans_month
)
SELECT
    am.account_id,
    am.month,
    date_diff('month', date_trunc('month', da.opened_at), am.month) AS months_since_open,
    COALESCE(mo.n_transactions, 0) AS n_transactions,
    COALESCE(mo.n_client_transactions, 0) AS n_client_transactions,
    COALESCE(mo.total_in, 0) AS total_in,
    COALESCE(mo.total_out, 0) AS total_out,
    COALESCE(mo.net_flow, 0) AS net_flow,
    LAST_VALUE(mo.end_balance IGNORE NULLS) OVER (
        PARTITION BY am.account_id ORDER BY am.month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS end_balance,
    COALESCE(mo.n_client_transactions, 0) > 0 AS is_active
FROM account_months am
JOIN dim_account da ON am.account_id = da.account_id
LEFT JOIN monthly mo
       ON am.account_id = mo.account_id
      AND am.month = mo.month;
