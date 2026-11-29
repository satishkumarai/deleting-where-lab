-- 09_monitoring.sql
-- Purpose : What operators should watch: refresh mode, state, and per-refresh row counts.
-- You should see: every lab CI DT in CUSTOM_INCREMENTAL mode, all refreshes SUCCEEDED.
USE SCHEMA SC_DW_LAB.LAB;
SELECT COUNT(*) FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
  NAME => 'SC_DW_LAB.LAB.DT_FACT_AUDIENCES')) WHERE state <> 'SUCCEEDED';
-- EXPECT: [(0,)]
SELECT DISTINCT refresh_action FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
  NAME => 'SC_DW_LAB.LAB.DT_FACT_AUDIENCES')) WHERE refresh_action <> 'NO_DATA';
-- EXPECT: [('CUSTOM_INCREMENTAL',)]
-- Rows deleted/inserted per refresh live in STATISTICS (JSON):
SELECT statistics FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(
  NAME => 'SC_DW_LAB.LAB.DT_FACT_AUDIENCES')) ORDER BY refresh_start_time DESC LIMIT 3;
