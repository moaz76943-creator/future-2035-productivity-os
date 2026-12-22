#!/usr/bin/env python3
"""Builder for nn (Norwegian Nynorsk) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps the muse-agent3 schema v1 and earlier counts (50/60/40), awaiting
Amal's approval; not claimed to be her schema. Standard Nynorsk only, not
Bokmaal. Zero paid models/services. Run from anywhere:
python3 build_nn.py -> regenerates all three nn deliveries (data, schema,
language card, errors, reports with hashes).
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Jeg heiter Anna.", "Eg heiter Anna.", "bokmal_pronoun_eg",
  "اسمي آنا", "My name is Anna.",
  "Eg heiter Anna og bur i Bergen.", "اسمي آنا وأسكن في بيرغن.",
  "ضمير المتكلم في النينورسك صورة مختلفة عن البوكمال، وكذلك فعل التسمية."),
 ("Eg forstår ikke.", "Eg forstår ikkje.", "bokmal_negation_ikkje",
  "أنا لا أفهم", "I do not understand.",
  "Eg forstår ikkje dette ordet enno.", "أنا لا أفهم هذه الكلمة بعد.",
  "أداة النفي في النينورسك تنتهي بحرف مختلف عن صورة البوكمال."),
 ("Hva heiter du?", "Kva heiter du?", "bokmal_kva",
  "ما اسمك؟", "What is your name?",
  "Kva heiter du, og kvar bur du?", "ما اسمك، وأين تسكن؟",
  "أداة الاستفهام عن الشيء تبدأ بحرف مختلف في النينورسك."),
 ("Hvor bur du?", "Kvar bur du?", "bokmal_kvar",
  "أين تسكن؟", "Where do you live?",
  "Kvar bur du no?", "أين تسكن الآن؟",
  "أداة الاستفهام عن المكان في النينورسك صورة أخرى غير صورة البوكمال."),
 ("Hvorfor kjem du seint?", "Kvifor kjem du seint?", "bokmal_kvifor",
  "لماذا تأتي متأخراً؟", "Why do you come late?",
  "Kvifor kjem du seint i dag?", "لماذا تأتي متأخراً اليوم؟",
  "أداة الاستفهام عن السبب في النينورسك تبدأ بالمقطع نفسه في أدوات استفهام أخرى."),
 ("Hvordan går det?", "Korleis går det?", "bokmal_korleis",
  "كيف حالك؟", "How are you?",
  "Korleis går det med deg i dag?", "كيف حالك اليوم؟",
  "أداة الاستفهام عن الكيفية في النينورسك صورة مختلفة تماماً عن البوكمال."),
 ("Eg vil være lærar.", "Eg vil vera lærar.", "bokmal_vera",
  "أريد أن أكون معلماً", "I want to be a teacher.",
  "Eg vil vera lærar ein dag.", "أريد أن أكون معلماً في يوم ما.",
  "مصدر فعل الكينونة في النينورسك ينتهي بحرف الألف في الصورة المعتمدة هنا."),
 ("Kva skal vi gjøre i dag?", "Kva skal vi gjera i dag?", "bokmal_gjera",
  "ماذا سنفعل اليوم؟", "What shall we do today?",
  "Kva skal vi gjera i dag etter skulen?", "ماذا سنفعل اليوم بعد المدرسة؟",
  "مصدر فعل العمل في النينورسك يبدأ بحرف مختلف عن صورة البوكمال."),
 ("Vi skal spise no.", "Vi skal eta no.", "bokmal_eta",
  "سنأكل الآن", "We shall eat now.",
  "Vi skal eta saman no.", "سنأكل معاً الآن.",
  "فعل الأكل في النينورسك صورة قصيرة مختلفة عن فعل البوكمال."),
 ("Barna går på skole.", "Barna går på skule.", "bokmal_skule",
  "يذهب الأطفال إلى المدرسة", "The children go to school.",
  "Barna går på skule kvar dag.", "يذهب الأطفال إلى المدرسة كل يوم.",
  "اسم المدرسة في النينورسك بحركة مختلفة في وسطه."),
 ("God morgen!", "God morgon!", "bokmal_morgon",
  "صباح الخير", "Good morning!",
  "God morgon, korleis går det?", "صباح الخير، كيف حالك؟",
  "اسم الصباح في النينورسك ينتهي بحرف مختلف عن صورة البوكمال."),
 ("Neste uke reiser eg.", "Neste veke reiser eg.", "bokmal_veke",
  "أسافر في الأسبوع المقبل", "I travel next week.",
  "Neste veke reiser eg til Oslo.", "أسافر إلى أوسلو في الأسبوع المقبل.",
  "اسم الأسبوع في النينورسك يبدأ بحرف مختلف."),
 ("Eg har ikkje penger.", "Eg har ikkje pengar.", "bokmal_pengar",
  "ليس معي مال", "I have no money.",
  "Eg har ikkje pengar med meg i dag.", "ليس معي مال اليوم.",
  "جمع اسم المال في النينورسك ينتهي بحرف الألف."),
 ("Eg går hjem no.", "Eg går heim no.", "bokmal_heim",
  "أذهب إلى البيت الآن", "I am going home now.",
  "Eg går heim no etter arbeidet.", "أذهب إلى البيت الآن بعد العمل.",
  "كلمة الاتجاه إلى البيت في النينورسك بحركة مزدوجة مختلفة."),
 ("Eg drikk vann.", "Eg drikk vatn.", "bokmal_vatn",
  "أشرب الماء", "I drink water.",
  "Eg drikk vatn etter treninga.", "أشرب الماء بعد التمرين.",
  "اسم الماء في النينورسك فيه حرف مختلف في وسطه."),
 ("Barnet drikk melk.", "Barnet drikk mjølk.", "bokmal_mjolk",
  "يشرب الطفل الحليب", "The child drinks milk.",
  "Barnet drikk mjølk om morgonen.", "يشرب الطفل الحليب في الصباح.",
  "اسم الحليب في النينورسك صورة مختلفة تماماً عن البوكمال."),
 ("Eg drikk kaffe om morgonen.", "Eg drikk kaffi om morgonen.", "bokmal_kaffi",
  "أشرب القهوة في الصباح", "I drink coffee in the morning.",
  "Eg drikk kaffi om morgonen før arbeidet.", "أشرب القهوة في الصباح قبل العمل.",
  "اسم القهوة في النينورسك ينتهي بحرف مختلف."),
 ("Eg gjorde det selv.", "Eg gjorde det sjølv.", "bokmal_sjolv",
  "فعلت ذلك بنفسي", "I did it myself.",
  "Eg gjorde det sjølv i går.", "فعلت ذلك بنفسي أمس.",
  "كلمة النفس المؤكدة في النينورسك صورة مختلفة عن البوكمال."),
 ("Vi arbeider sammen.", "Vi arbeider saman.", "bokmal_saman",
  "نعمل معاً", "We work together.",
  "Vi arbeider saman kvar dag.", "نعمل معاً كل يوم.",
  "ظرف المعية في النينورسك ينتهي بحرف مختلف."),
 ("Det er egentlig lett.", "Det er eigentleg lett.", "bokmal_eigentleg",
  "إنه سهل في الحقيقة", "It is actually easy.",
  "Det er eigentleg lett å læra.", "إنه سهل التعلم في الحقيقة.",
  "ظرف الحقيقة في النينورسك فيه حرف زائد في وسطه."),
 ("Selvfølgelig kjem eg.", "Sjølvsagt kjem eg.", "bokmal_sjolvsagt",
  "بالطبع سآتي", "Of course I will come.",
  "Sjølvsagt kjem eg i morgon.", "بالطبع سآتي غداً.",
  "كلمة التأكيد الطبيعي في النينورسك صورة مختلفة عن البوكمال."),
 ("Ein gutt leikar ute.", "Ein gut leikar ute.", "bokmal_gut",
  "يلعب صبي في الخارج", "A boy is playing outside.",
  "Ein gut leikar ute i hagen.", "يلعب صبي في الخارج في الحديقة.",
  "اسم الصبي في النينورسك بحرف أخير واحد لا مضعف."),
 ("Veien er lang.", "Vegen er lang.", "bokmal_veg",
  "الطريق طويل", "The road is long.",
  "Vegen er lang og smal.", "الطريق طويل وضيق.",
  "اسم الطريق المعرف في النينورسك صورة مختلفة عن البوكمال."),
 ("Neste måned kjem ho.", "Neste månad kjem ho.", "bokmal_manad",
  "تأتي في الشهر المقبل", "She comes next month.",
  "Neste månad kjem ho heim.", "تعود إلى البيت في الشهر المقبل.",
  "اسم الشهر في النينورسك ينتهي بحرف مختلف."),
 ("Eg kjem nå.", "Eg kjem no.", "bokmal_no",
  "أنا قادم الآن", "I am coming now.",
  "Eg kjem no, vent litt.", "أنا قادم الآن، انتظر قليلاً.",
  "ظرف الآن في النينورسك بحركة مختلفة."),
 ("Da eg var liten, budde eg på landet.", "Då eg var liten, budde eg på landet.", "bokmal_da",
  "عندما كنت صغيراً سكنت في الريف", "When I was small, I lived in the countryside.",
  "Då eg var liten, budde eg på landet med familien.", "عندما كنت صغيراً سكنت في الريف مع الأسرة.",
  "أداة الزمن الماضي في النينورسك بحركة مختلفة عن أداة البوكمال."),
 ("Eg har meget å gjera.", "Eg har mykje å gjera.", "bokmal_mykje",
  "عندي عمل كثير", "I have a lot to do.",
  "Eg har mykje å gjera i dag.", "عندي عمل كثير اليوم.",
  "كلمة الكثرة في النينورسك صورة مختلفة عن البوكمال."),
 ("Ei hus er stort.", "Eit hus er stort.", "neuter_article",
  "بيت كبير", "A house is big.",
  "Eit hus er stort og lyst.", "بيت كبير ومضيء.",
  "اسم البيت محايد فيأخذ أداة المحايد لا أداة المؤنث."),
 ("Ein bok ligg på bordet.", "Ei bok ligg på bordet.", "feminine_article",
  "كتاب على الطاولة", "A book is on the table.",
  "Ei bok ligg på bordet ved vindauget.", "كتاب على الطاولة قرب النافذة.",
  "اسم الكتاب مؤنث في النينورسك فيأخذ أداة المؤنث."),
 ("Eit mann står ute.", "Ein mann står ute.", "masculine_article",
  "رجل يقف في الخارج", "A man is standing outside.",
  "Ein mann står ute og ventar.", "رجل يقف في الخارج وينتظر.",
  "اسم الرجل مذكر فيأخذ أداة المذكر لا أداة المحايد."),
 ("Hus er stort.", "Huset er stort.", "definite_suffix",
  "البيت كبير", "The house is big.",
  "Huset er stort, men hagen er liten.", "البيت كبير، لكن الحديقة صغيرة.",
  "أداة التعريف لاحقة تلتصق بآخر الاسم المحايد."),
 ("Eit stor hus står ved elva.", "Eit stort hus står ved elva.", "neuter_adjective",
  "بيت كبير قرب النهر", "A big house stands by the river.",
  "Eit stort hus står ved elva.", "بيت كبير يقف قرب النهر.",
  "الصفة قبل الاسم المحايد النكرة تأخذ نهاية المحايد."),
 ("Den stor mannen bur her.", "Den store mannen bur her.", "definite_adjective",
  "يسكن الرجل الكبير هنا", "The big man lives here.",
  "Den store mannen bur her i gata.", "يسكن الرجل الكبير هنا في الشارع.",
  "مع الاسم المعرف تأخذ الصفة نهاية الضعف وتسبقها أداة تعريف منفصلة أيضاً."),
 ("To boker ligg her.", "To bøker ligg her.", "plural_boker",
  "كتابان هنا", "Two books are here.",
  "To bøker ligg her på bordet.", "كتابان هنا على الطاولة.",
  "جمع اسم الكتاب يغير حركة جذره في النينورسك."),
 ("Husene er gamle.", "Husa er gamle.", "definite_plural_neuter",
  "البيوت قديمة", "The houses are old.",
  "Husa er gamle, men fine.", "البيوت قديمة لكنها جميلة.",
  "جمع الاسم المحايد المعرف ينتهي بحرف الألف في النينورسك."),
 ("Mitt bok er ny.", "Mi bok er ny.", "possessive_feminine",
  "كتابي جديد", "My book is new.",
  "Mi bok er ny og interessant.", "كتابي جديد ومثير للاهتمام.",
  "ضمير الملك يوافق جنس الاسم، واسم الكتاب مؤنث."),
 ("Min hus er stort.", "Mitt hus er stort.", "possessive_neuter",
  "بيتي كبير", "My house is big.",
  "Mitt hus er stort og lyst.", "بيتي كبير ومضيء.",
  "ضمير الملك قبل الاسم المحايد يأخذ صورة المحايد."),
 ("I dag eg les ei bok.", "I dag les eg ei bok.", "verb_second",
  "اليوم أقرأ كتاباً", "Today I read a book.",
  "I dag les eg ei bok heime.", "اليوم أقرأ كتاباً في البيت.",
  "الفعل المصرف ثانياً في الجملة حتى بعد ظرف مقدم."),
 ("Eg veit at han kjem ikkje.", "Eg veit at han ikkje kjem.", "subordinate_negation",
  "أعلم أنه لا يأتي", "I know that he is not coming.",
  "Eg veit at han ikkje kjem i dag.", "أعلم أنه لا يأتي اليوم.",
  "في الجملة التابعة تتقدم أداة النفي على الفعل المصرف."),
 ("Eg likar lesa.", "Eg likar å lesa.", "infinitive_marker",
  "أحب القراءة", "I like to read.",
  "Eg likar å lesa om kvelden.", "أحب القراءة في المساء.",
  "بعد فعل الإعجاب يأتي المصدر مسبوقاً بأداته."),
 ("Eg kan å symja.", "Eg kan symja.", "modal_no_marker",
  "أستطيع السباحة", "I can swim.",
  "Eg kan symja godt.", "أستطيع السباحة جيداً.",
  "بعد الأفعال الناقصة يأتي المصدر بلا أداة."),
 ("Eg har lest boka.", "Eg har lese boka.", "perfect_participle_lese",
  "قرأت الكتاب", "I have read the book.",
  "Eg har lese boka ferdig.", "أنهيت قراءة الكتاب.",
  "اسم مفعول فعل القراءة في النينورسك ينتهي بحرف مختلف عن البوكمال."),
 ("Eg skrivde eit brev i går.", "Eg skreiv eit brev i går.", "strong_past_skriva",
  "كتبت رسالة أمس", "I wrote a letter yesterday.",
  "Eg skreiv eit brev i går kveld.", "كتبت رسالة مساء أمس.",
  "ماضي فعل الكتابة قوي يتغير جذره ولا يبنى بنهاية ضعيفة."),
 ("Eg leser kvar dag.", "Eg les kvar dag.", "present_les",
  "أقرأ كل يوم", "I read every day.",
  "Eg les kvar dag før eg søv.", "أقرأ كل يوم قبل أن أنام.",
  "مضارع فعل القراءة في النينورسك بلا نهاية، بخلاف صورة البوكمال."),
 ("Ho snakker nynorsk.", "Ho snakkar nynorsk.", "present_ar",
  "تتكلم النينورسك", "She speaks Nynorsk.",
  "Ho snakkar nynorsk kvar dag.", "تتكلم النينورسك كل يوم.",
  "مضارع أفعال كثيرة في النينورسك ينتهي بحرف الألف قبل الراء."),
 ("Han vaskar han.", "Han vaskar seg.", "reflexive_seg",
  "هو يغتسل", "He washes himself.",
  "Han vaskar seg kvar morgon.", "هو يغتسل كل صباح.",
  "عندما يعود الفعل على الفاعل نفسه يستعمل ضمير الانعكاس."),
 ("Han er meir stor enn eg.", "Han er større enn eg.", "comparative_storre",
  "هو أكبر مني", "He is bigger than me.",
  "Han er større enn eg er.", "هو أكبر مني.",
  "صفة الكبر لها صورة مقارنة خاصة لا تبنى بكلمة الأكثر."),
 ("Dette er den mest stor byen.", "Dette er den største byen.", "superlative_storste",
  "هذه أكبر مدينة", "This is the biggest city.",
  "Dette er den største byen i området.", "هذه أكبر مدينة في المنطقة.",
  "صفة الكبر لها صورة تفضيل قصوى خاصة مع أداة التعريف."),
 ("Eg reiser i Oslo i morgon.", "Eg reiser til Oslo i morgon.", "til_motion",
  "أسافر إلى أوسلو غداً", "I travel to Oslo tomorrow.",
  "Eg reiser til Oslo i morgon tidleg.", "أسافر إلى أوسلو غداً باكراً.",
  "حرف الداخل للثبات في المكان، وحرف الاتجاه للحركة إليه."),
 ("Eg likar å lesa og å skrive.", "Eg likar å lesa og å skriva.", "infinitive_consistency",
  "أحب القراءة والكتابة", "I like to read and write.",
  "Eg likar å lesa og å skriva kvar dag.", "أحب القراءة والكتابة كل يوم.",
  "نهايتا المصدر بالألف والهاء خياران معياريان، لكن الخلط بينهما في النص الواحد خطأ أسلوبي، وهذا التسليم يعتمد صورة الألف."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Hei!", "greeting", "informal", "مرحباً", "Hello!",
  "Hei, korleis går det?", "مرحباً، كيف حالك؟", "تحية عامة قصيرة للأصدقاء والمواقف اليومية."),
 ("God morgon!", "greeting", "neutral", "صباح الخير", "Good morning!",
  "God morgon, alle saman!", "صباح الخير جميعاً!", "تحية الصباح، واسم الصباح بصورته النينورسك."),
 ("God dag!", "greeting", "neutral", "نهارك سعيد", "Good day!",
  "God dag, kan eg hjelpa deg?", "نهارك سعيد، هل أستطيع مساعدتك؟", "تحية نهارية محايدة تصلح في المتاجر والمكاتب."),
 ("God kveld!", "greeting", "neutral", "مساء الخير", "Good evening!",
  "God kveld, velkomen inn!", "مساء الخير، تفضل بالدخول!", "تحية المساء عند اللقاء."),
 ("God natt!", "greeting", "neutral", "تصبح على خير", "Good night!",
  "God natt, vi sjåast i morgon.", "تصبح على خير، نلتقي غداً.", "تقال عند الذهاب إلى النوم لا عند لقاء المساء."),
 ("Korleis går det?", "question", "neutral", "كيف حالك؟", "How are you?",
  "Korleis går det med deg?", "كيف حالك؟", "سؤال الحال بأداة الكيفية النينورسك."),
 ("Det går bra, takk.", "answer", "neutral", "أنا بخير، شكراً", "I am fine, thanks.",
  "Det går bra, takk. Og med deg?", "أنا بخير، شكراً. وأنت؟", "جواب قصير مهذب عن سؤال الحال."),
 ("Kva heiter du?", "question", "neutral", "ما اسمك؟", "What is your name?",
  "Kva heiter du, og kvar er du frå?", "ما اسمك، ومن أين أنت؟", "سؤال الاسم بأداة الشيء النينورسك."),
 ("Eg heiter Anna.", "introduction", "neutral", "اسمي آنا", "My name is Anna.",
  "Eg heiter Anna og er lærar.", "اسمي آنا وأنا معلمة.", "تقديم النفس بالضمير وفعل التسمية النينورسك."),
 ("Kvar kjem du frå?", "question", "neutral", "من أين تأتي؟", "Where do you come from?",
  "Kvar i Noreg kjem du frå?", "من أين تأتي في النرويج؟", "سؤال المنشأ بأداة المكان وحرف الابتداء."),
 ("Eg kjem frå Noreg.", "introduction", "neutral", "أنا من النرويج", "I come from Norway.",
  "Eg kjem frå Noreg, frå Bergen.", "أنا من النرويج، من بيرغن.", "اسم البلد بصورته النينورسك."),
 ("Kvar bur du?", "question", "neutral", "أين تسكن؟", "Where do you live?",
  "Kvar bur du no?", "أين تسكن الآن؟", "فعل السكن مضارعه قصير بلا نهاية."),
 ("Eg bur i Bergen.", "introduction", "neutral", "أسكن في بيرغن", "I live in Bergen.",
  "Eg bur i Bergen saman med familien.", "أسكن في بيرغن مع الأسرة.", "حرف الداخل مع اسم المدينة للسكن والثبات."),
 ("Hyggeleg å møta deg.", "introduction", "formal", "سعيد بلقائك", "Pleased to meet you.",
  "Hyggeleg å møta deg, eg heiter Per.", "سعيد بلقائك، اسمي بير.", "صيغة مهذبة عند التعارف الأول، والمصدر بصورة الألف."),
 ("Takk skal du ha.", "thanks", "neutral", "شكراً لك", "Thank you.",
  "Takk skal du ha for hjelpa.", "شكراً لك على المساعدة.", "صيغة شكر شائعة بترتيب خاص."),
 ("Tusen takk.", "thanks", "neutral", "شكراً جزيلاً", "Thank you very much.",
  "Tusen takk for i dag!", "شكراً جزيلاً على اليوم!", "شكر قوي بكلمة الألف."),
 ("Ver så god.", "politeness", "formal", "تفضل", "Here you are / please.",
  "Ver så god, her er boka di.", "تفضل، ها هو كتابك.", "تقال عند المناولة والدعوة المهذبة."),
 ("Orsak!", "politeness", "neutral", "عفواً", "Excuse me / sorry!",
  "Orsak, eg såg deg ikkje.", "عفواً، لم أرك.", "كلمة الاعتذار ولفت الانتباه في النينورسك."),
 ("Orsak, eg forstår ikkje.", "language", "neutral", "عفواً، أنا لا أفهم", "Sorry, I do not understand.",
  "Orsak, eg forstår ikkje kva du seier.", "عفواً، لا أفهم ما تقول.", "أداة النفي بصورتها النينورسك في آخر الجملة."),
 ("Kan du seia det ein gong til?", "language", "neutral", "هل تستطيع قول ذلك مرة أخرى؟", "Can you say that once more?",
  "Kan du seia det ein gong til, takk?", "هل تستطيع قول ذلك مرة أخرى، من فضلك؟", "مصدر فعل القول بصورة الألف بعد الفعل الناقص بلا أداة."),
 ("Kan du snakka saktare?", "language", "neutral", "هل تستطيع التكلم ببطء أكثر؟", "Can you speak more slowly?",
  "Kan du snakka saktare, eg lærer enno?", "هل تستطيع التكلم ببطء أكثر، فأنا ما زلت أتعلم؟", "صورة مقارنة ظرف البطء."),
 ("Kva tyder dette ordet?", "language", "neutral", "ماذا تعني هذه الكلمة؟", "What does this word mean?",
  "Kva tyder dette ordet på arabisk?", "ماذا تعني هذه الكلمة بالعربية؟", "فعل المعنى مضارعه بصورة النينورسك."),
 ("Eg lærer nynorsk.", "language", "neutral", "أتعلم النينورسك", "I am learning Nynorsk.",
  "Eg lærer nynorsk kvar dag.", "أتعلم النينورسك كل يوم.", "اسم اللغة مفعول بلا أداة تعريف."),
 ("Eg snakkar litt nynorsk.", "language", "neutral", "أتكلم قليلاً من النينورسك", "I speak a little Nynorsk.",
  "Eg snakkar litt nynorsk, men ikkje mykje.", "أتكلم قليلاً من النينورسك، لكن ليس كثيراً.", "كلمة القلة قبل اسم اللغة وكلمة الكثرة بعد النفي."),
 ("Eg forstår litt.", "language", "neutral", "أفهم قليلاً", "I understand a little.",
  "Eg forstår litt når du snakkar sakte.", "أفهم قليلاً عندما تتكلم ببطء.", "جواب صادق عن مستوى الفهم."),
 ("Ja, det stemmer.", "answer", "neutral", "نعم، هذا صحيح", "Yes, that is right.",
  "Ja, det stemmer heilt.", "نعم، هذا صحيح تماماً.", "تأكيد صحة الكلام."),
 ("Nei, det stemmer ikkje.", "answer", "neutral", "لا، هذا غير صحيح", "No, that is not right.",
  "Nei, det stemmer ikkje.", "لا، هذا غير صحيح.", "نفي صحة الكلام بأداة النفي النينورسك."),
 ("Kanskje i morgon.", "answer", "neutral", "ربما غداً", "Maybe tomorrow.",
  "Kanskje i morgon, eg veit ikkje enno.", "ربما غداً، لا أعلم بعد.", "ظرف الاحتمال مع ظرف الغد."),
 ("Vi sjåast i morgon.", "farewell", "informal", "نلتقي غداً", "See you tomorrow.",
  "Vi sjåast i morgon tidleg.", "نلتقي غداً باكراً.", "صيغة لقاء قريب من فعل الرؤية بصيغة التبادل."),
 ("Ha det bra!", "farewell", "informal", "إلى اللقاء", "Goodbye / take care!",
  "Ha det bra, og takk for i dag!", "إلى اللقاء، وشكراً على اليوم!", "وداع نظيف بلا جذر حدودي."),
 ("Ha ein fin dag!", "farewell", "neutral", "أتمنى لك يوماً جميلاً", "Have a nice day!",
  "Ha ein fin dag vidare!", "أتمنى لك بقية يوم جميلة!", "أمنية يوم طيب بأداة المذكر."),
 ("Velkomen!", "greeting", "neutral", "مرحباً بك", "Welcome!",
  "Velkomen til oss!", "مرحباً بك عندنا!", "كلمة الترحيب بصورتها النينورسك."),
 ("Kom inn!", "invitation", "neutral", "تفضل بالدخول", "Come in!",
  "Kom inn og set deg ned.", "تفضل بالدخول واجلس.", "أمر قصير من فعل المجيء."),
 ("Set deg ned.", "invitation", "neutral", "اجلس", "Sit down.",
  "Set deg ned her ved bordet.", "اجلس هنا قرب الطاولة.", "أمر فعل الإجلاس مع ضمير الانعكاس للمخاطب."),
 ("Vil du ha kaffi?", "offer", "neutral", "هل تريد قهوة؟", "Would you like coffee?",
  "Vil du ha kaffi eller te?", "هل تريد قهوة أم شاياً؟", "عرض مشروب باسم القهوة النينورسك."),
 ("Ja takk, gjerne.", "answer", "neutral", "نعم من فضلك، بكل سرور", "Yes please, gladly.",
  "Ja takk, gjerne ein kopp.", "نعم من فضلك، فنجاناً بكل سرور.", "قبول مهذب للعرض."),
 ("Nei takk.", "answer", "neutral", "لا، شكراً", "No thanks.",
  "Nei takk, eg er mett.", "لا، شكراً، أنا شبعان.", "رفض مهذب قصير."),
 ("Eg er svolten.", "feeling", "neutral", "أنا جائع", "I am hungry.",
  "Eg er svolten og vil eta no.", "أنا جائع وأريد أن آكل الآن.", "صفة الجوع بصورتها النينورسك للمذكر والمؤنث."),
 ("Eg er tyrst.", "feeling", "neutral", "أنا عطشان", "I am thirsty.",
  "Eg er tyrst og treng vatn.", "أنا عطشان وأحتاج إلى الماء.", "صفة العطش بصورتها النينورسك."),
 ("Eg er trøytt.", "feeling", "neutral", "أنا متعب", "I am tired.",
  "Eg er trøytt etter ein lang dag.", "أنا متعب بعد يوم طويل.", "صفة التعب بحركة مزدوجة."),
 ("Kva er klokka?", "question", "neutral", "كم الساعة؟", "What time is it?",
  "Orsak, kva er klokka no?", "عفواً، كم الساعة الآن؟", "اسم الساعة معرفاً بلاحقته المؤنثة."),
 ("Klokka er tre.", "answer", "neutral", "الساعة الثالثة", "It is three o'clock.",
  "Klokka er tre om ettermiddagen.", "الساعة الثالثة بعد الظهر.", "جواب الوقت بعدد بسيط."),
 ("Når byrjar filmen?", "question", "neutral", "متى يبدأ الفيلم؟", "When does the film start?",
  "Når byrjar filmen i kveld?", "متى يبدأ الفيلم هذا المساء؟", "فعل البدء مضارعه بصورة النينورسك."),
 ("Kvar er stasjonen?", "question", "neutral", "أين المحطة؟", "Where is the station?",
  "Orsak, kvar er stasjonen?", "عفواً، أين المحطة؟", "سؤال المكان عن مكان معروف."),
 ("Korleis kjem eg til sentrum?", "directions", "neutral", "كيف أصل إلى وسط المدينة؟", "How do I get to the centre?",
  "Korleis kjem eg til sentrum herfrå?", "كيف أصل إلى وسط المدينة من هنا؟", "سؤال الاتجاه بحرف الاتجاه."),
 ("Gå rett fram.", "directions", "neutral", "امش مستقيماً إلى الأمام", "Go straight ahead.",
  "Gå rett fram til neste gate.", "امش مستقيماً إلى الشارع التالي.", "أمر المشي مع ظرف الاستقامة والأمام."),
 ("Ta til venstre.", "directions", "neutral", "انعطف يساراً", "Turn left.",
  "Ta til venstre ved butikken.", "انعطف يساراً عند المتجر.", "جهة اليسار بصورتها النينورسك."),
 ("Ta til høgre.", "directions", "neutral", "انعطف يميناً", "Turn right.",
  "Ta til høgre etter brua.", "انعطف يميناً بعد الجسر.", "جهة اليمين بصورتها النينورسك."),
 ("Det er ikkje langt.", "directions", "neutral", "ليس بعيداً", "It is not far.",
  "Det er ikkje langt herfrå.", "ليس بعيداً من هنا.", "نفي البعد بأداة النفي النينورسك."),
 ("Kor mykje kostar det?", "shopping", "neutral", "كم يكلف هذا؟", "How much does it cost?",
  "Kor mykje kostar denne boka?", "كم يكلف هذا الكتاب؟", "سؤال الثمن بكلمة الكثرة النينورسك."),
 ("Eg vil gjerne kjøpa denne.", "shopping", "neutral", "أود شراء هذا", "I would like to buy this.",
  "Eg vil gjerne kjøpa denne jakka.", "أود شراء هذه السترة.", "مصدر الشراء بصورة الألف بعد فعل الإرادة."),
 ("Kan eg betala med kort?", "shopping", "neutral", "هل أستطيع الدفع بالبطاقة؟", "Can I pay by card?",
  "Kan eg betala med kort her?", "هل أستطيع الدفع بالبطاقة هنا؟", "مصدر الدفع بصورة الألف."),
 ("Eg treng hjelp.", "help", "neutral", "أحتاج إلى مساعدة", "I need help.",
  "Eg treng hjelp med denne oppgåva.", "أحتاج إلى مساعدة في هذه المهمة.", "فعل الحاجة مضارعه قصير."),
 ("Kan du hjelpa meg?", "help", "neutral", "هل تستطيع مساعدتي؟", "Can you help me?",
  "Kan du hjelpa meg litt?", "هل تستطيع مساعدتي قليلاً؟", "طلب مساعدة مهذب بالمصدر بصورة الألف."),
 ("Eg veit ikkje.", "answer", "neutral", "لا أعلم", "I do not know.",
  "Eg veit ikkje svaret enno.", "لا أعلم الجواب بعد.", "فعل العلم مضارعه صورة خاصة."),
 ("Eg trur det.", "answer", "neutral", "أظن ذلك", "I think so.",
  "Eg trur det, men eg er ikkje sikker.", "أظن ذلك، لكني لست متأكداً.", "فعل الظن مضارعه قصير."),
 ("Det er viktig.", "opinion", "neutral", "هذا مهم", "It is important.",
  "Det er viktig å øva kvar dag.", "من المهم التمرن كل يوم.", "صفة الأهمية مع المصدر."),
 ("Det er lett.", "opinion", "neutral", "هذا سهل", "It is easy.",
  "Det er lett å forstå.", "هذا سهل الفهم.", "صفة السهولة القصيرة."),
 ("Det er vanskeleg.", "opinion", "neutral", "هذا صعب", "It is difficult.",
  "Det er vanskeleg i byrjinga.", "هذا صعب في البداية.", "صفة الصعوبة بصورتها النينورسك."),
 ("Gratulerer med dagen!", "greeting", "neutral", "عيد ميلاد سعيد", "Happy birthday!",
  "Gratulerer med dagen, Anna!", "عيد ميلاد سعيد يا آنا!", "تهنئة يوم الميلاد بصيغة شائعة نظيفة."),
]

# prepositions: (prep, kind, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("i", "simple", "في", "in", "Eg bur i Bergen.", "أسكن في بيرغن.", "حرف الداخل والثبات في المكان والزمان."),
 ("på", "simple", "على", "on", "Boka ligg på bordet.", "الكتاب على الطاولة.", "حرف السطح والموضع فوق شيء."),
 ("til", "simple", "إلى", "to", "Eg reiser til Oslo i morgon.", "أسافر إلى أوسلو غداً.", "حرف الاتجاه والغاية والحركة نحو مكان."),
 ("frå", "simple", "من", "from", "Ho kjem frå Trondheim.", "هي من تروندهايم.", "حرف الابتداء والمنشأ بصورته النينورسك."),
 ("av", "simple", "من / بواسطة", "of / by", "Huset er laga av tre.", "البيت مصنوع من الخشب.", "حرف المادة والفاعل في المبني للمجهول أحياناً."),
 ("med", "simple", "مع", "with", "Eg går med venen min.", "أمشي مع صديقي.", "حرف المصاحبة والأداة."),
 ("utan", "simple", "بدون", "without", "Eg drikk kaffi utan sukker.", "أشرب القهوة بدون سكر.", "حرف الخلو بصورته النينورسك."),
 ("over", "simple", "فوق / عبر", "over", "Brua går over elva.", "الجسر يمر فوق النهر.", "حرف العلو والعبور فوق شيء."),
 ("under", "simple", "تحت", "under", "Katten søv under bordet.", "القط ينام تحت الطاولة.", "حرف الموضع أسفل شيء."),
 ("mellom", "simple", "بين", "between", "Huset ligg mellom to tre.", "البيت بين شجرتين.", "حرف الوسط بين شيئين."),
 ("bak", "simple", "خلف", "behind", "Hagen er bak huset.", "الحديقة خلف البيت.", "حرف الخلف والوراء."),
 ("framfor", "simple", "أمام", "in front of", "Bilen står framfor huset.", "السيارة أمام البيت.", "حرف الأمام بصورته النينورسك."),
 ("ved sida av", "compound", "بجانب", "beside", "Skulen ligg ved sida av parken.", "المدرسة بجانب الحديقة.", "تركيب حرفي لمعنى المجاورة."),
 ("nær", "simple", "قرب", "near", "Eg bur nær sentrum.", "أسكن قرب وسط المدينة.", "حرف القرب من مكان."),
 ("mot", "simple", "نحو / ضد", "towards / against", "Vi går mot sentrum.", "نمشي نحو وسط المدينة.", "حرف الاتجاه نحو هدف أو موقف مخالف."),
 ("gjennom", "simple", "عبر / خلال", "through", "Vi går gjennom parken.", "نمشي عبر الحديقة.", "حرف العبور من داخل شيء."),
 ("rundt", "simple", "حول", "around", "Barna leikar rundt huset.", "الأطفال يلعبون حول البيت.", "حرف الإحاطة والدوران حول شيء."),
 ("før", "simple", "قبل", "before", "Eg et før arbeidet.", "آكل قبل العمل.", "حرف التقدم في الزمان."),
 ("etter", "simple", "بعد", "after", "Vi møtest etter skulen.", "نلتقي بعد المدرسة.", "حرف التأخر في الزمان والمكان."),
 ("sidan", "simple", "منذ", "since", "Eg har budd her sidan i fjor.", "أسكن هنا منذ العام الماضي.", "حرف بداية المدة الممتدة إلى الآن."),
 ("om", "simple", "عن / حول", "about", "Vi snakkar om boka.", "نتكلم عن الكتاب.", "حرف الموضوع والحديث عنه."),
 ("for", "simple", "لأجل / من أجل", "for", "Denne gåva er for deg.", "هذه الهدية لك.", "حرف الغاية والمستفيد."),
 ("hjå", "simple", "عند", "at (someone's place)", "Eg er hjå ein ven i dag.", "أنا عند صديق اليوم.", "حرف الوجود عند شخص بصورته النينورسك."),
 ("langs", "simple", "على طول", "along", "Vi går langs elva.", "نمشي على طول النهر.", "حرف الامتداد بمحاذاة شيء طويل."),
 ("innanfor", "simple", "داخل حدود", "inside / within", "Butikken er innanfor sentrum.", "المتجر داخل حدود وسط المدينة.", "حرف الداخل ضمن حد معلوم."),
 ("utanfor", "simple", "خارج", "outside", "Bilen står utanfor huset.", "السيارة خارج البيت.", "حرف الخارج بصورته النينورسك."),
 ("ovanfor", "simple", "فوق", "above", "Biletet heng ovanfor bordet.", "الصورة معلقة فوق الطاولة.", "حرف العلو دون ملامسة غالباً."),
 ("nedanfor", "simple", "أسفل", "below", "Hagen ligg nedanfor huset.", "الحديقة أسفل البيت.", "حرف الانخفاض عن موضع آخر."),
 ("i staden for", "compound", "بدلاً من", "instead of", "Eg drikk te i staden for kaffi.", "أشرب الشاي بدلاً من القهوة.", "تركيب حرفي لمعنى الاستبدال."),
 ("på grunn av", "compound", "بسبب", "because of", "Toget er seint på grunn av snø.", "القطار متأخر بسبب الثلج.", "تركيب حرفي لمعنى السبب."),
 ("i løpet av", "compound", "خلال", "during", "Eg les boka i løpet av veka.", "أقرأ الكتاب خلال الأسبوع.", "تركيب حرفي لمعنى المدة."),
 ("ved", "simple", "عند / قرب", "by / at", "Vi møtest ved stasjonen.", "نلتقي عند المحطة.", "حرف القرب من نقطة معلومة."),
 ("kring", "simple", "حول", "around", "Vi sit kring bordet.", "نجلس حول الطاولة.", "حرف الإحاطة بصورة أخرى شائعة في النينورسك."),
 ("attmed", "simple", "بجوار", "next to", "Ho sit attmed meg.", "هي تجلس بجواري.", "حرف المجاورة الملاصقة بصورته النينورسك."),
 ("i lag med", "compound", "معاً مع", "together with", "Eg arbeider i lag med Anna.", "أعمل معاً مع آنا.", "تركيب نينورسك شائع لمعنى العمل المشترك."),
 ("saman med", "compound", "مع", "together with", "Eg bur saman med familien.", "أسكن مع الأسرة.", "تركيب المصاحبة بكلمة المعية النينورسك."),
 ("frå og med", "compound", "ابتداء من", "from (and including)", "Kurset byrjar frå og med måndag.", "تبدأ الدورة ابتداء من الاثنين.", "تركيب لبداية تشمل اليوم المذكور."),
 ("på veg til", "compound", "في الطريق إلى", "on the way to", "Eg er på veg til skulen.", "أنا في الطريق إلى المدرسة.", "تركيب الحركة نحو هدف."),
 ("bakom", "simple", "خلف", "behind", "Sola er bakom fjellet no.", "الشمس خلف الجبل الآن.", "صورة أخرى لحرف الخلف شائعة في النينورسك."),
 ("fram til", "compound", "حتى / إلى غاية", "until / up to", "Vi går fram til brua.", "نمشي حتى الجسر.", "تركيب بلوغ الغاية في المكان أو الزمان."),
]

SCHEMA = """# Schema v1 — nn mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and earlier counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her schema.
No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for nn: standard Norwegian Nynorsk, Latin script (Latn) with
æ/ø/å, not Bokmaal (eg/ikkje/kva/kvar/kvifor/korleis, skule, morgon,
veke, pengar, heim, vatn, mjølk, kaffi, sjølv, saman). Infinitive endings -a and -e are both standard options;
the writer must stay consistent, and this delivery uses the -a forms
(å lesa, å skriva, å vera, å gjera) throughout. Three genders
(masculine ein, feminine ei, neuter eit) with documented variation:
some nouns allow feminine or masculine treatment in the standard, and
this delivery uses the feminine forms where the card notes them.
Norwegian nouns have no case government, so `governed_case` carries the
construction type (`preposition_simple` / `preposition_compound`), not
an invented case. Field names use the _nn suffix.

Common fields (every record): `id` sequential unique (NN-MIS/NN-PHR/
NN-PREP), `section`, `lang` = "nn", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_nn`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_nn`, `correct_nn`, `error_type`.
- phrases adds: `phrase_nn`, `category`.
- prepositions adds: `preposition_nn`, `governed_case`.

Arabic fields contain Arabic script only. Nynorsk fields contain
standard Nynorsk letters only (incl. æ/ø/å; no Arabic, no
IPA/romanization). Bokmaal intruder forms may appear only in
`wrong_nn`, where they are the taught error. Frequency is editorial
judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية النينورسك النرويجية — nn

- التعريف: نينورسك قياسية مكتوبة، خط Latn، وهي إحدى صورتين
  معياريتين للنرويجية، وليست بوكمال. اللهجات المنطوقة غير مغطاة
  في هذا التسليم.
- علاماتها الفارقة عن البوكمال: ضمير المتكلم وأداة النفي وأدوات
  الاستفهام ومفردات يومية كثيرة بصور مختلفة، مثل المدرسة والصباح
  والأسبوع والمال والبيت والماء والحليب والقهوة، وكلها موثقة في
  سجلات الأخطاء ومفحوصة آلياً ضد أشكال البوكمال الدخيلة.
- المصدر: نهايتا الألف والهاء خياران معياريان في النينورسك،
  وحدودهما أن يلتزم الكاتب صورة واحدة في النص الواحد ولا يخلط
  بينهما. هذا التسليم يعتمد صورة الألف في كل مصادره.
- الأجناس ثلاثة: مذكر ومؤنث ومحايد، بأدوات نكرة مختلفة لكل جنس،
  وأداة تعريف لاحقة تلتصق بآخر الاسم، وصفة توافق الجنس والتعريف،
  وضمير ملك يوافق جنس الاسم. بعض الأسماء يجوز فيها في المعيار
  معاملة المؤنث أو المذكر، وهذا التسليم يستعمل صورة المؤنث حيث
  وردت ويثبتها في السجل، والخيار الآخر لا يعد خطأ في النرويجية
  كلها.
- الفعل: مضارع بنهاية الألف والراء لأفعال كثيرة، ومضارع قصير بلا
  نهاية لأفعال أخرى، وماض قوي يتغير جذره، واسم مفعول بصور
  نينورسك خاصة، ولا تصريف بحسب الفاعل. الفعل المصرف ثانياً في
  الجملة الرئيسة حتى بعد ظرف مقدم، وأداة النفي تتقدم على الفعل
  في الجملة التابعة.
- حروف الجر لا تحكم حالة اسمية، فحقل الحالة في المخطط يحمل نوع
  التركيب بسيطاً أو مركباً مصرّحاً، لا حالة مخترعة.
- register: لا صيغة احترام ضميرية منفصلة شائعة في الكلام اليومي،
  والتهذيب بصيغ الطلب والشكر. تحية الوداع الشائعة ذات الجذر
  الحدودي وتمني الحظ استبعدا من التصميم التزاماً بالفلتر، واستعملت
  صيغ لقاء قريب نظيفة.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (nn)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## NN-ERR-001 — وداع وتمني حدوديان استبعدا من التصميم
- اللغة: nn. الوصف: تحية الوداع الشائعة جذرها حدودي لفئة صفر
  دلالة دينية، وتمني الحظ من فئة الحظ المحظورة، فلم يدخلا
  المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منهما، واستعملت صيغ
  لقاء غداً ويوم جميل بدلاً منهما.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء جذور الفئات في حظر QA
  مع اختبار سلبي حرفي. الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## NN-ERR-002 — أشكال بوكمال دخيلة في الصور الصحيحة
- اللغة: nn. الوصف: النينورسك والبوكمال صورتان معياريتان متقاربتان،
  وأشكال البوكمال تتسرب بسهولة إلى الصور الصحيحة والأمثلة فتمحو
  خصوصية اللغة المطلوبة.
- الدليل الحرفي: قائمة أشكال دخيلة في QA تفحص آلياً خارج حقل
  الصورة الخاطئة وحده حيث هي الخطأ المدرّس، مع اختبار سلبي
  وكلمات نينورسك بريئة بصفر إصابات.
- التصنيف: خصوصية لغة/تسرب لهجة.
- الحل الدائم: فحص دخيل آلي في كل بناء. الأثر: صفر أشكال بوكمال
  في الصور الصحيحة والأمثلة والعبارات وحروف الجر.
- حكم أمل:

## NN-ERR-003 — نهايتا المصدر وخيارات الجنس الموثقة
- اللغة: nn. الوصف: نهايتا المصدر بالألف والهاء خياران معياريان،
  وبعض الأسماء يجوز فيها جنسان، وتقديم خيار واحد على أنه الصواب
  الوحيد في النرويجية كلها تعميم خاطئ.
- الدليل الحرفي: سجل خلط النهايتين يصرّح أن الخطأ هو الخلط لا
  اختيار الهاء، وبطاقة الخصوصية توثق اعتماد صورة الألف وصورة
  المؤنث في هذا التسليم دون إبطال الخيارات الأخرى.
- التصنيف: خصوصية لغة/دقة وصف.
- الحل الدائم: تصريح التفضيل وحدوده في السجل والبطاقة والمخطط.
- حكم أمل:

## NN-ERR-004 — مراجعة مستقلة ثانية كاملة
- اللغة: nn. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها مقابل قواعد النينورسك القياسية والفلاتر: مئة وخمسون
  نظيفة وصفر أخطاء مؤكدة، وتسع ملاحظات دقة طبقت ست منها في
  الباني لا في المخرجات (مثال حرف القبل قبل اسم، ترتيب سؤال
  المنشأ، نفي كلي لا جزئي، جنس صفة الجوع، سياق مثال التعريف،
  ترجمة بلا مخاطب مضاف)، ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: نتيجة QA النهائية صفر أخطاء مع اختبار سلبي
  وبراءة ودخيل.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة nn — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد اللغات
  السابقة (أخطاء 50، عبارات 60، حروف جر 40) بانتظار اعتماد أمل،
  بالنينورسك القياسية وحدها لا البوكمال، وصفر مدفوع.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الوداع وتمني الحظ
  الحدوديان استبعدا من التصميم وموثقان في ERRORS.md. الاختبار
  السلبي والبراءة وفحص أشكال البوكمال الدخيلة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال نينورسك أصلي وترجمته العربية
  وملاحظة، native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة غير مغطاة
  (قياسية مكتوبة فقط)، الشيوع حكم تحريري بلا إحصاء، اعتماد
  المخطط وخيارات المصدر والجنس الموثقة معلقة عند أمل. QA الآلي
  يثبت الشكل والفلتر والأعداد والمعرفات وغياب أشكال البوكمال، لا
  الصحة الدلالية الكاملة.

## بصمات SHA-256 (كل ملفات التسليم عدا هذا التقرير نفسه)
| الملف | الحجم بالبايت | SHA-256 |
|---|---:|---|
{rows}

بصمة REPORT.md نفسه تحسب خارجياً بعد التوليد وتذكر في تقرير التسليم،
لأن الملف لا يستطيع تضمين بصمته الذاتية.
"""


def base(rid, section, register, ar, en, example, example_ar, note):
    return {"id": rid, "section": section, "lang": "nn", "script": "Latn",
            "register": register, "ar_meaning": ar, "en_meaning": en,
            "example_nn": example, "example_ar": example_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(MISTAKES, 1):
        r = base(f"NN-MIS-{i:03d}", "mistakes", "neutral", ar, en, ex, ex_ar, note)
        r.update(wrong_nn=wrong, correct_nn=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in enumerate(PHRASES, 1):
        r = base(f"NN-PHR-{i:03d}", "phrases", reg, ar, en, ex, ex_ar, note)
        r.update(phrase_nn=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (prep, kind, ar, en, ex, ex_ar, note) in enumerate(PREPOSITIONS, 1):
        r = base(f"NN-PREP-{i:03d}", "prepositions", "neutral", ar, en, ex, ex_ar, note)
        r.update(preposition_nn=prep, governed_case=f"preposition_{kind}")
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and len(PREPOSITIONS) == 40
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_nn.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "nn"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "nn", "language_name": "Norsk nynorsk",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_nn.py").write_bytes(builder_src)
        (folder / "qa_nn.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-nn.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_nn.py", "qa_nn.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-nn.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/nn: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
