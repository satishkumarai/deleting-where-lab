-- 99_cleanup.sql
-- Purpose : Remove everything this repo created.
-- You should see: database and role dropped.
USE ROLE ACCOUNTADMIN;
DROP DATABASE IF EXISTS SC_DW_LAB;
DROP ROLE IF EXISTS SC_DW_LAB_WRITER;
