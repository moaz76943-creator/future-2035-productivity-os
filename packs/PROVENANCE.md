# سياسة مصدر الكلمات (Provenance) — ملزمة لكل الوكلاء

الهدف: كل كلمة في الحزم ملك للمشروع بلا التزامات قانونية، ولا نعتمد على أي قاموس أو قاعدة بيانات خارجية الآن أو مستقبلاً.

## المصادر المسموحة
1. **كلمات يولّدها الوكلاء** (عامل + ناقد من مزوّدين مختلفين + ترجمة عكسية)، وهذا هو المصدر الأساسي.
2. **قوائم المالك الخاصة** (`packs/seed/*.csv`) التي يملكها المشروع.

## ممنوع
- نسخ كلمات أو ترجمات أو أمثلة من قواميس أو قواعد بيانات لغوية أو مواقع (ويكيقاموس، PanLex، WordNet، Tatoeba، Google/DeepL… وغيرها)، ولا تحميل مجموعات بيانات جاهزة إلى الحزم.
- أي ترخيص يفرض نسب المصدر أو «الترخيص بالمثل» (CC BY-SA وما يشبهه) أو أي التزام على بيانات المشروع أو التطبيق.

## التحقق (بإذن المالك 2026-12-10)
للتحقق فقط من كلمة مشكوك فيها: مدقق إملائي محلي (hunspell/wordfreq)، ترجمة عكسية عبر Google Translate، أو بحث ويب. المخرجات تُستخدم للتأكد فقط ولا تُنسخ إلى الحزم، ولا حاجة لذكر ترخيص. كلمة لم تُتأكد = تُحجز في `packs/held` ولا تُحذف.

## استثناء مؤقت (بإذن صريح من المالك فقط)
إن احتاج الأمر مصدراً خارجياً مؤقتاً: يُسجَّل أولاً في `packs/SOURCES.md` (الاسم، الرابط، الترخيص، التاريخ، السبب، ما أُخذ)، ويُستخدم للتحقق أو الاستئناس فقط، **ثم تُزال الكلمات المأخوذة منه بالكامل** من الحزم ومن سجل git عند الإمكان، ويُكتب في `SOURCES.md` أنها أُزيلت. لا تبقى أي كلمة مصدرها خارجي في الحزم المنشورة.

## ملاحظات
- لا تلصق قوائم من مصادر مجهولة في `packs/seed/`؛ أكد أن المالك هو مصدرها.
- مخرجات النماذج: التزم بشروط مزوّد كل نموذج (مفاتيح المالك فقط)، ولا تضع أسرار أو بيانات مستخدمين في الموجهات.
- هذه سياسة هندسية وليست استشارة قانونية؛ أي شك قانوني يُرفع للمالك.

## Owner's uploaded lists (2026-12-07)

The owner uploaded three word-list packs (`vocab_bridge_files`, `deep_focus_all_previous_schedules`,
`all_master_g3_schedules`), made earlier by the owner's own agents. They are the owner's material, but
their quality is uneven (the big `master_g3` list pads phrases with filler words, repeats words and
leaks other languages), so they are **candidates**, not packs: `tool/ai/packs/make_candidates.py`
filters them deterministically into `packs/candidates/<lang>.csv` (no pronunciation column), and a
reviewer from another provider approves every word before it enters a pack (`tool/ai/packs/lists.py`).
Rejected rows are listed in `packs/quarantine/`. No dictionary or external dataset is involved.
