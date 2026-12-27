CREATE OR REPLACE TABLE dim_account AS
SELECT
    a.account_id,
    a.opened_at,
    a.statement_frequency,
    a.district_id,
    -- owner
    c.client_id AS owner_client_id,
    c.gender AS owner_gender,
    c.age_at_1999 AS owner_age,
    -- card
    cr.card_id IS NOT NULL AS has_card,
    cr.card_type,
    -- loan
    l.loan_id IS NOT NULL AS has_loan,
    l.loan_amount,
    l.loan_status,
    l.is_default AS loan_is_default
FROM stg_account a
JOIN stg_disp dp ON a.account_id = dp.account_id AND dp.disp_type = 'owner'
JOIN stg_client c ON dp.client_id = c.client_id
LEFT JOIN stg_card cr ON dp.disp_id = cr.disp_id
LEFT JOIN stg_loan l ON a.account_id = l.account_id;