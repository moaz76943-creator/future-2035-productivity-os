# الكلمات الشائعة الناقصة — Deep Focus
مجلد مستقل للمراجعة؛ لا يغيّر ملفات اللغات الأصلية، ولا يُستورد إلى التطبيق تلقائيًا.

- المصدر المثبّت: فرع `content-packs` عند `acbf2a13f9bb8b814e28c22ab73bbb9c6ca59fb2`.
- فُحصت **505 مفاهيم يومية ذات أولوية** عبر **127 حزمة لغة**. الأولوية تحريرية ومدعومة بمستويات التطبيق والتغطية؛ ليست ترتيب شيوع مستخرجًا من متن لغوي.
- `coverage.tsv` ملخص يمكن فتحه في جدول، و`coverage.json` ملخص للبرامج. يشرح `concept-index.tsv` المعرفات وألفاظها. في `languages/` ملف مستقل لكل لغة.
- `verified_additions` اقتراحات مراجعة تستوفي غياب المفتاح واللفظ المكرر المطابق بعد التطبيع، وتحتفظ بأصلها أو بدليل المراجعة. تدخل مرحلة مراجعة لغوية عامة قبل أي إدماج. لا تُستبدل ترجمة حالية.
- `unknown_or_pending` نقاط تحتاج بحثًا: غياب المعرّف وحده لا يثبت غياب الكلمة؛ قد يكون المعنى موجودًا تحت معرف آخر. القائمة لا تزعم أن كل كلمات التطبيق أو كل لغاته اكتملت.
- نستبعد المحتوى المخلّ أو المشبوه، وما يتصل بالخمر والخنزير والتدخين والقمار والبنوك والضرائب والموضوعات الدينية الحساسة. لا تُدرج الجمل ضمن هذه الدفعة.

## English
Standalone, review-only supplement. Existing live packs and application code are not modified.
Each language file is keyed by exact app concept IDs: proposed reviewed additions in `verified_additions`, raw exact-key gaps requiring more review in `unknown_or_pending`. A raw key gap may already be expressed under another key. The seed prioritizes practical everyday terms, not measured corpus frequency. Only native-language review should authorize ingestion. Keep exact-key and normalized-lexeme duplicate checks when extending the supplement.

## حزم المفردات المستخدمة في التطبيق
إعدادات هذه النسخة تعرض 71 خيارًا للغات، وتعتمد 67 ملف مفردات مختلفًا. يلخّص `app-pack-coverage.tsv` ملفات التطبيق الفعلية بدل عدّ كل ملفات المصدر. الصفر لا يعني اكتمال اللغة؛ ومفاتيح الانتظار ليست وحدها دليلًا على نقص الترجمة. لا تُدمج هذه الإضافات تلقائيًا.
