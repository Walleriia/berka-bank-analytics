-- Q2. How much did each client spend over the last year, excluding clients whose account was opened in the last 4 weeks?
-- "Today" = 1998-12-31 (end of data). Spend = client-initiated debits
-- (bank fees and sanction interest excluded).

-- Finding: 4,490 clients spent 933M CZK in 1998. Median spend 163k, mean 208k (a few heavy spenders pull the mean up; top client: 965k).
-- The 4-week filter excludes 0 accounts: the last account was opened on 1997-12-29. Kept for correctness. 10 accounts had no client activity in 1998 at all.
-- Note: NOT on a column with NULLs silently drops rows - fixed upstream with COALESCE in fct_transactions.
WITH params AS (
    SELECT DATE '1998-12-31' AS today
),
eligible_accounts AS (
    -- accounts opened at least 4 weeks before "today"
    SELECT da.account_id, da.owner_client_id
    FROM dim_account da, params p
    WHERE da.opened_at <= p.today - INTERVAL '4 weeks'
)
SELECT
    e.owner_client_id AS client_id,
    ROUND(SUM(t.transaction_amount), 2) AS spent_last_year
FROM eligible_accounts e
JOIN fct_transactions t ON e.account_id = t.account_id
CROSS JOIN params p
WHERE t.transaction_type = 'debit'
  AND NOT t.is_bank_generated
  AND t.trans_date > p.today - INTERVAL '1 year'
GROUP BY e.owner_client_id
ORDER BY spent_last_year DESC;