-- Capstone 2 : Congo Resource Gold (CRG)
-- Base : crg_mining_db.sql (exécuté avec SQLite)

-- =====================================================================
-- MISSION A : EXPLORATION ET AUDIT
-- =====================================================================

-- A1. Inventaire : nombre d'engins par site
SELECT s.nom AS site, COUNT(e.id_engin) AS nb_engins
FROM sites AS s
LEFT JOIN engins AS e ON e.id_site = s.id_site
GROUP BY s.id_site, s.nom
ORDER BY nb_engins DESC, s.nom;

-- A2. Vérification : jours où la production a été nulle
SELECT p.date_prod, s.nom AS site, p.type_minerai, p.tonnage_brut
FROM production AS p
INNER JOIN sites AS s ON s.id_site = p.id_site
WHERE p.tonnage_brut = 0
ORDER BY p.date_prod;

-- A3. Jointure de contrôle : chaque engin avec le nom de son site
SELECT e.id_engin, e.type AS engin, s.nom AS site, s.province
FROM engins AS e
INNER JOIN sites AS s ON s.id_site = e.id_site
ORDER BY s.nom, e.id_engin;

-- A4. Contrôle complémentaire : périodes couvertes par chaque table
SELECT 'production' AS source, MIN(date_prod) AS debut, MAX(date_prod) AS fin, COUNT(*) AS lignes
FROM production
UNION ALL
SELECT 'exportations', MIN(date_export), MAX(date_export), COUNT(*)
FROM exportations;

-- =====================================================================
-- MISSION B : INTELLIGENCE METIER ET KPIs
-- =====================================================================

-- B0. Test sur un petit échantillon (Kamoto, 1er janvier)
-- Attendu à la main : 500 t x 3,2 % = 16 t de métal
SELECT p.tonnage_brut, p.teneur, ROUND(p.tonnage_brut * p.teneur / 100, 2) AS contenu_fin_t
FROM production AS p
WHERE p.id_site = 1 AND p.date_prod = '2024-01-01';

-- B1. Production totale par province et par type de minerai
SELECT s.province, p.type_minerai, ROUND(SUM(p.tonnage_brut), 2) AS tonnage_brut_t
FROM production AS p
INNER JOIN sites AS s ON s.id_site = p.id_site
GROUP BY s.province, p.type_minerai
ORDER BY tonnage_brut_t DESC;

-- B2. Contenu fin (métal pur) par site
-- La teneur est un pourcentage : on divise par 100.
SELECT s.nom AS site,
       p.type_minerai,
       ROUND(SUM(p.tonnage_brut), 2) AS tonnage_brut_t,
       ROUND(SUM(p.tonnage_brut * p.teneur / 100), 2) AS contenu_fin_t
FROM production AS p
INNER JOIN sites AS s ON s.id_site = p.id_site
GROUP BY s.id_site, s.nom, p.type_minerai
ORDER BY contenu_fin_t DESC;

-- B3. Chiffre d'affaires total par site
-- On part de exportations seule : joindre aussi production multiplierait les lignes
-- (et donc le chiffre d'affaires) par le nombre de jours de production.
SELECT s.nom AS site,
       ROUND(SUM(e.tonnage_vendu), 2) AS tonnage_vendu_t,
       ROUND(SUM(e.tonnage_vendu * e.prix_unitaire_usd), 2) AS chiffre_affaires_usd
FROM exportations AS e
INNER JOIN sites AS s ON s.id_site = e.id_site
GROUP BY s.id_site, s.nom
ORDER BY chiffre_affaires_usd DESC;

-- B4. Alerte teneur : sites dont la teneur moyenne est inférieure à 2,5 %
SELECT s.nom AS site, p.type_minerai, ROUND(AVG(p.teneur), 3) AS teneur_moyenne_pct
FROM production AS p
INNER JOIN sites AS s ON s.id_site = p.id_site
GROUP BY s.id_site, s.nom, p.type_minerai
HAVING AVG(p.teneur) < 2.5
ORDER BY teneur_moyenne_pct;

-- B4 bis. Même calcul sans les jours d'arrêt (teneur saisie à 0)
-- Ruashi repasse au-dessus du seuil : son alerte vient d'un seul jour d'arrêt.
SELECT s.nom AS site,
       ROUND(AVG(p.teneur), 3) AS moyenne_tous_jours,
       ROUND(AVG(CASE WHEN p.tonnage_brut > 0 THEN p.teneur END), 3) AS moyenne_jours_actifs,
       ROUND(SUM(p.tonnage_brut * p.teneur) / SUM(p.tonnage_brut), 3) AS moyenne_ponderee
FROM production AS p
INNER JOIN sites AS s ON s.id_site = p.id_site
GROUP BY s.id_site, s.nom
ORDER BY moyenne_jours_actifs;

-- B5. Contrôle de cohérence : tonnage vendu comparé au métal produit
-- Chaque table est agrégée séparément avant la jointure.
WITH metal AS (
    SELECT id_site, SUM(tonnage_brut * teneur / 100) AS contenu_fin_t
    FROM production GROUP BY id_site
), vendu AS (
    SELECT id_site, SUM(tonnage_vendu) AS tonnage_vendu_t
    FROM exportations GROUP BY id_site
)
SELECT s.nom AS site,
       ROUND(m.contenu_fin_t, 1) AS contenu_fin_t,
       v.tonnage_vendu_t,
       ROUND(v.tonnage_vendu_t / m.contenu_fin_t, 1) AS ratio_vendu_sur_produit
FROM sites AS s
INNER JOIN metal AS m ON m.id_site = s.id_site
INNER JOIN vendu AS v ON v.id_site = s.id_site
ORDER BY ratio_vendu_sur_produit DESC;
