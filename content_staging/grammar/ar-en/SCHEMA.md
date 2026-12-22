# مخطط grammar ar/en — v1 مقترح بانتظار اعتماد أمل

الحالة: `proposed_v1_pending_aml_approval`. مخطط أمل الأصلي وبطاقات
G0001–G0060 غير مرئية في claude-dev، فهذا مخطط مقترح موثق لا مخططها،
والتقاطع الموضوعي مع البطاقات الستين الأصلية UNKNOWN حتى فحصها.

## الوثيقة
`schema_version=grammar_v1`، `section=grammar`، `lang_pair=ar-en`،
`agent=muse-agent4`، `range=G0061-G0160`، `proprietary_safe=true`،
`native_reviewed=false`، `link_status=topic_tags_only`.

## البطاقة
- `id`: ‏G0061..G0160 متسلسلة بلا نقص/تكرار.
- `axis_ar/axis_en`: المحور الرئيس (أزمنة، شرط، أدوات، بنية جملة...).
- `subaxis_ar/subaxis_en`: المحور الفرعي الموثق داخل المحور.
- `title_ar/title_en`: عنوان البطاقة.
- `rule_ar`: قاعدة مبسطة بالعربية، بلا حروف لاتينية.
- `pattern_en`: الصيغة/النمط بالإنجليزية.
- `examples`: مثالان أصليان `{en, ar}`.
- `common_mistake`: ‏`{wrong_en, correct_en, note_ar}`.
- `exercise`: ‏`{prompt_en}` فيه فراغ `____`، و`answer_en`، و`prompt_ar`،
  و`accepted_answers` اختيارياً حيث توجد بدائل صحيحة موثقة.
- `level`: ‏A1/A2/B1/B2 حكم تحريري بلا corpus.
- `register`: ‏neutral/formal/informal.
- `tags`: وسوم موضوعات إنجليزية؛ `vocabulary_links=[]` دائماً حتى تتوفر
  معرّفات مفردات موثقة (الروابط UNKNOWN، لا معرّفات مخترعة).
- `proprietary_safe=true` و`native_reviewed=false` في كل بطاقة.

## البوابات
باني حتمي من `source_parts/`، وQA آلي: أعداد/معرّفات/فرادة عناوين وأمثلة،
U+FFFD، «حضرتك»، تنوين الفتح على الألف ترتيباً ونقصاً، فلتر محظورات
AR/EN مع اختبار سلبي بجذور حرفية وصفر إصابات على كلمات بريئة ملتبسة،
تسرب أبجدية بين الحقول العربية والإنجليزية، مثالان وخطأ وتمرين لكل بطاقة.
QA يثبت الشكل والفلتر والأعداد، لا الصحة الدلالية الكاملة بلا ناطق أصلي.
