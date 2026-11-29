# Contributing
- Keep SQL files numbered, idempotent and runnable top to bottom.
- Every new claim needs an `-- EXPECT:` or `-- EXPECT_ERROR:` line under the statement that proves it.
- Run `python tests/test_lint.py` and `python tests/run_all.py` and commit the updated `results/`.
- If you observe different behavior, open an issue with region, `CURRENT_VERSION()` and the exact error text.
