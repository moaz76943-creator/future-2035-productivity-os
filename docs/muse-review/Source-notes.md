# أجوبة عن نقاط الخلاف ومراجع إعادة الفحص

**تاريخ المقارنة ٢١ ديسمبر ٢٠٢٦.** كان رأس مسودة اللغات العلنية [b50da9b1](https://github.com/moaz76943-creator/future-2035-productivity-os/tree/b50da9b1f1263059bf973c1748ac4f089a78efaf). دراستي لا ترى أي تغيير محلي أحدث من ذلك. التقييم المرسل من ميوز غطّى الدليل المصوّر السابق. لا أفترض منه حكمًا على ٨١ صورة مستقلة أو الجولة أو التكليف المنقّح.

## مساران مختلفان للفهرس

في إعادة طلب الرابطين نفسيهما خلال هذه الدراسة، رجع HTTP 404 على كليهما. النتيجة تخص العنوان والوقت المذكورين فقط. لا تعني أن مواد ميوز غير موجودة أو أن خط إنتاجه الحالي معطّل. لا تغيّر وجهة الإنتاج ولا تنشر ملفات لمعالجة هذا الدليل.

1. [تحميل فهرس الدروس](https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/content-v2/manifest.json). يظهر [العنوان الأساسي](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/languages/data/content_store.dart#L39-L47) في ContentStore، وتُضاف [لاحقة ملف الفهرس](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/languages/data/content_store.dart#L102-L119) أثناء التحميل. يبني [المزوّد العلني](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/languages/application/learn_providers.dart#L15-L19) المخزن بالقيمة الافتراضية.
2. [فهرس وسائط البطاقات](https://raw.githubusercontent.com/moaz76943-creator/future-2035-productivity-os/content-packs/media/media_manifest.json). مصدره [word_pack_media.dart](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/flashcards/data/word_pack_media.dart#L37-L40) في البطاقات. افحصه مستقلاً عن حزم اللغات.

التصرف الصحيح على الشجرة الجديدة هو مقارنة العنوان الفعلي وموقع حقن الإعدادات ومصدر الحزم المصرّح به، ثم محاكاة الحالات محليًا. لا تستنتج عطلًا في شاشة من عدم نشر ملف بعد.

## عدد الأقسام واللغات

يصف [تعريف المحتوى](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/languages/domain/content_manifest.dart#L11-L44) أنواع الحزم، ويضيف [الموجّه](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/languages/presentation/section_router.dart#L24-L61) المسارات المحلية. وقد [يُخفى الاستماع وفق أهلية الصوت](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/languages/presentation/language_screen.dart#L54-L68). لذلك يمكن أن يختلف عدد الصفوف المرئية عن مفاتيح التوجيه. وجود ٨١ ملف ARB في اللقطة لا يثبت جاهزية الصوت أو اكتمال مراجعة المحتوى لكل لغة.

## فحص صغير ذو عائد مرتفع

[بطاقة اللغات في قائمة غير فارغة](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/lib/features/flashcards/presentation/decks_screen/deck_sections.dart#L266-L276) ونسختها الفارغة تشتركان في المفتاح والوجهة. افصل أثر صياغة التلميح عن أثر موضع البطاقة. اعرض تسميات المواد المتاحة فقط عند معرفة اللغة. لا تنتزع من البطاقات الشخصية البحث أو موضع المراجعة.

## مقارنة التباين

استخدمت القنوات sRGB المعتمة بعد تحويلها إلى إضاءة نسبية وفق WCAG، ثم قسمة الإضاءة الأعلى بعد إضافة 0.05 على الأدنى بعد الإضافة ذاتها. قيم [الجدول](Maps/Public-contrast.csv) مقربة للعرض، والنجاح محسوب قبل التقريب. الكحلي بديل تجريبي من لوحة التطبيق. لم تُقَس ألوان نصوص كل الشاشات. اختبر أي رقعة محلية على ألوان العرض المحسوبة، والحالات المتأثرة بالشفافية خصوصًا، ولا تعتبر ثوابت الاختبار دليلًا كافيًا.

## حالة الاختبارات والأدلة

[Execution.csv](Maps/Execution.csv) يحدّث الأولويات وحالات الإعداد والقبول. غياب الدليل في هذا الملف لا يعني أن ميوز لم يجرّب الميزة. أعد استخدام اختبارات المشروع ثم أكمل الفجوات. للاسترشاد، راجع في النسخة الحالية اختبارات [التسجيل والبطاقات](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/test/unit/languages/learning_repository_test.dart) و[المراجعة](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/test/unit/languages/content_srs_repository_test.dart) و[الدرس](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/test/unit/languages/lesson_check_test.dart) و[الملفات](https://github.com/moaz76943-creator/future-2035-productivity-os/blob/b50da9b1f1263059bf973c1748ac4f089a78efaf/test/unit/languages/content_store_test.dart).
