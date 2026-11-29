-- 04_traps.sql
-- Purpose : The traps a new user hits first. Each statement documents observed behavior.
USE SCHEMA SC_DW_LAB.LAB;
CREATE OR REPLACE TABLE trap_t (id INT, grp VARCHAR, v INT) CHANGE_TRACKING = TRUE;
INSERT INTO trap_t VALUES (1,'a',10), (2,'b',20), (3,NULL,30);

-- Trap 1: forgetting the parentheses is a syntax error.  lint: allow DW001
INSERT OVERWRITE INTO trap_t DELETING WHERE grp = 'a' SELECT 1,'a',11;
-- EXPECT_ERROR: syntax error
-- Trap 2: DELETING WHERE requires OVERWRITE.
INSERT INTO trap_t DELETING WHERE (grp = 'a') SELECT 1,'a',11;
-- EXPECT_ERROR: unexpected 'DELETING'
-- Trap 3: the USING relation is NOT a join source; use IN (SELECT ...).  lint: allow DW004
INSERT OVERWRITE INTO trap_t AS t USING (SELECT 1 AS id) d DELETING WHERE (t.id = d.id) SELECT 1,'a',11;
-- EXPECT_ERROR: invalid identifier 'D.ID'
-- Trap 4: NULL predicate keeps the row. grp <> 'a' is NULL for id 3, so only id 2 is deleted.
INSERT OVERWRITE INTO trap_t DELETING WHERE (grp <> 'a') SELECT 9,'z',90 WHERE FALSE;
-- EXPECT: [(1, 0)]
-- Trap 5: an EMPTY insert query still deletes (see trap 4: 1 deleted, 0 inserted).
-- Trap 6: inserted rows are not filtered by the predicate, and duplicates are kept.
INSERT OVERWRITE INTO trap_t DELETING WHERE (id = 1) SELECT 1,'a',11 UNION ALL SELECT 1,'a',11;
-- EXPECT: [(1, 2)]
SELECT id, v FROM trap_t ORDER BY id, v;
-- EXPECT: [(1, 11), (1, 11), (3, 30)]
-- Trap 7: atomic. A failing insert rolls back the delete too.
INSERT OVERWRITE INTO trap_t DELETING WHERE (id = 3) SELECT 3, 'c', 'not_a_number';
-- EXPECT_ERROR: is not recognized
SELECT COUNT(*) FROM trap_t WHERE id = 3;
-- EXPECT: [(1,)]
-- Trap 8: streams see a DELETE + INSERT pair, NOT an update (METADATA$ISUPDATE = FALSE).
CREATE OR REPLACE STREAM trap_s ON TABLE trap_t;
INSERT OVERWRITE INTO trap_t DELETING WHERE (id = 3) SELECT 3, NULL, 31;
-- EXPECT: [(1, 1)]
SELECT METADATA$ACTION, METADATA$ISUPDATE FROM trap_s ORDER BY 1;
-- EXPECT: [('DELETE', False), ('INSERT', False)]
