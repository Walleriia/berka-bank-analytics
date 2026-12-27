SELECT 'account.opened_at' AS date_column,
       MIN(opened_at)      AS min_date,
       MAX(opened_at)      AS max_date
FROM stg_account
UNION ALL
SELECT 'trans.trans_date', MIN(trans_date), MAX(trans_date)
FROM stg_trans
UNION ALL
SELECT 'loan.loan_date', MIN(loan_date), MAX(loan_date)
FROM stg_loan
UNION ALL
SELECT 'card.issued_at', MIN(issued_at), MAX(issued_at)
FROM stg_card
UNION ALL
SELECT 'client.birth_date', MIN(birth_date), MAX(birth_date)
FROM stg_client;