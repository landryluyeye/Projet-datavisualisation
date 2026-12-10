-- =====================================================================
-- 01 · Création des tables et chargement des fichiers CSV
-- Base : indicateursfedesdb (MySQL 8, utf8mb4)
-- Les CSV doivent être copiés dans le dossier autorisé par MySQL :
--   SHOW VARIABLES LIKE 'secure_file_priv';
--   (par défaut sous Windows : C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/)
-- Version nettoyée des requêtes exécutées dans Navicat (voir journal_navicat/).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS indicateursfedesdb CHARACTER SET utf8mb4;
USE indicateursfedesdb;

-- ---------------------------------------------------------------------
-- Licences 2023 par commune, fédération, sexe et âge (INJEP, données géocodées)
-- code_commune et departement élargis : les lignes « NR - Non réparti »
-- ont des codes plus longs que prévu et faisaient échouer le chargement.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS licences_2023;
CREATE TABLE licences_2023 (
  code_commune VARCHAR(30), commune VARCHAR(100), code_qpv VARCHAR(20), nom_qpv VARCHAR(150),
  departement VARCHAR(10), region VARCHAR(60), statut_geo VARCHAR(30),
  code_fede VARCHAR(5), federation VARCHAR(120),
  f_1_4 INT, f_5_9 INT, f_10_14 INT, f_15_19 INT, f_20_24 INT, f_25_29 INT, f_30_34 INT, f_35_39 INT,
  f_40_44 INT, f_45_49 INT, f_50_54 INT, f_55_59 INT, f_60_64 INT, f_65_69 INT, f_70_74 INT, f_75_79 INT,
  f_80_99 INT, f_nr INT,
  h_1_4 INT, h_5_9 INT, h_10_14 INT, h_15_19 INT, h_20_24 INT, h_25_29 INT, h_30_34 INT, h_35_39 INT,
  h_40_44 INT, h_45_49 INT, h_50_54 INT, h_55_59 INT, h_60_64 INT, h_65_69 INT, h_70_74 INT, h_75_79 INT,
  h_80_99 INT, h_nr INT,
  total INT
) CHARACTER SET utf8mb4;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/lic-data-2023.csv'
INTO TABLE licences_2023
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- ---------------------------------------------------------------------
-- Clubs 2023 par commune et fédération (INJEP, données géocodées)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS clubs_2023;
CREATE TABLE clubs_2023 (
  code_commune VARCHAR(30), commune VARCHAR(100), code_qpv VARCHAR(20), nom_qpv VARCHAR(150),
  departement VARCHAR(10), region VARCHAR(60), statut_geo VARCHAR(30),
  code_fede VARCHAR(5), federation VARCHAR(120),
  clubs_actifs INT, epa_actifs INT, total_actifs INT, clubs INT, epa INT, total INT
) CHARACTER SET utf8mb4;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/clubs-data-2023.csv'
INTO TABLE clubs_2023
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Index : accélèrent les regroupements par département et par fédération
ALTER TABLE licences_2023 ADD INDEX idx_dep (departement), ADD INDEX idx_fede (code_fede);
ALTER TABLE clubs_2023    ADD INDEX idx_dep (departement), ADD INDEX idx_fede (code_fede);

-- ---------------------------------------------------------------------
-- Licences annuelles par fédération 2002-2025 (ministère des Sports, lics_histo)
-- Attention : le fichier contient des lignes de total et de sous-total
-- (code_fede_ref = 'TOT'), à exclure de toute somme.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS lics_histo;
CREATE TABLE lics_histo (
  code_fede_2025 VARCHAR(5), code_fede_ref VARCHAR(5), federation VARCHAR(120),
  annee DATE, evol_20ans DOUBLE, evol_10ans DOUBLE, evol_5ans DOUBLE,
  lics INT, lics_100_2002 DOUBLE, lics_100_2016 DOUBLE, fede_gp VARCHAR(50)
) CHARACTER SET utf8mb4;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/lics_histo.csv'
INTO TABLE lics_histo
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(code_fede_2025, code_fede_ref, federation, annee, @e20, @e10, @e5, @lics, @l02, @l16, fede_gp)
SET evol_20ans = NULLIF(@e20,''), evol_10ans = NULLIF(@e10,''), evol_5ans = NULLIF(@e5,''),
    lics = NULLIF(@lics,''), lics_100_2002 = NULLIF(@l02,''), lics_100_2016 = NULLIF(@l16,'');

-- ---------------------------------------------------------------------
-- Population par département (INSEE, populations de référence 2023)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS population_dep;
CREATE TABLE population_dep (
  code_region VARCHAR(3), region VARCHAR(60),
  departement VARCHAR(10), nom_departement VARCHAR(60),
  nb_arr INT, nb_cantons INT, nb_communes INT,
  pop_municipale INT, pop_totale INT,
  PRIMARY KEY (departement)
) CHARACTER SET utf8mb4;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/donnees_departements.csv'
INTO TABLE population_dep
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(code_region, region, departement, nom_departement, @arr, @can, @com, pop_municipale, pop_totale)
SET nb_arr = NULLIF(@arr,''), nb_cantons = NULLIF(@can,''), nb_communes = NULLIF(@com,'');

-- Mayotte est absente du fichier départemental : ajout manuel
INSERT INTO population_dep VALUES ('06','Mayotte','976','Mayotte',NULL,NULL,17,310022,310022);

-- Contrôle rapide du chargement
SELECT 'licences' AS table_, COUNT(*) AS nb_lignes, SUM(total) AS somme_total FROM licences_2023
UNION ALL
SELECT 'clubs', COUNT(*), SUM(total) FROM clubs_2023;
-- Attendu : 1 014 746 lignes / 16 535 056 licences ; 121 700 lignes / 164 949 clubs
