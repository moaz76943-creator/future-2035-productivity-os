#!/usr/bin/env python3
"""Builder for sw (Swahili, Kiswahili) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl counts (50/60/40),
awaiting Amal's approval; not claimed to be her schema. Standard
Swahili only (Kiswahili sanifu), Latin script. Documented delta:
Swahili has few simple prepositions (na, kwa, katika, kwenye, tangu,
mpaka, bila, kuhusu, kama, kuliko, kutoka, kupitia, kuelekea), many
compound prepositions built with ya/na (juu ya, chini ya, karibu na),
and a locative suffix -ni (nyumbani, shuleni, sokoni) that does the
work of in/at/on; going to a person uses kwa, never -ni. Noun-class
concord governs adjectives, possessives, demonstratives, numbers,
subject/object/relative prefixes and locative copulas, so governed_case
carries the construction type (preposition_simple, preposition_compound
or locative_suffix), declared here rather than inventing case
government. The common farewell built on the heri root is excluded by
design under the filter; tutaonana forms are used instead. Run from
anywhere: python3 build_sw.py regenerates all three sw deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Kitabu mzuri.", "Kitabu kizuri.", "class7_adjective",
  "الكتاب جميل", "The book is beautiful.",
  "Kitabu kizuri kiko mezani.", "الكتاب الجميل على الطاولة.",
  "الصفة تتبع فئة الاسم، وفئة الكتاب تأخذ بادئة خاصة بها."),
 ("Vitabu kizuri viko hapa.", "Vitabu vizuri viko hapa.", "class8_adjective",
  "الكتب جميلة", "The books are beautiful.",
  "Vitabu vizuri viko hapa karibu nami.", "الكتب الجميلة هنا قربي.",
  "جمع فئة الكتاب يغير بادئة الصفة أيضاً."),
 ("Nyumba mzuri.", "Nyumba nzuri.", "class9_adjective",
  "البيت جميل", "The house is beautiful.",
  "Nyumba nzuri iko karibu na shule.", "البيت الجميل قرب المدرسة.",
  "فئة البيت والمدرسة تأخذ بادئة أنفية في الصفة."),
 ("Watoto mzuri wanacheza.", "Watoto wazuri wanacheza.", "class2_adjective",
  "الأطفال الحسنون يلعبون", "The good children are playing.",
  "Watoto wazuri wanacheza bustanini.",
  "الأطفال الحسنون يلعبون في الحديقة.",
  "جمع فئة الأشخاص يأخذ بادئة الجمع في الصفة والفعل معاً."),
 ("Miti mzuri inakua.", "Miti mizuri inakua.", "class4_adjective",
  "الأشجار الجميلة تنمو", "The beautiful trees are growing.",
  "Miti mizuri inakua karibu na mto.", "الأشجار الجميلة تنمو قرب النهر.",
  "جمع فئة الشجرة والمدينة يأخذ بادئة مختلفة عن المفرد."),
 ("Kitabu yangu kiko hapa.", "Kitabu changu kiko hapa.",
  "class7_possessive",
  "كتابي هنا", "My book is here.",
  "Kitabu changu kiko hapa mezani.", "كتابي هنا على الطاولة.",
  "ضمير الملكية يتبع فئة الاسم المملوك لا المالك."),
 ("Nyumba changu ni kubwa.", "Nyumba yangu ni kubwa.", "class9_possessive",
  "بيتي كبير", "My house is big.",
  "Nyumba yangu ni kubwa na nzuri.", "بيتي كبير وجميل.",
  "ملكية فئة البيت تبدأ بحرف مختلف عن ملكية فئة الكتاب."),
 ("Watoto yangu wanasoma.", "Watoto wangu wanasoma.", "class2_possessive",
  "أطفالي يدرسون", "My children are studying.",
  "Watoto wangu wanasoma shuleni.", "أطفالي يدرسون في المدرسة.",
  "ملكية جمع الأشخاص تأخذ بادئة الجمع."),
 ("Kitabu iko mezani.", "Kitabu kiko mezani.", "class7_locative_copula",
  "الكتاب على الطاولة", "The book is on the table.",
  "Kitabu kiko mezani karibu na kikombe.", "الكتاب على الطاولة قرب الكوب.",
  "فعل المكان يتوافق مع فئة الاسم، فلكل فئة صيغته."),
 ("Mti inakua haraka.", "Mti unakua haraka.", "class3_subject",
  "الشجرة تنمو بسرعة", "The tree is growing fast.",
  "Mti unakua haraka bustanini.", "الشجرة تنمو بسرعة في الحديقة.",
  "فاعل فئة الشجرة المفردة له بادئة خاصة في الفعل."),
 ("Watu anaenda sokoni.", "Watu wanaenda sokoni.", "class2_subject",
  "الناس يذهبون إلى السوق", "People are going to the market.",
  "Watu wanaenda sokoni asubuhi.", "الناس يذهبون إلى السوق في الصباح.",
  "جمع الأشخاص يأخذ بادئة الجمع في الفعل."),
 ("Mimi anaenda shuleni.", "Mimi ninaenda shuleni.", "first_person_subject",
  "أنا أذهب إلى المدرسة", "I am going to school.",
  "Mimi ninaenda shuleni kila siku.", "أنا أذهب إلى المدرسة كل يوم.",
  "بادئة المتكلم في الفعل ثابتة لا تتغير بتغير الزمن."),
 ("Wewe ninaenda kazini.", "Wewe unaenda kazini.", "second_person_subject",
  "أنت تذهب إلى العمل", "You are going to work.",
  "Wewe unaenda kazini mapema.", "أنت تذهب إلى العمل مبكراً.",
  "بادئة المخاطب المفرد تختلف عن بادئة المتكلم."),
 ("Nyinyi unaenda mjini.", "Nyinyi mnaenda mjini.", "second_plural_subject",
  "أنتم تذهبون إلى المدينة", "You are going to town.",
  "Nyinyi mnaenda mjini leo.", "أنتم تذهبون إلى المدينة اليوم.",
  "بادئة المخاطبين خاصة بهم في كل الأزمنة."),
 ("Sisoma kitabu.", "Sisomi kitabu.", "negative_present",
  "لا أقرأ كتاباً", "I do not read a book.",
  "Sisomi kitabu jioni, ninapumzika.", "لا أقرأ كتاباً في المساء، أستريح.",
  "نفي الحاضر يغير آخر الفعل أيضاً لا البادئة وحدها."),
 ("Jana sisomi kitabu.", "Jana sikusoma kitabu.", "negative_past",
  "لم أقرأ كتاباً أمس", "I did not read a book yesterday.",
  "Jana sikusoma kitabu, nilipumzika.", "لم أقرأ كتاباً أمس، استرحت.",
  "نفي الماضي له علامة زمن خاصة داخل الفعل."),
 ("Kesho sienda shuleni.", "Kesho sitaenda shuleni.", "negative_future",
  "لن أذهب إلى المدرسة غداً", "I will not go to school tomorrow.",
  "Kesho sitaenda shuleni, nitapumzika nyumbani.",
  "لن أذهب إلى المدرسة غداً، سأستريح في البيت.",
  "نفي المستقبل يحتفظ بعلامة المستقبل مع بادئة النفي."),
 ("Ni vizuri unaenda mapema.", "Ni vizuri uende mapema.",
  "subjunctive_after_vizuri",
  "من الجيد أن تذهب مبكراً", "It is good for you to go early.",
  "Ni vizuri uende mapema kesho.", "من الجيد أن تذهب مبكراً غداً.",
  "بعد التعبير عن الجودة يأتي الفعل بصيغة الالتماس المنتهية بحرف مختلف."),
 ("Nataka unasoma kitabu.", "Nataka usome kitabu.", "subjunctive_after_want",
  "أريدك أن تقرأ كتاباً", "I want you to read a book.",
  "Nataka usome kitabu hiki leo.", "أريدك أن تقرأ هذا الكتاب اليوم.",
  "إرادة فعل شخص آخر تحتاج صيغة الالتماس لا الحاضر."),
 ("Lazima ninaenda sasa.", "Lazima niende sasa.", "subjunctive_after_lazima",
  "يجب أن أذهب الآن", "I must go now.",
  "Lazima niende sasa hivi.", "يجب أن أذهب الآن فوراً.",
  "بعد كلمة الوجوب يأتي الفعل بصيغة الالتماس."),
 ("Soma nyote kitabu!", "Someni kitabu!", "imperative_plural",
  "اقرؤوا الكتاب", "Read the book (all of you)!",
  "Someni kitabu hiki darasani.", "اقرؤوا هذا الكتاب في الصف.",
  "أمر الجمع ينتهي بعلامة جمع خاصة."),
 ("Usisoma kitabu!", "Usisome kitabu!", "negative_imperative",
  "لا تقرأ الكتاب", "Do not read the book!",
  "Usisome kitabu hiki sasa.", "لا تقرأ هذا الكتاب الآن.",
  "النهي يستعمل صيغة الالتماس مع بادئة النهي."),
 ("Ninala chakula.", "Ninakula chakula.", "monosyllabic_ku_eat",
  "آكل طعاماً", "I am eating food.",
  "Ninakula chakula cha mchana nyumbani.", "آكل طعام الغداء في البيت.",
  "الأفعال القصيرة جداً تحتفظ بعلامة المصدر داخل التصريف."),
 ("Ninanywa maji.", "Ninakunywa maji.", "monosyllabic_ku_drink",
  "أشرب ماء", "I am drinking water.",
  "Ninakunywa maji baridi.", "أشرب ماء بارداً.",
  "فعل الشرب قصير فيحتفظ بعلامة المصدر في الحاضر."),
 ("Ninaja nyumbani.", "Ninakuja nyumbani.", "monosyllabic_ku_come",
  "آتي إلى البيت", "I am coming home.",
  "Ninakuja nyumbani jioni.", "آتي إلى البيت في المساء.",
  "فعل المجيء قصير فيحتفظ بعلامة المصدر."),
 ("Ninaipenda kitabu hiki.", "Ninakipenda kitabu hiki.",
  "object_infix_class7",
  "أحب هذا الكتاب", "I like this book.",
  "Ninakipenda kitabu hiki sana.", "أحب هذا الكتاب جداً.",
  "ضمير المفعول داخل الفعل يتبع فئة المفعول."),
 ("Ninampenda watoto.", "Ninawapenda watoto.", "object_infix_plural",
  "أحب الأطفال", "I love the children.",
  "Ninawapenda watoto wangu sana.", "أحب أطفالي جداً.",
  "مفعول جمع الأشخاص له ضمير داخلي خاص بالجمع."),
 ("Kitabu ninayosoma ni kizuri.", "Kitabu ninachosoma ni kizuri.",
  "relative_class7",
  "الكتاب الذي أقرؤه جميل", "The book that I am reading is beautiful.",
  "Kitabu ninachosoma ni kizuri na kifupi.",
  "الكتاب الذي أقرؤه جميل وقصير.",
  "علامة الوصل داخل الفعل تتبع فئة الاسم الموصول."),
 ("Kitabu huyu ni changu.", "Kitabu hiki ni changu.", "demonstrative_class7",
  "هذا الكتاب لي", "This book is mine.",
  "Kitabu hiki ni changu, kile ni chako.", "هذا الكتاب لي، وذاك لك.",
  "اسم الإشارة يتبع فئة الاسم، فلا يستعمل إشارة الأشخاص للكتاب."),
 ("Watu huyu ni walimu.", "Watu hawa ni walimu.", "demonstrative_class2",
  "هؤلاء الناس معلمون", "These people are teachers.",
  "Watu hawa ni walimu wa shule yetu.", "هؤلاء الناس معلمون في مدرستنا.",
  "إشارة جمع الأشخاص صيغة جمع خاصة."),
 ("Vitabu mbili viko hapa.", "Vitabu viwili viko hapa.", "number_class8",
  "كتابان هنا", "Two books are here.",
  "Vitabu viwili viko hapa mezani.", "كتابان هنا على الطاولة.",
  "العدد اثنان يتوافق مع فئة الاسم المعدود."),
 ("Watoto mbili wanasoma.", "Watoto wawili wanasoma.", "number_class2",
  "طفلان يدرسان", "Two children are studying.",
  "Watoto wawili wanasoma darasani.", "طفلان يدرسان في الصف.",
  "عدد الأشخاص يأخذ بادئة فئتهم."),
 ("Watu nyingi wako sokoni.", "Watu wengi wako sokoni.", "many_class2",
  "أناس كثيرون في السوق", "Many people are at the market.",
  "Watu wengi wako sokoni leo.", "أناس كثيرون في السوق اليوم.",
  "كلمة الكثرة تتوافق مع فئة الاسم أيضاً."),
 ("Watu zote wamefika.", "Watu wote wamefika.", "all_class2",
  "وصل الناس كلهم", "All the people have arrived.",
  "Watu wote wamefika shuleni.", "وصل الناس كلهم إلى المدرسة.",
  "كلمة الكل تتوافق مع فئة الاسم."),
 ("Nzuri nyumba iko hapa.", "Nyumba nzuri iko hapa.", "adjective_order",
  "البيت الجميل هنا", "The beautiful house is here.",
  "Nyumba nzuri iko hapa karibu na mto.", "البيت الجميل هنا قرب النهر.",
  "الصفة تأتي بعد الاسم لا قبله."),
 ("Kitabu yupi unapenda?", "Kitabu kipi unapenda?", "which_class7",
  "أي كتاب تحب؟", "Which book do you like?",
  "Kitabu kipi unapenda zaidi?", "أي كتاب تحب أكثر؟",
  "كلمة أي تتوافق مع فئة الاسم المسؤول عنه."),
 ("Vitabu wangapi viko hapa?", "Vitabu vingapi viko hapa?",
  "how_many_class8",
  "كم كتاباً هنا؟", "How many books are here?",
  "Vitabu vingapi viko hapa darasani?", "كم كتاباً هنا في الصف؟",
  "كلمة كم تتوافق مع فئة المعدود."),
 ("Mavitabu viko hapa.", "Vitabu viko hapa.", "plural_class8",
  "الكتب هنا", "The books are here.",
  "Vitabu viko hapa juu ya rafu.", "الكتب هنا فوق الرف.",
  "جمع فئة الكتاب ببادئتها الخاصة لا ببادئة فئة أخرى."),
 ("Majicho yanauma.", "Macho yanauma.", "plural_class6_eye",
  "العينان تؤلمان", "The eyes hurt.",
  "Macho yangu yanauma leo.", "عيناي تؤلمانني اليوم.",
  "جمع العين صيغة خاصة لا تبنى بقياس عام."),
 ("Maji imeisha.", "Maji yameisha.", "class6_subject_water",
  "نفد الماء", "The water has run out.",
  "Maji yameisha jikoni.", "نفد الماء في المطبخ.",
  "الماء من فئة الجمع فيأخذ بادئة فئته في الفعل."),
 ("Ninaweza soma Kiswahili.", "Ninaweza kusoma Kiswahili.",
  "infinitive_after_weza",
  "أستطيع قراءة السواحيلية", "I can read Swahili.",
  "Ninaweza kusoma Kiswahili vizuri.", "أستطيع قراءة السواحيلية جيداً.",
  "بعد فعل الاستطاعة يأتي المصدر كاملاً."),
 ("Yeye ni zaidi mrefu kuliko mimi.", "Yeye ni mrefu kuliko mimi.",
  "comparative_zaidi_order",
  "هو أطول مني", "He is taller than me.",
  "Yeye ni mrefu kuliko mimi kidogo.", "هو أطول مني قليلاً.",
  "كلمة الزيادة تأتي بعد الصفة أو تحذف مع أداة المقارنة، لا تتقدم الصفة."),
 ("Barua imeandika na mwalimu.", "Barua imeandikwa na mwalimu.", "passive",
  "كتبت الرسالة بيد المعلم", "The letter was written by the teacher.",
  "Barua imeandikwa na mwalimu wetu.", "كتبت الرسالة بيد معلمنا.",
  "المبني للمجهول يضيف علامة خاصة إلى آخر الفعل."),
 ("Ninaandika rafiki yangu barua.", "Ninamwandikia rafiki yangu barua.",
  "applied_extension",
  "أكتب رسالة إلى صديقي", "I am writing a letter to my friend.",
  "Ninamwandikia rafiki yangu barua leo.", "أكتب رسالة إلى صديقي اليوم.",
  "صيغة التوجيه في الفعل تغني عن حرف جر منفصل."),
 ("Niko nyumba sasa.", "Niko nyumbani sasa.", "locative_suffix",
  "أنا في البيت الآن", "I am at home now.",
  "Niko nyumbani sasa na familia yangu.", "أنا في البيت الآن مع أسرتي.",
  "لاحقة المكان تلتصق بآخر الاسم بمعنى في."),
 ("Ninaenda rafiki yanguni.", "Ninaenda kwa rafiki yangu.", "kwa_person",
  "أذهب إلى صديقي", "I am going to my friend.",
  "Ninaenda kwa rafiki yangu jioni.", "أذهب إلى صديقي في المساء.",
  "الذهاب إلى شخص يستعمل حرفاً منفصلاً لا لاحقة مكان."),
 ("Nyumba iko karibu shule.", "Nyumba iko karibu na shule.", "karibu_na",
  "البيت قرب المدرسة", "The house is near the school.",
  "Nyumba yangu iko karibu na shule.", "بيتي قرب المدرسة.",
  "كلمة القرب تحتاج حرف المصاحبة بعدها."),
 ("Kama ningekuwa na wakati, nitaenda.",
  "Kama ningekuwa na wakati, ningeenda.", "conditional_nge",
  "لو كان عندي وقت لذهبت", "If I had time, I would go.",
  "Kama ningekuwa na wakati, ningeenda mjini.",
  "لو كان عندي وقت لذهبت إلى المدينة.",
  "جواب الشرط غير الواقعي يحتاج علامة الشرط في الفعلين."),
 ("Mimi na kitabu.", "Nina kitabu.", "have_na",
  "عندي كتاب", "I have a book.",
  "Nina kitabu kipya cha Kiswahili.", "عندي كتاب سواحيلية جديد.",
  "الامتلاك يبنى ببادئة الفاعل مع حرف المصاحبة في كلمة واحدة."),
 ("Kitabu ni mezani.", "Kitabu kiko mezani.", "copula_vs_locative",
  "الكتاب موجود على الطاولة", "The book is on the table.",
  "Kitabu kiko mezani, si chini.", "الكتاب على الطاولة، لا تحتها.",
  "الرابطة العامة لا تستعمل للمكان، بل فعل مكان متوافق."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Habari?", "greeting", "neutral",
  "مرحباً، كيف الحال؟", "Hello, how are you?",
  "Habari? Mimi ni mzima, asante.", "مرحباً، كيف الحال؟ أنا بخير، شكراً.",
  "تحية عامة يرد عليها عادةً بذكر الحال والشكر."),
 ("Habari yako?", "greeting", "neutral",
  "كيف حالك؟", "How are you?",
  "Habari yako leo? Mimi ni mzima.", "كيف حالك اليوم؟ أنا بخير.",
  "سؤال عن حال المخاطب المفرد."),
 ("Habari za asubuhi?", "greeting", "neutral",
  "صباح الخير", "Good morning",
  "Habari za asubuhi? Karibu shuleni.", "صباح الخير، أهلاً بك في المدرسة.",
  "تحية الصباح تسأل عن أخبار الصباح."),
 ("Shikamoo", "greeting", "formal",
  "تحية احترام لكبير السن", "Respectful greeting to an elder",
  "Shikamoo, bibi. Marahaba, karibu.",
  "أحييك باحترام يا جدتي، أهلاً بك.",
  "تحية احترام لكبار السن يرد عليها بكلمة الترحيب."),
 ("Hujambo?", "greeting", "neutral",
  "أأنت بخير؟", "How are you?",
  "Hujambo? Sijambo, asante.", "أأنت بخير؟ أنا بخير، شكراً.",
  "تحية مفردة جوابها نفي وجود مشكلة."),
 ("Hamjambo?", "greeting", "neutral",
  "كيف حالكم؟", "How are you all?",
  "Hamjambo nyote? Hatujambo, asante.",
  "كيف حالكم جميعاً؟ نحن بخير، شكراً.",
  "صيغة الجمع من التحية نفسها."),
 ("Mambo?", "greeting", "informal",
  "ما الأخبار؟", "What is up?",
  "Mambo? Poa, asante.", "ما الأخبار؟ تمام، شكراً.",
  "تحية قريبة غير رسمية بين الأصدقاء."),
 ("Asante", "courtesy", "neutral",
  "شكراً", "Thank you",
  "Asante kwa msaada wako.", "شكراً على مساعدتك.",
  "كلمة الشكر الأساسية للمفرد والجمع."),
 ("Asante sana", "courtesy", "neutral",
  "شكراً جزيلاً", "Thank you very much",
  "Asante sana kwa chakula kitamu.", "شكراً جزيلاً على الطعام اللذيذ.",
  "تقوية الشكر بكلمة الكثرة."),
 ("Tafadhali", "courtesy", "neutral",
  "من فضلك", "Please",
  "Tafadhali, nisaidie kubeba sanduku.", "من فضلك، ساعدني في حمل الصندوق.",
  "كلمة التلطف قبل الطلب أو بعده."),
 ("Samahani", "courtesy", "neutral",
  "عذراً", "Excuse me / sorry",
  "Samahani, nimechelewa kidogo.", "عذراً، تأخرت قليلاً.",
  "للاعتذار أو لفت الانتباه بأدب."),
 ("Karibu", "courtesy", "neutral",
  "أهلاً بك", "Welcome",
  "Karibu nyumbani kwetu.", "أهلاً بك في بيتنا.",
  "ترحيب بالمفرد عند الوصول."),
 ("Karibuni", "courtesy", "neutral",
  "أهلاً بكم", "Welcome (all of you)",
  "Karibuni shuleni kwetu.", "أهلاً بكم في مدرستنا.",
  "ترحيب بالجمع بعلامة جمع خاصة."),
 ("Pole", "courtesy", "neutral",
  "أشعر بالأسف لأجلك", "Sorry (sympathy)",
  "Pole, pumzika leo nyumbani.", "آسف لأجلك، استرح اليوم في البيت.",
  "تقال مواساة عند التعب أو المشكلة لا اعتذاراً عن خطأ."),
 ("Hongera", "courtesy", "neutral",
  "تهانينا", "Congratulations",
  "Hongera kwa kazi nzuri!", "تهانينا على العمل الجيد.",
  "للتهنئة بنجاح أو إنجاز."),
 ("Jina langu ni Amina.", "introduction", "neutral",
  "اسمي أمينة", "My name is Amina.",
  "Jina langu ni Amina, ninatoka mjini.", "اسمي أمينة، أنا من المدينة.",
  "الملكية تتبع فئة كلمة الاسم."),
 ("Ninaitwa Zawadi.", "introduction", "neutral",
  "اسمي زوادي", "My name is Zawadi.",
  "Ninaitwa Zawadi na ninaishi kijijini.", "اسمي زوادي وأسكن في القرية.",
  "صيغة المبني للمجهول من فعل التسمية للتعريف بالنفس."),
 ("Unaitwa nani?", "introduction", "neutral",
  "ما اسمك؟", "What is your name?",
  "Unaitwa nani? Ninaitwa Amina.", "ما اسمك؟ اسمي أمينة.",
  "كلمة السؤال عن الأشخاص تأتي آخر الجملة غالباً."),
 ("Nimetoka mjini.", "introduction", "neutral",
  "أنا من المدينة", "I come from town.",
  "Nimetoka mjini, sasa ninaishi kijijini.",
  "أنا من المدينة، والآن أسكن في القرية.",
  "صيغة الإتمام مع فعل الخروج لبيان الأصل."),
 ("Ninaishi karibu na shule.", "introduction", "neutral",
  "أسكن قرب المدرسة", "I live near the school.",
  "Ninaishi karibu na shule yetu.",
  "أسكن قرب مدرستنا.",
  "فعل السكن مع كلمة القرب وحرفها."),
 ("Mimi ni mwanafunzi.", "introduction", "neutral",
  "أنا طالب", "I am a student.",
  "Mimi ni mwanafunzi wa Kiswahili.", "أنا طالب سواحيلية.",
  "الرابطة العامة تربط الضمير بالمهنة أو الصفة."),
 ("Nimefurahi kukutana nawe.", "introduction", "neutral",
  "سعيد بلقائك", "Pleased to meet you.",
  "Nimefurahi kukutana nawe leo.", "سعيد بلقائك اليوم.",
  "صيغة الإتمام للتعبير عن سرور اللقاء."),
 ("Huyu ni rafiki yangu.", "introduction", "neutral",
  "هذه صديقتي", "This is my friend.",
  "Huyu ni rafiki yangu, anaitwa Zawadi.", "هذه صديقتي، اسمها زوادي.",
  "إشارة الأشخاص المفردة قبل الرابطة."),
 ("Ninaamka mapema.", "daily", "neutral",
  "أستيقظ مبكراً", "I wake up early.",
  "Ninaamka mapema kila siku.", "أستيقظ مبكراً كل يوم.",
  "فعل الاستيقاظ مع ظرف التبكير."),
 ("Ninakula kifungua kinywa.", "daily", "neutral",
  "أتناول الفطور", "I eat breakfast.",
  "Ninakula kifungua kinywa na familia yangu.", "أتناول الفطور مع أسرتي.",
  "اسم الفطور مركب من فعل الفتح وكلمة الفم."),
 ("Ninakwenda kazini.", "daily", "neutral",
  "أذهب إلى العمل", "I go to work.",
  "Ninakwenda kazini asubuhi na mapema.", "أذهب إلى العمل في الصباح الباكر.",
  "لاحقة المكان على كلمة العمل."),
 ("Ninapika chakula.", "daily", "neutral",
  "أطبخ طعاماً", "I cook food.",
  "Ninapika chakula cha jioni.", "أطبخ طعام العشاء.",
  "فعل الطبخ مع مفعوله المباشر."),
 ("Ninasafisha nyumba.", "daily", "neutral",
  "أنظف البيت", "I clean the house.",
  "Ninasafisha nyumba Jumamosi.", "أنظف البيت يوم السبت.",
  "اسم اليوم القياسي يستعمل ظرفاً بلا حرف."),
 ("Ninapumzika jioni.", "daily", "neutral",
  "أستريح في المساء", "I rest in the evening.",
  "Ninapumzika jioni baada ya kazi.", "أستريح في المساء بعد العمل.",
  "ظرف الوقت بلا حرف جر."),
 ("Ninasoma Kiswahili.", "study", "neutral",
  "أدرس السواحيلية", "I study Swahili.",
  "Ninasoma Kiswahili kila siku shuleni.",
  "أدرس السواحيلية كل يوم في المدرسة.",
  "اسم اللغة ببادئة فئة اللغات والأشياء."),
 ("Ninaandika maneno mapya.", "study", "neutral",
  "أكتب كلمات جديدة", "I write new words.",
  "Ninaandika maneno mapya darasani.", "أكتب كلمات جديدة في الصف.",
  "صفة الجديد تتوافق مع جمع الكلمات."),
 ("Tafadhali rudia.", "study", "neutral",
  "أعد من فضلك", "Please repeat.",
  "Tafadhali rudia neno hilo polepole.", "أعد تلك الكلمة ببطء من فضلك.",
  "أمر مفرد مع كلمة التلطف."),
 ("Sielewi.", "study", "neutral",
  "لا أفهم", "I do not understand.",
  "Sielewi neno hili, tafadhali nieleze.",
  "لا أفهم هذه الكلمة، اشرح لي من فضلك.",
  "نفي الحاضر يغير آخر الفعل."),
 ("Unaelewa?", "study", "neutral",
  "هل تفهم؟", "Do you understand?",
  "Unaelewa somo la leo?", "هل تفهم درس اليوم؟",
  "سؤال بنبرة الصوت بلا أداة استفهام."),
 ("Nina swali.", "study", "neutral",
  "عندي سؤال", "I have a question.",
  "Nina swali kuhusu somo.", "عندي سؤال عن الدرس.",
  "الامتلاك ببادئة المتكلم وحرف المصاحبة."),
 ("Bei gani?", "shopping", "neutral",
  "كم الثمن؟", "How much is it?",
  "Bei gani ya kitabu hiki?", "كم ثمن هذا الكتاب؟",
  "كلمة السؤال عن النوع تستعمل للسعر أيضاً."),
 ("Ni ghali sana.", "shopping", "neutral",
  "إنه غال جداً", "It is very expensive.",
  "Bei hii ni ghali sana kwangu.", "هذا الثمن غال جداً علي.",
  "صفة الغلاء بلا توافق فئوي."),
 ("Unaweza kupunguza bei?", "shopping", "neutral",
  "هل تستطيع تخفيض الثمن؟", "Can you reduce the price?",
  "Unaweza kupunguza bei kidogo?", "هل تستطيع تخفيض الثمن قليلاً؟",
  "فعل الاستطاعة مع المصدر."),
 ("Ninataka kununua mkate.", "shopping", "neutral",
  "أريد شراء خبز", "I want to buy bread.",
  "Ninataka kununua mkate na maziwa.", "أريد شراء خبز وحليب.",
  "فعل الإرادة مع مصدر الشراء."),
 ("Nitachukua hiki.", "shopping", "neutral",
  "سآخذ هذا", "I will take this one.",
  "Asante, nitachukua hiki.", "شكراً، سآخذ هذا.",
  "إشارة فئة الشيء المشترى."),
 ("Saa ngapi sasa?", "time", "neutral",
  "كم الساعة الآن؟", "What time is it now?",
  "Saa ngapi sasa hivi?", "كم الساعة الآن؟",
  "كلمة كم تتوافق مع فئة كلمة الساعة."),
 ("Ni saa tatu asubuhi.", "time", "neutral",
  "إنها التاسعة صباحاً", "It is nine in the morning.",
  "Ni saa tatu asubuhi, twende shuleni.",
  "إنها التاسعة صباحاً، لنذهب إلى المدرسة.",
  "حساب الساعات يبدأ من شروق الشمس، فساعة الثالثة بالتوقيت السواحيلي توافق التاسعة صباحاً."),
 ("Tutakutana kesho.", "time", "neutral",
  "سنتقابل غداً", "We will meet tomorrow.",
  "Tutakutana kesho shuleni.", "سنتقابل غداً في المدرسة.",
  "صيغة التفاعل في فعل اللقاء."),
 ("Nimechelewa kidogo.", "time", "neutral",
  "تأخرت قليلاً", "I am a little late.",
  "Samahani, nimechelewa kidogo leo.", "عذراً، تأخرت قليلاً اليوم.",
  "صيغة الإتمام لبيان التأخر الحاصل."),
 ("Hali ya hewa ni nzuri leo.", "weather", "neutral",
  "الطقس جميل اليوم", "The weather is nice today.",
  "Hali ya hewa ni nzuri leo, twende bustanini.",
  "الطقس جميل اليوم، لنذهب إلى الحديقة.",
  "تركيب حال الهواء اسم للطقس."),
 ("Mvua inanyesha.", "weather", "neutral",
  "المطر ينزل", "It is raining.",
  "Mvua inanyesha sana leo.", "المطر ينزل كثيراً اليوم.",
  "فاعل المطر يأخذ بادئة فئته في الفعل."),
 ("Sijisikii vizuri.", "health", "neutral",
  "لا أشعر أنني بخير", "I do not feel well.",
  "Sijisikii vizuri leo, nitapumzika.",
  "لا أشعر أنني بخير اليوم، سأستريح.",
  "صيغة الانعكاس في فعل الشعور مع النفي."),
 ("Nina maumivu ya kichwa.", "health", "neutral",
  "عندي صداع", "I have a headache.",
  "Nina maumivu ya kichwa, ninahitaji kupumzika.",
  "عندي صداع، أحتاج إلى الراحة.",
  "تركيب آلام الرأس لبيان الصداع."),
 ("Ninahitaji kupumzika.", "health", "neutral",
  "أحتاج إلى الراحة", "I need to rest.",
  "Ninahitaji kupumzika baada ya kazi.", "أحتاج إلى الراحة بعد العمل.",
  "فعل الحاجة مع المصدر."),
 ("Basi linaondoka saa ngapi?", "travel", "neutral",
  "في أي ساعة تغادر الحافلة؟", "What time does the bus leave?",
  "Basi linaondoka saa ngapi kwenda mjini?",
  "في أي ساعة تغادر الحافلة إلى المدينة؟",
  "فاعل الحافلة يأخذ بادئة فئته."),
 ("Kituo cha basi kiko wapi?", "travel", "neutral",
  "أين موقف الحافلات؟", "Where is the bus stop?",
  "Kituo cha basi kiko wapi hapa mjini?",
  "أين موقف الحافلات هنا في المدينة؟",
  "كلمة المكان في آخر السؤال."),
 ("Ninapenda Kiswahili.", "opinion", "neutral",
  "أحب السواحيلية", "I like Swahili.",
  "Ninapenda Kiswahili na Waswahili.", "أحب السواحيلية وأهلها.",
  "فعل المحبة مع اسم اللغة."),
 ("Sipendi kelele.", "opinion", "neutral",
  "لا أحب الضجيج", "I do not like noise.",
  "Sipendi kelele usiku.", "لا أحب الضجيج في الليل.",
  "نفي المحبة يغير آخر الفعل."),
 ("Nadhani ni wazo zuri.", "opinion", "neutral",
  "أظن أنها فكرة جيدة", "I think it is a good idea.",
  "Nadhani ni wazo zuri sana.", "أظن أنها فكرة جيدة جداً.",
  "فعل الظن قبل الجملة الخبرية."),
 ("Ni kweli.", "opinion", "neutral",
  "هذا صحيح", "That is true.",
  "Ni kweli, nimeona mwenyewe.", "هذا صحيح، رأيت بنفسي.",
  "كلمة الحقيقة خبراً بالرابطة العامة."),
 ("Hilo si kweli.", "opinion", "neutral",
  "ذلك غير صحيح", "That is not true.",
  "Hilo si kweli, sikusema hivyo.", "ذلك غير صحيح، لم أقل ذلك.",
  "نفي الرابطة قبل كلمة الحقيقة."),
 ("Labda kesho.", "opinion", "neutral",
  "من المحتمل غداً", "Maybe tomorrow.",
  "Labda kesho tutaenda mjini.", "من المحتمل أن نذهب إلى المدينة غداً.",
  "كلمة الاحتمال في أول الجملة."),
 ("Bila shaka.", "opinion", "neutral",
  "بلا شك", "Without doubt.",
  "Bila shaka, tutafika mapema.", "بلا شك، سنصل مبكراً.",
  "أداة بمعنى بدون مع كلمة الشك."),
 ("Tutaonana.", "farewell", "neutral",
  "إلى اللقاء", "See you later.",
  "Tutaonana kesho asubuhi.", "إلى اللقاء غداً في الصباح.",
  "صيغة التفاعل من فعل الرؤية للوداع."),
 ("Tuonane kesho.", "farewell", "neutral",
  "لنلتق غداً", "Let us meet tomorrow.",
  "Tuonane kesho shuleni.", "لنلتق غداً في المدرسة.",
  "صيغة الالتماس للجمع في الوداع."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
# Delta: governed_case carries construction type, not case government.
PREPOSITIONS = [
 ("na", "preposition_simple",
  "مع", "with, and",
  "Ninazungumza na mwalimu.", "أتكلم مع المعلم.",
  "حرف المصاحبة والعطف معاً."),
 ("kwa", "preposition_simple",
  "لأجل / إلى شخص / بواسطة", "for, to a person, by",
  "Barua hii ni kwa mwalimu.", "هذه الرسالة للمعلم.",
  "يستعمل للغاية والذهاب إلى شخص والوسيلة."),
 ("katika", "preposition_simple",
  "في", "in",
  "Kitabu kiko katika sanduku.", "الكتاب في الصندوق.",
  "حرف مكان عام داخل حدود الشيء."),
 ("kwenye", "preposition_simple",
  "عند / على", "at, on (a place)",
  "Ninakaa kwenye kiti.", "أجلس على الكرسي.",
  "صيغة مكانية تستعمل مع أسماء الأماكن والأشياء."),
 ("tangu", "preposition_simple",
  "منذ", "since",
  "Nimekuwa hapa tangu asubuhi.", "أنا هنا منذ الصباح.",
  "لبداية زمن مستمر إلى الآن."),
 ("mpaka", "preposition_simple",
  "حتى", "until, up to",
  "Nitasubiri mpaka jioni.", "سأنتظر حتى المساء.",
  "لنهاية الزمن أو المكان."),
 ("bila", "preposition_simple",
  "بلا", "without",
  "Aliondoka bila kusema neno.", "غادر بلا أن يقول كلمة.",
  "يتبعه مصدر أو اسم."),
 ("kuhusu", "preposition_simple",
  "عن / بخصوص", "about",
  "Tunazungumza kuhusu kazi.", "نتكلم عن العمل.",
  "لموضوع الكلام."),
 ("kama", "preposition_simple",
  "مثل", "like, as",
  "Yeye ni mrefu kama kaka yake.", "هو طويل مثل أخيه.",
  "للتشبيه والمماثلة."),
 ("kuliko", "preposition_simple",
  "من في المقارنة", "than",
  "Nyumba hii ni kubwa kuliko ile.", "هذا البيت أكبر من ذاك.",
  "أداة المقارنة بين شيئين."),
 ("kutoka", "preposition_simple",
  "من", "from",
  "Ninarudi kutoka kazini.", "أعود من العمل.",
  "لبيان مصدر الحركة."),
 ("kupitia", "preposition_simple",
  "عبر", "through, via",
  "Nilienda mjini kupitia barabara kuu.",
  "ذهبت إلى المدينة عبر الطريق الرئيسي.",
  "لبيان الطريق الممرور به."),
 ("kuelekea", "preposition_simple",
  "نحو", "towards",
  "Basi linaenda kuelekea mjini.", "الحافلة تذهب نحو المدينة.",
  "صيغة فعلية تستعمل حرف اتجاه."),
 ("juu ya", "preposition_compound",
  "فوق", "on top of",
  "Kitabu kiko juu ya meza.", "الكتاب فوق الطاولة.",
  "مركب من كلمة العلو وحرف الإضافة."),
 ("chini ya", "preposition_compound",
  "تحت", "under",
  "Paka amelala chini ya kiti.", "القط نائم تحت الكرسي.",
  "مركب من كلمة الأسفل وحرف الإضافة."),
 ("mbele ya", "preposition_compound",
  "أمام", "in front of",
  "Mti uko mbele ya nyumba.", "الشجرة أمام البيت.",
  "مركب من كلمة الأمام وحرف الإضافة."),
 ("nyuma ya", "preposition_compound",
  "خلف", "behind",
  "Bustani iko nyuma ya nyumba.", "الحديقة خلف البيت.",
  "مركب من كلمة الخلف وحرف الإضافة."),
 ("ndani ya", "preposition_compound",
  "داخل", "inside",
  "Maji yako ndani ya kikombe.", "الماء داخل الكوب.",
  "مركب من كلمة الداخل وحرف الإضافة."),
 ("nje ya", "preposition_compound",
  "خارج", "outside",
  "Watoto wanacheza nje ya nyumba.", "الأطفال يلعبون خارج البيت.",
  "مركب من كلمة الخارج وحرف الإضافة."),
 ("kando ya", "preposition_compound",
  "بجانب", "beside",
  "Ninakaa kando ya rafiki yangu.", "أجلس بجانب صديقي.",
  "مركب من كلمة الجانب وحرف الإضافة."),
 ("kati ya", "preposition_compound",
  "بين", "between, among",
  "Nyumba iko kati ya miti.", "البيت بين الأشجار.",
  "مركب من كلمة الوسط وحرف الإضافة."),
 ("katikati ya", "preposition_compound",
  "في وسط", "in the middle of",
  "Meza iko katikati ya chumba.", "الطاولة في وسط الغرفة.",
  "مركب مضاعف لبيان الوسط تماماً."),
 ("baada ya", "preposition_compound",
  "بعد", "after",
  "Nitapumzika baada ya kazi.", "سأستريح بعد العمل.",
  "مركب زمني لما يلي الحدث."),
 ("kabla ya", "preposition_compound",
  "قبل", "before",
  "Ninakula kabla ya kwenda shuleni.", "آكل قبل الذهاب إلى المدرسة.",
  "مركب زمني لما يسبق الحدث."),
 ("badala ya", "preposition_compound",
  "بدلاً من", "instead of",
  "Ninakunywa maji badala ya chai.", "أشرب الماء بدلاً من الشاي.",
  "مركب للاستبدال."),
 ("dhidi ya", "preposition_compound",
  "ضد", "against",
  "Timu yetu inacheza dhidi ya timu nyingine.",
  "فريقنا يلعب ضد فريق آخر.",
  "مركب للمواجهة والمقابلة."),
 ("upande wa", "preposition_compound",
  "جهة / جانب", "side of",
  "Duka liko upande wa kushoto.", "المتجر في الجهة اليسرى.",
  "مركب من كلمة الجهة وحرف إضافة يوافق فئتها."),
 ("karibu na", "preposition_compound",
  "قرب", "near",
  "Shule iko karibu na nyumba yetu.", "المدرسة قرب بيتنا.",
  "مركب من كلمة القرب وحرف المصاحبة."),
 ("mbali na", "preposition_compound",
  "بعيد عن", "far from",
  "Kijiji kiko mbali na mji.", "القرية بعيدة عن المدينة.",
  "مركب من كلمة البعد وحرف المصاحبة."),
 ("pamoja na", "preposition_compound",
  "معاً مع", "together with",
  "Ninaenda sokoni pamoja na mama.", "أذهب إلى السوق مع أمي.",
  "مركب لتقوية المصاحبة."),
 ("kwa ajili ya", "preposition_compound",
  "لأجل", "for the sake of",
  "Ninajifunza Kiswahili kwa ajili ya kazi.",
  "أتعلم السواحيلية لأجل العمل.",
  "مركب من حرف الغاية وكلمة الأجل."),
 ("kwa sababu ya", "preposition_compound",
  "بسبب", "because of",
  "Nimechelewa kwa sababu ya mvua.", "تأخرت بسبب المطر.",
  "مركب لبيان السبب."),
 ("nyumbani", "locative_suffix",
  "في البيت", "at home",
  "Niko nyumbani sasa.", "أنا في البيت الآن.",
  "لاحقة مكان على كلمة البيت."),
 ("shuleni", "locative_suffix",
  "في المدرسة", "at school",
  "Watoto wako shuleni.", "الأطفال في المدرسة.",
  "لاحقة مكان على كلمة المدرسة."),
 ("sokoni", "locative_suffix",
  "في السوق / إلى السوق", "at/to the market",
  "Mama anaenda sokoni.", "أمي تذهب إلى السوق.",
  "لاحقة مكان على كلمة السوق."),
 ("kazini", "locative_suffix",
  "في العمل", "at work",
  "Baba yuko kazini.", "أبي في العمل.",
  "لاحقة مكان على كلمة العمل."),
 ("mjini", "locative_suffix",
  "في المدينة", "in town",
  "Ninaishi mjini.", "أسكن في المدينة.",
  "لاحقة مكان على كلمة المدينة."),
 ("mezani", "locative_suffix",
  "على الطاولة", "on the table",
  "Kikombe kiko mezani.", "الكوب على الطاولة.",
  "لاحقة مكان على كلمة الطاولة."),
 ("mlangoni", "locative_suffix",
  "عند الباب", "at the door",
  "Mgeni amesimama mlangoni.", "الضيف واقف عند الباب.",
  "لاحقة مكان على كلمة الباب."),
 ("jikoni", "locative_suffix",
  "في المطبخ", "in the kitchen",
  "Mama anapika chakula jikoni.", "أمي تطبخ الطعام في المطبخ.",
  "لاحقة مكان على كلمة المطبخ."),
]

SCHEMA = """# Schema v1 — sw mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for sw: Swahili (Kiswahili sanifu, standard), Latin script
(Latn). Noun classes drive concord everywhere: class 1/2 m-/wa-
(mtu/watu, mtoto/watoto), 3/4 m-/mi- (mti/miti, mji/miji), 5/6
ji-/ma- (jicho/macho, gari/magari), 7/8 ki-/vi- (kitabu/vitabu,
chakula/vyakula), 9/10 n-/n- (nyumba, shule), 11/10 u- (ukuta/kuta),
14 u- abstract, 15 ku- infinitive, 16/17/18 pa/ku/mu locative.
Adjectives, possessives (-angu/-ako/-ake/-etu/-enu/-ao), demonstratives
(huyu/hawa, hiki/hivi, hii/hizi), numbers (-wili, -ngapi), -ingi and
-ote, subject prefixes (ni-/u-/a-/tu-/m-/wa-), object infixes,
relative infixes (-cho-, -yo-) and locative copulas (-ko/-po/-mo:
niko, yuko, kiko, viko, iko, yako) all agree with the noun class.
Tenses: -na- present, -li- past, -ta- future, -me- perfect, -ki-
simultaneous/conditional, -nge- conditional, hu- habitual; negative
present changes the final vowel (sisomi), negative past -ku-
(sikusoma), negative future keeps -ta- (sitaenda), not-yet -ja-
(sijasoma). Subjunctive final -e after ni vizuri, lazima and wanting
another person's action. Monosyllabic stems keep ku- (ninakula,
ninakunywa, ninakuja). Applied extension -ia/-ea replaces a separate
preposition (ninamwandikia = I write to him/her).

Preposition delta: Swahili has few simple prepositions (na, kwa,
katika, kwenye, tangu, mpaka, bila, kuhusu, kama, kuliko, kutoka,
kupitia, kuelekea); most relations use compound prepositions with
ya/na (juu ya, chini ya, mbele ya, nyuma ya, ndani ya, nje ya, kando
ya, kati ya, katikati ya, baada ya, kabla ya, badala ya, dhidi ya,
upande wa, karibu na, mbali na, pamoja na, kwa ajili ya, kwa sababu
ya) or the locative suffix -ni (nyumbani, shuleni, sokoni, kazini,
mjini, mezani, mlangoni, jikoni). Going to a person takes kwa, never
-ni. No nominal case is governed, so `governed_case` carries the
construction type (preposition_simple, preposition_compound,
locative_suffix), declared here rather than inventing case government.
Field names use the _sw suffix.

Common fields (every record): `id` sequential unique (SW-MIS/SW-PHR/
SW-PREP), `section`, `lang` = "sw", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_sw`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_sw`, `correct_sw`, `error_type`.
- phrases adds: `phrase_sw`, `category`.
- prepositions adds: `preposition_sw`, `governed_case` (construction).

Arabic fields contain Arabic script only. Swahili fields contain
standard Swahili letters only (a-z; no Arabic, no IPA/romanization —
Swahili is natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية اللغة السواحيلية — sw

- التعريف: Kiswahili، خط Latn. السواحيلية القياسية وحدها في هذا
  التسليم، واللهجات المنطوقة غير مغطاة.
- فئات الأسماء قلب اللغة: فئة الأشخاص مفرداً وجمعاً، وفئة الشجرة
  والمدينة، وفئة العين والسيارة، وفئة الكتاب والطعام، وفئة البيت
  والمدرسة مفرداً وجمعاً بصورة واحدة، وفئة الجدار، وفئة المجردات،
  وفئة المصدر، وفئات المكان الثلاث. التوافق يتبع الفئة في الصفة
  والملكية والإشارة والعدد وكلمة الكثرة وكلمة الكل وبادئة الفاعل
  وضمير المفعول الداخلي وعلامة الوصل وفعل المكان.
- الأزمنة علامات داخل الفعل: الحاضر والماضي والمستقبل والإتمام
  والشرط والعادة. النفي يغير آخر الفعل في الحاضر، وله علامة خاصة
  في الماضي، ويحتفظ بعلامة المستقبل، وصيغة لم بعد خاصة. صيغة
  الالتماس بعد الوجوب والجودة وإرادة فعل الغير. الأفعال القصيرة
  تحتفظ بعلامة المصدر في التصريف. صيغة التوجيه في الفعل تغني عن
  حرف جر منفصل، والمبني للمجهول بعلامة في آخر الفعل.
- حروف الجر قليلة بسيطة، وأكثر العلاقات بمركبات مع حرف الإضافة أو
  المصاحبة، أو بلاحقة المكان على آخر الاسم بمعنى في أو عند أو على.
  الذهاب إلى شخص بحرف منفصل لا بلاحقة مكان. لا حكم حالة للأسماء،
  فحقل الحالة يحمل نوع التركيب مصرّحاً في المخطط.
- حساب الساعات يبدأ من شروق الشمس، فالثالثة صباحاً هي التاسعة.
  تحية الاحترام لكبار السن رسمية، وتحية الأصدقاء القريبة غير
  رسمية، وبقية العبارات محايدة. صيغة الوداع الشائعة ذات الجذر
  الحدودي للفلتر استبعدت من التصميم واستعملت صيغ اللقاء.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (sw)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## SW-ERR-001 — لا حكم حالة لحروف الجر ولاحقة مكان بدلها
- اللغة: sw. الوصف: لا توجد حالة اسمية تحكمها حروف الجر، وأكثر
  علاقات المكان بلاحقة تلتصق بآخر الاسم أو بمركبات مع حرف
  الإضافة، فاختراع قيم حالة كان سيزيف بنية اللغة.
- الدليل الحرفي: سجلات القسم الأربعون بأنواع تركيب مصرّحة: بسيطة
  ومركبة ولاحقة مكان، والدلتا موثقة في المخطط والبطاقة.
- التصنيف: مخطط/خصوصية لغة.
- الحل الدائم: تسجيل نوع التركيب بدل الحالة المخترعة، مع فحص
  آلي لقيمه وبنية كل نوع. الأثر: أربعون سجلاً صادق البنية.
- حكم أمل:

## SW-ERR-002 — توافق فئات الأسماء في كل موضع
- اللغة: sw. الوصف: الصفة والملكية والإشارة والعدد والكثرة والكل
  وبادئة الفاعل وضمير المفعول وعلامة الوصل وفعل المكان تتبع فئة
  الاسم، والقياس على فئة واحدة ينتج أخطاء مؤكدة في بقية الفئات.
- الدليل الحرفي: سجلات أخطاء مستقلة لكل موضع توافق وفئات عدة،
  وكلها مصححة ببادئة فئتها.
- التصنيف: خصوصية لغة.
- الحل الدائم: سجل خطأ لكل موضع توافق ومثال أصلي به، ومراجعة
  مستقلة لكل سجل.
- حكم أمل:

## SW-ERR-003 — النفي والالتماس والأفعال القصيرة
- اللغة: sw. الوصف: نفي الحاضر يغير آخر الفعل، ونفي الماضي
  والمستقبل بعلامتين مختلفتين، وصيغة الالتماس بعد الوجوب والجودة
  وإرادة فعل الغير، والأفعال القصيرة تحتفظ بعلامة المصدر.
- الدليل الحرفي: سجلات أخطاء النفي الثلاثة والالتماس الثلاثة
  والأفعال القصيرة الثلاثة، مصححة كلها في الباني.
- التصنيف: خصوصية لغة.
- الحل الدائم: سجل خطأ لكل صيغة ومثال أصلي بها.
- حكم أمل:

## SW-ERR-004 — وداع حدودي الفلتر استبعد من التصميم
- اللغة: sw. الوصف: صيغة الوداع الشائعة تحمل جذراً حدودياً
  للفلتر، فلم تدخل المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منها، واستعملت صيغ
  اللقاء القريب والغد بدلاً منها.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء جذور الفئات في حظر
  QA مع اختبار سلبي حرفي. الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## SW-ERR-005 — مراجعة مستقلة ثانية كاملة
- اللغة: sw. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها فوجد خطأ مؤكداً واحداً: صيغة مقارنة بصيغة الزيادة قبل
  حرف الإضافة قيلت خاطئة وهي بديل مقبول شائع، فاستبدلت بصيغة
  خاطئة فعلاً بتقديم كلمة الزيادة على الصفة، وعدلت الملاحظة.
  وطبقت ستة تحسينات أسلوبية من عنده: توضيح أهل اللغة باسمهم،
  وتسمية أداة الخلو بدقة، وتوحيد ترجمة التحية، وبيان اتجاهية
  لاحقة السوق، وإزالة التباس تكرار حرف المصاحبة، وتوضيح حساب
  الساعات. صحح الكل في الباني لا في المخرجات، ثم أعيد البناء
  وQA حتى صفر.
- الدليل الحرفي: سجل المقارنة وسجلات التحية والسكن والساعة
  والمحبة والشك والسوق، وبقية السجلات نظيفة عنده والفلاتر
  نظيفة في المئة والخمسين كلها.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، والصيغة
  المقبولة الشائعة لا تقدم خاطئة في سجل أخطاء.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة sw — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe وis وeu وgl (أخطاء 50، عبارات 60، حروف جر 40) بانتظار
  اعتماد أمل، بالسواحيلية القياسية وحدها. دلتا موثقة: حروف بسيطة
  ومركبة ولاحقة مكان، ولا حكم حالة بل نوع تركيب مصرّح في حقل
  الحالة، وتوافق فئات الأسماء في كل موضع.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الوداع الحدودي استبعد
  من التصميم وموثق في ERRORS.md. الاختبار السلبي والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال سواحيلي أصلي وترجمته العربية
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
    return {"id": rid, "section": section, "lang": "sw", "script": "Latn",
            "register": register, "ar_meaning": ar, "en_meaning": en,
            "example_sw": example, "example_ar": example_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(MISTAKES, 1):
        r = base(f"SW-MIS-{i:03d}", "mistakes", "neutral", ar, en, ex, ex_ar, note)
        r.update(wrong_sw=wrong, correct_sw=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in enumerate(PHRASES, 1):
        r = base(f"SW-PHR-{i:03d}", "phrases", reg, ar, en, ex, ex_ar, note)
        r.update(phrase_sw=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in enumerate(PREPOSITIONS, 1):
        r = base(f"SW-PREP-{i:03d}", "prepositions", "neutral", ar, en, ex, ex_ar, note)
        r.update(preposition_sw=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_sw.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "sw"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "sw", "language_name": "Kiswahili",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_sw.py").write_bytes(builder_src)
        (folder / "qa_sw.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-sw.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_sw.py", "qa_sw.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-sw.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/sw: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
