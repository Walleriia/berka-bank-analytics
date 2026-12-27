CREATE OR REPLACE VIEW stg_district AS
SELECT
    A1                          AS district_id,
    A2                          AS district_name,
    A3                          AS region,
    A4                          AS population,
    A9                          AS n_cities,
    A10                         AS urban_ratio,
    A11                         AS avg_salary,
    TRY_CAST(A12 AS DOUBLE)     AS unemployment_1995,
    A13                         AS unemployment_1996,
    A14                         AS entrepreneurs_per_1000,
    TRY_CAST(A15 AS INTEGER)    AS crimes_1995,
    A16                         AS crimes_1996
FROM read_csv('data/raw/district.csv', delim=';', header=true);
