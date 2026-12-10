# Les licencié·es sportif·ves en France : état des lieux 2023 et effet des JO de Paris 2024

Projet de datavisualisation réalisé avec **MySQL** et **Power BI** à partir de données ouvertes (INJEP, ministère des Sports, INSEE).
L'étude décrit où se trouvent les 16,5 millions de licences sportives en France, quelle place y occupent les femmes, quelle est la taille des clubs et si les Jeux olympiques et paralympiques de Paris 2024 ont fait bouger les chiffres.

![Page d'accueil du rapport Power BI](images/01_accueil.png)

**Outils** : MySQL 8 · Navicat · SQL · pilote MySQL Connector/ODBC · Power BI Desktop · DAX

**Livrables** : [rapport Power BI (PDF, 6 pages)](docs/rapport_power_bi.pdf) · [présentation (PDF)](docs/presentation_15min.pdf) · [guide de retour d'expérience (PDF)](docs/guide_retex.pdf)

---

## Sommaire
1. [Contexte et questions](#1-contexte-et-questions)
2. [Données](#2-données)
3. [Démarche](#3-démarche)
4. [Modèle de données](#4-modèle-de-données)
5. [Résultats](#5-résultats)
6. [Méthode et limites](#6-méthode-et-limites)
7. [Reproduire le projet](#7-reproduire-le-projet)
8. [Organisation du dépôt](#8-organisation-du-dépôt)

---

## 1. Contexte et questions

Une **licence** est l'adhésion à une fédération sportive agréée par le ministère chargé des Sports. Les données de licences permettent de mesurer la pratique sportive **encadrée en club** sur tout le territoire, Outre-mer compris.

| # | Question | Page du rapport |
|---|---|---|
| Q1 | Où se trouvent les licencié·es ? | Répartition territoriale |
| Q2 | Quelle place pour les femmes ? | Féminisation |
| Q3 | Certains départements sont-ils plus sportifs que d'autres, à population égale ? | Disparités territoriales |
| Q4 | Les clubs sont-ils grands ou petits selon les sports ? | Clubs et licenciés |
| Q5 | Les fédérations ont-elles gagné des licencié·es après les JO 2024 ? | Effet JO Paris 2024 |

## 2. Données

Toutes les sources sont publiques, sous Licence Ouverte. Les fichiers bruts ne sont **pas** inclus dans le dépôt (le fichier des licences pèse environ 250 Mo, au-delà de la limite de GitHub) : ils se téléchargent aux adresses ci-dessous.

| Source | Contenu | Échelle | Période | Volume chargé | Fichier |
|---|---|---|---|---|---|
| [INJEP · données géocodées des licences et clubs](https://www.data.gouv.fr/datasets/donnees-geocodees-issues-du-recensement-des-licences-et-clubs-aupres-des-federations-sportives-agreees-par-le-ministere-charge-des-sports) | Licences par commune, fédération, sexe et âge | Commune | 2023 | 1 014 746 lignes · 16 535 056 licences | `lic-data-2023.csv` |
| Idem | Clubs par commune et fédération | Commune | 2023 | 121 700 lignes · 164 949 clubs | `clubs-data-2023.csv` |
| [Ministère des Sports · licences annuelles](https://data.sports.gouv.fr/explore/dataset/lics_histo/export/) | Licences par fédération et par année | France | 2002-2025 | 3 204 lignes | `lics_histo.csv` |
| [Ministère des Sports · indicateurs clés](https://data.sports.gouv.fr/) | Licences, part des femmes, clubs, groupe de fédération | France | oct. 2026 | 124 fédérations + 1 ligne total | indicateurs clés |
| [INSEE · populations de référence 2023](https://www.insee.fr/fr/statistiques/8680659) | Population municipale par département | Département | 2023 | 100 départements + Mayotte | `donnees_departements.csv` |

> Les données **par commune** s'arrêtent à **2023** (dernier millésime géocodé). Les tendances 2019-2025 sont donc étudiées au niveau **national**, par fédération.

## 3. Démarche

Six étapes en deux phases :

```
PHASE 1 · COLLECTER ET STOCKER                PHASE 2 · ANALYSER ET MONTRER
① Collecte     open data (CSV)                ④ Connexion     pilote ODBC (DSN licences_sport)
② Nettoyage    requêtes SQL                   ⑤ Analyse       Power BI : modèle, mesures DAX, 6 pages
③ Stockage     base MySQL indicateursfedesdb  ⑥ Restitution   rapport PDF, présentation
```

Points notables :
- **Chargement** par `LOAD DATA INFILE` (quelques secondes pour un million de lignes ; l'assistant d'import graphique échouait).
- **Nettoyage en SQL** : codes stockés en texte (« 01 » ne devient pas « 1 »), colonnes élargies pour les lignes « NR · Non réparti », Mayotte ajoutée à la population, lignes de total repérées.
- **Familles de sport** : 117 fédérations classées à la main en 9 familles (le classement automatique par mots-clés en laissait 55 sans famille).
- **Vues de synthèse** : Power BI lit quelques milliers de lignes (département × fédération) au lieu d'un million.
- **Contrôle** : sept requêtes de test avec résultat attendu avant de brancher Power BI ([`sql/05_tests_controle.sql`](sql/05_tests_controle.sql)).

## 4. Modèle de données

Modèle en étoile : les tables de faits (nombres) au centre, les dimensions (ce qui sert à filtrer) autour.

```
                    dim_federation (code_fede, fédération, famille)
                 ┌──────────┼───────────┬────────────────┐
           v_dep_fede  v_clubs_dep_fede  lics_histo  indicateurs_cles_fede
        (licences 2023)  (clubs 2023)   (2002-2025)   (oct. 2026, lien 1:1)
                 └──────────┬───────────┘
                     population_dep (habitants 2023)
```

Dans Power BI : 5 relations plus un lien 1:1 vers `indicateurs_cles_fede`, et une table `_Mesures` qui regroupe les mesures DAX ([`dax/mesures.dax`](dax/mesures.dax)).

| Indicateur | Calcul |
|---|---|
| Licences pour 1 000 habitants | licences ÷ population × 1 000 |
| Écart à la moyenne nationale | taux du département − taux France |
| Taux de féminisation | licences féminines ÷ licences |
| Licenciés par club | licences ÷ clubs |
| Effet JO (points) | évolution 2023-2025 − évolution 2019-2023 |

## 5. Résultats

**Chiffres clés 2023** : 16,54 M de licences · 164 949 clubs · 38,6 % de femmes · 242 licences pour 1 000 habitants · 100 licencié·es par club.

### Q1 · Où sont les licencié·es ?
Le football domine (plus de 2 M de licences), devant les fédérations scolaires, le tennis, l'équitation, le basket et le handball. Les écarts entre départements sont nets : **Vendée 307** licences pour 1 000 habitants, **Yonne 201**. Les DROM sont en retrait (**172** en moyenne, de 193 à La Réunion à 136 à Mayotte).

![Répartition territoriale](images/02_repartition_territoriale.png)

### Q2 · Quelle place pour les femmes ?
**6,39 M** de licences féminines (38,6 %). Les sports les plus féminisés : twirling bâton (90,9 %), gymnastique volontaire (90,6 %), sports de glace, équitation, danse. Les moins féminisés : aéromodélisme (4,8 %), ULM, ball-trap, motocyclisme. Le **football**, première fédération, compte **10,2 %** de femmes.
Une régression linéaire sur 117 fédérations (taille × taux de féminisation) donne **r ≈ 0,10 et R² ≈ 0,01** : la taille d'une fédération n'explique pas sa féminisation.

![Féminisation](images/03_feminisation.png)

### Q3 · Des territoires inégaux ?
La carte colore chaque département selon son écart à la moyenne nationale, fédération par fédération. Exemple du karaté (3,55 licences pour 1 000 habitants) : surreprésenté en Île-de-France et sur la Côte d'Azur, sous-représenté dans le Centre et le Sud-Ouest.

![Disparités territoriales](images/04_disparites_territoriales.png)

### Q4 · Petits clubs, grands clubs
**100** licencié·es par club en moyenne. Les sports collectifs ont les plus grands clubs (**165**), devant les sports nautiques (136) et la raquette (116) ; les sports aériens et mécaniques reposent sur de petites structures (46).

![Clubs et licenciés](images/05_clubs_licencies.png)

### Q5 · Effet des JO de Paris 2024
**16,17 M** de licences en 2019, **16,45 M** en 2023, **17,35 M** en 2025 : environ **+1,7 %** sur 2019-2023 (Covid inclus) contre **+5,5 %** sur 2023-2025. Les familles qui accélèrent : raquette et balle (≈ +13 %), précision et boules, arts martiaux et combat. Celles qui reculent : sports nautiques (la voile en tête) et sports aériens et mécaniques. Classements limités aux fédérations de plus de 10 000 licences.

![Effet JO Paris 2024](images/06_effet_jo_2024.png)

## 6. Méthode et limites
- **Licence ≠ personne** : une même personne peut détenir plusieurs licences ; la pratique libre n'est pas comptée.
- **Lieu du club ≠ lieu de vie** : les licences sont rattachées à la commune du club.
- **Décalage temporel** : carte 2023, tendances nationales jusqu'en 2025.
- **Doubles comptes évités** : lignes de total (`TOT`, « 0. Toutes fédés ») exclues des sommes.
- **Outre-mer** : Polynésie française, Nouvelle-Calédonie et Wallis-et-Futuna hors ratios (pas de population chargée) mais comptées dans les totaux.
- **Effet JO** : difficile à isoler de la sortie de crise sanitaire ; les petites fédérations affichent mécaniquement de gros pourcentages (d'où le seuil de 10 000 licences) ; la FF des Clubs Omnisports (+380 %, changement de périmètre) est écartée.
- **Familles de sport** : classement propre à l'étude, discutable pour quelques fédérations.

Difficultés rencontrées et solutions : voir le [guide de retour d'expérience](docs/guide_retex.pdf).

## 7. Reproduire le projet
Prérequis : MySQL 8 (avec Navicat, MySQL Workbench ou la ligne de commande), Power BI Desktop, MySQL Connector/ODBC 64 bits.

1. **Télécharger** les fichiers listés en [section 2](#2-données) et les copier dans le dossier autorisé par MySQL (`SHOW VARIABLES LIKE 'secure_file_priv';`, par défaut `C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/`).
2. **Exécuter les scripts SQL** dans l'ordre :
   - [`01_creation_tables_chargement.sql`](sql/01_creation_tables_chargement.sql) : création des tables et chargement des CSV
   - [`02_indicateurs_fede_gp.sql`](sql/02_indicateurs_fede_gp.sql) : table des indicateurs clés (après import du CSV)
   - [`03_dim_federation_familles.sql`](sql/03_dim_federation_familles.sql) : dimension fédération et 9 familles
   - [`04_vues.sql`](sql/04_vues.sql) : vues de synthèse
   - [`05_tests_controle.sql`](sql/05_tests_controle.sql) : 7 tests, à comparer aux résultats attendus
   - [`06_cles_etrangeres_optionnel.sql`](sql/06_cles_etrangeres_optionnel.sql) : facultatif
3. **Créer la source ODBC** : *Sources de données ODBC (64 bits)* › *Sources de données système* › *Ajouter* › pilote MySQL Unicode ; nom `licences_sport`, serveur `localhost`, port `3306`, base `indicateursfedesdb`.
4. **Dans Power BI** : *Obtenir les données* › *ODBC* › `licences_sport`, charger les vues et tables, créer les relations puis les mesures de [`dax/mesures.dax`](dax/mesures.dax).

## 8. Organisation du dépôt
```
├── README.md
├── docs/
│   ├── rapport_power_bi.pdf        rapport Power BI exporté (6 pages)
│   ├── presentation_15min.pdf      support de présentation orale
│   └── guide_retex.pdf             guide pédagogique et retour d'expérience
├── images/                         captures des pages du rapport
├── sql/
│   ├── 01 à 06_*.sql               scripts nettoyés, à exécuter dans l'ordre
│   └── journal_navicat/            requêtes brutes enregistrées pendant le projet
└── dax/
    └── mesures.dax                 mesures de la table _Mesures
```

---
*Sources : INJEP-MEDES (recensement des licences et clubs 2023), ministère chargé des Sports (data.sports.gouv.fr), INSEE (populations de référence 2023). Données sous Licence Ouverte Etalab.*
