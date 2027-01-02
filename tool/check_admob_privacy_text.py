#!/usr/bin/env python3
"""Guard: in-app privacy texts must disclose the Google AdMob banner.

The app shows ads via google_mobile_ads (lib/core/ads). Any privacy string
claiming "no tracking" while omitting AdMob is false. Every full locale's
four privacy strings must name Google AdMob; delta variants inherit their
base locale. Fails (exit 1) listing every offending locale/key.
"""
import json, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
KEYS = ["settingsPrivacyStatement", "faqPrivacyA", "onboardPrivateBody",
        "onboardingPrivatePointTracking"]

def check(l10n_dir):
    errors, full = [], 0
    for f in sorted(pathlib.Path(l10n_dir).glob("app_*.arb")):
        d = json.loads(f.read_text(encoding="utf-8"))
        if KEYS[0] not in d:
            continue  # delta variant inherits base locale
        full += 1
        for k in KEYS:
            if "Google AdMob" not in str(d.get(k, "")):
                errors.append(f"{f.name}:{k} does not disclose Google AdMob")
    return full, errors

if __name__ == "__main__":
    full, errors = check(sys.argv[1] if len(sys.argv) > 1 else ROOT / "lib/l10n")
    for e in errors:
        print("FAIL", e)
    print(f"admob-privacy: {full} full locales, {len(errors)} errors")
    sys.exit(1 if errors else 0)
