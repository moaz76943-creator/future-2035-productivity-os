#!/usr/bin/env python3
"""QA for pt-BR content_staging (common_errors + idioms + prepositions).

Checks shape, counts, sequential ids, script leakage, tanwin, forbidden
filter (with negative test + innocent-word test), banned address form,
IPA/transliteration, pt-PT vocabulary, tu-forms, flags, U+FFFD.
Semantic correctness is NOT proven by this script (native_reviewed=false).
Exit 0 = PASS, 1 = FAIL.
"""
import json
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]  # content_staging/
SECTIONS = {
    "common_errors": (ROOT / "common_errors/pt/common_errors_pt.json", 100, "pt-ce"),
    "idioms": (ROOT / "idioms/pt/idioms_pt.json", 200, "pt-id"),
    "prepositions": (ROOT / "prepositions/pt/prepositions_pt.json", 67, "pt-pr"),
}

PT_FORBIDDEN = {
    # religious connotation (whole-token, accent-insensitive)
    "deus", "deusa", "igreja", "padre", "bispo", "anjo", "demonio", "diabo",
    "inferno", "paraiso", "ceu", "alma", "espirito", "oracao", "rezar",
    "missa", "culto", "biblia", "profeta", "milagre", "bencao", "pecado",
    "sagrado", "sagrada", "divino", "divina", "fe", "adeus", "amem", "oxala",
    "santo", "santa", "santos", "santas",
    # haram / immoral topics
    "cerveja", "vinho", "alcool", "cachaca", "porco", "presunto", "bacon",
    "cassino", "aposta", "apostar", "musica", "cancao", "cantar", "guitarra",
    "violao", "namoro", "namorar", "namorado", "namorada", "beijo", "beijar",
    "juros", "cigarro", "fumar", "droga", "drogas", "maconha", "sorte",
    "azar", "horoscopo", "magia", "bruxa", "bruxo", "matar", "guerra",
    "sangue", "morte",
}
AR_FORBIDDEN = {
    "الله", "إله", "دين", "كنيسة", "مسجد", "صلاة", "نبي", "ملاك", "شيطان",
    "خمر", "خمور", "بيرة", "خنزير", "قمار", "موسيقى", "أغنية", "غناء",
    "جيتار", "مواعدة", "ربا", "تدخين", "سجائر", "مخدرات", "سحر", "تنجيم",
    "أبراج", "حظ", "حرب",
}
PT_PT_VOCAB = {"autocarro", "autocarros", "telemovel", "ecra", "comboio",
               "fixe", "pequeno-almoco"}
TU_FORMS = {"tu", "teu", "tua", "teus", "tuas", "contigo2"}
IPA_CHARS = set("ˈˌːɑɛɪɔʊʃʒθðŋɐɾʁ")
TANWIN_MISSING = {"جدا", "غدا", "مثالا", "فعلا", "حقا", "طبعا", "أحيانا",
                  "دائما", "أبدا", "قريبا", "بعيدا", "كثيرا", "قليلا",
                  "أولا", "ثانيا", "أيضا", "مجانا", "عمدا", "نسبيا",
                  "نهائيا", "رسميا", "يوميا"}
LATIN = re.compile(r"[A-Za-zÀ-ÖØ-öø-ÿ]")
ARABIC = re.compile(r"[\u0600-\u06FF]")
PT_TOKEN = re.compile(r"[a-zà-ÿ]+(?:-[a-zà-ÿ]+)?")
AR_TOKEN = re.compile(r"[\u0621-\u064A]+")
PUNCT = ".,;:!?؟،؛«»\"'()[]{}"


def unaccent(s):
    return "".join(c for c in unicodedata.normalize("NFKD", s.lower())
                   if not unicodedata.combining(c))


def forbidden_hits(text):
    """Return list of forbidden roots found as whole tokens in text."""
    hits = []
    for tok in PT_TOKEN.findall(text.lower()):
        if unaccent(tok) in PT_FORBIDDEN:
            hits.append(tok)
    for tok in AR_TOKEN.findall(text):
        if tok in AR_FORBIDDEN:
            hits.append(tok)
    return hits


def walk_fields(obj, key=""):
    if isinstance(obj, dict):
        for k, v in obj.items():
            yield from walk_fields(v, k)
    elif isinstance(obj, list):
        for v in obj:
            yield from walk_fields(v, key)
    elif isinstance(obj, str):
        yield key, obj


def main():
    errors = []
    # --- filter self-tests (negative + innocent) ---
    neg = forbidden_hits("deus") + forbidden_hits("cerveja") + \
        forbidden_hits("graças a deus") + forbidden_hits("خمر")
    if len(neg) < 4:
        errors.append(f"negative test FAILED: filter missed literal roots {neg}")
    innocent = forbidden_hits("coração corações cidade pão mão")
    innocent += forbidden_hits("مدينة فائدة عادة")
    if innocent:
        errors.append(f"innocent-word test FAILED: false hits {innocent}")
    print(f"filter negative test: caught {neg}")
    print(f"filter innocent test (coração etc.): hits={innocent}")

    for section, (path, expected, prefix) in SECTIONS.items():
        if not path.exists():
            errors.append(f"{section}: missing file {path}")
            continue
        raw = path.read_text(encoding="utf-8")
        if "\ufffd" in raw:
            errors.append(f"{section}: U+FFFD present")
        data = json.loads(raw)
        meta, records = data.get("meta", {}), data.get("records", [])
        if meta.get("language") != "pt" or meta.get("locale") != "pt-BR":
            errors.append(f"{section}: meta language/locale wrong {meta}")
        if meta.get("schema_status") != "SCHEMA_UNKNOWN_PENDING_AMAL":
            errors.append(f"{section}: schema_status missing")
        if len(records) != expected or meta.get("count") != expected:
            errors.append(f"{section}: count {len(records)}/{meta.get('count')} != {expected}")
        ids = [r.get("id") for r in records]
        want = [f"{prefix}-{i:03d}" for i in range(1, expected + 1)]
        if ids != want:
            errors.append(f"{section}: ids not sequential/unique")
        seen = set()
        for r in records:
            if r.get("proprietary_safe") is not True:
                errors.append(f"{r.get('id')}: proprietary_safe != true")
            if r.get("native_reviewed") is not False:
                errors.append(f"{r.get('id')}: native_reviewed != false")
            key = r.get("idiom_pt") or r.get("form_pt") or \
                (r.get("wrong_pt", "") + "|" + r.get("correct_pt", ""))
            norm = unaccent(key.strip().lower())
            if norm in seen:
                errors.append(f"{r.get('id')}: duplicate headword {key}")
            seen.add(norm)
            if section == "prepositions" and not r.get("uses"):
                errors.append(f"{r.get('id')}: no uses")
            if section == "idioms" and r.get("arabic_equivalent_ar") is None \
                    and r.get("equivalent_status") != "meaning_only_no_equivalent_claimed":
                errors.append(f"{r.get('id')}: equivalent status inconsistent")
            for field, value in walk_fields(r):
                if not value.strip():
                    errors.append(f"{r.get('id')}.{field}: empty")
                if "حضرتك" in value:
                    errors.append(f"{r.get('id')}.{field}: banned address form")
                if IPA_CHARS & set(value):
                    errors.append(f"{r.get('id')}.{field}: IPA chars")
                if field in ("ipa", "transliteration", "pronunciation", "romaji", "pinyin"):
                    errors.append(f"{r.get('id')}: transliteration field {field}")
                hits = forbidden_hits(value)
                if hits:
                    errors.append(f"{r.get('id')}.{field}: forbidden {hits} in {value!r}")
                if field.endswith("_ar"):
                    if LATIN.search(value):
                        errors.append(f"{r.get('id')}.{field}: Latin in Arabic field: {value!r}")
                    if "ًا" in value:  # tanwin before alif = wrong order
                        errors.append(f"{r.get('id')}.{field}: tanwin order wrong: {value!r}")
                    for tok in value.split():
                        if tok.strip(PUNCT) in TANWIN_MISSING:
                            errors.append(f"{r.get('id')}.{field}: tanwin missing on {tok!r}")
                if field.endswith("_pt"):
                    if ARABIC.search(value):
                        errors.append(f"{r.get('id')}.{field}: Arabic in pt field: {value!r}")
                    toks = {unaccent(t) for t in PT_TOKEN.findall(value.lower())}
                    bad = toks & PT_PT_VOCAB
                    if bad:
                        errors.append(f"{r.get('id')}.{field}: pt-PT vocab {bad}")
                    bad_tu = toks & TU_FORMS
                    if bad_tu:
                        errors.append(f"{r.get('id')}.{field}: tu-form {bad_tu}")
        print(f"{section}: {len(records)} records checked")

    if errors:
        print(f"\nQA FAIL: {len(errors)} error(s)")
        for e in errors[:80]:
            print(" -", e)
        return 1
    print("\nQA PASS: 0 errors (shape/filter/counts/ids; semantics await independent review)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
