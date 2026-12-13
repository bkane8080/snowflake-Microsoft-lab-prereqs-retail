# Prerequis Snowflake - Lab Retail Fabric x Snowflake

Installe dans Snowflake les references, objectifs, historique (210 240 lignes),
deux semantic views, l'agent Cortex `RETAIL_CORTEX_TEST`, le warehouse
`RETAIL_LAB_WH` et le role de lecture `RETAIL_LAB_READER`.

La suite du lab (mirroring, lecture OneLake, analyse Lille, serveur MCP + OAuth
pour Foundry, bonus) se deroule pendant le hands-on dans le notebook guide
`notebook/RETAIL_LAB_HANDS_ON.ipynb`, qui n'est **pas** execute pendant le setup.

## Installation avec Cortex Code

```bash
git clone https://github.com/bkane8080/snowflake-Microsoft-lab-prereqs-retail.git
cd snowflake-Microsoft-lab-prereqs-retail
```

Ouvrir le dossier dans Cortex Code, puis demander :

> Installe les prerequis Snowflake du lab en suivant AGENTS.md.

Cortex Code confirme role/warehouse, puis execute les etapes 00 → 01 → 02 → 08 → 09 → 13 → 10 → 14 (→ 15 optionnel : affichage dans CoWork)
et compare les comptages attendus.

## Contenu

- `sql/` : scripts d'installation dans l'ordre.
- `data/` : 5 CSV synthetiques (charges via le stage `KIT_FILES`).
- `optional/11_prepare_ticket_agent.sql` : agent tickets du scenario 2
  (necessite la source OneLake de l'organisateur).
- `AGENTS.md` : procedure detaillee suivie par Cortex Code.
- `notebook/RETAIL_LAB_HANDS_ON.ipynb` : hands-on guide, etapes numerotees 0.1 a 5.4
  (a importer dans un Workspace Snowflake le jour du lab).
- `notebook/RETAIL_LAB_HANDS_ON_EN.ipynb` : meme hands-on en anglais (SQL identique)
  pour les collegues anglophones.
- `validate_data.py`, `data_manifest.json`, `data_contract.json` : controles et contrat.
