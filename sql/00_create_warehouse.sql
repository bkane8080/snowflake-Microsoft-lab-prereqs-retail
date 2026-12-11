-- Dedicated warehouse for the lab. Run with ACCOUNTADMIN (installation role for the whole kit).
-- IF NOT EXISTS: never replaces an existing warehouse.
USE ROLE ACCOUNTADMIN;
CREATE WAREHOUSE IF NOT EXISTS RETAIL_LAB_WH
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  COMMENT = 'Retail Fabric x Snowflake lab - kit, semantic views and Cortex agent';
USE WAREHOUSE RETAIL_LAB_WH;
