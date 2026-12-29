-- Q10. Suspicious activity: which client debits are unusually large for the account that made them?

-- Rule: amount > account mean + 4 standard deviations (z-score > 4) and amount >= 10,000 CZK.
-- Only accounts with at least 10 client debits (enough history).
-- This is a simple rule-based flag, not proven fraud.

-- Finding: the rule flags 2,613 debits (0.53% of client debits) on 1,677 accounts, all of them cash withdrawals.
-- 56% of all flags fall in June (1,472 of 2,613): the same June cash peak found in Q5.
-- So most "anomalies" are seasonal behaviour, i.e. false positives.
-- Implication: a fraud rule must account for seasonality (e.g. compare to the client's own June history), otherwise operations teams get flooded with alerts every summer.
-- Note: a first version (amount > 3x the account median) flagged 7% of debits, far too many, because some accounts have tiny median debits.

-- How common are flagged transactions?
WITH client_debits AS (
    SELECT trans_id, account_id, trans_date, transaction_operation, transaction_amount
    FROM fct_transactions
    WHERE transaction_type = 'debit'
      AND NOT is_bank_generated
),
account_profile AS (
    SELECT
        account_id,
        AVG(transaction_amount) AS mean_debit,
        STDDEV_SAMP(transaction_amount) AS sd_debit
    FROM client_debits
    GROUP BY account_id
    HAVING COUNT(*) >= 10
),
flagged AS (
    SELECT
        d.*,
        ROUND((d.transaction_amount - p.mean_debit) / p.sd_debit, 1) AS z_score
    FROM client_debits d
    JOIN account_profile p ON d.account_id = p.account_id
    WHERE d.transaction_amount > p.mean_debit + 4 * p.sd_debit
      AND d.transaction_amount >= 10000
)
SELECT
    (SELECT COUNT(*) FROM client_debits) AS n_client_debits,
    COUNT(*) AS n_flagged,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM client_debits), 2) AS pct_flagged,
    COUNT(DISTINCT account_id) AS n_accounts_flagged
FROM flagged;

-- Flags by calendar month (seasonality check)
WITH client_debits AS (
    SELECT account_id, trans_date, transaction_amount
    FROM fct_transactions
    WHERE transaction_type = 'debit'
      AND NOT is_bank_generated
),
account_profile AS (
    SELECT
        account_id,
        AVG(transaction_amount) AS mean_debit,
        STDDEV_SAMP(transaction_amount) AS sd_debit
    FROM client_debits
    GROUP BY account_id
    HAVING COUNT(*) >= 10
)
SELECT
    MONTH(d.trans_date) AS calendar_month,
    COUNT(*) AS n_flagged,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_flags
FROM client_debits d
JOIN account_profile p ON d.account_id = p.account_id
WHERE d.transaction_amount > p.mean_debit + 4 * p.sd_debit
  AND d.transaction_amount >= 10000
GROUP BY 1
ORDER BY 1;

-- Top 10 most extreme cases
WITH client_debits AS (
    SELECT account_id, trans_date, transaction_operation, transaction_amount
    FROM fct_transactions
    WHERE transaction_type = 'debit'
      AND NOT is_bank_generated
),
account_profile AS (
    SELECT
        account_id,
        AVG(transaction_amount) AS mean_debit,
        STDDEV_SAMP(transaction_amount) AS sd_debit
    FROM client_debits
    GROUP BY account_id
    HAVING COUNT(*) >= 10
)
SELECT
    d.account_id,
    d.trans_date,
    d.transaction_operation,
    d.transaction_amount,
    ROUND(p.mean_debit) AS usual_debit,
    ROUND((d.transaction_amount - p.mean_debit) / p.sd_debit, 1) AS z_score
FROM client_debits d
JOIN account_profile p ON d.account_id = p.account_id
WHERE d.transaction_amount >= 10000
ORDER BY z_score DESC
LIMIT 10;
