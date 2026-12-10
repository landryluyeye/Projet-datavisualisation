-- =====================================================================
-- 04 · Vues de synthèse lues par Power BI
-- Power BI lit quelques milliers de lignes (département × fédération)
-- au lieu du million de lignes communales.
-- =====================================================================
USE indicateursfedesdb;

-- Licences femmes / hommes / total par département et fédération
CREATE OR REPLACE VIEW v_dep_fede AS
SELECT l.departement, l.code_fede,
  SUM(f_1_4+f_5_9+f_10_14+f_15_19+f_20_24+f_25_29+f_30_34+f_35_39+f_40_44+f_45_49
     +f_50_54+f_55_59+f_60_64+f_65_69+f_70_74+f_75_79+f_80_99+f_nr) AS lic_femmes,
  SUM(h_1_4+h_5_9+h_10_14+h_15_19+h_20_24+h_25_29+h_30_34+h_35_39+h_40_44+h_45_49
     +h_50_54+h_55_59+h_60_64+h_65_69+h_70_74+h_75_79+h_80_99+h_nr) AS lic_hommes,
  SUM(l.total) AS lic_total
FROM licences_2023 l
GROUP BY l.departement, l.code_fede;

-- Clubs par département et fédération
CREATE OR REPLACE VIEW v_clubs_dep_fede AS
SELECT departement, code_fede, SUM(total) AS nb_clubs
FROM clubs_2023
GROUP BY departement, code_fede;

-- Contrôle : 16 535 056 licences, taux de féminisation ≈ 0,3865
SELECT SUM(lic_total) AS licences, SUM(lic_femmes) / SUM(lic_total) AS taux_fem FROM v_dep_fede;
