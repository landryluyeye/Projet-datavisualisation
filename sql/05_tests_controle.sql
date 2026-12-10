-- =====================================================================
-- 05 · Sept requêtes de contrôle avant de brancher Power BI
-- Chaque test indique le résultat attendu.
-- =====================================================================
USE indicateursfedesdb;

-- Test 1 · Toutes les lignes sont-elles là ?
-- Attendu : 1 014 746 · 121 700 · 3 204 · 101 (100 départements + Mayotte) · 117
SELECT 'licences_2023' AS table_, COUNT(*) AS nb_lignes FROM licences_2023
UNION ALL SELECT 'clubs_2023',     COUNT(*) FROM clubs_2023
UNION ALL SELECT 'lics_histo',     COUNT(*) FROM lics_histo
UNION ALL SELECT 'population_dep', COUNT(*) FROM population_dep
UNION ALL SELECT 'dim_federation', COUNT(*) FROM dim_federation;

-- Test 2 · Totaux nationaux
-- Attendu : 16 535 056 licences et 164 949 clubs
SELECT (SELECT SUM(total) FROM licences_2023) AS licences,
       (SELECT SUM(total) FROM clubs_2023)    AS clubs;

-- Test 3 · Féminisation
-- Attendu : ≈ 6,39 M licences féminines, taux ≈ 0,3865
SELECT SUM(lic_femmes) AS femmes, SUM(lic_total) AS licences,
       ROUND(SUM(lic_femmes) / SUM(lic_total), 4) AS taux_fem
FROM v_dep_fede;

-- Test 4 · Top 10 des fédérations
-- Attendu : FF de Football en tête (plus de 2 M), puis UNSS, UGSEL, tennis, USEP, équitation
SELECT f.federation, f.famille, SUM(v.lic_total) AS licences
FROM v_dep_fede v JOIN dim_federation f ON f.code_fede = v.code_fede
GROUP BY f.federation, f.famille
ORDER BY licences DESC LIMIT 10;

-- Test 5 · Licences pour 1 000 habitants
-- Attendu : ≈ 242 en France ; Vendée ≈ 307, Yonne ≈ 201, Mayotte ≈ 136
SELECT ROUND((SELECT SUM(total) FROM licences_2023) * 1000
           / (SELECT SUM(pop_municipale) FROM population_dep)) AS lic_1000_france;

SELECT p.departement, p.nom_departement,
       ROUND(SUM(v.lic_total) * 1000 / p.pop_municipale) AS lic_1000_hab
FROM v_dep_fede v JOIN population_dep p ON p.departement = v.departement
GROUP BY p.departement, p.nom_departement, p.pop_municipale
ORDER BY lic_1000_hab DESC;

-- Test 6 · Départements sans population
-- Attendu : uniquement les codes NR et ceux des collectivités d'outre-mer (975, 977, 978, 986, 987, 988)
SELECT l.departement, COUNT(*) AS nb_lignes, SUM(l.total) AS licences
FROM licences_2023 l
LEFT JOIN population_dep p ON p.departement = l.departement
WHERE p.departement IS NULL
GROUP BY l.departement ORDER BY licences DESC;

-- Test 7 · Lignes « TOT » de l'historique
-- Attendu hors TOT : ≈ 16,17 M (2019) · 16,45 M (2023) · 17,35 M (2025)
SELECT YEAR(annee) AS an,
       SUM(lics) AS total_brut,
       SUM(CASE WHEN code_fede_ref <> 'TOT' THEN lics END) AS total_hors_tot
FROM lics_histo
WHERE YEAR(annee) IN (2019, 2023, 2025)
GROUP BY an ORDER BY an;
