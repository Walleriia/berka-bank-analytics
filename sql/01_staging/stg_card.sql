CREATE OR REPLACE VIEW stg_card AS
SELECT 
    card_id,
    disp_id,
    type as card_type,
    strptime(issued, '%y%m%d %H:%M:%S')::DATE AS issued_at;
FROM read_csv('data/raw/card.csv', delim=';', header=true);
