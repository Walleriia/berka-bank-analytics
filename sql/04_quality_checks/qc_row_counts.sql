-- Quality check 1: row counts per table
SELECT 'account' AS table_name, COUNT(*) AS n_rows FROM stg_account
UNION ALL
SELECT 'card',                  COUNT(*)           FROM stg_card
UNION ALL
SELECT 'client',                COUNT(*)           FROM stg_client
UNION ALL
SELECT 'disp',                  COUNT(*)           FROM stg_disp
UNION ALL
SELECT 'loan',                  COUNT(*)           FROM stg_loan
UNION ALL
SELECT 'order',                 COUNT(*)           FROM stg_order
UNION ALL
SELECT 'trans',                 COUNT(*)           FROM stg_trans
UNION ALL
SELECT 'district',              COUNT(*)           FROM stg_district
ORDER BY n_rows DESC;
