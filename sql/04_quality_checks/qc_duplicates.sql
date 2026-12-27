SELECT 'account' AS table_name,
       COUNT(*) AS n_rows,
       COUNT(DISTINCT account_id) AS n_unique,
       COUNT(*) - COUNT(DISTINCT account_id) AS n_duplicates
FROM stg_account
UNION ALL
SELECT 'card', COUNT(*), COUNT(DISTINCT card_id), COUNT(*) - COUNT(DISTINCT card_id)
FROM stg_card
UNION ALL
SELECT 'client', COUNT(*), COUNT(DISTINCT client_id), COUNT(*) - COUNT(DISTINCT client_id)
FROM stg_client
UNION ALL
SELECT 'disp', COUNT(*), COUNT(DISTINCT disp_id), COUNT(*) - COUNT(DISTINCT disp_id)
FROM stg_disp
UNION ALL
SELECT 'loan', COUNT(*), COUNT(DISTINCT loan_id), COUNT(*) - COUNT(DISTINCT loan_id)
FROM stg_loan
UNION ALL
SELECT 'order', COUNT(*), COUNT(DISTINCT order_id), COUNT(*) - COUNT(DISTINCT order_id)
FROM stg_order
UNION ALL
SELECT 'trans', COUNT(*), COUNT(DISTINCT trans_id), COUNT(*) - COUNT(DISTINCT trans_id)
FROM stg_trans
UNION ALL
SELECT 'district', COUNT(*), COUNT(DISTINCT district_id), COUNT(*) - COUNT(DISTINCT district_id)
FROM stg_district;
