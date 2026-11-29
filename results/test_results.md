# Test results

{"run_at": "2026-11-29T10:09:47+00:00", "region": "AWS_AP_NORTHEAST_1", "snowflake_version": "10.42.104", "assertions": 32, "passed": 32, "failed": 0, "setup_failures": 0}

| File | Statement | Expect | Pass |
|---|---|---|---|
| 00_setup.sql | `SELECT COUNT(*) FROM daily_sales` | `[(5,)]` | PASS |
| 01_old_way_delete_insert.sql | `DELETE FROM daily_sales WHERE sale_day = '2026-11-02'` | `[(3,)]` | PASS |
| 01_old_way_delete_insert.sql | `INSERT INTO daily_sales VALUES ('2026-11-02', 1, 111), ('2026-11-02', 2, 211)` | `[(2,)]` | PASS |
| 01_old_way_delete_insert.sql | `SELECT sale_day, COUNT(*) FROM daily_sales GROUP BY 1 ORDER BY 1` | `[(date(2026,11,1), 2), (date(2026,11,2), 2)]` | PASS |
| 02_deleting_where.sql | `INSERT OVERWRITE INTO daily_sales` | `[(2, 3)]` | PASS |
| 02_deleting_where.sql | `SELECT sale_day, COUNT(*), SUM(revenue) FROM daily_sales GROUP BY 1 ORDER BY 1` | `[(date(2026,11,1), 2, Decimal('300.00')), (date(2026,11,2), 3, Decimal('636.00'))]` | PASS |
| 03_using_delta.sql | `INSERT OVERWRITE INTO daily_sales AS tgt` | `[(2, 2)]` | PASS |
| 03_using_delta.sql | `SELECT store_id, revenue FROM daily_sales WHERE sale_day = '2026-11-02' ORDER BY 1` | `[(1, Decimal('999.00')), (2, Decimal('212.00')), (3, Decimal('333.00'))]` | PASS |
| 04_traps.sql | `INSERT OVERWRITE INTO trap_t DELETING WHERE grp = 'a' SELECT 1,'a',11` | `syntax error` | PASS |
| 04_traps.sql | `INSERT INTO trap_t DELETING WHERE (grp = 'a') SELECT 1,'a',11` | `unexpected 'DELETING'` | PASS |
| 04_traps.sql | `INSERT OVERWRITE INTO trap_t AS t USING (SELECT 1 AS id) d DELETING WHERE (t.id = d.id) SE` | `invalid identifier 'D.ID'` | PASS |
| 04_traps.sql | `INSERT OVERWRITE INTO trap_t DELETING WHERE (grp <> 'a') SELECT 9,'z',90 WHERE FALSE` | `[(1, 0)]` | PASS |
| 04_traps.sql | `INSERT OVERWRITE INTO trap_t DELETING WHERE (id = 1) SELECT 1,'a',11 UNION ALL SELECT 1,'a` | `[(1, 2)]` | PASS |
| 04_traps.sql | `SELECT id, v FROM trap_t ORDER BY id, v` | `[(1, 11), (1, 11), (3, 30)]` | PASS |
| 04_traps.sql | `INSERT OVERWRITE INTO trap_t DELETING WHERE (id = 3) SELECT 3, 'c', 'not_a_number'` | `is not recognized` | PASS |
| 04_traps.sql | `SELECT COUNT(*) FROM trap_t WHERE id = 3` | `[(1,)]` | PASS |
| 04_traps.sql | `INSERT OVERWRITE INTO trap_t DELETING WHERE (id = 3) SELECT 3, NULL, 31` | `[(1, 1)]` | PASS |
| 04_traps.sql | `SELECT METADATA$ACTION, METADATA$ISUPDATE FROM trap_s ORDER BY 1` | `[('DELETE', False), ('INSERT', False)]` | PASS |
| 05_privileges.sql | `INSERT OVERWRITE INTO daily_sales DELETING WHERE (store_id = 3) SELECT '2026-11-02', 3, 30` | `must have DELETE granted` | PASS |
| 05_privileges.sql | `INSERT OVERWRITE INTO daily_sales DELETING WHERE (store_id = 3) SELECT '2026-11-02', 3, 30` | `[(1, 1)]` | PASS |
| 05_privileges.sql | `TRUNCATE TABLE daily_sales` | `must have TRUNCATE granted` | PASS |
| 06_ci_dt_fanout.sql | `SELECT COUNT(*) FROM dt_fact_audiences` | `[(16,)]` | PASS |
| 06_ci_dt_fanout.sql | `SELECT fact_key, COUNT(*) FROM dt_fact_audiences GROUP BY 1 ORDER BY 1` | `[(1, 1), (4, 4)]` | PASS |
| 07_ci_dt_late_data.sql | `SELECT event_day, revenue FROM dt_daily_revenue ORDER BY 1` | `[(date(2026,11,1), Decimal('15.00')), (date(2026,11,2), Decimal('7.00')), (date(2026,11,3), Decimal('1.00'))]` | PASS |
| 07_ci_dt_late_data.sql | `SELECT event_day, revenue, event_count FROM dt_daily_revenue ORDER BY 1` | `[(date(2026,11,1), Decimal('115.00'), 3), (date(2026,11,2), Decimal('7.00'), 1)]` | PASS |
| 08_ci_dt_traps.sql | `SELECT LISTAGG(id, ',') FROM dt_wipe` | `[('4',)]` | PASS |
| 08_ci_dt_traps.sql | `CREATE OR REPLACE DYNAMIC TABLE dt_bad (id INT) TARGET_LAG = '30 minutes' WAREHOUSE = COMP` | `SELF cannot be used with CHANGES clause` | PASS |
| 08_ci_dt_traps.sql | `DELETE FROM dt_fact_audiences WHERE fact_key = 4` | `[(4,)]` | PASS |
| 08_ci_dt_traps.sql | `SELECT COUNT(*) FROM dt_fact_audiences` | `[(1,)]` | PASS |
| 08_ci_dt_traps.sql | `DELETE FROM dt_select_based WHERE id = 1` | `Invalid Operation DELETE on Dynamic Table` | PASS |
| 09_monitoring.sql | `SELECT COUNT(*) FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY(` | `[(0,)]` | PASS |
| 09_monitoring.sql | `SELECT DISTINCT refresh_action FROM TABLE(INFORMATION_SCHEMA.DYNAMIC_TABLE_REFRESH_HISTORY` | `[('CUSTOM_INCREMENTAL',)]` | PASS |
