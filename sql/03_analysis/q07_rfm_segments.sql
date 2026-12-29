-- Q7. RFM segmentation: how can clients be grouped by Recency (days since last spend), Frequency (number of spends) and Monetary value (amount spent) in 1998?

-- Method: client-initiated debits in 1998, "today" = 1998-12-31.
-- Each dimension is scored 1-4 by quartile (NTILE), 4 = best.
-- Segment rules are a simple, explainable heuristic, not a statistical model.

-- Finding: spending is concentrated in a small group of clients.
-- "Champions" (20% of accounts: recent, frequent, high spend) generate 37.8% of all 1998 client spending.
-- Together with "Loyal, less recent" (15%) they make up 61% of spending.
-- "At risk" (20%: low recency and frequency) bring only 6.7% of spending.
-- 10 accounts had no client spending in 1998 at all.
-- Implication: premium and retention offers for Champions and Loyal, re-activation campaigns for At risk (see also Q6).

WITH rfm_base AS (
    SELECT
        da.account_id,
        date_diff('day', MAX(t.trans_date), DATE '1998-12-31') AS recency_days,
        COUNT(t.trans_id) AS frequency,
        COALESCE(SUM(t.transaction_amount), 0) AS monetary
    FROM dim_account da
    LEFT JOIN fct_transactions t
        ON da.account_id = t.account_id
        AND t.transaction_type = 'debit'
        AND NOT t.is_bank_generated
        AND YEAR(t.trans_date) = 1998
    GROUP BY da.account_id
),
rfm_scores AS (
    SELECT
        *,
        -- most recent spenders get 4, account_id breaks ties so the result is the same on every run
        NTILE(4) OVER (ORDER BY COALESCE(recency_days, 9999) DESC, account_id) AS r_score,
        NTILE(4) OVER (ORDER BY frequency, account_id) AS f_score,
        NTILE(4) OVER (ORDER BY monetary, account_id) AS m_score
    FROM rfm_base
),
segments AS (
    SELECT
        *,
        CASE
            WHEN frequency = 0 THEN '6. Inactive in 1998'
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN '1. Champions'
            WHEN f_score >= 3 AND m_score >= 3 THEN '2. Loyal, less recent'
            WHEN m_score >= 3 THEN '3. Big spenders, infrequent'
            WHEN r_score <= 2 AND f_score <= 2 THEN '5. At risk'
            ELSE '4. Regular'
        END AS segment
    FROM rfm_scores
)
SELECT
    segment,
    COUNT(*) AS n_accounts,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_accounts,
    ROUND(MEDIAN(recency_days)) AS median_recency_days,
    ROUND(MEDIAN(frequency)) AS median_frequency,
    ROUND(MEDIAN(monetary)) AS median_spend,
    ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_total_spend
FROM segments
GROUP BY segment
ORDER BY segment;
