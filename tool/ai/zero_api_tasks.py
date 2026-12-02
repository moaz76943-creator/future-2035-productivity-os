#!/usr/bin/env python3
"""Deterministic Zero-API tasks that run even when all LLM quotas are exhausted."""
import csv
import datetime
import glob
import json
import os
import subprocess
import sys

FORBIDDEN_LANGS = {"he", "iw", "syr"}
TARGET_PER_LANG = 720


def utc_now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def atomic_write_json(path: str, payload: dict) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = f"{path}.tmp"
    with open(tmp, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    os.replace(tmp, path)


def run_gap_report(root: str) -> tuple[bool, str]:
    built_dir = os.path.join(root, "packs", "built")
    files = sorted(glob.glob(os.path.join(built_dir, "*.json")))
    counts: dict[str, int] = {}
    bad_json: list[str] = []
    forbidden_found: list[str] = []

    for fpath in files:
        lang = os.path.basename(fpath)[:-5]
        if lang.lower() in FORBIDDEN_LANGS:
            forbidden_found.append(lang)
            continue
        try:
            with open(fpath, encoding="utf-8") as fh:
                data = json.load(fh)
            if isinstance(data, list):
                n = len(data)
            elif isinstance(data, dict):
                n = sum(len(v) if isinstance(v, (list, dict)) else 1 for v in data.values())
            else:
                n = 0
            counts[lang] = n
        except Exception as exc:
            bad_json.append(f"{lang}: {exc}")

    under_target = sorted(
        [{"lang": k, "count": v, "missing": TARGET_PER_LANG - v}
         for k, v in counts.items() if v < TARGET_PER_LANG],
        key=lambda x: x["count"],
    )
    report = {
        "generated_at_utc": utc_now(),
        "total_built_langs": len(counts),
        "total_entries": sum(counts.values()),
        "target_per_lang": TARGET_PER_LANG,
        "under_target_count": len(under_target),
        "under_target_priority": under_target,
        "bad_json": bad_json,
        "forbidden_found": forbidden_found,
    }
    out_path = os.path.join(root, "packs", "gap_report.json")
    atomic_write_json(out_path, report)
    ok = (not bad_json) and (not forbidden_found)
    msg = (f"gap_report: langs={len(counts)}, entries={report['total_entries']}, "
           f"under_{TARGET_PER_LANG}={len(under_target)}, bad={len(bad_json)}")
    return ok, msg


def run_forbidden_and_pron_audit(root: str) -> tuple[bool, str]:
    issues: list[str] = []
    for folder in (os.path.join(root, "packs", "built"), os.path.join(root, "lib", "l10n")):
        if not os.path.isdir(folder):
            continue
        for name in os.listdir(folder):
            low = name.lower()
            for bad in FORBIDDEN_LANGS:
                if low == f"{bad}.json" or low.endswith(f"_{bad}.arb"):
                    issues.append(f"forbidden_file:{os.path.join(folder, name)}")

    seed_csv = os.path.join(root, "packs", "seed", "master_all.csv")
    non_empty_pron = 0
    forbidden_rows = 0
    if os.path.isfile(seed_csv):
        with open(seed_csv, encoding="utf-8", errors="replace") as fh:
            reader = csv.DictReader(fh)
            for row in reader:
                lang = (row.get("lang") or "").strip().lower()
                if lang in FORBIDDEN_LANGS:
                    forbidden_rows += 1
                if (row.get("pron") or "").strip():
                    non_empty_pron += 1

    if forbidden_rows:
        issues.append(f"forbidden_csv_rows:{forbidden_rows}")
    if non_empty_pron:
        issues.append(f"non_empty_pron_rows:{non_empty_pron}")

    ok = len(issues) == 0
    return ok, ("audit_ok" if ok else "; ".join(issues))


def run_shell_gate(root: str, cmd: list[str], timeout_sec: int = 300) -> tuple[bool, str]:
    script_path = os.path.join(root, cmd[1]) if len(cmd) > 1 and cmd[0] == "python3" else None
    if script_path and not os.path.isfile(script_path):
        return True, f"skipped_missing:{cmd[1]}"
    try:
        proc = subprocess.run(
            cmd,
            cwd=root,
            capture_output=True,
            text=True,
            timeout=timeout_sec,
        )
        tail = (proc.stdout + "\n" + proc.stderr).strip().splitlines()[-3:]
        summary = " | ".join(tail) if tail else f"exit={proc.returncode}"
        return proc.returncode == 0, summary[:280]
    except subprocess.TimeoutExpired:
        return False, f"timeout_after_{timeout_sec}s"
    except Exception as exc:
        return False, f"exec_error:{exc}"


if __name__ == "__main__":
    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
    ok1, m1 = run_gap_report(repo_root)
    ok2, m2 = run_forbidden_and_pron_audit(repo_root)
    print(m1)
    print(m2)
    sys.exit(0 if (ok1 and ok2) else 1)
