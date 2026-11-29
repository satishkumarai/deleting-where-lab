-- 06_ci_dt_fanout.sql
-- Purpose : Custom incremental dynamic table for a fan-out join (1 fact -> N rows).
--           When a fact changes or is deleted, ALL its old rows are replaced. No stale rows.
-- You should see: 16 rows after first refresh, then exactly 5 rows (fact 1 x1, fact 4 x4).
USE SCHEMA SC_DW_LAB.LAB;
CREATE OR REPLACE TABLE facts (fact_key INT NOT NULL, audience VARCHAR, amount INT);
CREATE OR REPLACE TABLE dim1 (dim1_key INT NOT NULL, audience VARCHAR);
CREATE OR REPLACE TABLE dim2 (dim2_key INT NOT NULL, audience VARCHAR);
INSERT INTO facts VALUES (1,'broad',100),(2,'broad',200),(3,'broad',300),(4,'broad',400);
INSERT INTO dim1 VALUES (10,'broad'),(11,'broad'),(12,'narrow');
INSERT INTO dim2 VALUES (20,'broad'),(21,'broad'),(22,'narrow');

CREATE OR REPLACE DYNAMIC TABLE dt_fact_audiences (fact_key INT, dim1_key INT, dim2_key INT, amount INT)
  TARGET_LAG = '30 minutes' WAREHOUSE = COMPUTE_WH INITIALIZE = ON_SCHEDULE
  REFRESH USING (
    INSERT OVERWRITE INTO SELF AS tgt
    USING (SELECT fact_key, audience, amount, METADATA$ACTION AS action
           FROM facts CHANGES(INFORMATION => DEFAULT)) AS delta      -- keep DELETEs here!
    DELETING WHERE (tgt.fact_key IN (SELECT fact_key FROM delta))
    SELECT f.fact_key, d1.dim1_key, d2.dim2_key, f.amount
    FROM delta f JOIN dim1 d1 ON f.audience = d1.audience
                 JOIN dim2 d2 ON f.audience = d2.audience
    WHERE f.action = 'INSERT');
ALTER DYNAMIC TABLE dt_fact_audiences SUSPEND;   -- lab only: refresh manually, no schedule spend
ALTER DYNAMIC TABLE dt_fact_audiences REFRESH;
SELECT COUNT(*) FROM dt_fact_audiences;
-- EXPECT: [(16,)]

UPDATE facts SET audience = 'narrow', amount = 150 WHERE fact_key = 1;  -- 4 rows -> 1
UPDATE facts SET audience = 'none' WHERE fact_key = 2;                  -- 4 rows -> 0
DELETE FROM facts WHERE fact_key = 3;                                   -- 4 rows -> 0
ALTER DYNAMIC TABLE dt_fact_audiences REFRESH;
SELECT fact_key, COUNT(*) FROM dt_fact_audiences GROUP BY 1 ORDER BY 1;
-- EXPECT: [(1, 1), (4, 4)]
