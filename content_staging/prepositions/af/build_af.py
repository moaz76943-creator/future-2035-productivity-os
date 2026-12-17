#!/usr/bin/env python3
"""Builder for af (Afrikaans) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw counts
(50/60/40), awaiting Amal's approval; not claimed to be her schema.
Standard Afrikaans only, Latin script (Latn). Afrikaans is not Dutch:
verbs do not conjugate for person (ek/jy/hy/ons praat), the only
common irregular present forms are is/was, het, sal/sou, kan/kon,
wil/wou, moet/moes and weet. Negation is double (nie ... nie) with
the second nie at the end of the clause. Main clauses are verb-second
(Vandag werk ek), subordinate clauses verb-final (dat hy siek is).
Perfect: het + ge-participle at the end (gelees, geskryf); verbs with
be-/ge-/er-/her-/ont-/ver- take no ge- (begin, verkoop). Separable
verbs split (ek staan vroeg op, opgestaan). Modals and sal send the
infinitive to the end; om ... te + infinitive; progressive besig om
te / aan die + infinitive. Possession with se (Jan se boek) and
my/jou/sy/haar/ons/julle/hulle; object pronouns my/jou/hom/haar;
formal you is u. Articles die and 'n; attributive adjectives often
take -e (die vriendelike man, 'n goeie boek, die ou huis, die nuwe
boek, die hoë berg). Plurals in -e/-s (boeke, tafels, kinders),
diminutives in -ie/-tjie/-pie (boekie, huisie). No nominal case is
governed by prepositions, so governed_case carries the construction
type (preposition_simple / preposition_compound), declared here
rather than inventing case government. The common congratulation
built on the geluk root is excluded by design under the filter;
Mooi so is used instead. Run from anywhere: python3 build_af.py
regenerates all three af deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Ek praat nie Afrikaans.", "Ek praat nie Afrikaans nie.",
  "double_negation",
  "أنا لا أتكلم الأفريكانية", "I do not speak Afrikaans.",
  "Ek praat nie Afrikaans nie, maar ek leer dit elke dag.",
  "أنا لا أتكلم الأفريكانية، لكني أتعلمها كل يوم.",
  "النفي في الأفريكانية مزدوج غالباً، وتأتي الأداة الثانية في آخر الجملة."),
 ("Ek kan nie swem.", "Ek kan nie swem nie.",
  "double_negation_modal",
  "أنا لا أستطيع السباحة", "I cannot swim.",
  "Ek kan nie swem nie, maar ek kan goed hardloop.",
  "أنا لا أستطيع السباحة، لكني أستطيع الجري جيداً.",
  "حتى مع الفعل المساعد يبقى النفي مزدوجاً وآخر الجملة للأداة الثانية."),
 ("Hy praats Afrikaans.", "Hy praat Afrikaans.",
  "no_conjugation",
  "هو يتكلم الأفريكانية", "He speaks Afrikaans.",
  "Hy praat Afrikaans by die huis en by die werk.",
  "هو يتكلم الأفريكانية في البيت وفي العمل.",
  "الفعل لا يتصرف بحسب الفاعل، فالصيغة واحدة للجميع."),
 ("Ons werke elke dag.", "Ons werk elke dag.",
  "no_conjugation_plural",
  "نحن نعمل كل يوم", "We work every day.",
  "Ons werk elke dag in die tuin.",
  "نحن نعمل كل يوم في الحديقة.",
  "لا توجد نهاية خاصة بالجمع في الفعل كما في الهولندية."),
 ("Vandag ek werk by die huis.", "Vandag werk ek by die huis.",
  "inversion_after_adverbial",
  "اليوم أعمل في البيت", "Today I work at home.",
  "Vandag werk ek by die huis, nie by die kantoor nie.",
  "اليوم أعمل في البيت، لا في المكتب.",
  "إذا بدأت الجملة بظرف زمان جاء الفعل قبل الفاعل."),
 ("Môre ek gaan skool toe.", "Môre gaan ek skool toe.",
  "inversion_future",
  "غداً أذهب إلى المدرسة", "Tomorrow I go to school.",
  "Môre gaan ek vroeg skool toe.",
  "غداً أذهب إلى المدرسة مبكراً.",
  "تقديم ظرف الزمان يقلب ترتيب الفاعل والفعل، وكلمة الاتجاه في الآخر."),
 ("Gister ek is by die huis.", "Gister was ek by die huis.",
  "was_past_copula",
  "أمس كنت في البيت", "Yesterday I was at home.",
  "Gister was ek by die huis en ek het gelees.",
  "أمس كنت في البيت وقرأت.",
  "ماضي فعل الكون صيغة خاصة، ومع تقديم الظرف يتقدم الفعل على الفاعل."),
 ("Ek het honger.", "Ek is honger.",
  "is_not_het_hunger",
  "أنا جائع", "I am hungry.",
  "Ek is honger en ek wil nou eet.",
  "أنا جائع وأريد أن آكل الآن.",
  "الجوع والعطش والتعب بالصيغة القياسية الحديثة مع فعل الكون لا فعل الملكية."),
 ("Ek het die boek lees.", "Ek het die boek gelees.",
  "participle_ge",
  "قرأت الكتاب", "I read the book.",
  "Ek het die boek gister gelees.",
  "قرأت الكتاب أمس.",
  "اسم المفعول في الماضي التام يبدأ ببادئة خاصة ويأتي في آخر الجملة."),
 ("Ek het die brief skryf.", "Ek het die brief geskryf.",
  "participle_ge_write",
  "كتبت الرسالة", "I wrote the letter.",
  "Ek het die brief vanoggend geskryf.",
  "كتبت الرسالة هذا الصباح.",
  "فعل الكتابة يأخذ البادئة نفسها في اسم المفعول."),
 ("Ek het die huis geverkoop.", "Ek het die huis verkoop.",
  "no_ge_ver_prefix",
  "بعت البيت", "I sold the house.",
  "Ek het die ou huis verlede jaar verkoop.",
  "بعت البيت القديم في العام الماضي.",
  "الأفعال التي تبدأ ببادئة غير منبورة لا تأخذ بادئة اسم المفعول."),
 ("Ek het vroeg gebegin.", "Ek het vroeg begin.",
  "no_ge_be_prefix",
  "بدأت مبكراً", "I started early.",
  "Ons het vroeg met die werk begin.",
  "بدأنا العمل مبكراً.",
  "فعل البدء من الأفعال التي لا تأخذ بادئة اسم المفعول."),
 ("Ek opstaan vroeg.", "Ek staan vroeg op.",
  "separable_verb",
  "أستيقظ مبكراً", "I get up early.",
  "Ek staan elke dag vroeg op.",
  "أستيقظ كل يوم مبكراً.",
  "الفعل المنفصل ينقسم في الجملة الرئيسة وتذهب أداته إلى الآخر."),
 ("Ek het vroeg geopstaan.", "Ek het vroeg opgestaan.",
  "separable_participle",
  "استيقظت مبكراً", "I got up early.",
  "Ek het vandag vroeg opgestaan.",
  "استيقظت اليوم مبكراً.",
  "في اسم المفعول تدخل البادئة بين أداة الفعل المنفصل وجذره."),
 ("Ek maak toe die deur.", "Ek maak die deur toe.",
  "separable_door",
  "أغلق الباب", "I close the door.",
  "Ek maak die deur toe as dit koud is.",
  "أغلق الباب عندما يكون الجو بارداً.",
  "أداة الفعل المنفصل تأتي بعد المفعول به في آخر الجملة."),
 ("Ek kan praat Afrikaans.", "Ek kan Afrikaans praat.",
  "modal_infinitive_end",
  "أستطيع تكلم الأفريكانية", "I can speak Afrikaans.",
  "Ek kan nou goed Afrikaans praat.",
  "أستطيع الآن تكلم الأفريكانية جيداً.",
  "مع الفعل المساعد يذهب المصدر إلى آخر الجملة."),
 ("Ek wil gaan huis toe.", "Ek wil huis toe gaan.",
  "modal_direction_end",
  "أريد الذهاب إلى البيت", "I want to go home.",
  "Ek wil nou huis toe gaan.",
  "أريد الذهاب إلى البيت الآن.",
  "عبارة الاتجاه قبل المصدر الأخير مع فعل الإرادة."),
 ("Ek sal werk môre.", "Ek sal môre werk.",
  "future_sal_end",
  "سأعمل غداً", "I will work tomorrow.",
  "Ek sal môre in die tuin werk.",
  "سأعمل غداً في الحديقة.",
  "فعل المستقبل يرسل المصدر إلى آخر الجملة ويأتي الظرف قبله."),
 ("Ek dink dat hy is siek.", "Ek dink dat hy siek is.",
  "subordinate_verb_final",
  "أظن أنه مريض", "I think that he is sick.",
  "Ek dink dat hy vandag siek is.",
  "أظن أنه مريض اليوم.",
  "في الجملة التابعة يأتي الفعل في آخرها."),
 ("Omdat ek is moeg, bly ek tuis.", "Omdat ek moeg is, bly ek tuis.",
  "subordinate_omdat",
  "لأني متعب أبقى في البيت", "Because I am tired, I stay home.",
  "Omdat ek moeg is, bly ek vandag tuis.",
  "لأني متعب أبقى اليوم في البيت.",
  "بعد أداة التعليل يذهب الفعل إلى آخر الجملة التابعة."),
 ("Die man wat woon hier is vriendelik.",
  "Die man wat hier woon, is vriendelik.",
  "relative_wat_final",
  "الرجل الذي يسكن هنا ودود", "The man who lives here is friendly.",
  "Die man wat hier woon, is baie vriendelik.",
  "الرجل الذي يسكن هنا ودود جداً.",
  "في جملة الصلة يأتي الفعل بعد الظرف في آخر الجملة التابعة."),
 ("Ek het boek.", "Ek het 'n boek.",
  "indefinite_article",
  "عندي كتاب", "I have a book.",
  "Ek het 'n nuwe boek gekoop.",
  "اشتريت كتاباً جديداً.",
  "أداة النكرة كلمة قصيرة خاصة لا تحذف قبل الاسم المفرد."),
 ("Die kinders speel in tuin.", "Die kinders speel in die tuin.",
  "definite_article",
  "الأطفال يلعبون في الحديقة", "The children play in the garden.",
  "Die kinders speel in die tuin agter die huis.",
  "الأطفال يلعبون في الحديقة خلف البيت.",
  "أداة التعريف واحدة لكل الأسماء ولا تتغير بتغير الجنس أو العدد."),
 ("Die vriendelik man help ons.", "Die vriendelike man help ons.",
  "adjective_e",
  "الرجل الودود يساعدنا", "The friendly man helps us.",
  "Die vriendelike man help ons elke dag.",
  "الرجل الودود يساعدنا كل يوم.",
  "الصفة قبل الاسم تأخذ نهاية خاصة في أكثر الأحوال."),
 ("Ek het 'n goed boek.", "Ek het 'n goeie boek.",
  "adjective_goed",
  "عندي كتاب جيد", "I have a good book.",
  "Ek het 'n goeie boek oor die stad.",
  "عندي كتاب جيد عن المدينة.",
  "صفة الجودة تتغير صورتها قبل الاسم."),
 ("Die oud huis is groot.", "Die ou huis is groot.",
  "adjective_oud",
  "البيت القديم كبير", "The old house is big.",
  "Die ou huis is groot en mooi.",
  "البيت القديم كبير وجميل.",
  "صفة القدم تفقد حرفها الأخير قبل الاسم."),
 ("Ek lees 'n nuut boek.", "Ek lees 'n nuwe boek.",
  "adjective_nuut",
  "أقرأ كتاباً جديداً", "I am reading a new book.",
  "Ek lees 'n nuwe boek oor plante.",
  "أقرأ كتاباً جديداً عن النباتات.",
  "صفة الجدة تتغير صورتها قبل الاسم."),
 ("Die hoog berg is ver.", "Die hoë berg is ver.",
  "adjective_hoog",
  "الجبل العالي بعيد", "The high mountain is far.",
  "Die hoë berg is ver van die stad.",
  "الجبل العالي بعيد عن المدينة.",
  "صفة العلو تأخذ صورة خاصة قبل الاسم."),
 ("Ek het twee boek.", "Ek het twee boeke.",
  "plural_e",
  "عندي كتابان", "I have two books.",
  "Ek het twee boeke op die tafel.",
  "عندي كتابان على الطاولة.",
  "جمع الكتاب بنهاية خاصة بعد العدد أيضاً."),
 ("Daar is baie kind in die park.", "Daar is baie kinders in die park.",
  "plural_kinders",
  "يوجد أطفال كثيرون في الحديقة العامة",
  "There are many children in the park.",
  "Daar is baie kinders in die park vandag.",
  "يوجد أطفال كثيرون في الحديقة العامة اليوم.",
  "جمع الطفل صورة خاصة لا تقاس على جمع الكتاب."),
 ("Die tafelen is nuut.", "Die tafels is nuut.",
  "plural_s_not_en",
  "الطاولات جديدة", "The tables are new.",
  "Die tafels in die kamer is nuut.",
  "الطاولات في الغرفة جديدة.",
  "جمع الطاولة بنهاية قصيرة، ولا توجد نهاية الجمع الهولندية الطويلة."),
 ("Ek het 'n boekjie.", "Ek het 'n boekie.",
  "diminutive_boekie",
  "عندي كتيب صغير", "I have a small book.",
  "Ek het 'n boekie vir die kind gekoop.",
  "اشتريت كتيباً صغيراً للطفل.",
  "تصغير الكتاب بنهاية قصيرة خاصة."),
 ("Jan boek is nuut.", "Jan se boek is nuut.",
  "possessive_se",
  "كتاب يان جديد", "Jan's book is new.",
  "Jan se boek is nuut en interessant.",
  "كتاب يان جديد ومثير للاهتمام.",
  "الملكية بعد الاسم العلم بأداة خاصة بين المالك والمملوك."),
 ("Myne boek is hier.", "My boek is hier.",
  "possessive_my",
  "كتابي هنا", "My book is here.",
  "My boek is hier op die tafel.",
  "كتابي هنا على الطاولة.",
  "ضمير الملكية قبل الاسم صورة، والصورة المستقلة لا تستعمل قبله."),
 ("Ek sien hy.", "Ek sien hom.",
  "object_pronoun_hom",
  "أنا أراه", "I see him.",
  "Ek sien hom elke dag by die skool.",
  "أراه كل يوم عند المدرسة.",
  "ضمير المفعول للمذكر صورة خاصة تختلف عن ضمير الفاعل."),
 ("Ek help sy.", "Ek help haar.",
  "object_pronoun_haar",
  "أنا أساعدها", "I help her.",
  "Ek help haar met die werk.",
  "أساعدها في العمل.",
  "ضمير المفعول للمؤنث صورة خاصة تختلف عن ضمير الفاعل."),
 ("Ek was ek elke oggend.", "Ek was my elke oggend.",
  "reflexive_myself",
  "أغتسل كل صباح", "I wash myself every morning.",
  "Ek was my elke oggend met koue water.",
  "أغتسل كل صباح بماء بارد.",
  "الانعكاسي بصورة ضمير المفعول نفسها، والصورة ذات اللاحقة للتوكيد فقط."),
 ("Hoe gaan dit met jy?", "Hoe gaan dit met jou?",
  "pronoun_after_preposition",
  "كيف حالك؟", "How are you?",
  "Hoe gaan dit met jou vandag?",
  "كيف حالك اليوم؟",
  "بعد حرف الجر تأتي صورة المفعول من ضمير المخاطب لا صورة الفاعل."),
 ("Ek gee die brief na hom.", "Ek gee die brief aan hom.",
  "preposition_aan_give",
  "أعطي الرسالة له", "I give the letter to him.",
  "Ek gee die brief aan hom by die deur.",
  "أعطي الرسالة له عند الباب.",
  "العطاء لشخص بحرف خاص، وحرف الاتجاه للمكان لا للشخص المستلم."),
 ("Ek wag op jou.", "Ek wag vir jou.",
  "preposition_wag_vir",
  "أنا أنتظرك", "I am waiting for you.",
  "Ek wag vir jou by die stasie.",
  "أنتظرك عند المحطة.",
  "فعل الانتظار يأخذ حرفاً خاصاً لا حرف السطح."),
 ("Ek hou koffie.", "Ek hou van koffie.",
  "hou_van",
  "أنا أحب القهوة", "I like coffee.",
  "Ek hou van koffie in die oggend.",
  "أحب القهوة في الصباح.",
  "فعل المحبة يحتاج حرفاً بعده قبل الشيء المحبوب."),
 ("Ek kyk die prent.", "Ek kyk na die prent.",
  "kyk_na",
  "أنظر إلى الصورة", "I look at the picture.",
  "Ek kyk na die prent teen die muur.",
  "أنظر إلى الصورة على الجدار.",
  "فعل النظر يأخذ حرف الاتجاه قبل المنظور إليه."),
 ("Ek luister die onderwyser.", "Ek luister na die onderwyser.",
  "luister_na",
  "أستمع إلى المعلم", "I listen to the teacher.",
  "Ek luister na die onderwyser in die klas.",
  "أستمع إلى المعلم في الصف.",
  "فعل الاستماع يأخذ حرف الاتجاه قبل المستمع إليه."),
 ("Ek dink op my werk elke dag.", "Ek dink aan my werk elke dag.",
  "dink_aan",
  "أفكر في عملي كل يوم", "I think of my work every day.",
  "Ek dink aan my werk as ek huis toe gaan.",
  "أفكر في عملي عندما أذهب إلى البيت.",
  "ما يخطر بالبال بحرف خاص، وحرف الموضوع للتأمل المطول صيغة صحيحة بمعنى آخر."),
 ("Hy is meer groot as ek.", "Hy is groter as ek.",
  "comparative_er",
  "هو أكبر مني", "He is bigger than me.",
  "Hy is groter as ek, maar jonger.",
  "هو أكبر مني حجماً، لكنه أصغر سناً.",
  "المقارنة بنهاية تلحق الصفة، وكلمة المقارنة بعدها خاصة."),
 ("Dit is die mees groot huis.", "Dit is die grootste huis.",
  "superlative_ste",
  "هذا أكبر بيت", "This is the biggest house.",
  "Dit is die grootste huis in die straat.",
  "هذا أكبر بيت في الشارع.",
  "صيغة الأفعل بنهاية تلحق الصفة مع أداة التعريف."),
 ("Ek het baie boeke as jy.", "Ek het meer boeke as jy.",
  "meer_as",
  "عندي كتب أكثر منك", "I have more books than you.",
  "Ek het meer boeke as jy op die rak.",
  "عندي كتب أكثر منك على الرف.",
  "كلمة الكثرة في المقارنة صورة خاصة قبل الاسم."),
 ("Ek leer om praat Afrikaans.", "Ek leer om Afrikaans te praat.",
  "om_te_infinitive",
  "أتعلم تكلم الأفريكانية", "I am learning to speak Afrikaans.",
  "Ek leer om Afrikaans te praat by die skool.",
  "أتعلم تكلم الأفريكانية في المدرسة.",
  "تركيب الغاية يضع المفعول قبل أداة المصدر والفعل في الآخر."),
 ("Ek is lees 'n boek.", "Ek is besig om 'n boek te lees.",
  "progressive_besig",
  "أنا أقرأ كتاباً الآن", "I am reading a book now.",
  "Ek is besig om 'n boek te lees, wag 'n bietjie.",
  "أنا أقرأ كتاباً الآن، انتظر قليلاً.",
  "الاستمرار بتركيب الانشغال مع المصدر في آخر الجملة."),
 ("Ek het nie nog geëet nie.", "Ek het nog nie geëet nie.",
  "nog_nie_not_yet",
  "لم آكل بعد", "I have not eaten yet.",
  "Ek het nog nie geëet nie, ek is honger.",
  "لم آكل بعد، أنا جائع.",
  "كلمة بعد تأتي قبل أداة النفي الأولى في تركيب لم بعد."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Hallo!", "greeting", "neutral",
  "مرحباً!", "Hello!",
  "Hallo! Hoe gaan dit met jou?",
  "مرحباً! كيف حالك؟",
  "تحية عامة في كل وقت."),
 ("Goeiemôre!", "greeting", "neutral",
  "صباح الخير!", "Good morning!",
  "Goeiemôre! Het jy goed geslaap?",
  "صباح الخير! هل نمت جيداً؟",
  "تحية الصباح حتى قرب الظهر."),
 ("Goeiemiddag!", "greeting", "neutral",
  "طاب بعد ظهرك!", "Good afternoon!",
  "Goeiemiddag! Welkom by ons huis.",
  "طاب بعد ظهرك! أهلاً بك في بيتنا.",
  "تحية ما بعد الظهر."),
 ("Goeienaand!", "greeting", "neutral",
  "مساء الخير!", "Good evening!",
  "Goeienaand! Kom sit hier by ons.",
  "مساء الخير! تعال اجلس هنا عندنا.",
  "تحية المساء عند اللقاء."),
 ("Hoe gaan dit?", "greeting", "neutral",
  "كيف الحال؟", "How are you?",
  "Hoe gaan dit? Dit gaan goed met my.",
  "كيف الحال؟ أنا بخير.",
  "سؤال عام عن الحال."),
 ("Goed, dankie.", "response", "neutral",
  "بخير، شكراً.", "Fine, thank you.",
  "Goed, dankie. En met jou?",
  "بخير، شكراً. وأنت؟",
  "جواب قصير عن سؤال الحال مع الشكر."),
 ("En met jou?", "response", "neutral",
  "وأنت؟", "And you?",
  "Dit gaan goed met my. En met jou?",
  "أنا بخير. وأنت؟",
  "رد السؤال على المخاطب القريب."),
 ("Wat is jou naam?", "introduction", "neutral",
  "ما اسمك؟", "What is your name?",
  "Wat is jou naam? My naam is Sara.",
  "ما اسمك؟ اسمي سارة.",
  "سؤال الاسم عند التعارف."),
 ("My naam is Sara.", "introduction", "neutral",
  "اسمي سارة.", "My name is Sara.",
  "My naam is Sara en ek woon in die stad.",
  "اسمي سارة وأسكن في المدينة.",
  "تقديم النفس بالاسم."),
 ("Aangename kennis.", "introduction", "formal",
  "سعيد بمعرفتك.", "Pleased to meet you.",
  "Aangename kennis. Welkom hier.",
  "سعيد بمعرفتك. أهلاً بك هنا.",
  "عبارة تعارف مهذبة عند أول لقاء."),
 ("Waar kom jy vandaan?", "introduction", "neutral",
  "من أين أنت؟", "Where do you come from?",
  "Waar kom jy vandaan? Ek kom van die suide.",
  "من أين أنت؟ أنا من الجنوب.",
  "سؤال عن بلد المنشأ أو جهته."),
 ("Ek kom van Suid-Afrika.", "introduction", "neutral",
  "أنا من جنوب أفريقيا.", "I come from South Africa.",
  "Ek kom van Suid-Afrika en ek praat Afrikaans.",
  "أنا من جنوب أفريقيا وأتكلم الأفريكانية.",
  "ذكر بلد المنشأ بحرف المنشأ."),
 ("Waar woon jy?", "introduction", "neutral",
  "أين تسكن؟", "Where do you live?",
  "Waar woon jy? Ek woon naby die skool.",
  "أين تسكن؟ أسكن قرب المدرسة.",
  "سؤال عن مكان السكن."),
 ("Ek woon in die stad.", "introduction", "neutral",
  "أسكن في المدينة.", "I live in the city.",
  "Ek woon in die stad, naby my werk.",
  "أسكن في المدينة، قرب عملي.",
  "ذكر السكن في المدينة بحرف المكان الداخلي."),
 ("Dankie.", "courtesy", "neutral",
  "شكراً.", "Thank you.",
  "Dankie vir jou hulp.",
  "شكراً على مساعدتك.",
  "كلمة الشكر الأساسية."),
 ("Baie dankie.", "courtesy", "neutral",
  "شكراً جزيلاً.", "Thank you very much.",
  "Baie dankie vir die boek.",
  "شكراً جزيلاً على الكتاب.",
  "شكر أقوى بكلمة الكثرة قبل كلمة الشكر."),
 ("Asseblief.", "courtesy", "neutral",
  "من فضلك.", "Please.",
  "Gee my die boek asseblief.",
  "أعطني الكتاب من فضلك.",
  "كلمة الطلب المهذب، وتقال أيضاً عند تقديم شيء."),
 ("Verskoon my.", "courtesy", "formal",
  "عذراً.", "Excuse me.",
  "Verskoon my, waar is die stasie?",
  "عذراً، أين المحطة؟",
  "عبارة مهذبة لبدء سؤال أو طلب مرور."),
 ("Jammer.", "courtesy", "neutral",
  "آسف.", "Sorry.",
  "Jammer, ek is laat vandag.",
  "آسف، أنا متأخر اليوم.",
  "كلمة الاعتذار القصيرة."),
 ("Dis reg, dankie.", "courtesy", "neutral",
  "لا بأس، شكراً.", "That is all right, thank you.",
  "Dis reg, dankie. Ek het alles.",
  "لا بأس، شكراً. عندي كل شيء.",
  "جواب مهذب عند رفض عرض بلطف."),
 ("Totsiens!", "farewell", "neutral",
  "إلى اللقاء!", "Goodbye!",
  "Totsiens! Sien jou môre.",
  "إلى اللقاء! أراك غداً.",
  "وداع عام عند الانصراف."),
 ("Sien jou later!", "farewell", "informal",
  "أراك لاحقاً!", "See you later!",
  "Sien jou later by die huis!",
  "أراك لاحقاً في البيت!",
  "وداع الأصدقاء عند لقاء قريب متوقع."),
 ("Sien jou môre!", "farewell", "neutral",
  "أراك غداً!", "See you tomorrow!",
  "Sien jou môre by die skool!",
  "أراك غداً في المدرسة!",
  "وداع مع تحديد اللقاء في الغد."),
 ("Lekker dag!", "farewell", "neutral",
  "يوماً سعيداً!", "Have a nice day!",
  "Lekker dag! Werk lekker vandag.",
  "يوماً سعيداً! عملاً طيباً اليوم.",
  "تمني يوم طيب عند الوداع."),
 ("Sterkte met die werk!", "encouragement", "neutral",
  "بالتوفيق في العمل!", "All the best with the work!",
  "Sterkte met die werk vandag!",
  "بالتوفيق في العمل اليوم!",
  "عبارة تشجيع قبل عمل صعب."),
 ("Mooi so!", "encouragement", "neutral",
  "أحسنت!", "Well done!",
  "Mooi so! Jy het goed gewerk.",
  "أحسنت! لقد عملت جيداً.",
  "ثناء قصير على عمل حسن."),
 ("Hoeveel kos dit?", "shopping", "neutral",
  "كم ثمن هذا؟", "How much does this cost?",
  "Hoeveel kos dit? Dit kos tien rand.",
  "كم ثمن هذا؟ ثمنه عشرة راند.",
  "سؤال الثمن في السوق أو المتجر."),
 ("Dit is te duur.", "shopping", "neutral",
  "هذا غالٍ جداً.", "This is too expensive.",
  "Dit is te duur vir my.",
  "هذا غالٍ جداً بالنسبة إلي.",
  "اعتراض على الثمن المرتفع."),
 ("Ek soek 'n boek.", "shopping", "neutral",
  "أبحث عن كتاب.", "I am looking for a book.",
  "Ek soek 'n boek oor diere.",
  "أبحث عن كتاب عن الحيوانات.",
  "طلب شيء في متجر أو مكتبة."),
 ("Kan jy my help?", "help", "neutral",
  "هل تستطيع مساعدتي؟", "Can you help me?",
  "Kan jy my help met hierdie tas?",
  "هل تستطيع مساعدتي في هذه الحقيبة؟",
  "طلب مساعدة بصيغة القدرة."),
 ("Ek verstaan nie.", "communication", "neutral",
  "أنا لا أفهم.", "I do not understand.",
  "Ek verstaan nie. Praat stadig, asseblief.",
  "أنا لا أفهم. تكلم ببطء من فضلك.",
  "إعلان عدم الفهم بنفي مفرد في آخر الجملة القصيرة."),
 ("Praat stadig, asseblief.", "communication", "neutral",
  "تكلم ببطء من فضلك.", "Speak slowly, please.",
  "Praat stadig, asseblief. Ek leer nog.",
  "تكلم ببطء من فضلك. ما زلت أتعلم.",
  "طلب الإبطاء في الكلام."),
 ("Kan jy dit herhaal?", "communication", "neutral",
  "هل تستطيع تكرار ذلك؟", "Can you repeat that?",
  "Kan jy dit herhaal, asseblief?",
  "هل تستطيع تكرار ذلك من فضلك؟",
  "طلب إعادة الكلام."),
 ("Wat beteken dit?", "communication", "neutral",
  "ما معنى هذا؟", "What does this mean?",
  "Wat beteken dit in Arabies?",
  "ما معنى هذا بالعربية؟",
  "سؤال عن معنى كلمة أو عبارة."),
 ("Hoe sê jy dit in Afrikaans?", "communication", "neutral",
  "كيف تقول هذا بالأفريكانية؟", "How do you say this in Afrikaans?",
  "Hoe sê jy dit in Afrikaans? Ek wil leer.",
  "كيف تقول هذا بالأفريكانية؟ أريد أن أتعلم.",
  "سؤال عن المقابل في اللغة."),
 ("Ek leer Afrikaans.", "communication", "neutral",
  "أنا أتعلم الأفريكانية.", "I am learning Afrikaans.",
  "Ek leer Afrikaans elke dag.",
  "أتعلم الأفريكانية كل يوم.",
  "ذكر تعلم اللغة."),
 ("Waar is die stasie?", "directions", "neutral",
  "أين المحطة؟", "Where is the station?",
  "Waar is die stasie? Dit is naby.",
  "أين المحطة؟ إنها قريبة.",
  "سؤال عن مكان المحطة."),
 ("Hoe kom ek by die mark?", "directions", "neutral",
  "كيف أصل إلى السوق؟", "How do I get to the market?",
  "Hoe kom ek by die mark? Gaan reguit aan.",
  "كيف أصل إلى السوق؟ امضِ مستقيماً.",
  "سؤال عن طريق الوصول."),
 ("Gaan reguit aan.", "directions", "neutral",
  "امضِ مستقيماً.", "Go straight ahead.",
  "Gaan reguit aan tot by die brug.",
  "امضِ مستقيماً حتى الجسر.",
  "إرشاد طريق بالمضي المستقيم."),
 ("Draai links.", "directions", "neutral",
  "انعطف يساراً.", "Turn left.",
  "Draai links by die hoek.",
  "انعطف يساراً عند الزاوية.",
  "إرشاد طريق بالانعطاف يساراً."),
 ("Draai regs.", "directions", "neutral",
  "انعطف يميناً.", "Turn right.",
  "Draai regs by die skool.",
  "انعطف يميناً عند المدرسة.",
  "إرشاد طريق بالانعطاف يميناً."),
 ("Dit is naby.", "directions", "neutral",
  "هذا قريب.", "It is near.",
  "Dit is naby, net om die hoek.",
  "هذا قريب، حول الزاوية مباشرة.",
  "وصف قرب المكان."),
 ("Dit is ver.", "directions", "neutral",
  "هذا بعيد.", "It is far.",
  "Dit is ver van hier af.",
  "هذا بعيد عن هنا.",
  "وصف بعد المكان."),
 ("Hoe laat is dit?", "time", "neutral",
  "كم الساعة؟", "What time is it?",
  "Hoe laat is dit? Dit is drie-uur.",
  "كم الساعة؟ إنها الثالثة.",
  "سؤال عن الوقت."),
 ("Dit is drie-uur.", "time", "neutral",
  "إنها الثالثة.", "It is three o'clock.",
  "Dit is drie-uur en ons gaan huis toe.",
  "إنها الثالثة ونذهب إلى البيت.",
  "ذكر الساعة الثالثة."),
 ("Dit is warm vandag.", "weather", "neutral",
  "الجو حار اليوم.", "It is warm today.",
  "Dit is warm vandag, dra 'n hoed.",
  "الجو حار اليوم، البس قبعة.",
  "وصف حرارة اليوم."),
 ("Dit reën vandag.", "weather", "neutral",
  "إنها تمطر اليوم.", "It is raining today.",
  "Dit reën vandag, neem 'n sambreel.",
  "إنها تمطر اليوم، خذ مظلة.",
  "وصف مطر اليوم بفعل خاص."),
 ("Ek is honger.", "needs", "neutral",
  "أنا جائع.", "I am hungry.",
  "Ek is honger en ek wil eet.",
  "أنا جائع وأريد أن آكل.",
  "ذكر الجوع مع فعل الكون."),
 ("Ek is dors.", "needs", "neutral",
  "أنا عطشان.", "I am thirsty.",
  "Ek is dors, gee my water asseblief.",
  "أنا عطشان، أعطني ماءً من فضلك.",
  "ذكر العطش مع فعل الكون."),
 ("Ek is moeg.", "needs", "neutral",
  "أنا متعب.", "I am tired.",
  "Ek is moeg en ek gaan slaap.",
  "أنا متعب وسأنام.",
  "ذكر التعب مع فعل الكون."),
 ("Ek voel siek.", "health", "neutral",
  "أشعر بالمرض.", "I feel sick.",
  "Ek voel siek vandag en bly tuis.",
  "أشعر بالمرض اليوم وأبقى في البيت.",
  "وصف الشعور بالمرض."),
 ("Ek het 'n dokter nodig.", "health", "neutral",
  "أحتاج إلى طبيب.", "I need a doctor.",
  "Ek het 'n dokter nodig, ek voel siek.",
  "أحتاج إلى طبيب، أشعر بالمرض.",
  "طلب طبيب بتركيب الحاجة."),
 ("Wag 'n bietjie.", "daily", "neutral",
  "انتظر قليلاً.", "Wait a bit.",
  "Wag 'n bietjie, ek kom nou.",
  "انتظر قليلاً، أنا قادم الآن.",
  "طلب انتظار قصير."),
 ("Kom hier, asseblief.", "daily", "neutral",
  "تعال هنا من فضلك.", "Come here, please.",
  "Kom hier, asseblief, en kyk na dit.",
  "تعال هنا من فضلك وانظر إلى هذا.",
  "دعوة إلى الاقتراب."),
 ("Sit hier, asseblief.", "daily", "neutral",
  "اجلس هنا من فضلك.", "Sit here, please.",
  "Sit hier, asseblief, by die tafel.",
  "اجلس هنا من فضلك عند الطاولة.",
  "دعوة إلى الجلوس."),
 ("Maak die deur oop, asseblief.", "daily", "neutral",
  "افتح الباب من فضلك.", "Open the door, please.",
  "Maak die deur oop, asseblief, dit is warm.",
  "افتح الباب من فضلك، الجو حار.",
  "طلب فتح الباب بفعل منفصل."),
 ("Maak die venster toe, asseblief.", "daily", "neutral",
  "أغلق النافذة من فضلك.", "Close the window, please.",
  "Maak die venster toe, asseblief, dit is koud.",
  "أغلق النافذة من فضلك، الجو بارد.",
  "طلب إغلاق النافذة بفعل منفصل."),
 ("Ek hou van hierdie boek.", "opinion", "neutral",
  "أحب هذا الكتاب.", "I like this book.",
  "Ek hou van hierdie boek oor die see.",
  "أحب هذا الكتاب عن البحر.",
  "إبداء محبة كتاب معين."),
 ("Dit is 'n goeie idee.", "opinion", "neutral",
  "هذه فكرة جيدة.", "This is a good idea.",
  "Dit is 'n goeie idee, ons doen dit môre.",
  "هذه فكرة جيدة، نفعلها غداً.",
  "ثناء على فكرة."),
 ("Ek kom nou.", "daily", "neutral",
  "أنا قادم الآن.", "I am coming now.",
  "Ek kom nou, wag by die deur.",
  "أنا قادم الآن، انتظر عند الباب.",
  "إعلان القدوم الفوري."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("in", "preposition_simple",
  "في", "in",
  "Die boek is in die tas.",
  "الكتاب في الحقيبة.",
  "حرف المكان الداخلي والزمان العام."),
 ("op", "preposition_simple",
  "على", "on",
  "Die boek lê op die tafel.",
  "الكتاب على الطاولة.",
  "حرف السطح الذي يستقر عليه الشيء."),
 ("by", "preposition_simple",
  "عند / قرب", "at, near",
  "Ek wag by die deur.",
  "أنتظر عند الباب.",
  "حرف القرب من مكان أو شخص."),
 ("na", "preposition_simple",
  "إلى", "to",
  "Ek gaan na die mark.",
  "أذهب إلى السوق.",
  "حرف اتجاه الحركة إلى مكان."),
 ("van", "preposition_simple",
  "من / عن", "from, of",
  "Ek kom van die skool af.",
  "آتي من المدرسة.",
  "حرف المنشأ والابتعاد، ويأتي معه حرف الإبعاد في آخر العبارة غالباً."),
 ("vir", "preposition_simple",
  "لأجل / لِـ", "for",
  "Hierdie boek is vir jou.",
  "هذا الكتاب لك.",
  "حرف الغاية والمستفيد."),
 ("met", "preposition_simple",
  "مع / بواسطة", "with",
  "Ek praat met my vriend.",
  "أتكلم مع صديقي.",
  "حرف المصاحبة والوسيلة."),
 ("sonder", "preposition_simple",
  "بدون", "without",
  "Ek gaan sonder my tas.",
  "أذهب بدون حقيبتي.",
  "حرف الخلو من الشيء."),
 ("oor", "preposition_simple",
  "عن / فوق", "about, over",
  "Ons praat oor die werk.",
  "نتكلم عن العمل.",
  "حرف الموضوع، ويستعمل أيضاً لمعنى العبور فوق شيء."),
 ("onder", "preposition_simple",
  "تحت", "under",
  "Die kat slaap onder die tafel.",
  "القطة تنام تحت الطاولة.",
  "حرف المكان الأسفل."),
 ("tussen", "preposition_simple",
  "بين", "between",
  "Die huis is tussen die bome.",
  "البيت بين الأشجار.",
  "حرف المكان الوسط بين شيئين."),
 ("agter", "preposition_simple",
  "خلف", "behind",
  "Die tuin is agter die huis.",
  "الحديقة خلف البيت.",
  "حرف المكان الخلفي."),
 ("voor", "preposition_simple",
  "أمام / قبل", "in front of, before",
  "Die boom staan voor die huis.",
  "الشجرة أمام البيت.",
  "حرف المكان الأمامي، ويستعمل قبل الوقت أيضاً."),
 ("langs", "preposition_simple",
  "بجانب / على طول", "beside, along",
  "Ons loop langs die rivier.",
  "نمشي بجانب النهر.",
  "حرف الجانب والامتداد على طول شيء."),
 ("deur", "preposition_simple",
  "عبر / بواسطة", "through, by",
  "Ons loop deur die park.",
  "نمشي عبر الحديقة العامة.",
  "حرف العبور من داخل مكان."),
 ("teen", "preposition_simple",
  "ضد / على جدار", "against",
  "Die prent hang teen die muur.",
  "الصورة معلقة على الجدار.",
  "حرف الملاصقة العمودية والمقابلة."),
 ("tot", "preposition_simple",
  "حتى", "until, to",
  "Ons werk tot vyfuur.",
  "نعمل حتى الخامسة.",
  "حرف نهاية الزمان أو المكان."),
 ("uit", "preposition_simple",
  "من داخل / خارجاً من", "out of",
  "Hy kom uit die kamer.",
  "هو يخرج من الغرفة.",
  "حرف الخروج من مكان مغلق."),
 ("om", "preposition_simple",
  "حول / في الساعة", "around, at (time)",
  "Die kinders speel om die boom.",
  "الأطفال يلعبون حول الشجرة.",
  "حرف الإحاطة، ويستعمل مع الساعة أيضاً."),
 ("bo", "preposition_simple",
  "فوق", "above",
  "Die lamp hang bo die tafel.",
  "المصباح معلق فوق الطاولة.",
  "حرف المكان الأعلى دون ملامسة غالباً."),
 ("binne", "preposition_simple",
  "داخل", "inside",
  "Die kinders is binne die huis.",
  "الأطفال داخل البيت.",
  "حرف الداخل الصريح."),
 ("buite", "preposition_simple",
  "خارج", "outside",
  "Die hond slaap buite die huis.",
  "الكلب ينام خارج البيت.",
  "حرف الخارج الصريح."),
 ("naby", "preposition_simple",
  "قرب", "near",
  "Ek woon naby die skool.",
  "أسكن قرب المدرسة.",
  "حرف القرب المكاني."),
 ("rondom", "preposition_simple",
  "حول", "around",
  "Daar is bome rondom die huis.",
  "توجد أشجار حول البيت.",
  "حرف الإحاطة الكاملة بالمكان."),
 ("tydens", "preposition_simple",
  "أثناء", "during",
  "Ons eet tydens die pouse.",
  "نأكل أثناء الاستراحة.",
  "حرف زمان الحدث المصاحب."),
 ("volgens", "preposition_simple",
  "بحسب / وفقاً لِـ", "according to",
  "Volgens die onderwyser is die werk klaar.",
  "بحسب المعلم العمل منجز.",
  "حرف المصدر الذي ينقل عنه الحكم."),
 ("weens", "preposition_simple",
  "بسبب", "because of",
  "Die pad is toe weens die reën.",
  "الطريق مغلق بسبب المطر.",
  "حرف السبب قبل الاسم."),
 ("behalwe", "preposition_simple",
  "ما عدا / إلا", "except",
  "Almal is hier behalwe Jan.",
  "الجميع هنا ما عدا يان.",
  "حرف الاستثناء."),
 ("aan", "preposition_simple",
  "إلى شخص / على", "to (a person), on",
  "Ek gee die boek aan my vriend.",
  "أعطي الكتاب لصديقي.",
  "حرف المستلم في العطاء، ويستعمل للتعليق على شيء أيضاً."),
 ("sedert", "preposition_simple",
  "منذ", "since",
  "Ek woon sedert verlede jaar hier.",
  "أسكن هنا منذ العام الماضي.",
  "حرف بداية الزمان المستمر."),
 ("per", "preposition_simple",
  "بواسطة / لكل", "by, per",
  "Ons ry per bus na die stad.",
  "نسافر بالحافلة إلى المدينة.",
  "حرف وسيلة النقل والتوزيع."),
 ("in plaas van", "preposition_compound",
  "بدلاً من", "instead of",
  "Ek drink water in plaas van tee.",
  "أشرب الماء بدلاً من الشاي.",
  "عبارة الاستبدال المركبة."),
 ("ten spyte van", "preposition_compound",
  "رغم", "in spite of",
  "Ons werk ten spyte van die reën.",
  "نعمل رغم المطر.",
  "عبارة المقابلة المركبة."),
 ("ver van", "preposition_compound",
  "بعيداً عن", "far from",
  "Die plaas is ver van die stad.",
  "المزرعة بعيدة عن المدينة.",
  "عبارة البعد المركبة."),
 ("bo-op", "preposition_compound",
  "فوق سطح", "on top of",
  "Die boek lê bo-op die rak.",
  "الكتاب فوق الرف.",
  "عبارة السطح الأعلى المركبة بواصلة."),
 ("aan die kant van", "preposition_compound",
  "بجانب", "beside",
  "Die boom staan aan die kant van die pad.",
  "الشجرة بجانب الطريق.",
  "عبارة الجانب المركبة."),
 ("in die middel van", "preposition_compound",
  "في وسط", "in the middle of",
  "Die tafel staan in die middel van die kamer.",
  "الطاولة في وسط الغرفة.",
  "عبارة الوسط المركبة."),
 ("aan die einde van", "preposition_compound",
  "في نهاية", "at the end of",
  "Ons rus aan die einde van die dag.",
  "نستريح في نهاية اليوم.",
  "عبارة النهاية المركبة."),
 ("aan die begin van", "preposition_compound",
  "في بداية", "at the beginning of",
  "Ons werk aan die begin van die week.",
  "نعمل في بداية الأسبوع.",
  "عبارة البداية المركبة."),
 ("op pad na", "preposition_compound",
  "في الطريق إلى", "on the way to",
  "Ek is op pad na die huis.",
  "أنا في الطريق إلى البيت.",
  "عبارة الاتجاه المركبة."),
]

SCHEMA = """# Schema v1 — af mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw counts
(mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for af: Afrikaans (standard), Latin script (Latn). Afrikaans
is not Dutch. Verbs do not conjugate for person (ek/jy/hy/sy/ons/
julle/hulle praat); common irregular present forms are is/was,
het, sal/sou, kan/kon, wil/wou, moet/moes, mag and weet. Negation
is double (nie ... nie), the second nie closing the clause; nog
nie = not yet. Main clauses are verb-second, so a fronted adverbial
inverts subject and verb (Vandag werk ek; Môre gaan ek skool toe);
subordinate clauses (dat, omdat, wat) are verb-final. Perfect het
+ ge-participle clause-finally (gelees, geskryf); be-/ge-/er-/her-/
ont-/ver- verbs take no ge- (begin, verkoop). Separable verbs split
in main clauses (ek staan vroeg op; ek maak die deur toe) and take
ge- inside the participle (opgestaan). Modals and sal send the
infinitive to the end (ek kan Afrikaans praat; ek sal môre werk);
om ... te + infinitive (om Afrikaans te praat); progressive besig
om te / aan die + infinitive. Hunger, thirst and tiredness take is,
not het (ek is honger). Articles die (definite, invariant) and 'n
(indefinite). Attributive adjectives often take -e, with changed
forms goed/goeie, oud/ou, nuut/nuwe, hoog/hoë, laag/lae, lank/lang,
jonk/jong; comparison -er ... as, superlative die -ste; meer for
more with nouns. Plurals -e/-s (boeke, tafels, kinders, mense);
diminutives -ie/-tjie/-pie/-kie (boekie, huisie, boompie).
Possession: se after a name (Jan se boek), my/jou/sy/haar/ons/
julle/hulle before a noun; object pronouns my/jou/hom/haar/ons/
julle/hulle; reflexives myself/jouself/homself/haarself; formal
you u. Verb-governed prepositions: hou van, wag vir, kyk na,
luister na, dink aan, gee aan (a person) versus gaan na (a place).

Preposition delta: Afrikaans governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _af suffix.

Common fields (every record): `id` sequential unique (AF-MIS/AF-PHR/
AF-PREP), `section`, `lang` = "af", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_af`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_af`, `correct_af`, `error_type`.
- phrases adds: `phrase_af`, `category`.
- prepositions adds: `preposition_af`, `governed_case` (construction).

Arabic fields contain Arabic script only. Afrikaans fields contain
standard Afrikaans letters only (a-z plus ê ë î ô û ä ö ü é è and
their capitals; no Arabic, no IPA/romanization — Afrikaans is
natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية اللغة الأفريكانية — af

- التعريف: Afrikaans، خط Latn. الأفريكانية القياسية وحدها في هذا
  التسليم، واللهجات المنطوقة غير مغطاة.
- الأفريكانية ليست هولندية: الفعل لا يتصرف بحسب الفاعل، فالصيغة
  واحدة للمتكلم والمخاطب والغائب والجمع. الصيغ الشاذة الشائعة في
  الحاضر قليلة: فعل الكون وماضيه، وفعل الملكية والمساعد، وفعل
  المستقبل، وأفعال القدرة والإرادة والوجوب والإذن والمعرفة.
- النفي مزدوج غالباً، وتأتي الأداة الثانية في آخر الجملة، وتركيب
  لم بعد بترتيب خاص. الجملة الرئيسة فعلها في الموضع الثاني، فإذا
  تقدم ظرف الزمان تقدم الفعل على الفاعل. الجملة التابعة فعلها في
  آخرها بعد أدوات الربط والصلة.
- الماضي التام بفعل مساعد واسم مفعول في آخر الجملة يبدأ ببادئة،
  والأفعال ذات البادئات غير المنبورة لا تأخذها. الأفعال المنفصلة
  تنقسم في الجملة الرئيسة وتذهب أداتها إلى الآخر، وتدخل البادئة
  بين الأداة والجذر في اسم المفعول. الأفعال المساعدة وفعل المستقبل
  يرسلان المصدر إلى الآخر، وتركيب الغاية يضع المفعول قبل أداة
  المصدر، والاستمرار بتركيب الانشغال.
- الجوع والعطش والتعب مع فعل الكون لا مع فعل الملكية. أداة التعريف
  واحدة لا تتغير، وأداة النكرة كلمة قصيرة خاصة. الصفة قبل الاسم
  تأخذ نهاية غالباً وبعضها تتغير صورته. الجمع بنهايتين قصيرتين،
  والتصغير بنهايات خاصة. الملكية بأداة بعد الاسم العلم وبضمائر
  قبل الاسم، وضمائر المفعول والانعكاس صور خاصة، والمخاطب الرسمي
  ضمير خاص.
- حروف الجر لا تحكم حالة اسمية، فحقل الحالة يحمل نوع التركيب
  مصرّحاً في المخطط. أفعال كثيرة تحكم حرفها: المحبة والانتظار
  والنظر والاستماع والتفكير والعطاء لشخص والذهاب إلى مكان، ولكل
  منها حرفها المقرر لا يقاس على غيره.
- عبارة التهنئة الشائعة ذات جذر حدودي للفلتر استبعدت من التصميم
  واستعملت عبارة الثناء والتشجيع بدلاً منها.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (af)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## AF-ERR-001 — لا حكم حالة لحروف الجر
- اللغة: af. الوصف: لا توجد حالة اسمية تحكمها حروف الجر، فاختراع
  قيم حالة كان سيزيف بنية اللغة.
- الدليل الحرفي: سجلات القسم الأربعون بأنواع تركيب مصرّحة: بسيطة
  ومركبة، والدلتا موثقة في المخطط والبطاقة.
- التصنيف: مخطط/خصوصية لغة.
- الحل الدائم: تسجيل نوع التركيب بدل الحالة المخترعة، مع فحص
  آلي لقيمه وبنية كل نوع. الأثر: أربعون سجلاً صادق البنية.
- حكم أمل:

## AF-ERR-002 — الأفريكانية ليست هولندية
- اللغة: af. الوصف: الفعل لا يتصرف بحسب الفاعل، ولا نهاية جمع
  طويلة في الأسماء، والجوع مع فعل الكون لا مع فعل الملكية،
  والقياس على الهولندية ينتج أخطاء مؤكدة.
- الدليل الحرفي: سجلات أخطاء التصريف والجمع والجوع مصححة كلها
  بالصورة الأفريكانية.
- التصنيف: خصوصية لغة.
- الحل الدائم: سجل خطأ لكل موضع اختلاف ومثال أصلي به، ومراجعة
  مستقلة لكل سجل.
- حكم أمل:

## AF-ERR-003 — النفي المزدوج وترتيب الكلمات
- اللغة: af. الوصف: النفي مزدوج بأداة أخيرة، والجملة الرئيسة
  فعلها ثانٍ مع قلب بعد الظرف المتقدم، والتابعة فعلها أخير،
  والمصدر أخير مع المساعد والمستقبل، والأفعال المنفصلة تنقسم.
- الدليل الحرفي: سجلات أخطاء النفي والقلب والتابعية والمصدر
  والانفصال مصححة كلها في الباني.
- التصنيف: خصوصية لغة.
- الحل الدائم: سجل خطأ لكل قاعدة ترتيب ومثال أصلي بها.
- حكم أمل:

## AF-ERR-004 — تهنئة حدودية الفلتر استبعدت من التصميم
- اللغة: af. الوصف: عبارة التهنئة الشائعة تحمل جذراً حدودياً
  للفلتر، فلم تدخل المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منها، واستعملت
  عبارتا الثناء والتشجيع بدلاً منها.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء جذور الفئات في حظر
  QA مع اختبار سلبي حرفي. الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## AF-ERR-005 — مراجعة مستقلة ثانية كاملة
- اللغة: af. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها فوجد أربعة أخطاء مؤكدة: صيغة انعكاسية بصورة المفعول قيلت
  خاطئة وهي القياسية فاستبدلت بصورة الفاعل الخاطئة فعلاً، وصيغة
  تأمل بحرف الموضوع قيلت خاطئة وهي صحيحة بمعنى آخر فاستبدلت
  بحرف خاطئ فعلاً، وترجمة مثال جعلت المثير للاهتمام مفيداً،
  وعبارة بداية مركبة منقولة عن الهولندية صححت إلى الصيغة الثابتة
  القياسية. وطبقت تحسينات أسلوبية من عنده: تليين ملاحظة الجوع،
  ودقة تحية بعد الظهر والثمن والقرب، ومثال أوضح لكلمة الطلب،
  وصياغة ملاحظة حرف الأمام، وتوحيد وسم سجل الرد. صحح الكل في
  الباني لا في المخرجات، ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: سجلات الانعكاسي والتفكير والملكية وعبارة
  البداية، وبقية السجلات نظيفة عنده والفلاتر نظيفة في المئة
  والخمسين كلها.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، والصيغة
  القياسية الصحيحة لا تقدم خاطئة في سجل أخطاء.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة af — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe وis وeu وgl وsw (أخطاء 50، عبارات 60، حروف جر 40)
  بانتظار اعتماد أمل، بالأفريكانية القياسية وحدها. دلتا موثقة:
  لا تصريف للفعل بحسب الفاعل، نفي مزدوج، قلب بعد الظرف المتقدم،
  فعل أخير في التابعة، أفعال منفصلة، ولا حكم حالة بل نوع تركيب
  مصرّح في حقل الحالة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. التهنئة الحدودية استبعدت
  من التصميم وموثقة في ERRORS.md. الاختبار السلبي والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال أفريكاني أصلي وترجمته العربية
  وملاحظة، native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة غير مغطاة
  (قياسية فقط)، الشيوع حكم تحريري بلا إحصاء، اعتماد المخطط معلق
  عند أمل. QA الآلي يثبت الشكل والفلتر والأعداد والمعرفات لا
  الصحة الدلالية الكاملة.

## بصمات SHA-256 (كل ملفات التسليم عدا هذا التقرير نفسه)
| الملف | الحجم بالبايت | SHA-256 |
|---|---:|---|
{rows}

بصمة REPORT.md نفسه تحسب خارجياً بعد التوليد وتذكر في تقرير التسليم،
لأن الملف لا يستطيع تضمين بصمته الذاتية.
"""


def base(rid, section, register, ar, en, example, example_ar, note):
    return {"id": rid, "section": section, "lang": "af", "script": "Latn",
            "register": register, "ar_meaning": ar, "en_meaning": en,
            "example_af": example, "example_ar": example_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(MISTAKES, 1):
        r = base(f"AF-MIS-{i:03d}", "mistakes", "neutral", ar, en, ex, ex_ar, note)
        r.update(wrong_af=wrong, correct_af=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in enumerate(PHRASES, 1):
        r = base(f"AF-PHR-{i:03d}", "phrases", reg, ar, en, ex, ex_ar, note)
        r.update(phrase_af=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in enumerate(PREPOSITIONS, 1):
        r = base(f"AF-PREP-{i:03d}", "prepositions", "neutral", ar, en, ex, ex_ar, note)
        r.update(preposition_af=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_af.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "af"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "af", "language_name": "Afrikaans",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_af.py").write_bytes(builder_src)
        (folder / "qa_af.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-af.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_af.py", "qa_af.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-af.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/af: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
