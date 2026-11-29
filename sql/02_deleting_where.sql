-- 02_deleting_where.sql
-- Purpose : The same replacement in ONE atomic statement with INSERT OVERWRITE ... DELETING WHERE.
-- You should see: result columns "number of rows deleted" = 2, "number of rows inserted" = 3.
USE SCHEMA SC_DW_LAB.LAB;
INSERT OVERWRITE INTO daily_sales
  DELETING WHERE (sale_day = '2026-11-02')          -- parentheses are mandatory
  SELECT '2026-11-02'::DATE, column1, column2
  FROM VALUES (1, 112), (2, 212), (3, 312);
-- EXPECT: [(2, 3)]

-- Day 2026-11-01 is untouched because the predicate was FALSE for it.
SELECT sale_day, COUNT(*), SUM(revenue) FROM daily_sales GROUP BY 1 ORDER BY 1;
-- EXPECT: [(date(2026,11,1), 2, Decimal('300.00')), (date(2026,11,2), 3, Decimal('636.00'))]
