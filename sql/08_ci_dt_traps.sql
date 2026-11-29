-- 08_ci_dt_traps.sql
-- Purpose : Dynamic-table specific traps observed on a live account.
USE SCHEMA SC_DW_LAB.LAB;
CREATE OR REPLACE TABLE plain_src (id INT);
INSERT INTO plain_src VALUES (1),(2),(3);

-- Trap A: INSERT OVERWRITE INTO SELF *without* DELETING WHERE wipes the table every refresh.  lint: allow DW002
CREATE OR REPLACE DYNAMIC TABLE dt_wipe (id INT)
  TARGET_LAG = '30 minutes' WAREHOUSE = COMPUTE_WH INITIALIZE = ON_SCHEDULE
  REFRESH USING (INSERT OVERWRITE INTO SELF SELECT id FROM plain_src CHANGES());
ALTER DYNAMIC TABLE dt_wipe SUSPEND;
ALTER DYNAMIC TABLE dt_wipe REFRESH;
INSERT INTO plain_src VALUES (4);
ALTER DYNAMIC TABLE dt_wipe REFRESH;
SELECT LISTAGG(id, ',') FROM dt_wipe;
-- EXPECT: [('4',)]

-- Trap B: CHANGES() on SELF is rejected.
CREATE OR REPLACE DYNAMIC TABLE dt_bad (id INT) TARGET_LAG = '30 minutes' WAREHOUSE = COMPUTE_WH
  INITIALIZE = ON_SCHEDULE
  REFRESH USING (INSERT OVERWRITE INTO SELF AS t DELETING WHERE (t.id IN (SELECT id FROM SELF CHANGES()))
                 SELECT id FROM plain_src CHANGES());
-- EXPECT_ERROR: SELF cannot be used with CHANGES clause

-- Trap C (docs vs observed): the OWNER can run DML directly on a CI dynamic table,
-- and the next refresh does NOT repair it. A SELECT-based DT rejects the same DML.
DELETE FROM dt_fact_audiences WHERE fact_key = 4;
-- EXPECT: [(4,)]
ALTER DYNAMIC TABLE dt_fact_audiences REFRESH;
SELECT COUNT(*) FROM dt_fact_audiences;
-- EXPECT: [(1,)]
CREATE OR REPLACE DYNAMIC TABLE dt_select_based TARGET_LAG = '30 minutes' WAREHOUSE = COMPUTE_WH
  AS SELECT id FROM plain_src;
ALTER DYNAMIC TABLE dt_select_based SUSPEND;
DELETE FROM dt_select_based WHERE id = 1;
-- EXPECT_ERROR: Invalid Operation DELETE on Dynamic Table
