# Instructions pour Cortex Code - installation des prerequis Snowflake

Ce depot installe les prerequis **cote Snowflake** du lab Retail
Microsoft Fabric x Snowflake (kit `RETAIL_CROSS_LAB_KIT_V2.KIT`).
Source : https://github.com/marc-hadjeje/lab-snowflake

## Parametres (a confirmer avec l'utilisateur avant toute execution)

| Parametre | Defaut |
|---|---|
| Role | role de preparation approuve (eviter ACCOUNTADMIN si possible) |
| Warehouse existant | `COMPUTE_WH` |
| Base / schema | `RETAIL_CROSS_LAB_KIT_V2` / `KIT` |

Si le warehouse differe, remplacer `COMPUTE_WH` dans `sql/09_create_cortex_agent.sql`.
Si la base differe, remplacer `RETAIL_CROSS_LAB_KIT_V2` dans tous les fichiers `sql/`.

## Etapes - executer dans l'ordre, s'arreter a la premiere erreur

0. Controle local : `python3 validate_data.py` (aucune connexion).
1. Verifier le contexte : `SELECT CURRENT_ACCOUNT(), CURRENT_ROLE(), CURRENT_WAREHOUSE();`
   et que la base `RETAIL_CROSS_LAB_KIT_V2` n'existe pas deja
   (`SHOW DATABASES LIKE 'RETAIL_CROSS_LAB_KIT_V2';`). Si elle existe : STOP, demander.
2. Executer `sql/01_setup.sql` (base, schema, tables, format, stage `KIT_FILES`).
3. Televerser les 5 CSV de `data/` a la racine du stage, sans compression :
   `PUT file://<chemin_absolu>/data/*.csv @RETAIL_CROSS_LAB_KIT_V2.KIT.KIT_FILES AUTO_COMPRESS=FALSE OVERWRITE=FALSE;`
   (via `snow sql -q "..."` si le PUT local n'est pas supporte par l'outil SQL).
4. Executer `sql/02_load_reference_history.sql` (COPY INTO, jamais `FORCE=TRUE`).
5. Executer `sql/08_prepare_cortex_native.sql` (deux semantic views).
6. Executer `sql/09_create_cortex_agent.sql` (agent `RETAIL_CORTEX_TEST`).
7. Executer `sql/10_validate_cortex_preparation.sql` et comparer aux resultats attendus.

## Resultats attendus

| Table | Lignes |
|---|---:|
| DIM_STORE | 4 |
| DIM_PRODUCT | 6 |
| CAMPAIGN | 1 |
| SALES_TARGET_RATE | 24 |
| SALES_HISTORY_HOURLY | 210 240 |

LIL / CAMP_LILLE_20261215 : 6 SKU, remise 1 000 BPS (10 %).

## Regles

- Aucun `CREATE OR REPLACE`, `DROP`, `GRANT` ni changement de parametre de compte
  (notamment `CORTEX_ENABLED_CROSS_REGION`) sans accord explicite.
- Ne pas relancer les creations pour corriger un probleme de droits.
- Les scripts 09/10 ne lancent aucune inference : ne pas tester l'agent en
  conversation sans accord de l'utilisateur.
- `optional/11_prepare_ticket_agent.sql` (scenario 2) exige la source OneLake
  `SCENARIO_TWO.RETAIL_EVENTS_ONELAKE` fournie par l'organisateur Microsoft :
  ne l'executer que sur demande explicite.
