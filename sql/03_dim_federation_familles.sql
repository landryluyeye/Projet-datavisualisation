-- =====================================================================
-- 03 · Dimension fédération et classement en 9 familles de sport
-- Un premier classement automatique par mots-clés laissait 55 fédérations
-- dans « Autres » : le classement final est fait à la main, par code.
-- =====================================================================
USE indicateursfedesdb;

DROP TABLE IF EXISTS dim_federation;
CREATE TABLE dim_federation (
  code_fede  VARCHAR(5) PRIMARY KEY,
  federation VARCHAR(120),
  famille    VARCHAR(60)
) CHARACTER SET utf8mb4;

INSERT INTO dim_federation (code_fede, federation)
SELECT DISTINCT code_fede, federation FROM licences_2023;

SET SQL_SAFE_UPDATES = 0;
UPDATE dim_federation SET famille = CASE
  WHEN code_fede IN ('105','111','115','116','129','131','133','138','140','248','264') THEN 'Sports collectifs'
  WHEN code_fede IN ('103','123','124','141','207','208','227','231','241') THEN 'Sports de raquette et de balle'
  WHEN code_fede IN ('106','110','117','118','122','204','205','212','229','254','261','268') THEN 'Arts martiaux et combat'
  WHEN code_fede IN ('102','107','119','128','137','221','228','234','249','250','265','267') THEN 'Sports nautiques'
  WHEN code_fede IN ('121','135','217','218','244','245','251','255','271','112','214') THEN 'Sports de nature et de montagne'
  WHEN code_fede LIKE '4%' OR code_fede LIKE '5%' OR code_fede LIKE '6%' THEN 'Multisports, affinitaires, handi et scolaires'
  WHEN code_fede IN ('201','202','203','206','224','233','237','243','257','258','269') THEN 'Sports aériens et mécaniques'
  WHEN code_fede IN ('210','211','213','220','226','242','209','125','126') THEN 'Précision, boules et jeux'
  ELSE 'Sports individuels'
END;
SET SQL_SAFE_UPDATES = 1;

SELECT famille, COUNT(*) AS nb FROM dim_federation GROUP BY famille ORDER BY nb DESC;
-- Attendu : 117 fédérations réparties en 9 familles
