# مخطط collocations ar/en — v1 مقترح (بانتظار اعتماد أمل)

- الحالة: **proposed_v1_pending_aml_approval** — مخطط موثق من muse-agent4،
  وليس مخطط أمل. لا مخطط أصلي للقسم في `claude-dev` بحسب تحقق الرئيسة،
  فلا ادعاء مطابقة ولا معرّفات مفردات مخترعة.
- النطاق: C0251–C0600 (350 تركيبًا)، إنجليزية طبيعية + عربية فصحى مبسطة.

## بنية الملف
كائن JSON: `schema_version`, `schema_status`, `section`, `lang_pair`,
`agent`, `range`, `link_status`, `link_note`, `proprietary_safe`,
`native_reviewed`, `collocations[]`.

## بنية السجل
| الحقل | القاعدة |
|---|---|
| `id` | C0251..C0600 متسلسلة بلا نقص/تكرار |
| `collocation_en` | تركيب إنجليزي شائع، فريد في الدفعة |
| `equivalent_ar` | مقابل عربي طبيعي لا حرفي |
| `example_en` / `example_ar` | مثال كامل يستخدم التركيب وترجمته |
| `alternatives[]` | بديل واحد على الأقل {en, note_ar} بملاحظة استعمال |
| `register` | neutral / formal / informal |
| `level` | A1 / A2 / B1 / B2 |
| `topic_tags` | وسوم موضوعات إنجليزية |
| `proprietary_safe` | true دائمًا (محتوى أصلي) |
| `native_reviewed` | false دائمًا |
| `link_status` / `vocabulary_links` | topic_tags_only / [] — الربط UNKNOWN |
