CREATE OR REPLACE VIEW stg_trans AS
SELECT 
    trans_id,
    account_id,
    strptime(CAST(date AS VARCHAR), '%y%m%d')::DATE AS trans_date,
    CASE type
        WHEN 'PRIJEM' THEN 'credit'
        WHEN 'VYDAJ' THEN 'debit'
        WHEN 'VYBER' THEN 'debit'
    END AS transaction_type,
    CASE operation
        WHEN 'VYBER' THEN 'cash_withdrawal'
        WHEN 'VKLAD' THEN 'cash_deposit'
        WHEN 'PREVOD Z UCTU' THEN 'transfer_in'
        WHEN 'PREVOD NA UCET' THEN 'transfer_out'
        WHEN 'VYBER KARTOU' THEN 'card_withdrawal'
    END AS transaction_operation,
    amount as transaction_amount,
    balance as account_balance,
    CASE k_symbol
        WHEN 'SIPO' THEN 'household'
        WHEN 'POJISTNE' THEN 'insurance'
        WHEN 'DUCHOD' THEN 'pension'
        WHEN 'UVER' THEN 'loan_payment'
        WHEN 'SLUZBY' THEN 'statement_fee'
        WHEN 'SANKC. UROK' THEN 'sanction_interest'
        WHEN 'UROK' THEN 'interest_credited'
    END AS transaction_symbol,
    bank as partner_bank,
    account as partner_account,
    CASE
        WHEN type = 'PRIJEM' THEN amount
        ELSE -amount
    END AS signed_amount
FROM read_csv('data/raw/trans.csv', delim=';', header=true);
