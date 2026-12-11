# Prerequis Snowflake - Lab Retail Fabric x Snowflake

Installe dans Snowflake les references, objectifs, historique (210 240 lignes),
deux semantic views et l'agent Cortex `RETAIL_CORTEX_TEST` du lab.

## Installation avec Cortex Code

```bash
git clone <URL_DE_CE_DEPOT>
cd snowflake-Microsoft-lab-prereqs-retail
```

Ouvrir le dossier dans Cortex Code, puis demander :

> Installe les prerequis Snowflake du lab en suivant AGENTS.md.

Cortex Code confirme role/warehouse, puis execute les etapes 01 → 02 → 08 → 09 → 10
et compare les comptages attendus.

## Contenu

- `sql/` : scripts d'installation dans l'ordre.
- `data/` : 5 CSV synthetiques (charges via le stage `KIT_FILES`).
- `optional/11_prepare_ticket_agent.sql` : agent tickets du scenario 2
  (necessite la source OneLake de l'organisateur).
- `AGENTS.md` : procedure detaillee suivie par Cortex Code.
- `validate_data.py`, `data_manifest.json`, `data_contract.json` : controles et contrat.
