CREATE OR REPLACE VIEW stg_order AS
SELECT
    order_id,
    account_id,
    bank_to     AS recipient_bank,
    account_to  AS recipient_account,
    amount      AS order_amount,
    CASE k_symbol
        WHEN 'SIPO'     THEN 'household'
        WHEN 'UVER'     THEN 'loan_payment'
        WHEN 'POJISTNE' THEN 'insurance'
        WHEN 'LEASING'  THEN 'leasing'
    END AS order_purpose
FROM read_csv('data/raw/order.csv', delim=';', header=true);
