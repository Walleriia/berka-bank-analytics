-- Q5. How did client spending evolve month by month, and what is the trend once noise is smoothed out (3-month moving average)?

-- Finding: strong seasonality in client spending. Spend per active client spikes every January (~26k CZK) and June (~25k) vs ~16-17k in typical months, followed by a February dip (~13k). December is moderately higher.
-- Peaks are driven by cash withdrawals. Hypotheses: summer holidays (June), annual payments / post-holiday spending (January).
-- Implications: plan cash availability for Jan/Jun; compare spending YoY, not MoM (a Feb drop vs Jan is normal).

WITH monthly AS (
    SELECT
        trans_month AS month,
        SUM(transaction_amount) AS client_spend,
        COUNT(DISTINCT account_id) AS n_spenders
    FROM fct_transactions
    WHERE transaction_type = 'debit'
      AND NOT is_bank_generated
    GROUP BY trans_month
)
SELECT
    month,
    ROUND(client_spend / 1e6, 2) AS spend_mln,
    ROUND(AVG(client_spend) OVER (ORDER BY month
          ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) / 1e6, 2) AS spend_ma3_mln,
    n_spenders,
    ROUND(client_spend / n_spenders) AS spend_per_spender
FROM monthly
ORDER BY month;
