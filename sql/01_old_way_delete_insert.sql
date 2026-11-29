-- 01_old_way_delete_insert.sql
-- Purpose : The classic pattern: replace one day with DELETE + INSERT wrapped in a transaction.
--           Two statements, two privileges, and you must remember BEGIN/COMMIT.
-- You should see: 2026-11-02 now has 2 rows (store 3 removed), 2026-11-01 untouched.
USE SCHEMA SC_DW_LAB.LAB;
BEGIN;
DELETE FROM daily_sales WHERE sale_day = '2026-11-02';
-- EXPECT: [(3,)]
INSERT INTO daily_sales VALUES ('2026-11-02', 1, 111), ('2026-11-02', 2, 211);
-- EXPECT: [(2,)]
COMMIT;
SELECT sale_day, COUNT(*) FROM daily_sales GROUP BY 1 ORDER BY 1;
-- EXPECT: [(date(2026,11,1), 2), (date(2026,11,2), 2)]
