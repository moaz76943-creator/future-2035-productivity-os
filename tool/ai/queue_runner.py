#!/usr/bin/env python3
"""Continuous task-queue runner with cooldown fallback to Zero-API tasks."""
import argparse
import datetime
import json
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
QUEUE_PATH = os.path.join(HERE, "task_queue.json")
LOG_PATH = os.path.join(ROOT, "packs", "queue_runner_last.log")
LOCK_PATH = os.path.join(ROOT, ".git", "df_queue_runner.lock")

sys.path.insert(0, HERE)
import zero_api_tasks as zat  # noqa: E402

QUOTA_HINTS = ("429", "quota", "rate limit", "exhausted", "nomodelavailable", "503")


def utc_now() -> datetime.datetime:
    return datetime.datetime.now(datetime.timezone.utc)


def load_queue() -> dict:
    with open(QUEUE_PATH, encoding="utf-8") as fh:
        return json.load(fh)


def save_queue(data: dict) -> None:
    data["updated_at_utc"] = utc_now().isoformat()
    zat.atomic_write_json(QUEUE_PATH, data)


def refresh_cooldowns(tasks: list[dict], now: datetime.datetime) -> None:
    for task in tasks:
        if task.get("status") == "cooldown":
            retry_at = task.get("next_retry_utc")
            if not retry_at or datetime.datetime.fromisoformat(retry_at) <= now:
                task["status"] = "pending"
                task["next_retry_utc"] = None


def run_zero_api_handler(task: dict) -> tuple[bool, str]:
    handler = task.get("handler", "")
    if handler == "gap_report":
        return zat.run_gap_report(ROOT)
    if handler == "forbidden_and_pron_audit":
        return zat.run_forbidden_and_pron_audit(ROOT)
    if handler == "shell_gate":
        return zat.run_shell_gate(ROOT, task.get("cmd", []), timeout_sec=300)
    return False, f"unknown_handler:{handler}"


def run_api_task(task: dict, minutes_budget: int) -> tuple[str, str]:
    cmd = task.get("cmd", [])
    if not cmd:
        return "done", "no_command"
    if len(cmd) > 1 and cmd[0] == "python3":
        script_abs = os.path.join(ROOT, cmd[1])
        if not os.path.isfile(script_abs):
            return "cooldown", f"missing_script:{cmd[1]}"
    timeout_sec = max(120, minutes_budget * 60)
    try:
        proc = subprocess.run(
            cmd,
            cwd=ROOT,
            capture_output=True,
            text=True,
            timeout=timeout_sec,
        )
        combined = (proc.stdout + "\n" + proc.stderr).strip()
        low = combined.lower()
        tail = " | ".join(combined.splitlines()[-3:])[:280] if combined else f"exit={proc.returncode}"
        if proc.returncode == 0:
            return "done" if task.get("one_shot", False) else "pending", tail
        if any(h in low for h in QUOTA_HINTS):
            return "cooldown", f"quota_cooldown: {tail}"
        return "cooldown", f"retry_later(exit={proc.returncode}): {tail}"
    except subprocess.TimeoutExpired:
        return "pending", f"time_slice_complete_{minutes_budget}m"
    except Exception as exc:
        return "cooldown", f"exec_error:{exc}"


def acquire_lock() -> bool:
    if os.path.exists(LOCK_PATH):
        age = time.time() - os.path.getmtime(LOCK_PATH)
        if age < 3600:
            return False
    os.makedirs(os.path.dirname(LOCK_PATH), exist_ok=True)
    with open(LOCK_PATH, "w", encoding="utf-8") as fh:
        fh.write(f"{os.getpid()} {utc_now().isoformat()}\n")
    return True


def release_lock() -> None:
    try:
        if os.path.exists(LOCK_PATH):
            os.remove(LOCK_PATH)
    except OSError:
        pass


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--mode", choices=["all", "zero-api", "api"], default="all")
    parser.add_argument("--max-minutes", type=int, default=20)
    args = parser.parse_args()

    if not acquire_lock():
        print("Another queue_runner instance is active; exiting cleanly.")
        return 0

    lines: list[str] = [f"=== Queue Runner Start {utc_now().isoformat()} (mode={args.mode}) ==="]
    deadline = time.time() + args.max_minutes * 60
    try:
        queue = load_queue()
        tasks = queue.get("tasks", [])
        refresh_cooldowns(tasks, utc_now())

        # 1) API tasks (if allowed)
        if args.mode in ("all", "api"):
            for task in tasks:
                if time.time() >= deadline:
                    break
                if task.get("type") != "api" or task.get("status") != "pending":
                    continue
                rem_min = max(2, int((deadline - time.time()) // 60))
                status, msg = run_api_task(task, min(rem_min, task.get("slice_minutes", 12)))
                task["attempts"] = int(task.get("attempts", 0)) + 1
                task["last_run_utc"] = utc_now().isoformat()
                task["last_result"] = msg
                task["status"] = status
                if status == "cooldown":
                    cd_min = int(task.get("cooldown_minutes", 90))
                    task["next_retry_utc"] = (utc_now() + datetime.timedelta(minutes=cd_min)).isoformat()
                save_queue(queue)
                lines.append(f"[API] {task['id']} -> {status}: {msg}")

        # 2) Zero-API tasks always run to keep reports & guardrails fresh
        if args.mode in ("all", "zero-api"):
            for task in tasks:
                if task.get("type") != "zero_api":
                    continue
                ok, msg = run_zero_api_handler(task)
                task["attempts"] = int(task.get("attempts", 0)) + 1
                task["last_run_utc"] = utc_now().isoformat()
                task["last_result"] = msg
                task["status"] = "done" if ok else "pending"
                save_queue(queue)
                lines.append(f"[ZERO-API] {task['id']} -> {'OK' if ok else 'WARN'}: {msg}")
    finally:
        release_lock()

    lines.append(f"=== Queue Runner End {utc_now().isoformat()} ===")
    os.makedirs(os.path.dirname(LOG_PATH), exist_ok=True)
    with open(LOG_PATH, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")
    print("\n".join(lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
