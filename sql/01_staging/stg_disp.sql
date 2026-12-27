CREATE OR REPLACE VIEW stg_disp AS
SELECT 
    disp_id,
    client_id,
    account_id,
    LOWER(type) AS disp_type
FROM read_csv('data/raw/disp.csv', delim=';', header=true);
