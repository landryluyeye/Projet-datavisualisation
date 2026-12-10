-- =====================================================================
-- 06 · (Optionnel) Clés étrangères
-- Non nécessaire pour Power BI : les relations sont définies dans la vue
-- Modèle, et ODBC ne lit pas les clés étrangères. Ce script sert à protéger
-- la base lors de mises à jour futures.
-- Principe : une colonne de liaison recopie le code seulement s'il existe
-- dans la table de référence (NULL pour les lignes NR, COM et TOT).
-- Non exécuté pendant l'étude : à tester d'abord sur une copie de la base.
-- =====================================================================
USE indicateursfedesdb;
SET SQL_SAFE_UPDATES = 0;

-- 1. Licences 2023 -> départements (NR et COM exclus) et fédérations
ALTER TABLE licences_2023 ADD COLUMN dep_fk VARCHAR(10) NULL;
UPDATE licences_2023 l
JOIN population_dep p ON p.departement = l.departement
SET l.dep_fk = l.departement;
ALTER TABLE licences_2023
  ADD CONSTRAINT fk_lic_dep  FOREIGN KEY (dep_fk)    REFERENCES population_dep(departement),
  ADD CONSTRAINT fk_lic_fede FOREIGN KEY (code_fede) REFERENCES dim_federation(code_fede);

-- 2. Clubs 2023 -> départements (NR et COM exclus) et fédérations
ALTER TABLE clubs_2023 ADD COLUMN dep_fk VARCHAR(10) NULL, ADD COLUMN fede_fk VARCHAR(5) NULL;
UPDATE clubs_2023 c
JOIN population_dep p ON p.departement = c.departement
SET c.dep_fk = c.departement;
UPDATE clubs_2023 c
JOIN dim_federation f ON f.code_fede = c.code_fede
SET c.fede_fk = c.code_fede;
ALTER TABLE clubs_2023
  ADD CONSTRAINT fk_clubs_dep  FOREIGN KEY (dep_fk)  REFERENCES population_dep(departement),
  ADD CONSTRAINT fk_clubs_fede FOREIGN KEY (fede_fk) REFERENCES dim_federation(code_fede);

-- 3. Historique -> fédérations (lignes TOT et fédérations disparues exclues)
ALTER TABLE lics_histo ADD COLUMN fede_fk VARCHAR(5) NULL;
UPDATE lics_histo h
JOIN dim_federation f ON f.code_fede = h.code_fede_2025
SET h.fede_fk = h.code_fede_2025;
ALTER TABLE lics_histo
  ADD CONSTRAINT fk_histo_fede FOREIGN KEY (fede_fk) REFERENCES dim_federation(code_fede);

SET SQL_SAFE_UPDATES = 1;

-- 4. Contrôle : ce qui reste hors liaison (attendu : NR et codes COM uniquement)
SELECT departement, COUNT(*) AS nb_lignes, SUM(total) AS licences
FROM licences_2023 WHERE dep_fk IS NULL
GROUP BY departement ORDER BY licences DESC;

SELECT table_name, constraint_name, referenced_table_name
FROM information_schema.referential_constraints
WHERE constraint_schema = 'indicateursfedesdb';
-- Attendu : 5 clés étrangères

-- ---------------------------------------------------------------------
-- Retour en arrière si besoin
-- ---------------------------------------------------------------------
-- ALTER TABLE licences_2023 DROP FOREIGN KEY fk_lic_dep, DROP FOREIGN KEY fk_lic_fede, DROP COLUMN dep_fk;
-- ALTER TABLE clubs_2023    DROP FOREIGN KEY fk_clubs_dep, DROP FOREIGN KEY fk_clubs_fede, DROP COLUMN dep_fk, DROP COLUMN fede_fk;
-- ALTER TABLE lics_histo    DROP FOREIGN KEY fk_histo_fede, DROP COLUMN fede_fk;
