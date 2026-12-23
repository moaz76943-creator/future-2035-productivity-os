# تقرير لغة — pt البرازيلية (pt-BR) — muse-agent1

- التاريخ: 2026-12-17 (Asia/Amman)
- الحالة الصادقة: **منجز بانتظار فحص مستقل** — لا اعتماد نهائي، ولا مراجعة ناطق أصلي (`native_reviewed=false` في كل سجل).
- التسليم محلي جاهز للدفع على فرع `muse-agent1` وPR نحو `claude-dev` بإذن Saleem الصريح؛ الدفع والدمج ليسا من هذا التقرير، والدمج قرار Omran بعد فحص أمل.

## الأعداد الفعلية
| القسم | العدد | المعرّفات |
|---|---|---|
| common_errors | 100 | `pt-ce-001` إلى `pt-ce-100` |
| idioms | 200 | `pt-id-001` إلى `pt-id-200` |
| prepositions | 67 سجلاً بـ151 استعمالاً (16 أساسياً وأداة مكان في تركيب ثابت، 7 بحسب الاستعمال، 36 تركيباً، 7 اندماجات) | `pt-pr-001` إلى `pt-pr-067` |

المعرّفات متسلسلة بلا تكرار ولا نقص، وكل سجل `proprietary_safe=true` و`native_reviewed=false`. العبارات بمعنى عربي بسيط دون ادعاء مكافئ (`arabic_equivalent_ar=null` و`equivalent_status=meaning_only_no_equivalent_claimed` في المئتين كلها). لا ادعاء ترتيب تردد إحصائي.

## QA والاختبار السلبي
- سكربتات QA الثلاثة (كل منها يفحص الأقسام الثلاثة): **PASS بصفر أخطاء** بعد الإصلاحات وإعادة البناء.
- الاختبار السلبي: الفلتر أمسك الجذور الحرفية المحظورة الأربعة في عينات الاختبار (جذر عقدي برتغالي مرتين في عينة مفردة وعبارة، وجذر خمر برتغالي، وجذر خمر عربي).
- اختبار البراءة: صفر إصابات على كلمات بريئة ملتبسة منها `coração` و`corações` و«مدينة» و«فائدة» و«عادة».
- يفحص QA أيضاً: الأعداد، تسلسل المعرّفات وتفرد العناوين، صفر U+FFFD، حظر الحروف اللاتينية داخل الحقول العربية والعربية داخل حقول البرتغالية، تنوين الفتح ترتيباً (صفر «ًا») ونقصاً على قائمة كلمات، غياب «حضرتك»، غياب حروف IPA وحقول النقحرة، مفردات pt-PT، صيغ مخاطبة غير معتمدة، وأعلام الملكية والمراجعة.
- حد QA الصريح: يثبت الشكل والفلتر والأعداد والمعرّفات، لا الصحة الدلالية كاملة بلا ناطق أصلي.
- البواني قابلة لإعادة التشغيل من مصدر بيانات مضمّن، وأعيد تشغيلها فأنتجت البصمات نفسها (ثبات إعادة البناء).
- مستبعدات الفلتر عند الصياغة: 14 تعبيراً فريداً لم يدخل البيانات (تفصيلها في `ERRORS_LOG.md`).

## Dual-Pass وأخطاء أُصلحت قبل التسليم
راجع مراجع مستقل كل السجلات الـ365 دلالياً (قبل إضافة سجلي حروف الجر الأخيرين) فوجد أخطاء مؤكدة وملاحظات حدودية، وأُصلح كل مؤكد في مصدر الباني ثم أعيد البناء وQA:
- توحيد 7 صيغ أمر على نظام المخاطبة المعتمد، وإصلاح صيغة ضمير أوروبية إلى البرازيلية الطبيعية.
- استبدال 33 عبارة (ذيل أدوات خطاب عادية، أمثلة حرفية لمعان مجازية، 3 حدودية الفلتر احتياطاً، 3 مشكوك في شيوعها) بعبارات وأمثال برازيلية حقيقية، وتعديل 12 عبارة أخرى (معنى/مثال/ترجمة/صيغة أشيع).
- نحو 15 تعديلاً في الأخطاء الشائعة (شرح، ترجمات، ترتيب كلمات قُدم خطأً، تناقض حرفي اتجاه، سجل صيغة وجود يومية، خطآن مصنعان استُبدلا بخطأي حال واقعيين).
- نحو 20 تعديلاً في حروف الجر (استعمال مخترع حُذف، وسوم وترجمات وأمثلة أُصلحت، شرح ازدواج صورة ضمير) وإضافة سجلين (تركيب تقريب شائع وحرف استثناء يومي) فالعدد 67 بدل 65.
- قبل المراجعة: كلمة عنف في مثال إملائي استُبدلت وأُضيف جذرها للفلتر، ومثال حرف جر غير طبيعي استُبدل، وتجاوز عدد 101/201 أوقفه تأكيد الباني وحُذف أضعف سجلين.
التفصيل ببطاقات في `ERRORS_LOG.md` (8 بطاقات، خانة حكم أمل فارغة).

## حدود UNKNOWN
- `SCHEMA_UNKNOWN_PENDING_AMAL`: مخطط أمل المعتمد غير مرئي في المستودع؛ المخطط المصمم موثق في `PRIVACY_CARD.md` وقابل للتحويل الآلي، ولا يُدّعى مطابقته.
- مراجعة ناطق أصلي برازيلي: لم تحدث. فروق السجل الإقليمية داخل البرازيل: اعتُمدت الصياغة العامة المفهومة وطنياً.
- تردد الاستعمال: لا أرقام corpus، والشيوع حكم تحريري منهجي.
- شروح الإملاء لا تسمي الحروف اللاتينية داخل الحقول العربية التزاماً بحظر التسرب؛ وضوحها أقل من شرح يسمي الحرف، وهو قرار موثق لأمل.

## ملفات التسليم الجاهزة للدفع (مسارات نسبية داخل المستودع)
```
content_staging/common_errors/pt/common_errors_pt.json
content_staging/common_errors/pt/build_pt_common_errors.py
content_staging/common_errors/pt/qa_pt_common_errors.py
content_staging/common_errors/pt/PRIVACY_CARD.md
content_staging/common_errors/pt/LANGUAGE_REPORT.md
content_staging/common_errors/pt/ERRORS_LOG.md
content_staging/idioms/pt/idioms_pt.json
content_staging/idioms/pt/build_pt_idioms.py
content_staging/idioms/pt/qa_pt_idioms.py
content_staging/idioms/pt/PRIVACY_CARD.md
content_staging/idioms/pt/LANGUAGE_REPORT.md
content_staging/idioms/pt/ERRORS_LOG.md
content_staging/prepositions/pt/prepositions_pt.json
content_staging/prepositions/pt/build_pt_prepositions.py
content_staging/prepositions/pt/qa_pt_prepositions.py
content_staging/prepositions/pt/PRIVACY_CARD.md
content_staging/prepositions/pt/LANGUAGE_REPORT.md
content_staging/prepositions/pt/ERRORS_LOG.md
```
بطاقة الخصوصية وتقرير اللغة وملف الأخطاء متطابقة النسخ في المجلدات الثلاثة حتى يكون كل مجلد قسم مكتملاً وحده.

## بصمات SHA-256
بصمة هذا التقرير نفسه لا تُدرج داخل نفسه؛ تُحسب خارجياً وتُسلم مع تقرير الوكيل. بقية الملفات الخمسة عشر:

| الملف | SHA-256 |
|---|---|
| common_errors/pt/ERRORS_LOG.md | 071e68fb940a09abb91c7bcb8df869ed6f91661aaecb518c1f5e3c386615de41 |
| common_errors/pt/PRIVACY_CARD.md | de65a881da35177dacc7d1ff80e151907b9f09c78fbe9489b171b96ce40be6e9 |
| common_errors/pt/build_pt_common_errors.py | 1a876bf08d4076fd4fceb1b63c3618f588d795531b8cb4149a31c1f2e5df52e6 |
| common_errors/pt/common_errors_pt.json | bc19b45618ffe5d031a63ae102017d8fcd108bf117604e4064a96902c3e9d3a6 |
| common_errors/pt/qa_pt_common_errors.py | a0496e4112931c0dd28e39a857dd7954145efa71b09c132245b6084c355336cf |
| idioms/pt/ERRORS_LOG.md | 071e68fb940a09abb91c7bcb8df869ed6f91661aaecb518c1f5e3c386615de41 |
| idioms/pt/PRIVACY_CARD.md | de65a881da35177dacc7d1ff80e151907b9f09c78fbe9489b171b96ce40be6e9 |
| idioms/pt/build_pt_idioms.py | 89ceb2d73c912e42e9f0594b7284f621af96c6e92e487be61023fc0d2d6be1ee |
| idioms/pt/idioms_pt.json | ee262384139f3e2d4441136508c8c0e70440459b260cb6aaa4f45f546dd75185 |
| idioms/pt/qa_pt_idioms.py | a0496e4112931c0dd28e39a857dd7954145efa71b09c132245b6084c355336cf |
| prepositions/pt/ERRORS_LOG.md | 071e68fb940a09abb91c7bcb8df869ed6f91661aaecb518c1f5e3c386615de41 |
| prepositions/pt/PRIVACY_CARD.md | de65a881da35177dacc7d1ff80e151907b9f09c78fbe9489b171b96ce40be6e9 |
| prepositions/pt/build_pt_prepositions.py | 193cde16fc4f6029d46d37ec96a6f9850c644ca5b08b9b96be09d1f5eef448ca |
| prepositions/pt/prepositions_pt.json | db396c72443c317e9f74ac320c547dd80e2f57f0f62fcc27709b7f7c5a02077d |
| prepositions/pt/qa_pt_prepositions.py | a0496e4112931c0dd28e39a857dd7954145efa71b09c132245b6084c355336cf |
