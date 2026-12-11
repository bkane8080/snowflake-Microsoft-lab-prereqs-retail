-- Snowflake-managed MCP server exposing only the Cortex agent (for Foundry).
-- Run after 09, with the role that owns the agent. Fails if the server exists.
USE DATABASE RETAIL_CROSS_LAB_KIT_V2;
USE SCHEMA KIT;
CREATE MCP SERVER RETAIL_CROSS_LAB_KIT_V2.KIT.RETAIL_CORTEX_MCP_TEST
  FROM SPECIFICATION $$
  tools:
    - title: "Retail Cortex reference"
      name: "retail-cortex-reference"
      type: "CORTEX_AGENT_RUN"
      identifier: "RETAIL_CROSS_LAB_KIT_V2.KIT.RETAIL_CORTEX_TEST"
      description: "Objectifs et historique synthetiques natifs, pas ventes live."
  $$;
DESCRIBE MCP SERVER RETAIL_CROSS_LAB_KIT_V2.KIT.RETAIL_CORTEX_MCP_TEST;
-- Endpoint: https://<org>-<account>.snowflakecomputing.com/api/v2/databases/
--   RETAIL_CROSS_LAB_KIT_V2/schemas/KIT/mcp-servers/RETAIL_CORTEX_MCP_TEST
-- (replace underscores by hyphens in the account host name).
