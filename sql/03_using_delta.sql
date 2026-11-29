-- 03_using_delta.sql
-- Purpose : Replace only the stores that appear in a corrections feed.
--           USING (...) AS delta is shared by the delete predicate AND the insert query.
-- You should see: 2 deleted (stores 1 and 3 on 11-02), 2 inserted. Store 2 keeps 212.
USE SCHEMA SC_DW_LAB.LAB;
CREATE OR REPLACE TABLE sales_corrections (sale_day DATE, store_id INT, revenue NUMBER(10,2));
INSERT INTO sales_corrections VALUES ('2026-11-02', 1, 999), ('2026-11-02', 3, 333);

INSERT OVERWRITE INTO daily_sales AS tgt
  USING (SELECT sale_day, store_id, revenue FROM sales_corrections) AS delta
  DELETING WHERE ((tgt.sale_day, tgt.store_id) IN (SELECT sale_day, store_id FROM delta))
  SELECT sale_day, store_id, revenue FROM delta;
-- EXPECT: [(2, 2)]

SELECT store_id, revenue FROM daily_sales WHERE sale_day = '2026-11-02' ORDER BY 1;
-- EXPECT: [(1, Decimal('999.00')), (2, Decimal('212.00')), (3, Decimal('333.00'))]
