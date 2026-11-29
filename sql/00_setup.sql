-- 00_setup.sql
-- Purpose : Create a throwaway lab database and a small DAILY_SALES table.
-- Replace : COMPUTE_WH with your own warehouse (here and in files 06-08).
-- You should see: "Table DAILY_SALES successfully created." and 5 rows inserted.
CREATE DATABASE IF NOT EXISTS SC_DW_LAB;
CREATE SCHEMA IF NOT EXISTS SC_DW_LAB.LAB;
USE SCHEMA SC_DW_LAB.LAB;
USE WAREHOUSE COMPUTE_WH;

CREATE OR REPLACE TABLE daily_sales (sale_day DATE, store_id INT, revenue NUMBER(10,2));
INSERT INTO daily_sales VALUES
  ('2026-11-01', 1, 100), ('2026-11-01', 2, 200),
  ('2026-11-02', 1, 110), ('2026-11-02', 2, 210), ('2026-11-02', 3, 310);
SELECT COUNT(*) FROM daily_sales;
-- EXPECT: [(5,)]
