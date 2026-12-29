-- Q4. Retention: what share of each yearly cohort is active N months after opening? 
-- Active = made at least one client-initiated debit in that month (incoming salary/pension alone does not count).

-- Finding: retention curve is reversed vs. typical apps - activity RAMPS UP.
-- Share of accounts with client spending: ~22% in month 1, ~70% in month 3, ~97% by month 6, then stable (~97% at month 12). Virtually no churn.
-- All yearly cohorts follow the same curve: the 1996 peak (Q1) brought more clients, not different ones.
-- Implication: the critical window is the first 3 months (~30% still not spending) -> invest in onboarding, not retention.
-- Limitation: no data on closed accounts - possible survivorship bias.

WITH monthly_spenders AS (
    SELECT
        account_id, trans_month AS spend_month
    FROM fct_transactions
    WHERE transaction_type = 'debit'
      AND NOT is_bank_generated
      GROUP BY account_id, trans_month
),
activity AS (
       SELECT
        am.account_id,
        am.months_since_open,
        ms.account_id IS NOT NULL AS is_spender
    FROM fct_account_month am
    LEFT JOIN monthly_spenders ms
           ON am.account_id = ms.account_id
          AND am.month = ms.spend_month
)
SELECT
    YEAR(da.opened_at) AS cohort,
    COUNT(DISTINCT a.account_id) AS n_accounts,
    ROUND(100 * AVG(CASE WHEN a.months_since_open = 1  THEN a.is_spender::INT END), 1) AS month_1,
    ROUND(100 * AVG(CASE WHEN a.months_since_open = 3  THEN a.is_spender::INT END), 1) AS month_3,
    ROUND(100 * AVG(CASE WHEN a.months_since_open = 6  THEN a.is_spender::INT END), 1) AS month_6,
    ROUND(100 * AVG(CASE WHEN a.months_since_open = 12 THEN a.is_spender::INT END), 1) AS month_12
FROM activity a
JOIN dim_account da ON a.account_id = da.account_id
GROUP BY cohort
ORDER BY cohort;

