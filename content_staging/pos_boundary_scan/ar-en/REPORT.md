# pos_boundary_scan ar/en — تقرير تسليم (muse-agent4، المهمة 7)

الحالة: **منجز بانتظار فحص أمل المستقل** — 2026-12-17 (Asia/Amman).
محلياً فقط، دون أي لمس لـGitHub. جاهز للرئيسة لرفعه على فرع `muse-agent4`
ضمن PR نحو `claude-dev` دون دمج.

## الأرقام (VERIFIED بتشغيل فعلي)
- 174 مفهوماً حدّياً POS-001..POS-174 بلا نقص/تكرار، مفاهيم فريدة آلياً.
- التوزيع: **verb ‏78 / not_verb ‏62 / forbidden ‏34**.
  - verb: modal ‏9، auxiliary ‏3، phrasal ‏10، conversion ‏10، light_verb ‏6،
    stative ‏8، linking ‏6، ditransitive ‏5، verb_preposition ‏5،
    semi_modal ‏4، causative ‏4، perception ‏4، aspectual ‏4.
  - not_verb: ing_noun ‏8، ed_adjective ‏9، ing_adjective ‏5،
    noun_lookalike ‏8، a_adjective ‏7، adjective ‏1، adverb ‏8،
    connector ‏8، determiner ‏7، pronoun ‏1.
  - forbidden: religious ‏5، alcohol_pork ‏4، gambling ‏3، music ‏4،
    dating ‏3، interest ‏3، smoking_drugs ‏3، magic_astrology_luck ‏4،
    severe_violence ‏4، profanity ‏1.
- **لا معرّفات أفعال جديدة**: `new_verb_ids_created: 0`، وQA يفحص غياب أي
  نمط معرّف فعل في البيانات وأجزاء المصدر. لا إضافة إلى مخزون الأفعال
  1,451 قبل حسم أمل.
- كل سجل: مفهوم إنجليزي ومقابل عربي وتصنيف ونوع حدّي وتعليل عربي وملاحظة
  حدّية، `proprietary_safe=true` و`native_reviewed=false`.
- الباني حتمي: إعادة البناء بنفس بصمة البيانات.
- QA: **`QA PASSED: 0 errors`** — اختبار سلبي بجذور حرفية **76/76 ممسوكة**،
  كلمات بريئة ملتبسة **صفر إصابات**. الفحوص: أعداد/معرّفات/توزيع/فرادة/
  أعلام/U+FFFD/تسرب أبجدية/تنوين الفتح على الألف/غياب معرّفات أفعال/
  فلتر محظورات (الجذور المحظورة مسموحة داخل سجلات forbidden وحدها لأنها
  توثيق استبعاد، وأي جذر في verb/not_verb خطأ).
- مستبعدات بالفلتر من سجلات verb/not_verb: 0؛ مرشحات ما قبل التأليف
  UNKNOWN غير محسوبة.

## Dual-Pass
مراجع مستقل راجع الـ174 كلها: 167 نظيفاً و7 أخطاء مؤكدة (might وwould
وought to وready وrather وnone وdance الاحترازي) أُصلحت في `source_parts`
— واستُبدل dance بـhum وبقي dance مرشح HOLD لحسم أمل — مع تحسينات دقيقة
موثقة، ثم أعيد البناء وQA حتى صفر. البطاقات POS-ERR-001..003 في ERRORS.md
مع خانة حكم أمل، ومنها فجوة تغطية practice/practise الموثقة.

## المخطط وحدود UNKNOWN
- المخطط **pos_boundary_scan v1 مقترح بانتظار اعتماد أمل**
  (`proposed_v1_pending_aml_approval`)؛ لا مخطط ولا قائمة أصلية في claude-dev.
- **قائمة الـ174 مبنية تحريرياً، والتقاطع مع قائمة أمل الأصلية UNKNOWN**
  مصرّحاً في البيانات والمخطط والبطاقة.
- التوزيع 78/62/34 حكم تحريري بانتظار حسم أمل؛ لا مراجعة ناطق أصلي؛
  QA يثبت الشكل والفلتر والأعداد والمعرّفات وغياب معرّفات الأفعال،
  لا الصحة الدلالية الكاملة.

## البصمات SHA-256
- `pos_boundary_scan_174.json` (74,576 بايت): `c166dd080d2c8438084672d76af76b3f841827bc575a8b16d6ec144d10b45502`
- `build_pos_boundary_scan.py`: `c8c55962ccfe54fb97180fa6be3183c2533b54402d107d9ff22497f2156f9305`
- `qa_pos_boundary_scan.py`: `e4830c379a6b72bd988d5b664248ac855063857d0b461905326c1c7985556e79`
- `SCHEMA.md`: `6b4af91922b4dc7c84a9d64760ac73dd8e4f964322f186558424aa766dc2bf19`
- `PRIVACY-CARD.md`: `2a1dc70e5cd692987de9c4c65442c46556f5f114333f1719faaf88173a00d7a1`
- `ERRORS.md`: `734dfae9cc9b7a95be596be311a6ba2bec46b42b500863fcda1ec686148544df`
- `source_parts/part1.json`: `11e432eb145877984015d73f22ecad7a60f8df84b367bab1ac26fc5f1de9c058`
- `source_parts/part2.json`: `24f527f8d16463953d59c6fd9fa6965e0b65b690040cd648c481269c1f901197`
- `source_parts/part3.json`: `0a6efad68f19c754e558a4d7903c6dc5ea54a9a8fad35fb536acb6bf04da06ee`
- `source_parts/part4.json`: `daf9a54d7f247ff17a3e39c67a8a9d8bda471668e17cd73ad2e61e1ac6192800`
- بصمة هذا التقرير الذاتية في رسالة التسليم للرئيسة.
