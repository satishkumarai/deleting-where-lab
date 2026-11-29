# deleting-where-lab

Companion repo for the Snowflake Chronicles article
**"Stop Writing DELETE + INSERT: Snowflake's DELETING WHERE"**.

Release: [Nov 20, 2026 – DELETING WHERE](https://docs.snowflake.com/en/release-notes/2026/other/2026-11-20-insert-overwrite-deleting-where)
· Docs: [INSERT](https://docs.snowflake.com/en/sql-reference/sql/insert)
· [Custom incrementalization](https://docs.snowflake.com/en/user-guide/dynamic-tables/custom-incrementalization)


<img width="1672" height="941" alt="Replace Only What Changed Infographic" src="https://github.com/user-attachments/assets/ad959bb7-fdf4-4c96-9f12-3369369d517e" />

## What you'll run

| # | File | What it shows |
|---|---|---|
| 00 | `sql/00_setup.sql` | Throwaway DB `SC_DW_LAB`, table `DAILY_SALES` |
| 01 | `sql/01_old_way_delete_insert.sql` | The old way: `BEGIN; DELETE; INSERT; COMMIT` |
| 02 | `sql/02_deleting_where.sql` | Same result, one atomic statement |
| 03 | `sql/03_using_delta.sql` | `USING (...) AS delta`: replace only corrected keys |
| 04 | `sql/04_traps.sql` | 8 traps: parentheses, NULLs, empty inserts, duplicates, atomicity, streams |
| 05 | `sql/05_privileges.sql` | Needs INSERT + DELETE, not TRUNCATE |
| 06 | `sql/06_ci_dt_fanout.sql` | Custom incremental DT: fan-out join with no stale rows |
| 07 | `sql/07_ci_dt_late_data.sql` | Custom incremental DT: recompute only days touched by late data |
| 08 | `sql/08_ci_dt_traps.sql` | DT traps: full wipe, `CHANGES()` on SELF, direct DML bypass |
| 09 | `sql/09_monitoring.sql` | Refresh history checks |
| 99 | `sql/99_cleanup.sql` | Drops everything |

Each file has a header with **"You should see"**, and `-- EXPECT:` lines that the test runner asserts.

## Quick start (worksheet)
1. Replace `COMPUTE_WH` with your warehouse (files 00, 05–08).
2. Run files 00 → 09 in order in a Snowsight worksheet. Compare with each `-- EXPECT:` line.
3. Run `99_cleanup.sql`.

Requires a role that can create a database and a role (the lab used ACCOUNTADMIN in a trial account).
File 05 creates `SC_DW_LAB_WRITER` and grants it to your user.

## Automated run
```bash
pip install snowflake-connector-python
export SNOWFLAKE_ACCOUNT=<org-account> SNOWFLAKE_USER=<user> SNOWFLAKE_PASSWORD=<pwd>  # or key-pair/OAuth
python tests/run_all.py      # live: runs 99 then 00..09, writes results/
python tests/test_lint.py    # offline: lint rules DW001–DW004
```
The runner fails any SQL file that has zero assertions, so a file can't pass vacuously.

## Naming convention
`SC_DW_LAB` database, `LAB` schema, `DT_` prefix for dynamic tables, `SC_DW_LAB_` prefix for roles.
Lab dynamic tables are `SUSPEND`ed right after creation and refreshed manually, so they incur no schedule spend.

## Last verified
See `results/test_results.md`: region, Snowflake version and timestamp of the committed run.
Re-run after each Snowflake release; behavior marked "observed" may change.

## GitHub Repository

[GitHub Repository — deleting-where-lab](https://github.com/satishkumarai/deleting-where-lab)

The repository contains the complete SQL scripts, Dynamic Table examples, tests, monitoring queries, and verification notes used in this article.

If you find this project useful, please consider giving the repository a ⭐ **Star** on GitHub. It helps others discover the project and supports continued practical Snowflake open-source work.
