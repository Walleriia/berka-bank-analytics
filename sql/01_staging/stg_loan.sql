CREATE OR REPLACE VIEW stg_loan AS
SELECT 
    loan_id,
    account_id,
    strptime(CAST(date AS VARCHAR), '%y%m%d')::DATE AS loan_date,
    amount as loan_amount,
    duration as duration_months,
    payments as monthly_payment,
    CASE status
        WHEN 'A' THEN 'finished_ok'
        WHEN 'B' THEN 'finished_default'
        WHEN 'C' THEN 'running_ok'
        WHEN 'D' THEN 'running_default'
    END AS loan_status,
    status IN ('B', 'D') AS is_default,
    status IN ('A', 'B') AS is_finished
FROM read_csv('data/raw/loan.csv', delim=';', header=true);
