-- Q9. Do card holders spend more? Does it depend on card type? Spend = client-initiated debits in 1998.

-- Finding: spend rises with card tier. Median 1998 spend: gold 310k, classic 277k, junior 233k vs 126k for accounts without a card (2.5x gap between gold and no card).
-- This does NOT show that cards drive spending: cards are issued to selected clients (~2 years after opening, see Q3c), so high spenders get cards, not the other way round. Causal effect would need a before/after comparison or an experiment.
WITH spend_1998 AS (
    SELECT account_id, SUM(transaction_amount) AS spent
    FROM fct_transactions
    WHERE transaction_type = 'debit'
      AND NOT is_bank_generated
      AND YEAR(trans_date) = 1998
    GROUP BY account_id
)
SELECT
    COALESCE(da.card_type, 'no card') AS card_type,
    COUNT(*) AS n_accounts,
    ROUND(MEDIAN(COALESCE(s.spent, 0))) AS median_spend,
    ROUND(AVG(COALESCE(s.spent, 0))) AS avg_spend
FROM dim_account da
LEFT JOIN spend_1998 s ON da.account_id = s.account_id
GROUP BY 1
ORDER BY median_spend DESC;