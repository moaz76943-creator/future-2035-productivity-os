#!/usr/bin/env python3
"""QA for grammar G0061-G0160. Exit 0 = zero errors."""
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = HERE / "grammar_G0061-G0160.json"
errors = []

AR_ROOTS = ["خمر", "خنزير", "قمار", "تدخين", "سيجارة", "موسيقى", "غناء",
            "تنجيم", "أبراج", "حضرتك", "مواعدة", "مخدرات", "سحر"]
AR_WORDS = ["صلاة", "مسجد", "كنيسة", "إله", "نبي", "قرآن", "إنجيل", "توراة",
            "حج", "صيام", "رمضان", "كاهن", "معبد", "مقدس", "ملاك", "خطيئة", "ربا"]
EN_ROOTS = ["alcohol", "wine", "beer", "pork", "gambling", "casino",
            "cigarette", "smoking", "music", "song", "dating", "astrology",
            "horoscope", "god", "church", "mosque", "prayer", "bible",
            "quran", "priest", "temple", "sacred", "holy", "sin", "angel",
            "prophet", "christmas", "loan shark"]
ARABIC = re.compile(r"[\u0600-\u06FF]")
LATIN = re.compile(r"[A-Za-z]")
BAD_TANWEEN = re.compile("\u064b\u0627")
TANWEEN_REQUIRED = ["جدا", "غالبا", "أحيانا", "فورا", "أيضا", "أولا", "أخيرا",
                    "تماما", "حقا", "فعلا", "يوميا", "أسبوعيا", "شهريا",
                    "سنويا", "ثانيا", "مثلا", "طبعا", "دائما", "مباشرة"]
REQUIRED = ["id", "axis_ar", "axis_en", "subaxis_ar", "subaxis_en",
            "title_ar", "title_en", "rule_ar", "pattern_en", "examples",
            "common_mistake", "exercise", "level", "register", "tags",
            "proprietary_safe", "native_reviewed"]


def banned_ar(text):
    hits = [r for r in AR_ROOTS if r in text]
    for w in AR_WORDS:
        if re.search(r"(?<![\u0600-\u06FF])" + re.escape(w) +
                     r"(?![\u0600-\u06FF])", text):
            hits.append(w)
    return hits


def banned_en(text):
    low = text.lower()
    return [r for r in EN_ROOTS
            if re.search(r"\b" + re.escape(r) + r"\b", low)]


def check_ar(text, where):
    if not isinstance(text, str) or not text.strip():
        errors.append(f"{where}: empty Arabic field")
        return
    if LATIN.search(text):
        errors.append(f"{where}: latin leak in Arabic field: {text[:60]}")
    if BAD_TANWEEN.search(text):
        errors.append(f"{where}: tanween order error: {text[:60]}")
    for w in TANWEEN_REQUIRED:
        if re.search(r"(?<![\u0600-\u06FF])" + w +
                     r"(?![\u0600-\u06FF\u064b])", text):
            errors.append(f"{where}: missing fathatan on {w}: {text[:60]}")
    for r in banned_ar(text):
        errors.append(f"{where}: banned root {r}: {text[:60]}")


def check_en(text, where):
    if not isinstance(text, str) or not text.strip():
        errors.append(f"{where}: empty English field")
        return
    if ARABIC.search(text):
        errors.append(f"{where}: arabic leak in English field: {text[:60]}")
    for r in banned_en(text):
        errors.append(f"{where}: banned root {r}: {text[:60]}")


def main():
    raw = DATA.read_text(encoding="utf-8")
    if "\ufffd" in raw:
        errors.append("U+FFFD present")
    doc = json.loads(raw)
    cards = doc["cards"]
    if len(cards) != 100:
        errors.append(f"count={len(cards)} expected 100")
    ids = [c["id"] for c in cards]
    if ids != [f"G{61 + i:04d}" for i in range(100)]:
        errors.append("IDs not sequential G0061..G0160")
    titles = [c["title_en"].strip().lower() for c in cards]
    dup = [t for t, n in Counter(titles).items() if n > 1]
    if dup:
        errors.append(f"duplicate titles: {dup}")
    examples_en = []
    for c in cards:
        w = c["id"]
        for f in REQUIRED:
            if f not in c:
                errors.append(f"{w}: missing field {f}")
        check_ar(c["axis_ar"], w)
        check_en(c["axis_en"], w)
        check_ar(c["subaxis_ar"], w)
        check_en(c["subaxis_en"], w)
        check_ar(c["title_ar"], w)
        check_en(c["title_en"], w)
        check_ar(c["rule_ar"], w)
        check_en(c["pattern_en"], w)
        if len(c["examples"]) != 2:
            errors.append(f"{w}: examples={len(c['examples'])} expected 2")
        for ex in c["examples"]:
            check_en(ex["en"], w + "/ex")
            check_ar(ex["ar"], w + "/ex")
            examples_en.append(ex["en"].strip().lower())
        cm = c["common_mistake"]
        check_en(cm["wrong_en"], w + "/cm")
        check_en(cm["correct_en"], w + "/cm")
        check_ar(cm["note_ar"], w + "/cm")
        if cm["wrong_en"].strip().lower() == cm["correct_en"].strip().lower():
            errors.append(f"{w}: mistake wrong == correct")
        exr = c["exercise"]
        check_en(exr["prompt_en"], w + "/exercise")
        check_en(exr["answer_en"], w + "/exercise")
        check_ar(exr["prompt_ar"], w + "/exercise")
        if "____" not in exr["prompt_en"]:
            errors.append(f"{w}: exercise prompt lacks blank")
        for alt in exr.get("accepted_answers", []):
            check_en(alt, w + "/exercise/accepted")
        if exr.get("accepted_answers") and \
                exr["answer_en"] not in exr["accepted_answers"]:
            errors.append(f"{w}: answer not in accepted_answers")
        if c["level"] not in ("A1", "A2", "B1", "B2"):
            errors.append(f"{w}: bad level {c['level']}")
        if c["register"] not in ("neutral", "formal", "informal"):
            errors.append(f"{w}: bad register {c['register']}")
        if not c["tags"]:
            errors.append(f"{w}: no tags")
        if c["proprietary_safe"] is not True:
            errors.append(f"{w}: proprietary_safe not true")
        if c["native_reviewed"] is not False:
            errors.append(f"{w}: native_reviewed not false")
    dup_ex = [t for t, n in Counter(examples_en).items() if n > 1]
    if dup_ex:
        errors.append(f"duplicate examples: {dup_ex[:5]}")
    neg_ar = " ".join(AR_ROOTS + AR_WORDS)
    neg_en = " ".join(EN_ROOTS)
    neg_ok = len(banned_ar(neg_ar)) == len(AR_ROOTS) + len(AR_WORDS) and \
        len(banned_en(neg_en)) == len(EN_ROOTS)
    innocent_ok = not banned_ar(
        "لحظة كبيرة كهرباء فائدة عظيمة سحابة حظيرة حجة واضحة ربان السفينة") \
        and not banned_en(
            "a great benefit in class with twine and a sign for the singer")
    print(f"cards={len(cards)} axes={dict(Counter(c['axis_en'] for c in cards))}")
    print(f"levels={dict(Counter(c['level'] for c in cards))} "
          f"registers={dict(Counter(c['register'] for c in cards))} "
          f"examples={len(examples_en)}")
    print(f"negative_test={'PASS' if neg_ok else 'FAIL'} "
          f"innocent_zero_hits={'PASS' if innocent_ok else 'FAIL'}")
    if not neg_ok:
        errors.append("negative test failed")
    if not innocent_ok:
        errors.append("innocent lookalike false hit")
    if errors:
        print(f"QA FAILED: {len(errors)} errors")
        for e in errors[:80]:
            print(" -", e)
        return 1
    print("QA PASSED: 0 errors")
    return 0


if __name__ == "__main__":
    sys.exit(main())
