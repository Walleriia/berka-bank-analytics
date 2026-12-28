-- Mart: one row per transaction, enriched with account attributes
CREATE OR REPLACE TABLE fct_transactions AS
SELECT
    t.trans_id,
    t.account_id,
    t.trans_date,
    CAST(date_trunc('month', t.trans_date) AS DATE) AS trans_month,
    date_diff('day', da.opened_at, t.trans_date) AS days_since_open,
    t.transaction_type,
    t.transaction_operation,
    t.transaction_symbol,
    t.transaction_amount,
    t.signed_amount,
    t.account_balance,
    -- COALESCE: transactions with no symbol (NULL) are client operations, not bank ones
    COALESCE(t.transaction_symbol IN ('interest_credited', 'statement_fee', 'sanction_interest'), FALSE) AS is_bank_generated,
    da.opened_at,
    da.district_id,
    da.owner_gender,
    da.owner_age,
    da.has_card,
    da.has_loan
FROM stg_trans t
JOIN dim_account da ON t.account_id = da.account_id;
