# مخطط conversations ar/en — v1 مقترح (بانتظار اعتماد أمل)

- الحالة: **proposed_v1_pending_aml_approval** — هذا مخطط موثق من muse-agent4،
  وليس مخطط أمل. سبب الاقتراح: عند الإنتاج لم تكن `content_staging` ولا مخطط
  القسم ولا خطط D0001–D0030 موجودة في فرع `claude-dev` بحسب تحقق الرئيسة،
  فلا يمكن ادعاء مطابقة مخطط غير مرئي ولا اختراع روابط معرّفات مفردات.
- النطاق: D0121–D0240 (120 محادثة)، عربي فصحى مبسطة طبيعية + إنجليزية طبيعية مستقلة.

## بنية الملف
كائن JSON واحد: `schema_version`, `schema_status`, `section`, `lang_pair`,
`agent`, `range`, `link_status`, `link_note`, `proprietary_safe`,
`native_reviewed`, `conversations[]`.

## بنية المحادثة
| الحقل | النوع | القاعدة |
|---|---|---|
| `id` | string | D0121..D0240 متسلسلة بلا نقص/تكرار |
| `title_ar` / `title_en` | string | بلا تسرب أبجدية بين اللغتين |
| `register` | enum | neutral / formal / informal |
| `level` | enum | A1 / A2 / B1 |
| `topic_tags` | string[] | وسوم موضوعات إنجليزية قصيرة |
| `setting_ar` / `setting_en` | string | سياق المكان/الموقف |
| `speakers` | object[2] | {id: A/B, role_ar, role_en} |
| `turns` | object[6..8] | {n, speaker, ar, en} تناوب صارم يبدأ A |
| `follow_up_questions` | object[2] | {ar, en} |
| `proprietary_safe` | bool | true دائماً (محتوى أصلي) |
| `native_reviewed` | bool | false دائماً (لا ناطق أصلي راجع) |
| `link_status` | string | topic_tags_only |
| `vocabulary_links` | array | فارغة — لا معرّفات مخترعة |
| `unknowns` | array | حدود UNKNOWN الخاصة بالسجل إن وجدت |

## حدود الربط (UNKNOWN)
روابط معرّفات المفردات/الجمل غير معروفة لغياب خطط D0001–D0030 والمخطط
الأصلي: الربط الحالي وسوم موضوعات فقط. عناوين هذه الدفعة لا تكرر عناوين الدفعة الأولى D0031–D0120 (فحص آلي في QA بعناوين الدفعة الأولى مضمّنة). عند اعتماد أمل مخططاً أو روابط،
تُرحَّل البيانات بباني محدث وتُعاد بوابة QA كاملة قبل أي اعتماد.
