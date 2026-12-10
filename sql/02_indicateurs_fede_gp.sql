-- =====================================================================
-- 02 · Table des indicateurs clés par fédération (ministère des Sports)
-- La table indicateurs_cles_fede (124 fédérations + 1 ligne total) a été
-- importée dans Navicat à partir du CSV des indicateurs clés.
-- La colonne fede_gp contient « 1. Fédérations unisport olympiques »… :
-- on la sépare en un identifiant numérique et un libellé.
-- =====================================================================
USE indicateursfedesdb;
SET SQL_SAFE_UPDATES = 0;

ALTER TABLE indicateurs_cles_fede
  ADD COLUMN id_fede_gp TINYINT,
  ADD COLUMN nom_fede_gp VARCHAR(50);

UPDATE indicateurs_cles_fede
SET id_fede_gp  = CAST(SUBSTRING_INDEX(fede_gp, '.', 1) AS UNSIGNED),
    nom_fede_gp = TRIM(SUBSTRING(fede_gp, LOCATE('.', fede_gp) + 1));

SET SQL_SAFE_UPDATES = 1;

-- Contrôle : la ligne « 0. Toutes fédés » est un total, à ne pas additionner
SELECT fede_gp, id_fede_gp, nom_fede_gp, COUNT(*) AS nb
FROM indicateurs_cles_fede
GROUP BY 1, 2, 3 ORDER BY 2;
