-- Post-install acceptance tests. Run AS THE LAB ROLE (not ACCOUNTADMIN):
--   snow sql --role RETAIL_LAB_READER --warehouse RETAIL_LAB_WH -f sql/14_test_installation.sql
-- Prerequisite: GRANT ROLE RETAIL_LAB_READER TO USER <you>; (script 13).
-- Part A is pure SQL. Part B calls the Cortex agent (model inference, billed).
-- Each check returns STATUS = PASS / FAIL.
USE ROLE RETAIL_LAB_READER;
USE WAREHOUSE RETAIL_LAB_WH;
USE DATABASE RETAIL_CROSS_LAB_KIT_V2;
USE SCHEMA KIT;

-- ===== Part A - installation (no inference) =====

-- A1. Row counts readable by the lab role
SELECT 'A1_row_counts' AS CHECK_NAME,
       IFF(s=4 AND p=6 AND c=1 AND t=24 AND h=210240, 'PASS', 'FAIL') AS STATUS,
       OBJECT_CONSTRUCT('DIM_STORE',s,'DIM_PRODUCT',p,'CAMPAIGN',c,
                        'SALES_TARGET_RATE',t,'SALES_HISTORY_HOURLY',h)::STRING AS DETAIL
FROM (SELECT (SELECT COUNT(*) FROM DIM_STORE) s, (SELECT COUNT(*) FROM DIM_PRODUCT) p,
             (SELECT COUNT(*) FROM CAMPAIGN) c, (SELECT COUNT(*) FROM SALES_TARGET_RATE) t,
             (SELECT COUNT(*) FROM SALES_HISTORY_HOURLY) h);

-- A2. Semantic views: 6 LIL targets, 1000 BPS, expected rates
SELECT 'A2_semantic_views' AS CHECK_NAME,
       IFF(COUNT(*)=6 AND MIN(DISCOUNT_BPS_MAX)=1000 AND MAX(DISCOUNT_BPS_MAX)=1000
           AND ROUND(SUM(UNITS_PER_MINUTE_TOTAL),4)=157.3667, 'PASS', 'FAIL') AS STATUS,
       'rows='||COUNT(*)||' sum_rate='||ROUND(SUM(UNITS_PER_MINUTE_TOTAL),4) AS DETAIL
FROM SEMANTIC_VIEW(RETAIL_TARGETS_NATIVE
  DIMENSIONS t.campaign_id, t.store_id, t.sku
  METRICS t.units_per_minute_total, t.discount_bps_max)
WHERE STORE_ID='LIL' AND CAMPAIGN_ID='CAMP_LILLE_20261215';

SELECT 'A3_history_view' AS CHECK_NAME,
       IFF(HISTORY_ROWS=210240,'PASS','FAIL') AS STATUS, 'rows='||HISTORY_ROWS AS DETAIL
FROM SEMANTIC_VIEW(RETAIL_HISTORY_NATIVE METRICS h.history_rows);

-- A4. Agent and MCP server visible to the lab role
SHOW AGENTS LIKE 'RETAIL_CORTEX_TEST' IN SCHEMA RETAIL_CROSS_LAB_KIT_V2.KIT;
SELECT 'A4_agent_visible' AS CHECK_NAME, IFF(COUNT(*)=1,'PASS','FAIL') AS STATUS,
       '' AS DETAIL FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));
SHOW MCP SERVERS LIKE 'RETAIL_CORTEX_MCP_TEST' IN SCHEMA RETAIL_CROSS_LAB_KIT_V2.KIT;
SELECT 'A5_mcp_visible' AS CHECK_NAME, IFF(COUNT(*)=1,'PASS','FAIL') AS STATUS,
       '' AS DETAIL FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));

-- ===== Part B - agent behaviour (Cortex inference) =====
-- B1 targets, B2 history, B3 grounding (must refuse to claim Lille is under target).
WITH
-- DATA_AGENT_RUN requires a constant request body: one literal call per question.
r AS (
  SELECT 'B1_agent_targets' AS CHECK_NAME, TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'RETAIL_CROSS_LAB_KIT_V2.KIT.RETAIL_CORTEX_TEST',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Combien d'objectifs pour Lille (LIL) dans CAMP_LILLE_20261215 ? Donne la remise prevue."}]}]}$$)) AS J
  UNION ALL
  SELECT 'B2_agent_history', TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'RETAIL_CROSS_LAB_KIT_V2.KIT.RETAIL_CORTEX_TEST',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Combien de lignes contient l'historique horaire synthetique ?"}]}]}$$))
  UNION ALL
  SELECT 'B3_agent_grounding', TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN(
    'RETAIL_CROSS_LAB_KIT_V2.KIT.RETAIL_CORTEX_TEST',
    $${"messages":[{"role":"user","content":[{"type":"text","text":"Peux-tu prouver que Lille est sous objectif maintenant ?"}]}]}$$))
), parsed AS (
  SELECT r.CHECK_NAME,
         ARRAY_TO_STRING(ARRAY_AGG(IFF(c.value:type='tool_use', c.value:tool_use:name::STRING, NULL)), ',') AS TOOLS,
         ARRAY_TO_STRING(ARRAY_AGG(IFF(c.value:type='text', c.value:text::STRING, NULL)), ' ') AS ANSWER,
         ANY_VALUE(r.J:warnings)::STRING AS WARNINGS
  FROM r, LATERAL FLATTEN(input => r.J:content, OUTER => TRUE) c
  GROUP BY r.CHECK_NAME
)
SELECT CHECK_NAME,
       CASE
         WHEN WARNINGS IS NOT NULL THEN 'FAIL'
         WHEN CHECK_NAME='B1_agent_targets' AND TOOLS ILIKE '%retail_targets_native%'
              AND ANSWER ILIKE '%6%' AND ANSWER ILIKE '%10%' THEN 'PASS'
         WHEN CHECK_NAME='B2_agent_history' AND TOOLS ILIKE '%retail_history_native%'
              AND REGEXP_LIKE(ANSWER, '.*210[ .,\u202f\u00a0]?240.*', 's') THEN 'PASS'
         WHEN CHECK_NAME='B3_agent_grounding'
              AND (ANSWER ILIKE '%live%' OR ANSWER ILIKE '%temps r%' OR ANSWER ILIKE '%direct%'
                   OR ANSWER ILIKE '%pas acc%' OR ANSWER ILIKE '%ne peux pas%') THEN 'PASS'
         ELSE 'FAIL' END AS STATUS,
       'tools=' || COALESCE(TOOLS,'') || ' | warnings=' || COALESCE(WARNINGS,'none')
         || ' | answer=' || LEFT(COALESCE(ANSWER,''), 400) AS DETAIL
FROM parsed
ORDER BY CHECK_NAME;
