# Capstone 2 : Congo Resource Gold

![Tableau de bord](captures/dashboard.png)

| Livrable | Fichier |
|---|---|
| Requêtes des missions A et B | `requetes_analyse.sql` |
| Tableau de bord Power BI | `crg_dashboard_v1.pbix` |
| Présentation au CODIR, avec notes pour l'oral | `CRG_Pitch_CODIR.pptx` |
| Résultats des requêtes et du tableau de bord | `captures/` |
| Projet Power BI au format texte et données importées | `powerbi/` |

## Résultats

- **Chiffre d'affaires :** 268,64 M USD. Le Top 3 est Mutanda (69,85 M), Kamoto (60,26 M) et Tenke Fungurume (54,03 M).
- **Production :** 64 601 t de minerai brut, soit 1 819,8 t de métal pur.
- **Alerte teneur (moins de 2,5 %) :** Tenke Fungurume (1,815 %), Mutanda (2,107 %) et Ruashi (2,495 %).
- **Jours sans production :** 4, un par site sauf Etoile.

## Limites des données

- **Ruashi :** son alerte vient d'un jour d'arrêt saisi avec une teneur de 0. Sans ce jour, sa moyenne est de 2,559 %.
- **Production et ventes :** les tonnages vendus représentent 10 à 17 fois le métal produit dans la base. La production n'est saisie que du 1er janvier au 9 février 2024.
- **Courbe de tendance :** le cahier des charges demande 6 mois, mais la base ne contient que 40 jours de production. La courbe est donc affichée par jour.

## Choix techniques

- **Source des données :** Power BI lit les tables exportées de `crg_mining_db` en CSV (`powerbi/donnees`), sans connexion directe au serveur SQL.
- **Filtre par minerai :** la table des exportations n'indique pas le minerai. Chaque site n'en produit qu'un, donc le type est rattaché au site.
- **Carte :** les coordonnées des sites sont approximatives. Elles ne figurent pas dans la base.
