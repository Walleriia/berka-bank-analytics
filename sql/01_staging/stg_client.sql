CREATE OR REPLACE VIEW stg_client AS
WITH parsed AS (
    SELECT 
        client_id,
        CASE 
            WHEN CAST(SUBSTRING(birth_number, 3, 2) AS INTEGER) > 12 THEN 'F'
            ELSE 'M'
        END AS gender,  
        make_date(
            CAST(SUBSTRING(birth_number, 1, 2) AS INTEGER) + 1900,
            CASE
                WHEN CAST(SUBSTRING(birth_number, 3, 2) AS INTEGER) > 12
                THEN CAST(SUBSTRING(birth_number, 3, 2) AS INTEGER) - 50
                ELSE CAST(SUBSTRING(birth_number, 3, 2) AS INTEGER)
            END,
            CAST(SUBSTRING(birth_number, 5, 2) AS INTEGER)
        ) AS birth_date,
        district_id
    FROM read_csv('data/raw/client.csv', delim=';', header=true,types={'birth_number': 'VARCHAR'}))
SELECT
    *,
    date_sub('year', birth_date, DATE '1999-01-01') AS age_at_1999
FROM parsed;