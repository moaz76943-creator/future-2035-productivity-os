#!/usr/bin/env python3
"""QA for collocations C0251-C0600. Exit 0 = zero errors."""
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = HERE / "collocations_C0251-C0600.json"
errors = []

AR_ROOTS = ["خمر", "خنزير", "قمار", "تدخين", "سيجارة", "موسيقى", "غناء",
            "سحر", "تنجيم", "أبراج", "حضرتك", "مواعدة", "مخدرات"]
EN_ROOTS = ["alcohol", "wine", "beer", "pork", "gambling", "casino",
            "cigarette", "smoking", "music", "song", "dating", "astrology",
            "horoscope", "magic spell", "interest loan"]
ARABIC = re.compile(r"[\u0600-\u06FF]")
LATIN = re.compile(r"[A-Za-z]")
BAD_TANWEEN = re.compile("\u064b\u0627")  # fathatan before alif (wrong order)


def banned_ar(text):
    return [r for r in AR_ROOTS if r in text]


def banned_en(text):
    low = text.lower()
    return [r for r in EN_ROOTS if re.search(r"\b" + re.escape(r) + r"\b", low)]


def check_ar(text, where):
    if LATIN.search(text):
        errors.append(f"{where}: latin leak in Arabic field: {text[:60]}")
    if BAD_TANWEEN.search(text):
        errors.append(f"{where}: tanween order error: {text[:60]}")
    for r in banned_ar(text):
        errors.append(f"{where}: banned root {r}: {text[:60]}")


def check_en(text, where):
    if ARABIC.search(text):
        errors.append(f"{where}: arabic leak in English field: {text[:60]}")
    for r in banned_en(text):
        errors.append(f"{where}: banned root {r}: {text[:60]}")


def main():
    raw = DATA.read_text(encoding="utf-8")
    if "\ufffd" in raw:
        errors.append("U+FFFD present")
    doc = json.loads(raw)
    items = doc["collocations"]
    if len(items) != 350:
        errors.append(f"count={len(items)} expected 350")
    ids = [it["id"] for it in items]
    if ids != [f"C{251 + i:04d}" for i in range(350)]:
        errors.append("IDs not sequential C0251..C0600")
    cols = [it["collocation_en"].strip().lower() for it in items]
    dup = [c for c, n in Counter(cols).items() if n > 1]
    if dup:
        errors.append(f"duplicate collocations: {dup}")
    for it in items:
        w = it["id"]
        check_en(it["collocation_en"], w)
        check_ar(it["equivalent_ar"], w)
        check_en(it["example_en"], w)
        check_ar(it["example_ar"], w)
        if not it.get("alternatives"):
            errors.append(f"{w}: no alternatives")
        for alt in it.get("alternatives", []):
            check_en(alt["en"], w + "/alt")
            check_ar(alt["note_ar"], w + "/alt")
            if alt["en"].strip().lower() == it["collocation_en"].strip().lower():
                errors.append(f"{w}: alternative equals collocation")
        if it["register"] not in ("neutral", "formal", "informal"):
            errors.append(f"{w}: bad register {it['register']}")
        if it["level"] not in ("A1", "A2", "B1", "B2"):
            errors.append(f"{w}: bad level {it['level']}")
        if not it.get("topic_tags"):
            errors.append(f"{w}: no topic_tags")
        if it.get("proprietary_safe") is not True:
            errors.append(f"{w}: proprietary_safe not true")
        if it.get("native_reviewed") is not False:
            errors.append(f"{w}: native_reviewed not false")
        # example should normally contain the collocation head words
        head = it["collocation_en"].lower().split()[0].strip(".,")
        stem = head[:3]
        irregular = {"take": "took", "give": "gave", "get": "got",
                     "make": "made", "write": "wrote", "do": "did",
                     "have": "had", "feel": "felt", "break": "broke",
                     "go": "went", "find": "found", "run": "ran",
                     "be": "is", "lose": "lost", "send": "sent",
                     "keep": "kept", "speak": "spoke", "leave": "left",
                     "pay": "paid", "say": "said", "see": "saw",
                     "come": "came", "bring": "brought", "think": "thought",
                     "catch": "caught", "teach": "taught", "buy": "bought",
                     "spend": "spent", "meet": "met", "sit": "sat",
                     "stand": "stood", "win": "won", "grow": "grew",
                     "choose": "chose", "drive": "drove", "eat": "ate",
                     "drink": "drank", "sleep": "slept", "read": "read"}
        words = [w.strip(".,!?") for w in it["example_en"].lower().split()]
        ok = any(w.startswith(stem) for w in words) or \
            irregular.get(head) in words or (head == "have" and "has" in words) or \
            (head == "be" and any(w in ("am", "is", "are", "was", "were")
                                  for w in words))
        if not ok:
            errors.append(f"{w}: example lacks head word {head}")
    # negative test: literal banned roots must be caught
    neg_ar = " ".join(AR_ROOTS)
    neg_en = " ".join(EN_ROOTS)
    neg_ok = len(banned_ar(neg_ar)) == len(AR_ROOTS) and \
        len(banned_en(neg_en)) == len(EN_ROOTS)
    # innocent lookalikes must give zero hits
    innocent_ar = "لحظة كبيرة كهرباء فائدة عظيمة سحابة حظيرة"
    innocent_en = "a great benefit in class, a musical chair game is absent"
    innocent_ok = not banned_ar(innocent_ar) and not banned_en(
        "a great benefit in class")
    print(f"collocations={len(items)} registers={dict(Counter(i['register'] for i in items))} "
          f"levels={dict(Counter(i['level'] for i in items))}")
    print(f"negative_test={'PASS' if neg_ok else 'FAIL'} "
          f"innocent_zero_hits={'PASS' if innocent_ok else 'FAIL'}")
    if not neg_ok:
        errors.append("negative test failed")
    if not innocent_ok:
        errors.append("innocent lookalike false hit")
    if errors:
        print(f"QA FAILED: {len(errors)} errors")
        for e in errors[:60]:
            print(" -", e)
        return 1
    print("QA PASSED: 0 errors")
    return 0


if __name__ == "__main__":
    sys.exit(main())
