"""Offline test: lint passes on sql/ and catches every rule in the bad fixture."""
import subprocess, sys
ok = subprocess.run([sys.executable, "scripts/lint_sql.py"]).returncode == 0
out = subprocess.run([sys.executable, "scripts/lint_sql.py", "tests/lint_fixtures/*.sql"], capture_output=True, text=True).stdout
found = {r for r in ("DW001", "DW002", "DW003", "DW004") if r in out}
print("sql/ clean:", ok, "| fixture rules caught:", sorted(found))
sys.exit(0 if ok and len(found) == 4 else 1)
