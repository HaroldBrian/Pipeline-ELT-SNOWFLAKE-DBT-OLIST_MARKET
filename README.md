# Pipeline ELT e-commerce avec dbt et Snowflake

[![dbt](https://github.com/HaroldBrian/Pipeline-ELT-SNOWFLAKE-DBT-OLIST_MARKET/actions/workflows/dbt.yml/badge.svg)](https://github.com/HaroldBrian/Pipeline-ELT-SNOWFLAKE-DBT-OLIST_MARKET/actions/workflows/dbt.yml)

Pipeline analytique complet construit sur le dataset public Olist (e-commerce brésilien, ~100 000 commandes). Les données brutes partent de fichiers CSV, transitent par Amazon S3, sont chargées dans Snowflake, puis transformées avec dbt en un modèle en étoile prêt pour l'analyse et la BI.

L'objectif de ce projet est de montrer une chaîne de transformation de bout en bout telle qu'on la rencontre en entreprise : une donnée brute qu'on ne touche jamais, des couches de transformation successives, des tests de qualité, de la documentation générée automatiquement et un historique des changements.

## Stack technique

- Stockage : Amazon S3 (zone de dépôt des fichiers bruts)
- Data warehouse : Snowflake
- Transformation : dbt (data build tool)
- Intégration continue : GitHub Actions, sur une base DuckDB locale
- Restitution : couche marts prête à être branchée sur Power BI ou Looker

## Architecture

Le projet suit une approche ELT : on extrait, on charge la donnée brute, puis on transforme directement dans le warehouse.

```
Fichiers CSV (Olist)
        |
        v
   Amazon S3                         (zone de dépôt)
        |
        v  COPY INTO
   Snowflake — schéma RAW            (copie fidèle de la source, jamais modifiée)
        |
        v  dbt
   ┌─────────────────────────────────────────────┐
   │  staging       vues, nettoyage et typage     │
   │  intermediate  logique métier, jointures     │
   │  marts         modèle en étoile (dim / fct)   │
   └─────────────────────────────────────────────┘
        |
        v
   Power BI / Looker
```

### Les couches du projet

RAW : les tables chargées depuis S3, en types larges, sans aucune transformation. C'est la copie de référence de la source. Si quelque chose casse en aval, la donnée d'origine reste intacte.

Staging : une vue par table source. On y nettoie, on caste les types, on renomme les colonnes pour avoir une base propre et homogène. Aucune jointure à ce niveau, règle stricte d'un modèle pour une source.

Intermediate : la logique métier. C'est ici qu'on assemble les tables, qu'on agrège les paiements au niveau de la commande, qu'on calcule les délais de livraison. Ces modèles sont matérialisés en éphémère : ils ne créent pas d'objet dans Snowflake, leur SQL est injecté directement dans les modèles qui les utilisent.

Marts : le produit fini, consommé par la BI. On y trouve les dimensions (dim_customers, dim_products, dim_sellers) et les tables de faits (fct_orders, fct_order_items). C'est un modèle en étoile classique, complété par rpt_monthly_sales, une table d'indicateurs mensuels prête pour un tableau de bord.

## Matérialisations couvertes

Le projet illustre volontairement les principales stratégies de matérialisation de dbt :

| Couche / objet            | Matérialisation | Pourquoi                                                |
| ------------------------- | --------------- | ------------------------------------------------------- |
| staging                   | view            | léger, toujours à jour                                  |
| intermediate              | ephemeral       | logique réutilisable, sans objet créé dans le warehouse |
| dimensions, fct_orders    | table           | performant à requêter pour la BI                        |
| fct_order_items           | incremental     | ne retraite que les 30 derniers jours de commandes      |
| orders_snapshot           | snapshot        | historise les changements de statut (SCD type 2)        |
| traduction des catégories | seed            | table de correspondance versionnée dans le repo         |

## Structure du dépôt

```
models/
  staging/        modèles de nettoyage, un par source
  intermediate/   jointures et logique métier (éphémère)
  marts/          modèle en étoile, indicateurs mensuels et métriques
seeds/            CSV versionnés (traduction des catégories produit)
snapshots/        suivi historique du statut des commandes
macros/           fonctions SQL réutilisables
tests/            tests singuliers écrits en SQL et test générique min_row_count
scripts/          chargement des CSV dans DuckDB pour tester sans Snowflake
ci/               profil et versions utilisés par GitHub Actions
```

## Le dataset

Olist Brazilian E-Commerce, disponible sur Kaggle : neuf fichiers reliés entre elles couvrant les commandes, les clients, les produits, les vendeurs, les paiements, les avis et la géolocalisation. C'est un jeu de données réaliste qui permet de vraies jointures et un vrai modèle dimensionnel.

Lien : https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Mise en route

Prérequis : un compte Snowflake, un bucket S3 contenant les CSV, Python et dbt installé.

```bash
# 1. Installer dbt et l'adaptateur Snowflake
pip install dbt-snowflake

# 2. Installer les dépendances du projet (dbt_utils)
dbt deps

# 3. Vérifier la connexion au warehouse
dbt debug

# 4. Charger les seeds
dbt seed

# 5. Construire tous les modèles
dbt run

# 6. Lancer les tests de qualité
dbt test

# 7. Construire le snapshot
dbt snapshot

# 8. Générer et consulter la documentation
dbt docs generate
dbt docs serve
```

La configuration de connexion (compte, utilisateur, warehouse) se fait dans le fichier profiles.yml, situé dans ~/.dbt/ et volontairement exclu du dépôt pour des raisons de sécurité.

La table fct_order_items est incrémentale. Après une modification de sa logique, il faut la reconstruire une fois en entier : `dbt build --full-refresh --select fct_order_items`.

### Tester sans compte Snowflake

Le projet se construit aussi sur DuckDB, avec les CSV du dépôt :

```bash
pip install -r ci/requirements.txt
python scripts/load_raw_duckdb.py
dbt deps
dbt build --profiles-dir ci
```

## Quelques commandes utiles

```bash
dbt run --select staging          # construire uniquement la couche staging
dbt run --select fct_orders+      # un modèle et tout ce qui en dépend
dbt build                         # seed + run + test + snapshot en une commande
dbt compile                       # générer le SQL sans l'exécuter
```

## Tests et qualité

Les tests génériques (unicité, valeurs non nulles, valeurs autorisées, intégrité référentielle, nombre minimal de lignes) sont déclarés dans les fichiers YAML à côté des modèles. Les tests singuliers, écrits en SQL dans le dossier tests/, vérifient des règles métier :

- un article a toujours un prix positif et des frais de port qui ne sont pas négatifs ;
- une commande n'est jamais livrée avant d'avoir été passée ;
- aucun article vendu ne disparaît entre la source et la table de faits.

À chaque push sur main et à chaque pull request, GitHub Actions charge les CSV dans DuckDB, construit tous les modèles et lance tous les tests. Cette vérification ne remplace pas un `dbt build` sur Snowflake : les deux moteurs ont quelques différences de SQL, gérées dans macros/.

## Métriques

Les indicateurs sont définis une seule fois dans models/marts/_semantic_models.yml (couche sémantique dbt), avec les mêmes règles que rpt_monthly_sales.

| Métrique                 | Définition                                                                              | Valeur sur le dataset |
| ------------------------ | --------------------------------------------------------------------------------------- | --------------------- |
| chiffre_affaires         | prix des articles, sans frais de port ni commandes annulées ou indisponibles            | 13,49 M BRL           |
| nb_commandes             | commandes avec au moins un article, sans les annulées ni les indisponibles              | 98 199                |
| panier_moyen             | chiffre_affaires / nb_commandes                                                         | 137,42 BRL            |
| taux_livraison_a_l_heure | part des commandes livrées qui sont arrivées au plus tard le jour annoncé               | 93,2 %                |

Pour les interroger, avec MetricFlow (`pip install "dbt-metricflow[dbt-snowflake]"`) :

```bash
mf query --metrics chiffre_affaires,panier_moyen --group-by metric_time__month
```

## Documentation

dbt docs generate produit un site interactif qui rassemble la description de chaque modèle et de chaque colonne, ainsi que le graphe de dépendances (lineage) qui montre visuellement comment la donnée circule de la couche RAW jusqu'aux marts.
