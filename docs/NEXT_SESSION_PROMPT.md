# رسالة الجلسة القادمة: 20,000 كلمة حقيقية + تنظيف + إعادة تقسيم الأقسام

أنت تعمل على مشروع Deep Focus (المستودع moaz76943-creator/future-2035-productivity-os).
ابدأ بقراءة بالترتيب: CLAUDE.md ثم docs/WEAKNESS_PLAN.md ثم docs/NEEDS_NATIVE_REVIEW.md ثم docs/HANDOFF_CATEGORIES.md ثم docs/DATA_SAFETY.md.

## المبدأ الأول: الصحة قبل العدد
- لا تخمين ولا ترجمة حرفية ولا كلمة "تقريبية". الخانة غير المؤكدة تُترك فارغة. كل ما لا تعرفه معرفة تامة لا يُكتب.
- هدف 20,000 كلمة مقبولة (مجموع ما تطبعه tool/handwork/core9_build.py لكل لغة) هو سقف طموح. لا تُعبّئ لتصل للرقم: إن لم تستطع الوصول إليه بكلمات مؤكدة فتوقف عند ما وصلت إليه واذكر الرقم الفعلي بصدق.
- كل كلمة: كلمة واحدة أو تعبير شائع واحد طبيعي للمعنى نفسه الذي يقصده المفهوم الإنجليزي (انتبه لتعدد المعاني: bank/bat/light/right). لا تراكيب شارحة ("mwenye ..."، "ayanı ..."). لا أقواس ولا "..." ولا حروف لاتينية في لغة غير لاتينية. لا نطق صوتي مكتوب.
- ممنوع: كل ما يخص البنوك والضرائب والفائدة والتأمين والقروض والاستثمار، والكلمات المحرّمة أو غير الأخلاقية أو الجارحة. (المرفوض خارج المجموع.)

## اللغات (ثقة الكاتب)
- المستوى أ (اكتب بحرية): de fr es it pt nl ru pl tr uk cs sv ro hu fi el bg da id ms vi ca hr sk ko ja bn hi ar fa ur zh th sr sl no/nb fil.
- المستوى ب (اكتب الشائع المؤكد فقط وانتبه): lt lv et is sq mk be hy ka az kk uz ta te ml kn mr gu pa ne sw af gl eu bs mn ky.
- المستوى ج (لا تكتب، سجّلها في docs/NEEDS_NATIVE_REVIEW.md): السنهالية si إلا الأساسيات الأكيدة جدًا، وكل pack خارج الواجهة النادر (bo ug dv ff gn hmn haw ckb as fo وغيرها). لا تلمس main ولا release/play-store ولا android-release.yml.
- لا لغة العبرية (ليست لغة واجهة هنا).

## الخطوة 0: الإعداد
1. git fetch origin content-packs claude-dev ثم أعد ضبط فرع الجلسة على origin/claude-dev.
2. git archive origin/content-packs packs | tar x -C <مجلد مؤقت>. ثم قِس: python3 tool/taxonomy/coverage.py <مجلد>/packs --core (سجّل الوسيط قبل).
3. افتح docs/ui_map.txt قبل البحث عن أي ملف. لا تفحص المستودع كله.

## الخطوة 1: تنظيف أولًا (قبل إضافة أي شيء)
- راجع كل ما كُتب يدويًا في الدفعات 25 إلى 51 (packs/hand/core_25.csv إلى core_51.csv، وملفات tool/handwork/core*_data.py) وخصوصًا الخلايا المذكورة في docs/NEEDS_NATIVE_REVIEW.md. أي خلية تشك فيها (معنى مختلف، مصطلح مخمَّن، تركيب شارح، حرف من خط آخر، تحويل صوتي): احذفها من CSV أو صحّحها بيقين.
- أزل الكلمات الخاطئة والمعيوبة وغير الأخلاقية من الـ packs نفسها بالأدوات الموجودة: tool/ai/packs/purge.py (الكلمات تنتقل إلى packs/quarantine ولا تضيع)، tool/ai/packs/audit.py، tool/handwork/quality_scan.py. اكتب ما حذفته وسببه في تقرير قصير.
- لا تحذف أبدًا صفوف المستخدم في التطبيق ولا تلمس قاعدة البيانات (انظر القسم 6 في CLAUDE.md).

## الخطوة 2: إعادة تقسيم الأقسام بذكاء (قليل الفروع)
- اقرأ tool/taxonomy/sections.json وalias.json وbuild.py وdocs/HANDOFF_CATEGORIES.md. الهدف: قسم رئيسي لكل موضوع كبير، وتحته أقسام فرعية قليلة وواضحة، بلا تفرّع كثير في القسم الواحد.
- وزّع كل الكلمات الموجودة (القديمة من المراحل السابقة والجديدة) على الأقسام الأنسب: كلمة واحدة في قسم واحد، دون تكرار بين الأقسام. صنّف بالمعنى لا بالشكل. أبقِ الواجهات العامة كما هي (الحفاظ على واجهات Dart واستيراداتها؛ ملف Dart ≤ 400 سطر).
- أي تغيير في المفاتيح يجب ألا يحذف بيانات المستخدم ولا يعيد تسمية أعمدة؛ شغّل python3 tool/check_data_safety.py. واجعل التغيير مضافًا وقابلًا للتراجع. اشرح في الـ PR ما تغيّر ولماذا.

## الخطوة 3: الأولوية وجودة المستوى (A1 إلى C2)
- الأولوية دائمًا: الأقسام الأضعف والأكثر حاجة، ثم الأكثر شيوعًا. استخدم: python3 tool/taxonomy/gaps.py <مجلد>/packs <مخرج> --langs a,b,c,d,e,f --top 3000 (يرتّب: أضعف قسم أولًا ثم الأشيع).
- غطِّ المستويات كلها: A1–A2 (الأساسيات اليومية أولًا)، B1–B2، ثم C1–C2. استخدم تصنيف المستويات الموجود (tool/handwork/build_levels.py وlevels.py) ولا تبدأ بالمتقدم قبل أن يكتمل الأساسي في اللغة. خصوصية اللغة: إن كان لها نظام مستويات مختلف (مثل HSK للصينية وJLPT لليابانية وTOPIK للكورية) فتبعه ولا تفرضه من الإنجليزية.
- الأقسام الأولى (الأضعف): feelings، opposites، adjectives، character، directions، clothing، colors، shades، links_logic، links_time، calendar، time_words، restaurant، math، routine_rest، language_learning، ثم pantry، produce، family، shopping، greet، asking، body، materials. وزّع الدفعات بحيث لا تُترك لغة بلا قسم أساسي.

## الدفعة (كررها): 6 لغات لكل دفعة، نحو 1000 كلمة
**قاعدة صارمة: كل ما تنتهي دفعة (نحو ألف كلمة) تُدمج فورًا في claude-dev (الخطوات 1 إلى 6 كاملة) قبل أن تبدأ الدفعة التالية. لا تجمّع دفعات ولا تؤجّل الدمج لآخر الجلسة.**
1. اكتب tool/handwork/coreNN_data.py بصيغة core36_data.py (CODES وSCRIPT وT مفتاحها اسم القسم، السطر: en=لغة1|…|لغة6). استخدم كلمات en حرفيًا كما في ملف gaps.
2. ابنِ وجرّب: python3 -W ignore tool/handwork/core9_build.py <مجلد>/packs coreNN_data core_NN.csv (يطبع المقبول لكل لغة؛ اجمعها).
3. افحص الخلط: لا حرف لاتيني في لغة غير لاتينية، ولا حرف سيريلي داخل لغة لاتينية. بعد كل دفعة zh شغّل tool/handwork/zh_hant_convert.py أو حوّل عمود zh إلى zh_Hant (OpenCC s2twp).
4. bash tool/check_all.sh && bash tool/fast_check.sh ثم git checkout -- docs/ui_map.txt lib/l10n.
5. كومِت، ادفع (git push --force-with-lease لأن الفرع يُعاد ضبطه بعد كل دمج مضغوط)، افتح PR إلى claude-dev (gh api REST فقط)، ادمج بالدمج المضغوط عندما mergeable_state=clean، ثم: gh api -X POST repos/moaz76943-creator/future-2035-productivity-os/actions/workflows/df-packs.yml/dispatches -f ref=claude-dev -f 'inputs[chain]=0'
6. أعد ضبط الفرع على origin/claude-dev وانتقل للدفعة التالية. تأكد قبل كل ما سبق أن الكومِت دُفع فعلًا (حدثت حالة دفعة لم تُدفع).
- نص الكومِت ينتهي بسطري Co-Authored-By وClaude-Session كما في التعليمات، ونص الـPR ينتهي بـ "Generated with Claude Code" ورابط الجلسة.
- بعد كل 3 دفعات حدّث سطر المجموع المتراكم (من 20,000) في docs/WEAKNESS_PLAN.md.

## النهاية
- قِس coverage.py --core مرة ثانية. لاحظ أن df-packs يطبّق الملفات بعد الدمج وقد تُلغى بعض جولاته؛ اذكر هل وصلت الكلمات فعلًا إلى content-packs أم ما زالت معلّقة.
- اكتب تقريرًا قصيرًا بالعربية: المجموع الفعلي المقبول، الوسيط قبل/بعد، أضعف 5 لغات واجهة، ما حُذف وسببه، كيف أُعيد تقسيم الأقسام، وما يحتاج مراجعة ناطقين. اذكر بصراحة أن كل ما كُتب بلا مراجعة ناطقين لا يُعدّ صحيحًا 100%.
- تأكد أن كل ما فعلته مدموج في claude-dev وأن فرع الجلسة متزامن مع الفرع البعيد قبل الانتهاء.
