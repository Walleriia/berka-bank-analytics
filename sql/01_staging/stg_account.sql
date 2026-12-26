-- Staging: accounts
CREATE OR REPLACE VIEW stg_account AS
SELECT
    account_id,
    district_id,
    CASE frequency
        WHEN 'POPLATEK MESICNE'   THEN 'monthly'
        WHEN 'POPLATEK TYDNE'     THEN 'weekly'
        WHEN 'POPLATEK PO OBRATU' THEN 'after_transaction'
    END AS statement_frequency,
    strptime(CAST(date AS VARCHAR), '%y%m%d')::DATE AS opened_at
FROM read_csv('data/raw/account.csv', delim=';', header=true);