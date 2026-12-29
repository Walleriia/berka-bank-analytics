-- Q3. Activation: what share of new accounts made at least one client-initiated debit within the first 30 days after opening?

-- Finding: 21.1% of accounts made a client debit within 30 days of opening (948 of 4,500); activation is stable across years (19.7%-22.3%).
-- Card holders activated 2.2x more often (37.3% vs 17.0%), BUT no card was issued within the first 30 days (median: 658 days after opening).
-- So the card cannot cause early activation: active clients get cards later.

WITH activated AS (
    SELECT
        account_id
    FROM fct_transactions
    WHERE transaction_type = 'debit'
     AND NOT is_bank_generated
     AND days_since_open <= 30
     GROUP BY account_id
)

-- Overall activation rate
SELECT
    COUNT(*) AS n_accounts,
    COUNT(act.account_id) AS n_activated_accounts,
    ROUND(100.0 * COUNT(act.account_id) / COUNT(*), 2) AS pct_activated_accounts
FROM dim_account da
LEFT JOIN activated act ON da.account_id = act.account_id;

-- Activation by card ownership
WITH activated AS (
    SELECT
        account_id
    FROM fct_transactions
    WHERE transaction_type = 'debit'
     AND NOT is_bank_generated
     AND days_since_open <= 30
     GROUP BY account_id
)
SELECT
    da.has_card,
    COUNT(*) AS n_accounts,
    COUNT(act.account_id) AS n_activated_accounts,
    ROUND(100.0 * COUNT(act.account_id) / COUNT(*), 2) AS pct_activated_accounts
FROM dim_account da
LEFT JOIN activated act ON da.account_id = act.account_id
GROUP BY da.has_card;

-- When are cards issued relative to account opening? (checks whether the card can explain early activation)
SELECT
    COUNT(*) AS n_cards,
    COUNT(*) FILTER (WHERE date_diff('day', a.opened_at, cr.issued_at) <= 30)
        AS issued_within_30d,
    MEDIAN(date_diff('day', a.opened_at, cr.issued_at))
        AS median_days_to_card
FROM stg_card cr
JOIN stg_disp dp ON cr.disp_id = dp.disp_id
JOIN stg_account a ON dp.account_id = a.account_id;