#!/usr/bin/env python3
"""Automated QA for conversations D0121-D0240 (schema v1).

Checks counts/IDs, structure, script leakage, U+FFFD, banned address form,
tanwin-on-alef, forbidden-content filter with a literal-root negative test and
innocent-word zero-hit test, turn balance, duplicates. Exit 0 only if zero errors.
QA proves form/filter/counts/IDs, not full semantic correctness (no native reviewer).
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

BASE = Path(__file__).resolve().parent
DATA = BASE / "conversations_D0121-D0240.json"

ARABIC = re.compile(r"[؀-ۿ]")
LATIN = re.compile(r"[A-Za-z]")
BANNED_ADDRESS = "حضرتك"

# Forbidden roots/terms (word-boundary matched; Arabic clitics handled by
# allowing common prefixes/suffixes around the root inside a word token).
FORBIDDEN_AR = [
    "خمر", "خمور", "نبيذ", "بيرة", "خنزير", "قمار", "موسيقى", "غناء", "أغنية",
    "اغنية", "مواعدة", "ربا", "تدخين", "سيجارة", "مخدرات", "سحر", "تنجيم",
    "أبراج", "ابراج", "حظ", "مسجد", "كنيسة", "معبد", "صلاة", "قرآن", "قران",
    "إنجيل", "انجيل", "توراة", "رمضان", "عيد الفطر", "عيد الأضحى", "كريسماس",
    "السلام عليكم", "إن شاء الله", "ان شاء الله", "ما شاء الله", "الحمد لله",
    "بسم الله", "سبحان الله", "الله", "النبي", "الرسول", "الجنة", "جهنم",
    "ملاك", "شيطان", "حرام", "حلال", "فتوى", "دعاء", "مبارك",
    "قتل", "ثأر", "انتقام",
]
FORBIDDEN_EN = [
    "wine", "beer", "alcohol", "pork", "gambling", "casino", "music", "song",
    "singing", "dating", "interest loan", "smoking", "cigarette", "drugs",
    "magic", "astrology", "horoscope", "luck", "lucky", "mosque", "church",
    "temple", "prayer", "pray", "quran", "bible", "torah", "ramadan",
    "christmas", "god", "prophet", "angel", "devil", "heaven", "hell",
    "bless", "blessed", "sacred", "holy", "religion", "religious", "kill",
    "revenge",
]
# Innocent words that merely contain a forbidden substring; must give zero hits.
INNOCENT = ["حظيرة", "خميرة", "لحظة", "لحظات", "ادعاء", "ملاكمة", "twine", "pluck", "spork", "grape", "class", "hello"]


# Batch-1 titles (D0031-D0120) embedded for cross-batch duplicate check.
PREVIOUS_TITLES_AR = ['معاينة شقة للإيجار', 'إصلاح صنبور يسرب الماء', 'شراء خضار من السوق', 'شراء خبز من المخبز', 'طلب غداء في مطعم', 'طلب شاي وقهوة في مقهى', 'اختيار أريكة لغرفة المعيشة', 'تصليح غسالة ملابس', 'حجز خدمة تنظيف منزل', 'توصيل طاولة إلى المنزل', 'شراء حذاء رياضي', 'تبديل مقاس قميص', 'حجز موعد عند طبيب الأسنان', 'قص الشعر عند الحلاق', 'ترك ملابس في المغسلة', 'طلب سيارة أجرة', 'إرسال طرد في مكتب البريد', 'استخراج بطاقة مكتبة', 'نسخ مفتاح عند صانع المفاتيح', 'تركيب إنترنت في المنزل', 'الاستفسار عن فاتورة كهرباء', 'شراء نباتات للشرفة', 'شراء أدوات مطبخ', 'طلب بيتزا بالتوصيل', 'شراء عصير فواكه طازج', 'شراء جبن ولبن من محل ألبان', 'شراء دجاج من عند اللحام', 'اختيار لون دهان لغرفة', 'صيانة مكيف هواء', 'إرجاع غلاية معيبة إلى المتجر', 'حجز تذكرة قطار', 'السؤال عن موقف الحافلة', 'تسجيل الوصول في المطار', 'حجز غرفة في فندق', 'ركوب سيارة أجرة', 'استئجار دراجة', 'حقيبة مفقودة في المحطة', 'الطريق إلى المتحف', 'مواعيد العبّارة', 'حزم حقيبة السفر', 'حجز موعد طبي عام', 'روتين نوم أفضل', 'خطة مشي خفيف', 'فطور متوازن وماء', 'راحة العينين من الشاشة', 'موعد فحص الأسنان', 'شراء ضمادات من الصيدلية', 'وضعية الجلوس والتمدد', 'غسل اليدين في المدرسة', 'الاستعداد لفحص مخبري', 'استعارة كتاب من المكتبة', 'تنظيم مجموعة دراسة', 'سؤال المعلم عن الواجب', 'تحديد موعد مقابلة عمل', 'جدول أعمال اجتماع الفريق', 'مساعدة في جدول بيانات', 'التسجيل في دورة عبر الإنترنت', 'التحضير لعرض تقديمي', 'طلب مستلزمات مكتبية', 'تنظيم يوم العمل عن بعد', 'شحن بطارية الهاتف', 'تحديث تطبيقات الهاتف', 'مكان جهاز الشبكة المنزلية', 'إعادة تدوير القوارير البلاستيكية', 'زراعة الأعشاب على الشرفة', 'سقي الحديقة في الصيف', 'مشي الصباح في الحديقة العامة', 'دروس السباحة للمبتدئين', 'تدريب فريق كرة القدم', 'الذهاب إلى العمل بالدراجة', 'اختيار رواية من المكتبة', 'رسم منظر طبيعي', 'طبخ حساء الخضار', 'خبز الخبز في البيت', 'قائمة التسوق الأسبوعية', 'تنظيم جدول الدراسة', 'فرز النفايات في البيت', 'ترشيد استهلاك الماء', 'نشرة الطقس ونزهة الغد', 'مراقبة الطيور في الحديقة', 'أشجار الظل في الشارع', 'تنظيف الحي تطوعاً', 'مساعدة جارة مسنة', 'نادي القراءة في المكتبة', 'إصلاح إطار الدراجة', 'تذكيرات تطبيق التقويم', 'حماية كلمات المرور', 'تمارين الإحماء قبل الجري', 'التخطيط لزيارة عائلية', 'زراعة الطماطم في الحديقة']
PREVIOUS_TITLES_EN = ['Viewing an Apartment to Rent', 'Fixing a Leaking Faucet', 'Buying Vegetables at the Market', 'Buying Bread at the Bakery', 'Ordering Lunch at a Restaurant', 'Ordering Tea and Coffee at a Cafe', 'Choosing a Sofa for the Living Room', 'Repairing a Washing Machine', 'Booking a Home Cleaning Service', 'Delivering a Table to the Home', 'Buying Sports Shoes', 'Exchanging a Shirt Size', 'Booking a Dentist Appointment', 'Getting a Haircut at the Barber', 'Leaving Clothes at the Laundry', 'Ordering a Taxi', 'Sending a Parcel at the Post Office', 'Getting a Library Card', 'Copying a Key at the Locksmith', 'Installing Home Internet', 'Asking About an Electricity Bill', 'Buying Plants for the Balcony', 'Buying Kitchen Tools', 'Ordering Pizza for Delivery', 'Buying Fresh Fruit Juice', 'Buying Cheese and Yogurt at a Dairy Shop', 'Buying Chicken from the Butcher', 'Choosing a Paint Color for a Room', 'Servicing an Air Conditioner', 'Returning a Faulty Kettle to the Store', 'Booking a Train Ticket', 'Asking About a Bus Stop', 'Checking In at the Airport', 'Booking a Hotel Room', 'Taking a Taxi', 'Renting a Bicycle', 'A Lost Bag at the Station', 'The Way to the Museum', 'Ferry Times', 'Packing a Suitcase', 'Booking a General Medical Appointment', 'A Better Sleep Routine', 'A Light Walking Plan', 'A Balanced Breakfast and Water', 'Resting Your Eyes from the Screen', 'A Dental Checkup Appointment', 'Buying Bandages at the Pharmacy', 'Sitting Posture and Stretching', 'Handwashing at School', 'Preparing for a Lab Test', 'Borrowing a Book from the Library', 'Organizing a Study Group', 'Asking the Teacher About Homework', 'Scheduling a Job Interview', 'A Team Meeting Agenda', 'Help with a Spreadsheet', 'Enrolling in an Online Course', 'Preparing a Presentation', 'Ordering Office Supplies', 'Organizing a Remote Workday', 'Charging a Phone Battery', 'Updating Phone Apps', 'Placing the Home Router', 'Recycling Plastic Bottles', 'Growing Herbs on the Balcony', 'Watering the Garden in Summer', 'A Morning Walk in the Park', 'Swimming Lessons for Beginners', 'Football Team Training', 'Cycling to Work', 'Choosing a Novel at the Library', 'Sketching a Landscape', 'Cooking Vegetable Soup', 'Baking Bread at Home', 'The Weekly Shopping List', 'Organizing a Study Schedule', 'Sorting Waste at Home', 'Saving Water at Home', "The Weather Forecast and Tomorrow's Picnic", 'Watching Birds in the Park', 'Shade Trees on the Street', 'Volunteering to Clean the Neighborhood', 'Helping an Elderly Neighbor', 'The Library Reading Club', 'Fixing a Bicycle Tire', 'Calendar App Reminders', 'Protecting Passwords', 'Warm-Up Exercises Before Running', 'Planning a Family Visit', 'Growing Tomatoes in the Garden']

BARE_TANWIN = ["جدا", "غدا", "أيضا", "ايضا", "مثالا", "قريبا", "سريعا", "كثيرا",
               "قليلا", "جيدا", "تماما", "أحيانا", "احيانا", "دائما", "أبدا",
               "ابدا", "فورا", "معا", "صباحا", "ليلا", "نهارا", "حالا", "تقريبا"]


AR_TOKEN = re.compile(r"[\u0621-\u064A\u066E-\u06D3]+")
AR_PREFIXES = ("وال", "بال", "كال", "فال", "لل", "ال", "و", "ب", "ل", "ف")
AR_SUFFIXES = ("", "ة", "ات", "ون", "ين", "ان", "ي", "ه", "ها", "هم", "هن",
               "نا", "ك", "كم", "كن", "هما", "ى", "اً", "ا")


def ar_hit(text: str, root: str) -> bool:
    if " " in root:
        return root in text
    for token in AR_TOKEN.findall(text):
        if token in INNOCENT:
            continue
        stem = token
        for prefix in AR_PREFIXES:
            if stem.startswith(prefix) and len(stem) > len(prefix) + 1:
                stem = stem[len(prefix):]
                break
        if stem in INNOCENT:
            continue
        if stem.startswith(root) and stem[len(root):] in AR_SUFFIXES:
            return True
    return False


def en_hit(text: str, term: str) -> bool:
    return re.search(rf"(?<![a-z]){re.escape(term)}(?![a-z])", text.lower()) is not None


def filter_hits(text: str) -> list[str]:
    hits = [r for r in FORBIDDEN_AR if ar_hit(text, r)]
    hits += [t for t in FORBIDDEN_EN if en_hit(text, t)]
    return hits


def main() -> int:
    errors: list[str] = []
    raw = DATA.read_text(encoding="utf-8")
    if "�" in raw:
        errors.append("U+FFFD present in data file")
    payload = json.loads(raw)
    convs = payload.get("conversations", [])

    # Negative test: literal roots must be caught; innocent words zero hits.
    neg_ar = filter_hits("هذا خمر")  # literal root sample
    neg_en = filter_hits("this is wine")  # literal root sample
    if not neg_ar or not neg_en:
        errors.append(f"NEGATIVE TEST FAILED ar={neg_ar} en={neg_en}")
    innocent_hits = {w: filter_hits(w) for w in INNOCENT if filter_hits(w)}
    if innocent_hits:
        errors.append(f"INNOCENT-WORD FALSE POSITIVES: {innocent_hits}")

    expected = [f"D{n:04d}" for n in range(121, 241)]
    ids = [c.get("id") for c in convs]
    if ids != expected:
        errors.append(f"ID sequence mismatch: {len(ids)} ids")
    if len(set(ids)) != len(ids):
        errors.append("duplicate IDs")

    titles, titles_ar, turn_texts = [], [], []
    registers, levels = Counter(), Counter()
    total_turns = 0
    for c in convs:
        cid = c.get("id", "?")
        registers[c.get("register")] += 1
        levels[c.get("level")] += 1
        if c.get("register") not in ("neutral", "formal", "informal"):
            errors.append(f"{cid}: bad register {c.get('register')}")
        if c.get("level") not in ("A1", "A2", "B1"):
            errors.append(f"{cid}: bad level {c.get('level')}")
        if c.get("proprietary_safe") is not True:
            errors.append(f"{cid}: proprietary_safe not true")
        if c.get("native_reviewed") is not False:
            errors.append(f"{cid}: native_reviewed not false")
        if c.get("vocabulary_links") not in ([], None):
            errors.append(f"{cid}: invented vocabulary_links present")
        if not c.get("topic_tags"):
            errors.append(f"{cid}: missing topic_tags")
        titles.append(c.get("title_en", ""))
        titles_ar.append(c.get("title_ar", ""))
        turns = c.get("turns", [])
        total_turns += len(turns)
        if not 6 <= len(turns) <= 8:
            errors.append(f"{cid}: {len(turns)} turns (need 6-8)")
        speakers = [t.get("speaker") for t in turns]
        if speakers != [("A" if i % 2 == 0 else "B") for i in range(len(turns))]:
            errors.append(f"{cid}: speakers do not alternate from A: {speakers}")
        if abs(speakers.count("A") - speakers.count("B")) > 1:
            errors.append(f"{cid}: unbalanced turns")
        if [t.get("n") for t in turns] != list(range(1, len(turns) + 1)):
            errors.append(f"{cid}: turn numbering broken")
        if len(c.get("follow_up_questions", [])) != 2:
            errors.append(f"{cid}: follow_up_questions != 2")
        if not any("؟" in t.get("ar", "") for t in turns):
            errors.append(f"{cid}: no Arabic question in turns")
        # Field-level script + filter checks.
        ar_fields = [c.get("title_ar", ""), c.get("setting_ar", "")]
        en_fields = [c.get("title_en", ""), c.get("setting_en", "")]
        for s in c.get("speakers", []):
            ar_fields.append(s.get("role_ar", ""))
            en_fields.append(s.get("role_en", ""))
            if s.get("role_en", "")[:1].islower():
                errors.append(f"{cid}: role_en not capitalized: {s.get('role_en')}")
        for t in turns:
            ar_fields.append(t.get("ar", ""))
            en_fields.append(t.get("en", ""))
            turn_texts.append(t.get("en", ""))
        for q in c.get("follow_up_questions", []):
            ar_fields.append(q.get("ar", ""))
            en_fields.append(q.get("en", ""))
        for f in ar_fields:
            if LATIN.search(f):
                errors.append(f"{cid}: Latin letters in Arabic field: {f[:60]}")
            if BANNED_ADDRESS in f:
                errors.append(f"{cid}: banned address form present")
            if "ًا" in f:
                errors.append(f"{cid}: wrong-order tanwin in: {f[:60]}")
            if re.search(r"(?<!ا)ً", f):
                errors.append(f"{cid}: fathatan not on alef in: {f[:60]}")
            for bare in BARE_TANWIN:
                if re.search(rf"(?<![؀-ۿ]){bare}(?![؀-ۿ])", f):
                    errors.append(f"{cid}: bare tanwin word '{bare}' in: {f[:60]}")
            hits = filter_hits(f)
            if hits:
                errors.append(f"{cid}: forbidden filter hit {hits} in Arabic: {f[:60]}")
        for f in en_fields:
            if ARABIC.search(f):
                errors.append(f"{cid}: Arabic letters in English field: {f[:60]}")
            hits = filter_hits(f)
            if hits:
                errors.append(f"{cid}: forbidden filter hit {hits} in English: {f[:60]}")

    overlap_en = sorted(set(titles) & set(PREVIOUS_TITLES_EN))
    if overlap_en:
        errors.append(f"titles duplicated from batch1 D0031-D0120 (en): {overlap_en}")
    overlap_ar = sorted(set(titles_ar) & set(PREVIOUS_TITLES_AR))
    if overlap_ar:
        errors.append(f"titles duplicated from batch1 D0031-D0120 (ar): {overlap_ar}")
    dup_ar = [t for t, n in Counter(titles_ar).items() if n > 1]
    if dup_ar:
        errors.append(f"duplicate Arabic titles: {dup_ar}")
    dup_titles = [t for t, n in Counter(titles).items() if n > 1]
    if dup_titles:
        errors.append(f"duplicate English titles: {dup_titles}")
    dup_turns = [t for t, n in Counter(turn_texts).items() if n > 1]
    if dup_turns:
        errors.append(f"duplicate English turn texts: {len(dup_turns)} e.g. {dup_turns[:3]}")

    print(f"conversations={len(convs)} turns={total_turns} "
          f"registers={dict(registers)} levels={dict(levels)}")
    print(f"negative_test={'PASS' if neg_ar and neg_en else 'FAIL'} "
          f"innocent_zero_hits={'PASS' if not innocent_hits else 'FAIL'}")
    if errors:
        print(f"QA FAILED: {len(errors)} error(s)")
        for e in errors[:80]:
            print(" -", e)
        return 1
    print("QA PASSED: 0 errors")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
