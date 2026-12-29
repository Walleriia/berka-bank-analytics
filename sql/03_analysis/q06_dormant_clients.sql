-- Q6. Dormancy: which accounts had long breaks (> 90 days without client spending), and which are dormant right now (as of 1998-12-31)?

-- Finding: long breaks are rare - 233 accounts (5.2%) ever went > 90 days without client spending; the typical longest break is 31 days (median). 49 accounts are dormant now (no client spending in the last 90 days).
-- Signal: among accounts with long breaks, 7 of 10 loans defaulted (70%) vs 10.3% for other borrowers - but n = 10, so this is a hypothesis to test, not a conclusion. Dormancy could serve as an early-warning flag.

WITH client_ops AS (
    SELECT DISTINCT account_id, trans_date
    FROM fct_transactions
    WHERE transaction_type = 'debit'
      AND NOT is_bank_generated
),
gaps AS (
    SELECT
        account_id,
        trans_date,
        LAG(trans_date) OVER (PARTITION BY account_id ORDER BY trans_date) AS prev_date
    FROM client_ops
),
per_account AS (
    SELECT
        account_id,
        MAX(date_diff('day', prev_date, trans_date)) AS max_gap_days,
        MAX(trans_date) AS last_spend_date
    FROM gaps
    GROUP BY account_id
)
SELECT
    COUNT(*) AS n_accounts,
    COUNT(*) FILTER (WHERE max_gap_days > 90) AS n_had_long_gap,
    ROUND(100.0 * COUNT(*) FILTER (WHERE max_gap_days > 90) / COUNT(*), 1) AS pct_had_long_gap,
    MEDIAN(max_gap_days) AS median_max_gap,
    COUNT(*) FILTER (WHERE date_diff('day', last_spend_date, DATE '1998-12-31') > 90) AS n_dormant_now
FROM per_account;

-- Are accounts with long breaks riskier borrowers?

WITH client_ops AS (
    SELECT DISTINCT account_id, trans_date
    FROM fct_transactions
    WHERE transaction_type = 'debit' AND NOT is_bank_generated
),
gaps AS (
    SELECT account_id, trans_date,
           LAG(trans_date) OVER (PARTITION BY account_id ORDER BY trans_date) AS prev_date
    FROM client_ops
),
per_account AS (
    SELECT account_id, MAX(date_diff('day', prev_date, trans_date)) AS max_gap_days
    FROM gaps
    GROUP BY account_id
)
SELECT
    pa.max_gap_days > 90 AS had_long_gap,
    COUNT(*) AS n_accounts,
    COUNT(*) FILTER (WHERE da.has_loan) AS n_with_loan,
    ROUND(100.0 * AVG(da.loan_is_default::INT) FILTER (WHERE da.has_loan), 1) AS default_pct
FROM per_account pa
JOIN dim_account da ON pa.account_id = da.account_id
WHERE pa.max_gap_days IS NOT NULL
GROUP BY 1
ORDER BY 1;
