"""Static checks for the traps this repo documents. Exit 1 on any violation.

Usage: python scripts/lint_sql.py [glob]   (default sql/*.sql)
Rules (skipped when the statement's leading comment contains 'lint: allow <rule>'):
  DW001  DELETING WHERE must be followed by '(' .
  DW002  INSERT OVERWRITE INTO SELF without DELETING WHERE wipes the dynamic table every refresh.
  DW003  In a CI DT, filtering METADATA$ACTION = 'INSERT' inside USING(...) drops deleted keys -> stale rows.
  DW004  USING relation used as a join source in DELETING WHERE (alias.col = delta.col).
"""
import glob, re, sys
bad = 0
pattern = sys.argv[1] if len(sys.argv) > 1 else "sql/*.sql"
for path in sorted(glob.glob(pattern)):
    text = open(path).read()
    for i, stmt in enumerate(text.split(";")):
        code = re.sub(r"--.*", "", stmt); flat = " ".join(code.split()).upper()
        allow = set(re.findall(r"lint: allow (DW\d+)", stmt))
        def hit(rule, msg):
            global bad
            if rule not in allow: print(f"{path}: {rule} {msg}"); bad += 1
        if re.search(r"DELETING WHERE (?!\()", flat): hit("DW001", "missing parentheses after DELETING WHERE")
        if "INSERT OVERWRITE INTO SELF" in flat and "DELETING WHERE" not in flat:
            hit("DW002", "INSERT OVERWRITE INTO SELF without DELETING WHERE")
        m = re.search(r"USING \((.*?)\) (?:AS )?\w+ DELETING WHERE", flat)
        if m and re.search(r"METADATA\$ACTION\s*=\s*'INSERT'", m.group(1)):
            hit("DW003", "INSERT-only filter inside USING; deletes never reach DELETING WHERE")
        m = re.search(r"USING \(.*?\) (?:AS )?(\w+) DELETING WHERE \((.*?)\) ", flat)
        if m and re.search(rf"\b{m.group(1)}\.\w+", m.group(2)) and f"FROM {m.group(1)}" not in m.group(2):
            hit("DW004", f"'{m.group(1)}' referenced as a join source; use IN (SELECT ... FROM {m.group(1)})")
print("lint:", "FAIL" if bad else "OK", f"({bad} violation(s))"); sys.exit(1 if bad else 0)
