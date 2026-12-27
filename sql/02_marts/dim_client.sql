CREATE OR REPLACE TABLE dim_client AS
SELECT
    c.client_id,
    c.gender,
    c.birth_date,
    c.age_at_1999,
    dp.account_id,
    dp.disp_type,
    c.district_id,
    ds.district_name,
    ds.region,
    ds.avg_salary         AS district_avg_salary,
    ds.unemployment_1996  AS district_unemployment
FROM stg_client c
JOIN stg_disp dp       ON c.client_id = dp.client_id
LEFT JOIN stg_district ds ON c.district_id = ds.district_id;