SELECT 'trans -> account' AS check_name, COUNT(*) AS n_orphans
FROM stg_trans t LEFT JOIN stg_account a ON t.account_id = a.account_id
WHERE a.account_id IS NULL
UNION ALL
SELECT 'disp -> client' AS check_name, COUNT(*) AS n_orphans
FROM stg_disp d LEFT JOIN stg_client c ON d.client_id = c.client_id
WHERE c.client_id IS NULL
UNION ALL
SELECT 'loan -> account' AS check_name, COUNT(*) AS n_orphans
FROM stg_loan l LEFT JOIN stg_account a ON l.account_id = a.account_id
WHERE a.account_id IS NULL
UNION ALL
SELECT 'order -> account' AS check_name, COUNT(*) AS n_orphans
FROM stg_order o LEFT JOIN stg_account a ON o.account_id = a.account_id
WHERE a.account_id IS NULL
UNION ALL
SELECT 'card -> disp' AS check_name, COUNT(*) AS n_orphans
FROM stg_card c LEFT JOIN stg_disp d ON c.disp_id = d.disp_id
WHERE d.disp_id IS NULL
UNION ALL
SELECT 'disp -> account' AS check_name, COUNT(*) AS n_orphans
FROM stg_disp d LEFT JOIN stg_account a ON d.account_id = a.account_id
WHERE a.account_id IS NULL
UNION ALL
SELECT 'account -> district' AS check_name, COUNT(*) AS n_orphans
FROM stg_account a LEFT JOIN stg_district d ON a.district_id = d.district_id
WHERE d.district_id IS NULL
UNION ALL
SELECT 'client -> district', COUNT(*)
FROM stg_client c LEFT JOIN stg_district d ON c.district_id = d.district_id
WHERE d.district_id IS NULL;


