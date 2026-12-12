# Instructions pour Cortex Code - installation des prerequis Snowflake

Ce depot installe les prerequis **cote Snowflake** du lab Retail
Microsoft Fabric x Snowflake (kit `RETAIL_CROSS_LAB_KIT_V2.KIT`).
Source : https://github.com/marc-hadjeje/lab-snowflake

## Parametres (a confirmer avec l'utilisateur avant toute execution)

| Parametre | Defaut |
|---|---|
| Role d'installation | `ACCOUNTADMIN` pour toutes les etapes (proprietaire de tous les objets) |
| Warehouse dedie | `RETAIL_LAB_WH` (XSMALL, auto-suspend 60 s, cree par 00) |
| Base / schema | `RETAIL_CROSS_LAB_KIT_V2` / `KIT` |
| Role de lecture du lab | `RETAIL_LAB_READER` (cree par 13) |
| Utilisateurs du lab | a demander : recoivent `RETAIL_LAB_READER` |

Le role de preparation doit aussi pouvoir utiliser Cortex (CORTEX_USER / CORTEX_AGENT_USER).
Si le warehouse differe, remplacer `RETAIL_LAB_WH` dans `sql/00`, `sql/09` et `sql/13`.
Si la base differe, remplacer `RETAIL_CROSS_LAB_KIT_V2` dans tous les fichiers `sql/`.

## Etapes - executer dans l'ordre, s'arreter a la premiere erreur

1. Controle local : `python3 validate_data.py` (aucune connexion).
2. Verifier le contexte : `SELECT CURRENT_ACCOUNT(), CURRENT_ROLE(), CURRENT_WAREHOUSE();`
   et que la base `RETAIL_CROSS_LAB_KIT_V2` n'existe pas deja
   (`SHOW DATABASES LIKE 'RETAIL_CROSS_LAB_KIT_V2';`). Si elle existe : STOP, demander.
3. Executer `sql/00_create_warehouse.sql` (role ACCOUNTADMIN), puis rester en ACCOUNTADMIN
   avec `USE WAREHOUSE RETAIL_LAB_WH;` pour les etapes 3 a 8.
4. Executer `sql/01_setup.sql` (base, schema, tables, format, stage `KIT_FILES`).
5. Televerser les 5 CSV de `data/` a la racine du stage, sans compression :
   `PUT file://<chemin_absolu>/data/*.csv @RETAIL_CROSS_LAB_KIT_V2.KIT.KIT_FILES AUTO_COMPRESS=FALSE OVERWRITE=FALSE;`
   (via `snow sql -q "..."` si le PUT local n'est pas supporte par l'outil SQL).
6. Executer `sql/02_load_reference_history.sql` (COPY INTO, jamais `FORCE=TRUE`).
7. Executer `sql/08_prepare_cortex_native.sql` (deux semantic views).
8. Executer `sql/09_create_cortex_agent.sql` (agent `RETAIL_CORTEX_TEST`).
9. Executer `sql/13_create_lab_role.sql` (role ACCOUNTADMIN) : role `RETAIL_LAB_READER`
   et ses 13 grants (le 14e, USAGE sur le serveur MCP, est pose dans le notebook) ; puis `GRANT ROLE RETAIL_LAB_READER TO USER <user>` pour chaque
   utilisateur indique par l'utilisateur.
10. Executer `sql/10_validate_cortex_preparation.sql` et comparer aux resultats attendus.
11. Recette avec le role du lab (apres `GRANT ROLE RETAIL_LAB_READER TO USER <user>`) :
    `snow sql --role RETAIL_LAB_READER --warehouse RETAIL_LAB_WH -f sql/14_test_installation.sql`
    Attendu : 7 lignes `STATUS = PASS` (A1-A4 SQL, B1-B3 appels reels a l'agent).
    La partie B consomme des credits Cortex : la lancer avec l'accord de l'utilisateur.
12. Optionnel, avec accord : `sql/15_add_to_cowork.sql` rattache l'agent a l'objet CoWork
    (`SHOW SNOWFLAKE INTELLIGENCES;` pour son nom) afin qu'il apparaisse dans CoWork.
13. Uniquement si l'agent a ete cree avec une ancienne version de 09 (sans questions
    d'onboarding) : `sql/16_add_sample_questions.sql` reapplique la spec complete.

| Etape | Fichier |
|---|---|
| Upload CSV | `snow stage copy data/ @RETAIL_CROSS_LAB_KIT_V2.KIT.KIT_FILES --no-auto-compress` |

## Tests de recette (`sql/14_test_installation.sql`)

| Test | Verifie |
|---|---|
| A1 | Comptages des 5 tables lus par `RETAIL_LAB_READER` |
| A2 / A3 | Semantic views : 6 objectifs LIL, 1 000 BPS, somme 157,3667 u/min ; 210 240 lignes |
| A4 | Agent visible par le role du lab |
| B1 | Agent : outil `retail_targets_native`, 6 objectifs, 10 % |
| B2 | Agent : outil `retail_history_native`, 210 240 lignes |
| B3 | Agent : refuse de conclure sur Lille sans ventes live |

## Resultats attendus

| Table | Lignes |
|---|---:|
| DIM_STORE | 4 |
| DIM_PRODUCT | 6 |
| CAMPAIGN | 1 |
| SALES_TARGET_RATE | 24 |
| SALES_HISTORY_HOURLY | 210 240 |

LIL / CAMP_LILLE_20261215 : 6 SKU, remise 1 000 BPS (10 %).

## Fin du setup

Le setup des prerequis s'arrete ici. **Ne pas executer** `notebook/RETAIL_LAB_HANDS_ON.ipynb`
pendant le setup : il se deroule pas a pas pendant le hands-on avec les equipes Microsoft
(mirroring, lecture OneLake, analyse Lille, serveur MCP + OAuth Foundry, bonus).

## Regles

- Installation en `ACCOUNTADMIN` uniquement. Les connexions du lab (Foundry/OAuth,
  participants, tests de l'agent) utilisent `RETAIL_LAB_READER`, jamais `ACCOUNTADMIN`
  (bloque par defaut par Snowflake OAuth).

- Aucun `CREATE OR REPLACE`, `DROP`, `GRANT` hors script 13 ni changement de parametre de compte
  (notamment `CORTEX_ENABLED_CROSS_REGION`) sans accord explicite.
- Ne pas relancer les creations pour corriger un probleme de droits.
- Les scripts 09/10 ne lancent aucune inference : ne pas tester l'agent en
  conversation sans accord de l'utilisateur.
- `optional/11_prepare_ticket_agent.sql` (scenario 2) exige la source OneLake
  `SCENARIO_TWO.RETAIL_EVENTS_ONELAKE` fournie par l'organisateur Microsoft :
  ne l'executer que sur demande explicite.
