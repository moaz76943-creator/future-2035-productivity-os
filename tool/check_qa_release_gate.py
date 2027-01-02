#!/usr/bin/env python3
"""Guard: a QA pre-release may only publish after analyze+tests pass.

Regression guard for Android APK CI run 50422415471 (2026-12-23): the
build/publish job had no `needs:` on the verify matrix, so it published a
QA pre-release while three of four test shards were red.

Structural checks on .github/workflows/android-apk-ci.yml (no YAML library
needed, so it runs on a bare runner python3):
  1. The job containing `gh release create` declares `needs:` including the
     verify job (a matrix job in `needs` waits for every shard).
  2. Neither that job nor its publish step uses `if: always()` (or
     `!cancelled()`), which would defeat the needs gate.
  3. The publish step condition restricts publishing to push/workflow_dispatch
     on main or claude-dev, with no unparenthesised `|| workflow_dispatch`
     escape that would publish from any branch.
  4. The verify job still runs the analyzer and both test suites.
Exit 0 = gate intact, 1 = gate broken (prints why).
"""

import re
import sys
from pathlib import Path

WORKFLOW = Path(__file__).resolve().parent.parent / ".github/workflows/android-apk-ci.yml"


def job_blocks(text):
    """Yield (job_id, block_text) for each job under the top-level `jobs:`."""
    lines = text.splitlines()
    start = next(i for i, ln in enumerate(lines) if ln.rstrip() == "jobs:")
    jobs, current, buf = [], None, []
    for ln in lines[start + 1:]:
        m = re.match(r"^  ([A-Za-z0-9_-]+):\s*$", ln)
        if m:
            if current:
                jobs.append((current, "\n".join(buf)))
            current, buf = m.group(1), [ln]
        elif current:
            buf.append(ln)
    if current:
        jobs.append((current, "\n".join(buf)))
    return jobs


def needs_of(block):
    m = re.search(r"^    needs:\s*(.+)$", block, re.M)
    if not m:
        m = re.search(r"^    needs:\s*\n((?:      - .+\n?)+)", block, re.M)
        if not m:
            return []
        return re.findall(r"- ([A-Za-z0-9_-]+)", m.group(1))
    return re.findall(r"[A-Za-z0-9_-]+", m.group(1).strip("[]"))


def main(path=WORKFLOW):
    text = Path(path).read_text(encoding="utf-8")
    errors = []
    jobs = dict(job_blocks(text))

    publishers = [jid for jid, blk in jobs.items() if "gh release create" in blk]
    if len(publishers) != 1:
        errors.append(f"expected exactly 1 job with 'gh release create', found {publishers}")
        publishers = publishers[:1]

    verify = [jid for jid, blk in jobs.items()
              if "flutter analyze" in blk and "flutter test" in blk]
    if not verify:
        errors.append("no job runs both 'flutter analyze' and 'flutter test'")

    for jid in publishers:
        blk = jobs[jid]
        needs = needs_of(blk)
        for v in verify:
            if v not in needs:
                errors.append(
                    f"publish job '{jid}' does not need verify job '{v}' "
                    f"(needs={needs}); QA pre-release could publish on red tests")
        job_if = re.search(r"^    if:\s*(.+)$", blk, re.M)
        if job_if and ("always()" in job_if.group(1) or "!cancelled()" in job_if.group(1)):
            errors.append(f"publish job '{jid}' has defeating if: {job_if.group(1)}")
        # Publish step: the step whose run block creates the release.
        step = re.search(
            r"- name: Publish QA pre-release.*?(?=^      - name:|\Z)", blk, re.M | re.S)
        if not step:
            errors.append("publish step 'Publish QA pre-release' not found")
            continue
        step_if = re.search(r"^        if:\s*(.+)$", step.group(0), re.M)
        cond = step_if.group(1) if step_if else ""
        if "always()" in cond or "!cancelled()" in cond:
            errors.append(f"publish step has defeating if: {cond}")
        if "refs/heads/main" not in cond or "refs/heads/claude-dev" not in cond:
            errors.append(f"publish step not restricted to main/claude-dev: {cond!r}")
        if re.search(r"\|\|\s*github\.event_name == 'workflow_dispatch'\s*$", cond):
            errors.append(
                "publish condition has unparenthesised '|| workflow_dispatch' "
                f"escape (publishes from any branch): {cond}")

    if errors:
        print("QA RELEASE GATE BROKEN:")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("QA release gate intact: publish job needs verify (all shards), "
          "no always()/!cancelled() escape, publish restricted to main/claude-dev.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else WORKFLOW))
