"""Run sql/*.sql top to bottom and assert every '-- EXPECT:' / '-- EXPECT_ERROR:' annotation.

Usage: python tests/run_all.py            (uses SNOWFLAKE_* env vars, see README)
Writes results/test_results.json and results/test_results.md. Exit code 1 on any failure.
"""
import datetime, glob, json, os, re, sys
from datetime import date            # noqa: F401  (used by eval of EXPECT literals)
from decimal import Decimal          # noqa: F401
import snowflake.connector

def connect():
    kw = dict(account=os.environ["SNOWFLAKE_ACCOUNT"], warehouse=os.environ.get("SNOWFLAKE_WAREHOUSE", "COMPUTE_WH"),
              role=os.environ.get("SNOWFLAKE_ROLE", "ACCOUNTADMIN"))
    if os.environ.get("SNOWFLAKE_TOKEN_FILE_PATH"):
        kw.update(host=os.environ.get("SNOWFLAKE_HOST"), account=kw["account"].split(".")[0], authenticator="oauth",
                  token=open(os.environ["SNOWFLAKE_TOKEN_FILE_PATH"]).read().strip())
    else:
        kw.update(user=os.environ["SNOWFLAKE_USER"], password=os.environ.get("SNOWFLAKE_PASSWORD"),
                  authenticator=os.environ.get("SNOWFLAKE_AUTHENTICATOR", "snowflake"))
    return snowflake.connector.connect(**kw)

def parse(path):
    """Yield (sql, expect) where expect is None, ('rows', literal) or ('error', substring)."""
    stmts, buf = [], []
    for line in open(path):
        m = re.match(r"\s*--\s*EXPECT(_ERROR)?:\s*(.+)", line)
        if m:
            stmts[-1][1] = ("error", m.group(2).strip()) if m.group(1) else ("rows", m.group(2).strip())
            continue
        code = re.sub(r"--.*$", "", line).rstrip()
        if code.strip():
            buf.append(code)
        if code.endswith(";"):
            stmts.append(["\n".join(buf).rstrip(";"), None]); buf = []
    return stmts

def main():
    files = sorted(glob.glob(os.path.join(os.path.dirname(__file__), "..", "sql", "[0-9]*.sql")))
    run_order = [f for f in files if "99_" in f] + [f for f in files if "99_" not in f]   # clean start
    cur = connect().cursor()
    cur.execute("SELECT CURRENT_REGION(), CURRENT_VERSION()"); region, version = cur.fetchone()
    results = []
    for f in run_order:
        name = os.path.basename(f); asserted = 0
        for sql, exp in parse(f):
            try:
                cur.execute(sql); rows = cur.fetchall() if cur.description else []; err = None
            except snowflake.connector.errors.Error as e:
                rows, err = None, str(e)
            if exp is None:
                ok = err is None; detail = err or "ok"
            elif exp[0] == "error":
                ok = err is not None and exp[1].lower() in err.lower(); detail = (err or f"no error, rows={rows}")[:200]
            else:
                want = eval(exp[1]); ok = err is None and [tuple(r) for r in rows] == want
                detail = err[:200] if err else f"got={rows!r}"
            if exp: asserted += 1
            results.append(dict(file=name, sql=sql.splitlines()[0][:90], expect=exp and exp[1], passed=ok, detail=str(detail)))
            if not ok: print(f"FAIL {name}: {sql.splitlines()[0][:80]}\n     {detail}")
        if asserted == 0 and "99_" not in name:   # guard against vacuous passes
            results.append(dict(file=name, sql="<file>", expect="at least 1 assertion", passed=False, detail="0 assertions"))
    asserts = [r for r in results if r["expect"]]
    passed = sum(r["passed"] for r in asserts); failed = len(asserts) - passed
    setup_fail = sum(1 for r in results if not r["expect"] and not r["passed"])
    meta = dict(run_at=datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"), region=region,
                snowflake_version=version, assertions=len(asserts), passed=passed, failed=failed, setup_failures=setup_fail)
    out = os.path.join(os.path.dirname(__file__), "..", "results")
    json.dump(dict(meta=meta, results=results), open(os.path.join(out, "test_results.json"), "w"), indent=2, default=str)
    with open(os.path.join(out, "test_results.md"), "w") as fh:
        fh.write(f"# Test results\n\n{json.dumps(meta)}\n\n| File | Statement | Expect | Pass |\n|---|---|---|---|\n")
        for r in asserts:
            fh.write(f"| {r['file']} | `{r['sql'].replace('|','/')}` | `{str(r['expect']).replace('|','/')}` | {'PASS' if r['passed'] else 'FAIL'} |\n")
    print(json.dumps(meta)); sys.exit(1 if failed or setup_fail else 0)

if __name__ == "__main__":
    main()
