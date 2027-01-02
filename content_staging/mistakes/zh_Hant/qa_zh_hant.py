#!/usr/bin/env python3
"""Automated QA for zh_Hant mistakes/phrases/prepositions (schema v1).

Checks counts, sequential unique ids, required fields and JSON header,
U+FFFD, script leakage (Arabic fields: Arabic only, no Latin, no Han;
Chinese fields: Han plus Chinese punctuation only, no Latin, no
Arabic, no IPA, no zhuyin, including wrong_zh_Hant), tanwin-on-alef
ordering and missing tanwin, construction-type values and shapes for
prepositions (simple = one or two characters with no frame marker,
compound = a frame with the marker; Chinese governs no nominal
case), that each preposition form actually occurs in its example
(frame parts in order), duplicate examples within and across
sections, wrong != correct, an intruder check (mainland vocabulary
and Simplified characters may appear only inside wrong_zh_Hant) with
a literal negative test per form and innocent Taiwan forms that must
produce zero hits, and a banned-root filter (Arabic/English/Chinese
compound roots) with a literal-root negative test plus innocent
look-alike words that must produce zero hits. QA proves
form/filter/counts/ids, not full semantic correctness
(native_reviewed=false).
"""

import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
EXPECTED = {"mistakes": 50, "phrases": 60, "prepositions": 40}
PREFIX = {"mistakes": "ZHHANT-MIS", "phrases": "ZHHANT-PHR",
          "prepositions": "ZHHANT-PREP"}
AR_FIELDS = ("ar_meaning", "example_ar", "note_ar")
ZH_FIELDS = {"mistakes": ("correct_zh_Hant", "example_zh_Hant"),
             "phrases": ("phrase_zh_Hant", "example_zh_Hant"),
             "prepositions": ("preposition_zh_Hant", "example_zh_Hant")}
ZH_PUNCT = set("。，！？：；、…「」『』（）·—")
CONSTRUCTIONS = {"preposition_simple", "preposition_compound"}
IPA_CHARS = set("əʃʒθðŋɲɟɡɾɹɻʁχɣβɸʔɑɒɔɛɜɞɥɦɨʉʊɯɵœɶʏʌʐʑʀʙʛʜʝʟʡʢʣʤʥʦʧʨʩʪʫʬʭʮʯ")
INTRUDERS = [
    # mainland vocabulary (traditional characters, mainland words)
    "出租車", "地鐵", "公交車", "摩托車", "自行車", "視頻", "軟件",
    "網絡", "信息", "質量", "服務員", "衛生間", "土豆", "菠蘿",
    "西紅柿", "酸奶", "方便麵", "打印", "屏幕", "鼠標", "默認",
    "短信", "計算機", "水平", "周末",
    # Simplified-only characters
    "这", "么", "为", "国", "时", "过", "还", "进", "远", "运",
    "边", "达", "选", "话", "语", "说", "读", "谁", "谢", "请",
    "让", "认", "识", "记", "讲", "许", "论", "设", "访", "证",
    "评", "诉", "词", "试", "诚", "该", "误", "门", "开", "关",
    "问", "间", "车", "东", "马", "鱼", "鸟", "书", "画", "写",
    "买", "卖", "钱", "银", "饭", "饮", "馆", "点", "热", "爱",
    "应", "广", "厅", "历", "压", "双", "发", "变", "欢", "观",
    "觉", "亲", "见", "规", "视", "览", "习", "学", "个", "们",
    "颗", "凤", "红", "优", "标", "预", "讯", "计", "机", "脑",
    "软", "网", "络", "资", "产", "质", "务", "员", "卫", "萝",
]
INNOCENT_TAIWAN = ["計程車", "捷運", "公車", "機車", "腳踏車",
                   "影片", "軟體", "網路", "資訊", "品質", "服務生",
                   "洗手間", "馬鈴薯", "鳳梨", "番茄", "優格",
                   "泡麵", "列印", "螢幕", "滑鼠", "預設", "簡訊",
                   "電腦", "程度", "週末"]
BANNED_ROOTS = [
    "خمر", "خنزير", "قمار", "موسيقى", "غناء", "تدخين", "مخدرات", "سحر",
    "تنجيم", "أبراج", "ربا", "حضرتك", "حظ",
    "wine", "beer", "pork", "gambling", "music", "tobacco", "horoscope",
    "magic", "alcohol", "drugs", "luck", "astrology",
    "啤酒", "葡萄酒", "喝酒", "酒吧", "豬肉", "火腿", "賭博", "樂透",
    "音樂", "唱歌", "吉他", "抽菸", "抽煙", "香菸", "毒品", "魔法",
    "占卜", "星座", "運氣", "好運", "幸運", "利息", "廟", "拜拜",
    "神明", "神仙", "宗教", "教堂", "約會", "戰爭", "復仇",
]
INNOCENT = ["酒窩", "精神", "運動", "快樂", "捷運", "قمر", "خميرة",
            "twine"]
TANWIN_MISSING = ["جدا", "غدا", "مثالا", "شكرا", "لاحقا", "قليلا",
                  "عذرا", "حتما", "بعيدا", "أيضا", "مرحبا"]


def _is_han(text):
    return bool(re.search(r"[\u4e00-\u9fff]", text))


def _hits(roots, text):
    low = text.casefold()
    out = []
    for r in roots:
        if _is_han(r):
            if r in text:
                out.append(r)
        elif re.search(r"(?<!\w)" + re.escape(r) + r"(?!\w)", low):
            out.append(r)
    return out


def banned_hits(text):
    return _hits(BANNED_ROOTS, text)


def intruder_hits(text):
    return _hits(INTRUDERS, text)


def main():
    errors = []
    total = 0
    all_examples = []
    for section, expected in EXPECTED.items():
        folder = STAGING / section / "zh_Hant"
        path = folder / f"{section}.json"
        if not path.exists():
            errors.append(f"{section}: missing {path.name}")
            continue
        raw = path.read_text(encoding="utf-8")
        if "\ufffd" in raw:
            errors.append(f"{section}: U+FFFD in data")
        payload = json.loads(raw)
        header = {"lang": "zh_Hant",
                  "language_name": "Taiwan Traditional Chinese",
                  "script": "Hant", "section": section,
                  "schema": "v1_proposed_pending_amal_approval",
                  "native_reviewed": False, "proprietary_safe": True,
                  "count": expected}
        for key, want in header.items():
            if payload.get(key) != want:
                errors.append(f"{section}: header {key} != {want!r}")
        records = payload.get("records", [])
        total += len(records)
        if len(records) != expected:
            errors.append(f"{section}: count {len(records)} != {expected}")
        ids = [r.get("id") for r in records]
        want = [f"{PREFIX[section]}-{i:03d}"
                for i in range(1, expected + 1)]
        if ids != want:
            errors.append(f"{section}: ids not sequential/unique")
        examples = [r.get("example_zh_Hant") for r in records]
        all_examples += examples
        if len(set(examples)) != len(examples):
            errors.append(f"{section}: duplicate example_zh_Hant")
        for r in records:
            rid = r.get("id", "?")
            for field in ("ar_meaning", "en_meaning", "example_zh_Hant",
                          "example_ar", "note_ar", "register"):
                if not str(r.get(field, "")).strip():
                    errors.append(f"{rid}: empty {field}")
            if r.get("section") != section:
                errors.append(f"{rid}: bad section")
            if r.get("lang") != "zh_Hant" or r.get("script") != "Hant":
                errors.append(f"{rid}: bad lang/script")
            if r.get("native_reviewed") is not False:
                errors.append(f"{rid}: native_reviewed not false")
            if r.get("proprietary_safe") is not True:
                errors.append(f"{rid}: proprietary_safe not true")
            if r.get("source") != "original_authored_v1":
                errors.append(f"{rid}: bad source")
            if r.get("register") not in ("neutral", "formal", "informal"):
                errors.append(f"{rid}: bad register")
            if section == "mistakes":
                if not str(r.get("wrong_zh_Hant", "")).strip():
                    errors.append(f"{rid}: empty wrong_zh_Hant")
                if not str(r.get("correct_zh_Hant", "")).strip():
                    errors.append(f"{rid}: empty correct_zh_Hant")
                if not str(r.get("error_type", "")).strip():
                    errors.append(f"{rid}: empty error_type")
                if r.get("wrong_zh_Hant") == r.get("correct_zh_Hant"):
                    errors.append(f"{rid}: wrong == correct")
            if section == "phrases":
                if not str(r.get("phrase_zh_Hant", "")).strip():
                    errors.append(f"{rid}: empty phrase_zh_Hant")
                if not str(r.get("category", "")).strip():
                    errors.append(f"{rid}: empty category")
            if section == "prepositions":
                form = str(r.get("preposition_zh_Hant", ""))
                if not form.strip():
                    errors.append(f"{rid}: empty preposition_zh_Hant")
                constr = r.get("governed_case")
                if constr not in CONSTRUCTIONS:
                    errors.append(f"{rid}: bad governed_case")
                elif constr == "preposition_simple" and \
                        ("..." in form or len(form) > 2):
                    errors.append(f"{rid}: simple form is a frame")
                elif constr == "preposition_compound" and \
                        "..." not in form:
                    errors.append(f"{rid}: compound form has no frame")
                example = str(r.get("example_zh_Hant", ""))
                pos = 0
                for part in form.split("..."):
                    if not part:
                        continue
                    idx = example.find(part, pos)
                    if idx < 0:
                        errors.append(
                            f"{rid}: form part {part} absent from "
                            f"example")
                        break
                    pos = idx + len(part)
            for field in AR_FIELDS:
                text = str(r.get(field, ""))
                if not re.search(r"[\u0600-\u06FF]", text):
                    errors.append(f"{rid}: {field} has no Arabic")
                if re.search(r"[A-Za-zÀ-ÖØ-öø-ÿ\u0400-\u04FF"
                             r"\u4e00-\u9fff]", text):
                    errors.append(f"{rid}: {field} Latin/Han leakage")
                if "ًا" in text:
                    errors.append(f"{rid}: {field} tanwin before alef")
                for m in re.finditer("ً", text):
                    if m.start() == 0 or text[m.start() - 1] not in "اةء":
                        errors.append(
                            f"{rid}: {field} tanwin not on alef/ta")
                for word in TANWIN_MISSING:
                    if re.search(r"(?<!\w)" + word + r"(?!ً)(?!\w)", text):
                        errors.append(
                            f"{rid}: {field} missing tanwin: {word}")
            zh_check = list(ZH_FIELDS[section])
            if section == "mistakes":
                zh_check.append("wrong_zh_Hant")
            for field in zh_check:
                text = str(r.get(field, ""))
                if re.search(r"[\u0600-\u06FF\u0400-\u04FF]", text):
                    errors.append(
                        f"{rid}: {field} Arabic/Cyrillic leakage")
                if re.search(r"[A-Za-z]", text):
                    errors.append(
                        f"{rid}: {field} Latin/romanization leakage")
                if re.search(r"[\u3100-\u312f\u31a0-\u31bf]", text):
                    errors.append(f"{rid}: {field} zhuyin leakage")
                if any(c in IPA_CHARS for c in text):
                    errors.append(f"{rid}: {field} IPA character")
                bad = [c for c in text
                       if not ("\u4e00" <= c <= "\u9fff"
                               or c in ZH_PUNCT or c.isdigit()
                               or c == ".")]
                if bad:
                    errors.append(
                        f"{rid}: {field} non-Han characters {bad}")
            if re.search(r"[\u0600-\u06FF\u0400-\u04FF\u4e00-\u9fff]",
                         str(r.get("en_meaning", ""))):
                errors.append(f"{rid}: en_meaning Arabic/Han leakage")
            for key, value in r.items():
                if isinstance(value, str):
                    hits = banned_hits(value)
                    if hits:
                        errors.append(f"{rid}: banned roots {hits}")
                    if key != "wrong_zh_Hant":
                        ihits = intruder_hits(value)
                        if ihits:
                            errors.append(
                                f"{rid}: intruder forms outside "
                                f"wrong_zh_Hant {ihits} in {key}")
        for name in ("build_zh_hant.py", "qa_zh_hant.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-zh_Hant.md", "ERRORS.md", "REPORT.md"):
            p = folder / name
            if not p.exists() or p.stat().st_size == 0:
                errors.append(f"{section}: missing/empty {name}")
            elif "\ufffd" in p.read_text(encoding="utf-8"):
                errors.append(f"{section}: U+FFFD in {name}")
        report = (folder / "REPORT.md").read_text(encoding="utf-8") \
            if (folder / "REPORT.md").exists() else ""
        for name in (f"{section}.json", "build_zh_hant.py",
                     "qa_zh_hant.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-zh_Hant.md", "ERRORS.md"):
            p = folder / name
            if p.exists():
                digest = hashlib.sha256(p.read_bytes()).hexdigest()
                if digest not in report:
                    errors.append(f"{section}: REPORT hash mismatch {name}")
    if len(set(all_examples)) != len(all_examples):
        errors.append("duplicate example_zh_Hant across sections")
    neg_ok = 0
    for root in BANNED_ROOTS:
        if root in banned_hits(f"TEST {root} TEST"):
            neg_ok += 1
        else:
            errors.append(f"negative test missed root: {root}")
    intr_ok = 0
    for form in INTRUDERS:
        if form in intruder_hits(f"TEST {form} TEST"):
            intr_ok += 1
        else:
            errors.append(f"intruder negative test missed form: {form}")
    innocent_hits = {w: banned_hits(w) for w in INNOCENT if banned_hits(w)}
    if innocent_hits:
        errors.append(f"innocent look-alikes hit: {innocent_hits}")
    taiwan_hits = {w: intruder_hits(w) for w in INNOCENT_TAIWAN
                   if intruder_hits(w)}
    if taiwan_hits:
        errors.append(f"innocent Taiwan forms hit: {taiwan_hits}")
    print(f"records={total} expected=150")
    print(f"negative_test_roots_caught={neg_ok}/{len(BANNED_ROOTS)}")
    print(f"intruder_negative_test_caught={intr_ok}/{len(INTRUDERS)}")
    print(f"innocent_lookalikes={len(INNOCENT)} hits={len(innocent_hits)}")
    print(f"innocent_taiwan_forms={len(INNOCENT_TAIWAN)} "
          f"hits={len(taiwan_hits)}")
    if errors:
        print(f"QA FAIL errors={len(errors)}")
        for e in errors:
            print(" -", e)
        return 1
    print("QA PASS errors=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
