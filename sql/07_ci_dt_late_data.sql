-- 07_ci_dt_late_data.sql
-- Purpose : Daily aggregate that recomputes ONLY the days touched by new, late or deleted events.
-- You should see: 11-01 revenue 15 -> 115 (late event), 11-03 disappears (its only event deleted).
USE SCHEMA SC_DW_LAB.LAB;
CREATE OR REPLACE TABLE events (event_id INT, event_day DATE, amount NUMBER(10,2));
INSERT INTO events VALUES (1,'2026-11-01',10),(2,'2026-11-01',5),(3,'2026-11-02',7),(4,'2026-11-03',1);

CREATE OR REPLACE DYNAMIC TABLE dt_daily_revenue (event_day DATE, revenue NUMBER(18,2), event_count INT)
  TARGET_LAG = '30 minutes' WAREHOUSE = COMPUTE_WH INITIALIZE = ON_SCHEDULE
  REFRESH USING (
    INSERT OVERWRITE INTO SELF AS tgt
    USING (SELECT DISTINCT event_day FROM events CHANGES(INFORMATION => DEFAULT)) AS touched
    DELETING WHERE (tgt.event_day IN (SELECT event_day FROM touched))
    SELECT e.event_day, SUM(e.amount), COUNT(*)
    FROM events e WHERE e.event_day IN (SELECT event_day FROM touched)
    GROUP BY e.event_day);
ALTER DYNAMIC TABLE dt_daily_revenue SUSPEND;
ALTER DYNAMIC TABLE dt_daily_revenue REFRESH;
SELECT event_day, revenue FROM dt_daily_revenue ORDER BY 1;
-- EXPECT: [(date(2026,11,1), Decimal('15.00')), (date(2026,11,2), Decimal('7.00')), (date(2026,11,3), Decimal('1.00'))]

INSERT INTO events VALUES (5, '2026-11-01', 100);   -- late-arriving event for an old day
DELETE FROM events WHERE event_id = 4;              -- last event of 11-03 removed
ALTER DYNAMIC TABLE dt_daily_revenue REFRESH;
SELECT event_day, revenue, event_count FROM dt_daily_revenue ORDER BY 1;
-- EXPECT: [(date(2026,11,1), Decimal('115.00'), 3), (date(2026,11,2), Decimal('7.00'), 1)]
