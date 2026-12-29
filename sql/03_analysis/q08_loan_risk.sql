-- Q8. Loan risk: which client segments have higher default rates?

-- Default = loan status B or D (finished unpaid or running in debt).
-- Base: 682 loans, max one loan per account.

-- Finding: the overall default rate is 11.1%.
-- Card holders default far less: classic 2.3%, junior 4.8%, gold 6.3% vs 13.9% without a card.
-- As in Q3 and Q9, this is likely selection (cards go to vetted, active clients), not a protective effect of the card.
-- Regional unemployment matters moderately: 9.7% in districts with < 3% unemployment vs ~12.3% where it is 3% or more.
-- Age has little effect (10.5-11.0% up to 59), 60+ looks riskier (18.2%) but n = 33 is too small to rely on.
-- 12-month loans default less (8.4%) than longer ones (~12%).
-- Caveat: segments are small (often < 150 loans), so differences of 1-2 pp are within noise.

-- By card type
SELECT
    COALESCE(card_type, 'no card') AS card_type,
    COUNT(*) AS n_loans,
    ROUND(100.0 * AVG(loan_is_default::INT), 1) AS default_pct
FROM dim_account
WHERE has_loan
GROUP BY 1
ORDER BY 1;

-- By unemployment rate in the account's district (1996)
SELECT
    CASE
        WHEN ds.unemployment_1996 < 3 THEN '1. < 3%'
        WHEN ds.unemployment_1996 < 5 THEN '2. 3-5%'
        ELSE '3. 5%+'
    END AS unemployment_group,
    COUNT(*) AS n_loans,
    ROUND(100.0 * AVG(da.loan_is_default::INT), 1) AS default_pct
FROM dim_account da
JOIN stg_district ds ON da.district_id = ds.district_id
WHERE da.has_loan
GROUP BY 1
ORDER BY 1;

-- By owner age
SELECT
    CASE
        WHEN owner_age < 30 THEN '1. < 30'
        WHEN owner_age < 45 THEN '2. 30-44'
        WHEN owner_age < 60 THEN '3. 45-59'
        ELSE '4. 60+'
    END AS age_group,
    COUNT(*) AS n_loans,
    ROUND(100.0 * AVG(loan_is_default::INT), 1) AS default_pct
FROM dim_account
WHERE has_loan
GROUP BY 1
ORDER BY 1;

-- By loan term
SELECT
    duration_months,
    COUNT(*) AS n_loans,
    ROUND(100.0 * AVG(is_default::INT), 1) AS default_pct
FROM stg_loan
GROUP BY 1
ORDER BY 1;
