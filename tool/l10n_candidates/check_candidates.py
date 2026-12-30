#!/usr/bin/env python3
"""Gate for staged (non-live) future-language definitions.

candidates.json prepares languages Omran approved for a later wave. Nothing
here is live: a candidate must not appear in lib/l10n/languages.json (the 81),
must not have an ARB file, and must carry an explicit definition (language,
dialect scope, script, register, direction, TTS status) or a named
UNKNOWN/BLOCKED reason. Support claims (intl date data, Material texts,
CLDR plural categories) are re-derived from the repo's own sources
(tool/data/l10n_support.json, tool/l10n_common.py PLURAL_CATS) so the staging
file cannot quietly overstate what the app can do today.

    python3 tool/l10n_candidates/check_candidates.py          # human summary
    python3 tool/l10n_candidates/check_candidates.py --json   # machine summary

Exit 0 only when every candidate is completely defined or explicitly
blocked by name. "Blocked" is a valid staging state; a silent gap is not.
No learning content lives here, and no candidate may claim any.
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "tool"))
from l10n_common import PLURAL_CATS, RTL_SCRIPTS, base_code  # noqa: E402

# Approved by Omran for preparation only (2026-12-19 list, restated in the
# task). Syriac, Hebrew and Amazigh are banned outright and must never
# appear, in any code form.
APPROVED_NEW = {"yue", "km", "my", "lo", "ps", "am", "ha", "yo", "so",
                "jv", "su", "ku", "ckb", "sd", "tk"}
APPROVED_DELTAS = {"de_CH", "de_AT", "es_MX", "fr_BE", "nl_BE", "sw_KE"}
BANNED_BASES = {"he", "iw", "syr", "aii", "ber", "zgh", "tzm", "shi", "rif"}
REQUIRED = ("code", "tag", "english", "native", "script", "direction",
            "kind", "dialect_scope", "register", "tts", "gates",
            "blockers", "live", "content_status")
REGISTER_STATES = {"defined", "unknown", "blocked"}


def load():
    data = json.loads((HERE / "candidates.json").read_text(encoding="utf-8"))
    live = json.loads((ROOT / "lib/l10n/languages.json").read_text(encoding="utf-8"))
    support = json.loads((ROOT / "tool/data/l10n_support.json").read_text(encoding="utf-8"))
    return data, live, support


def derived_gates(cand, support):
    """What the repo can actually do for this candidate today."""
    base = base_code(cand["code"])
    intl = cand.get("intl") or cand["code"]
    return {
        "intl_dates": intl in support["intl_dates"],
        "material_texts": base in support["material"],
        "plural_cats": base in PLURAL_CATS,
    }


def problems(data, live, support):
    errs = []
    if data.get("status") != "non_live_staging":
        errs.append("candidates.json: status must be non_live_staging")
    if len(live) != 81:
        errs.append(f"live scope is {len(live)} languages, expected the untouched 81")
    live_codes = {l["code"] for l in live}
    live_tags = {l["tag"] for l in live}
    region_owner = {}
    for l in live:
        for r in l.get("regions", []):
            region_owner.setdefault((base_code(l["code"]), r), l["code"])
    cands = data.get("candidates", [])
    codes = [c.get("code") for c in cands]
    if len(set(codes)) != len(codes):
        errs.append("duplicate candidate code")
    if len({c.get("tag") for c in cands}) != len(cands):
        errs.append("duplicate candidate tag")
    for c in cands:
        name = c.get("code", "?")
        for f in REQUIRED:
            if f not in c:
                errs.append(f"{name}: missing field {f}")
        if c.get("live") is not False:
            errs.append(f"{name}: live must be false; staging is not a launch")
        if c.get("content_status") != "not_started":
            errs.append(f"{name}: content_status must be not_started; no invented content")
        if "ipa" in json.dumps(c).lower() or "transliteration" in json.dumps(c).lower():
            errs.append(f"{name}: IPA/transliteration is banned in Deep Focus")
        base = base_code(c.get("code", ""))
        if base in BANNED_BASES:
            errs.append(f"{name}: banned language family, never prepare it")
        if c.get("kind") == "new_language" and base not in APPROVED_NEW:
            errs.append(f"{name}: not on the approved new-language list")
        if c.get("kind") == "regional_delta" and c.get("code") not in APPROVED_DELTAS:
            errs.append(f"{name}: not on the approved delta list")
        if c.get("kind") not in ("new_language", "regional_delta"):
            errs.append(f"{name}: kind must be new_language or regional_delta")
        if name in live_codes or c.get("tag") in live_tags:
            errs.append(f"{name}: already live; staging must not duplicate the 81")
        if (ROOT / "lib/l10n" / f"app_{name}.arb").exists():
            errs.append(f"{name}: an ARB file exists; that would make it live")
        want_dir = "rtl" if c.get("script") in RTL_SCRIPTS else "ltr"
        if c.get("direction") != want_dir:
            errs.append(f"{name}: script {c.get('script')} runs {want_dir}, "
                        f"not {c.get('direction')}")
        reg = c.get("register", {})
        if reg.get("status") not in REGISTER_STATES or not reg.get("note"):
            errs.append(f"{name}: register needs a status in {sorted(REGISTER_STATES)} and a note")
        if reg.get("status") in ("unknown", "blocked") and not c.get("blockers"):
            errs.append(f"{name}: register is {reg.get('status')} but no blocker names why")
        tts = c.get("tts", {})
        if not tts.get("locale_tag") or tts.get("status") != "unknown_device_dependent":
            errs.append(f"{name}: TTS is device-engine dependent; status must say "
                        "unknown_device_dependent with a locale_tag to probe on device")
        if c.get("kind") == "regional_delta":
            if c.get("base") not in live_codes:
                errs.append(f"{name}: delta base {c.get('base')} is not a live language")
            region = c.get("code", "").rsplit("_", 1)[-1]
            owner = region_owner.get((base, region))
            if owner and owner != name:
                named = any("duplicate" in b for b in c.get("blockers", []))
                if not named:
                    errs.append(f"{name}: region {region} is already served by live "
                                f"{owner}; name that duplicate as a blocker")
        derived = derived_gates(c, support)
        for gate, actual in derived.items():
            if c.get("gates", {}).get(gate) is not actual:
                errs.append(f"{name}: gates.{gate} claims "
                            f"{c.get('gates', {}).get(gate)} but repo sources say {actual}")
            if not actual and not any(gate in b for b in c.get("blockers", [])):
                errs.append(f"{name}: {gate} is missing today and no blocker names it")
        for b in c.get("blockers", []):
            if not isinstance(b, str) or ":" not in b:
                errs.append(f"{name}: blocker {b!r} must be 'name: reason'")
    present_new = {base_code(c["code"]) for c in cands if c.get("kind") == "new_language"}
    present_delta = {c["code"] for c in cands if c.get("kind") == "regional_delta"}
    if data.get("complete_list") is True:
        for missing in sorted(APPROVED_NEW - present_new):
            errs.append(f"approved language {missing} is not prepared")
        for missing in sorted(APPROVED_DELTAS - present_delta):
            errs.append(f"approved delta {missing} is not prepared")
    return errs


def summary(data, support):
    rows = []
    for c in data.get("candidates", []):
        rows.append({
            "code": c["code"], "tag": c["tag"], "english": c["english"],
            "kind": c["kind"], "script": c["script"], "direction": c["direction"],
            "register": c["register"]["status"],
            "gates": derived_gates(c, support),
            "blockers": c["blockers"],
        })
    return rows


def main():
    data, live, support = load()
    errs = problems(data, live, support)
    rows = summary(data, support)
    if "--json" in sys.argv:
        print(json.dumps({"candidates": rows, "problems": errs},
                         ensure_ascii=False, indent=2))
    else:
        for r in rows:
            gates = " ".join(f"{k}={'yes' if v else 'NO'}"
                             for k, v in r["gates"].items())
            print(f"{r['code']:8} {r['tag']:12} {r['english']:28} "
                  f"{r['script']} {r['direction']} register={r['register']} {gates}")
            for b in r["blockers"]:
                print(f"         BLOCKED {b}")
        ready = sum(1 for r in rows if not r["blockers"])
        print(f"candidates={len(rows)} definition_ready={ready} "
              f"blocked={len(rows) - ready} live_scope={len(live)} (untouched)")
    if errs:
        print("\n".join("ERROR " + e for e in errs), file=sys.stderr)
        return 1
    if "--json" not in sys.argv:
        print("CANDIDATES_OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
