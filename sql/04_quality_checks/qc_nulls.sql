SELECT
    'stg_trans'                                         AS table_name,
    'transaction_operation'                             AS column_name,
    COUNT(*) FILTER (WHERE transaction_operation IS NULL) AS n_null,
    ROUND(100.0 * COUNT(*) FILTER (WHERE transaction_operation IS NULL) / COUNT(*), 1) AS pct_null
FROM stg_trans
UNION ALL
SELECT 'stg_trans', 'transaction_symbol',
       COUNT(*) FILTER (WHERE transaction_symbol IS NULL),
       ROUND(100.0 * COUNT(*) FILTER (WHERE transaction_symbol IS NULL) / COUNT(*), 1)
FROM stg_trans
UNION ALL
SELECT 'stg_trans', 'partner_bank',
       COUNT(*) FILTER (WHERE partner_bank IS NULL),
       ROUND(100.0 * COUNT(*) FILTER (WHERE partner_bank IS NULL) / COUNT(*), 1)
FROM stg_trans
UNION ALL
SELECT 'stg_order', 'order_purpose',
       COUNT(*) FILTER (WHERE order_purpose IS NULL),
       ROUND(100.0 * COUNT(*) FILTER (WHERE order_purpose IS NULL) / COUNT(*), 1)
FROM stg_order
UNION ALL
SELECT 'stg_district', 'unemployment_1995',
       COUNT(*) FILTER (WHERE unemployment_1995 IS NULL),
       ROUND(100.0 * COUNT(*) FILTER (WHERE unemployment_1995 IS NULL) / COUNT(*), 1)
FROM stg_district
UNION ALL
SELECT 'stg_district', 'crimes_1995',
       COUNT(*) FILTER (WHERE crimes_1995 IS NULL),
       ROUND(100.0 * COUNT(*) FILTER (WHERE crimes_1995 IS NULL) / COUNT(*), 1)
FROM stg_district
ORDER BY pct_null DESC;
