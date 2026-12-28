-- Q1. How many new accounts were opened each month, and how did it change month over month?
-- Finding: growth was uneven. After 1,139 accounts in 1993, openings fell 61% in 1994, recovered in 1995 and peaked in 1996 (1,363, 2x vs 1995), before dropping 34% in 1997.
-- The 1996 peak was a step change, not gradual growth: openings doubled from Dec 1995 (50) to Jan 1996 (106) and fell back in Jan 1997 (125 -> 66).
-- This points to something tied to calendar year 1996 (campaign? pricing?) - not explained by the data, worth checking. No strong seasonality.
WITH monthly AS (
    SELECT
        CAST(date_trunc('month', opened_at) AS DATE) AS month,
        COUNT(*) AS new_accounts
    FROM dim_account
    GROUP BY month
),
with_prev AS (
    SELECT
        month,
        new_accounts,
        LAG(new_accounts) OVER (ORDER BY month) AS prev_new_accounts
    FROM monthly    
)
SELECT
    month,
    new_accounts,
    prev_new_accounts,
    ROUND(100.0 * (new_accounts - prev_new_accounts) / NULLIF(prev_new_accounts, 0), 1) AS change_in_new_accounts_pct
FROM with_prev
ORDER BY change_in_new_accounts_pct desc;
-- Yearly totals
SELECT YEAR(opened_at) AS year, COUNT(*) AS new_accounts
FROM dim_account
GROUP BY 1
ORDER BY 1;