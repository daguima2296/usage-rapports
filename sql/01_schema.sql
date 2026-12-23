-- Modèle en étoile : une table de faits (vues) et trois dimensions
CREATE OR REPLACE TABLE dim_utilisateur AS SELECT * FROM read_csv('donnees/utilisateurs.csv');
CREATE OR REPLACE TABLE dim_rapport     AS SELECT * FROM read_csv('donnees/rapports.csv');
CREATE OR REPLACE TABLE fait_vue        AS SELECT * FROM read_csv('donnees/vues.csv');

CREATE OR REPLACE TABLE dim_date AS
SELECT CAST(d AS DATE) AS date_jour, year(d) AS annee, month(d) AS mois, date_trunc('month', d) AS debut_mois
FROM generate_series(DATE '2025-01-01', DATE '2025-12-31', INTERVAL 1 DAY) t(d);
