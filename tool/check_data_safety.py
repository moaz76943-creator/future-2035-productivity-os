#!/usr/bin/env python3
"""Guards the one promise that matters: an app update never costs the user data.

Fails when:
  * the table definitions changed but schemaVersion was not raised (and the lock not updated);
  * a migration step is missing for the current schemaVersion;
  * a migration step drops/deletes/recreates user data;
  * a version step has no migration test (test/unit/database, `PRAGMA user_version = <from>`);
  * applicationId changed (a different id = a different app = every user's data gone).

After a legitimate schema change: bump `currentSchemaVersion`, add the guarded
`if (from < N)` step + its test, then run `python3 tool/check_data_safety.py --update`.
See docs/DATA_SAFETY.md.
"""
import hashlib, json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LOCK = ROOT / "tool" / "data_schema.lock"
DB = ROOT / "lib/core/database/app_database.dart"
TABLES = [ROOT / "lib/core/database/tables.dart", *sorted((ROOT / "lib/core/database/tables").glob("*.dart"))]
GRADLE = ROOT / "android/app/build.gradle.kts"
FORBIDDEN = [r"\bdropTable\b", r"\bdeleteTable\b", r"DROP\s+TABLE", r"DROP\s+COLUMN", r"DELETE\s+FROM",
             r"\bwipeAllUserData\b", r"\.delete\(", r"\bdeleteEverything\b"]
errors = []


def norm(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return re.sub(r"\s+", "", text)


def current_state():
    db = DB.read_text(encoding="utf-8")
    m = re.search(r"currentSchemaVersion\s*=\s*(\d+)", db)
    version = int(m.group(1)) if m else 0
    listed = re.search(r"@DriftDatabase\(\s*tables:\s*\[(.*?)\]", db, re.S)
    blob = norm(listed.group(1) if listed else "") + "".join(norm(p.read_text(encoding="utf-8")) for p in TABLES)
    app_id = re.search(r'applicationId\s*=\s*"([^"]+)"', GRADLE.read_text(encoding="utf-8"))
    return db, version, hashlib.sha256(blob.encode()).hexdigest()[:16], app_id.group(1) if app_id else ""


db, version, tables_hash, app_id = current_state()
if version <= 0:
    errors.append("currentSchemaVersion not found in app_database.dart")

# onUpgrade body
a = db.find("onUpgrade:")
b = db.find("beforeOpen:")
body = db[a:b] if a != -1 and b > a else ""
steps = [int(x) for x in re.findall(r"if\s*\(\s*from\s*<\s*(\d+)\s*\)", body)]
if version > 1 and (not steps or max(steps) != version):
    errors.append(f"schemaVersion is {version} but the last migration step is "
                  f"{max(steps) if steps else 'missing'}: add `if (from < {version})` to onUpgrade")
if set(range(2, version + 1)) - set(steps):
    errors.append(f"migration steps missing for versions {sorted(set(range(2, version + 1)) - set(steps))}")
code_only = re.sub(r"//[^\n]*", "", body)
for pat in FORBIDDEN:
    if re.search(pat, code_only, re.I):
        errors.append(f"onUpgrade must never destroy user data (found /{pat}/): add columns/tables only")
if "from > to" not in body:
    errors.append("onUpgrade must refuse data newer than the app (`if (from > to) throw ...`)")

# every step has a migration test
tests = "".join(p.read_text(encoding="utf-8") for p in (ROOT / "test/unit/database").glob("*.dart"))
for n in range(2, version + 1):
    if not re.search(rf"user_version\s*=\s*{n - 1}\b", tests):
        errors.append(f"no migration test for v{n - 1} -> v{n} in test/unit/database (seed a v{n - 1} file, "
                      f"set `PRAGMA user_version = {n - 1}`, open, check the old rows survive)")

# lock: table change <=> version bump
lock = json.loads(LOCK.read_text()) if LOCK.exists() else None
if "--update" in sys.argv:
    LOCK.write_text(json.dumps({"schemaVersion": version, "tablesHash": tables_hash, "applicationId": app_id}, indent=2) + "\n")
    print(f"data_schema.lock updated: v{version} {tables_hash} {app_id}")
    if errors:
        print("\n".join("DATA_SAFETY: " + e for e in errors)); sys.exit(1)
    sys.exit(0)
if lock is None:
    errors.append("tool/data_schema.lock missing: run python3 tool/check_data_safety.py --update")
else:
    if version < lock["schemaVersion"]:
        errors.append(f"schemaVersion went down ({lock['schemaVersion']} -> {version}); never lower it")
    if tables_hash != lock["tablesHash"] and version <= lock["schemaVersion"]:
        errors.append("table definitions changed but schemaVersion was not raised: bump it, add the migration "
                      "step + test, then run `python3 tool/check_data_safety.py --update`")
    if tables_hash == lock["tablesHash"] and version != lock["schemaVersion"]:
        errors.append("schemaVersion changed without a table change; run --update if intended")
    if tables_hash != lock["tablesHash"] and version > lock["schemaVersion"]:
        errors.append("schema changed: run `python3 tool/check_data_safety.py --update` to record it")
    if app_id != lock["applicationId"]:
        errors.append(f"applicationId changed ({lock['applicationId']} -> {app_id}): a new id installs as a different "
                      "app and every user loses their data. Never change it.")

if errors:
    print("\n".join("DATA_SAFETY: " + e for e in errors))
    sys.exit(1)
print(f"data safety OK: schema v{version}, {len(steps)} guarded steps, applicationId {app_id}")
