WITH totals AS (
    SELECT
        account_id,
        SUM(signed_amount) AS total_movements,
        MAX(trans_date)    AS last_date
    FROM stg_trans
    GROUP BY account_id
),
reconciliation AS (
    SELECT
        tot.account_id,
        tot.total_movements,
        MIN(ABS(t.account_balance - tot.total_movements)) AS gap
    FROM totals tot
    JOIN stg_trans t
      ON t.account_id = tot.account_id
     AND t.trans_date = tot.last_date
    GROUP BY tot.account_id, tot.total_movements
)
SELECT
    CASE
        WHEN gap < 0.01 THEN '1. exact match'
        WHEN gap <= 1   THEN '2. rounding difference (<= 1 CZK)'
        ELSE                 '3. real discrepancy (> 1 CZK)'
    END                 AS result,
    COUNT(*)            AS n_accounts,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct,
    ROUND(MAX(gap), 2)  AS max_gap
FROM reconciliation
GROUP BY result
ORDER BY result;
