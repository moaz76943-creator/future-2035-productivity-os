#!/usr/bin/env python3
"""Builder for ceb (Cebuano) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and the 50/60/40 counts of the previous
24 languages, awaiting Amal's approval; not claimed to be her schema.
Standard Cebuano only, Latin script (Latn). Cebuano is not Tagalog:
balay house (not bahay), pagkaon food, kan-on cooked rice, bugas
uncooked rice, utanon vegetables, merkado market, eskwelahan school,
higala friend, igsoon sibling, lingkuranan chair, sinina clothes,
lamesa table, dalan road (daan means old), kwarta money, babaye
woman, magtutudlo teacher, tinun-an student, karon now/today,
ugma tomorrow, gahapon yesterday, asa where, ngano why, kanus-a
when, giunsa how, tagpila how much; the Tagalog politeness particle
po is not Cebuano, palihug is please. Case markers: ang common
topic, si personal topic, ni personal genitive/agent, kang personal
oblique, sa common oblique, og indefinite object, ug and, mga
plural. Pronouns: kami excludes the listener, kita includes them;
siya is gender-neutral. Negation: dili for future and non-past,
wala for past, ayaw for prohibition, walay for none/no. Aspect in
actor voice: mo- contemplated, mi- perfective, nag- imperfective
(mokaon, mikaon, nagkaon); mag- verbs take mag-/nag- (magsulat,
nagsulat). Object voice -on with gi- perfective (kaonon, gikaon),
locative -an (ablihan), instrumental i- (isulat), causative pa-
(gipakaon fed, against gikaon ate), ability maka- (makabasa can
read, against mabasa can be read), accidental na- (nahulog fell).
Linker nga, contracted -ng after vowels (bag-ong libro); numbers
take ka and drop mga (duha ka libro). Demonstratives kini near the
speaker, kana near the listener, kadto far; diri here, diha there
near listener, didto far there. naa marks location, adunay/dunay
existence. Particles follow the predicate: na already, pa still or
not yet, ra only, kaayo very. Reciprocal -ay (nagtabangay), and
kaugalingon for oneself. Prepositions govern no nominal case, so
governed_case carries the construction type (preposition_simple /
preposition_compound), declared here rather than inventing case
government; most Cebuano relators are sa-compounds. Arabic fields
are normalised so tanwin al-fath sits on the alef. Run from
anywhere: python3 build_ceb.py regenerates all three ceb deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Wala ko mokaon ugma.", "Dili ko mokaon ugma.", "dili_future",
  "لن آكل غداً", "I will not eat tomorrow.",
  "Dili ko mokaon ugma sa buntag.",
  "لن آكل غداً في الصباح.",
  "نفي المستقبل بأداة، ونفي الماضي بأداة أخرى."),
 ("Dili ko mikaon gahapon.", "Wala ko mikaon gahapon.", "wala_past",
  "لم آكل أمس", "I did not eat yesterday.",
  "Wala ko mikaon gahapon sa gabii.",
  "لم آكل أمس في المساء.",
  "نفي الماضي بأداته الخاصة لا بأداة نفي المستقبل."),
 ("Dili pagdagan dinhi.", "Ayaw pagdagan dinhi.", "ayaw_prohibition",
  "لا تركض هنا", "Do not run here.",
  "Ayaw pagdagan dinhi sa dalan.",
  "لا تركض هنا في الطريق.",
  "النهي بأداته الخاصة مع صيغة المصدر."),
 ("Kita moadto, apan dili ka mouban.",
  "Kami moadto, apan dili ka mouban.", "kami_exclusive",
  "نحن ذاهبون وأنت لن ترافقنا",
  "We are going, but you will not join us.",
  "Kami moadto sa merkado, apan dili ka mouban.",
  "نحن ذاهبون إلى السوق وأنت لن ترافقنا.",
  "ضمير نحن المستثني للمخاطب إذا لم يكن مع الجماعة."),
 ("Kami magtuon, kay apil ka.", "Kita magtuon, kay apil ka.",
  "kita_inclusive",
  "سندرس معاً وأنت معنا", "We will study together, you included.",
  "Magtuon kita karon sa balay.",
  "سندرس معاً الآن في البيت.",
  "ضمير نحن الشامل للمخاطب إذا كان داخل الجماعة."),
 ("Ang Juan magtutudlo.", "Si Juan magtutudlo.", "si_personal",
  "خوان معلم", "Juan is a teacher.",
  "Si Juan magtutudlo sa eskwelahan.",
  "خوان معلم في المدرسة.",
  "أداة خاصة قبل أسماء الأشخاص في موضع الموضوع."),
 ("Si magtutudlo naa sa eskwelahan.",
  "Ang magtutudlo naa sa eskwelahan.", "ang_common",
  "المعلم في المدرسة", "The teacher is at school.",
  "Ang magtutudlo naa sa eskwelahan karon.",
  "المعلم في المدرسة الآن.",
  "الأداة العامة قبل الأسماء المشتركة لا أداة الأشخاص."),
 ("Gusto ko ang tubig.", "Gusto ko og tubig.", "og_indefinite",
  "أريد ماءً", "I want some water.",
  "Gusto ko og tubig, palihug.",
  "أريد ماءً من فضلك.",
  "المفعول غير المحدد بأداة خاصة، والمحدد موضوع بضمير مالك."),
 ("Mopalit ko og pan og gatas.", "Mopalit ko og pan ug gatas.",
  "ug_and",
  "سأشتري خبزاً وحليباً", "I will buy bread and milk.",
  "Mopalit ko og pan ug gatas sa tindahan.",
  "سأشتري خبزاً وحليباً من المتجر.",
  "أداة العطف غير أداة المفعول غير المحدد."),
 ("Ihatag ni sa Juan.", "Ihatag ni kang Juan.", "kang_person",
  "أعط هذا لخوان", "Give this to Juan.",
  "Ihatag ni kang Juan ugma.",
  "أعط هذا لخوان غداً.",
  "أداة خاصة قبل اسم الشخص في موضع المتلقي."),
 ("Balay sa Juan dako.", "Dako ang balay ni Juan.", "ni_possessor",
  "بيت خوان كبير", "Juan's house is big.",
  "Dako ang balay ni Juan duol sa dalan.",
  "بيت خوان كبير قرب الطريق.",
  "مالك اسم الشخص بأداة خاصة لا بأداة المكان العامة."),
 ("Mikaon ko ugma.", "Mokaon ko ugma.", "mo_contemplated",
  "سآكل غداً", "I will eat tomorrow.",
  "Mokaon ko ugma sa buntag.",
  "سآكل غداً في الصباح.",
  "صيغة الحدث المنتظر لبعض الأفعال ببادئة خاصة."),
 ("Mokaon ko gahapon.", "Mikaon ko gahapon.", "mi_perfective",
  "أكلت أمس", "I ate yesterday.",
  "Mikaon ko gahapon sa gabii.",
  "أكلت أمس في المساء.",
  "صيغة الحدث التام من الفعل نفسه ببادئة أخرى."),
 ("Mikaon ko sa pagkakaron.", "Nagkaon ko sa pagkakaron.",
  "nag_imperfective",
  "أنا آكل الآن", "I am eating now.",
  "Nagkaon ko sa pagkakaron, kadali lang.",
  "أنا آكل الآن، انتظر لحظة.",
  "صيغة الحدث الجاري ببادئة ثالثة."),
 ("Moluto ko og pagkaon ugma.", "Magluto ko og pagkaon ugma.",
  "mag_contemplated",
  "سأطبخ طعاماً غداً", "I will cook food tomorrow.",
  "Magluto ko og pagkaon ugma sa hapon.",
  "سأطبخ طعاماً غداً بعد الظهر.",
  "أفعال كثيرة تأخذ بادئة نشاط لا بادئة الحدث المنتظر."),
 ("Magsulat ko gahapon.", "Nagsulat ko gahapon.", "nag_perfective",
  "كتبت أمس", "I wrote yesterday.",
  "Nagsulat ko gahapon sa gabii.",
  "كتبت أمس في المساء.",
  "ماضي أفعال النشاط ببادئة الماضي والجاري معاً."),
 ("Mokaon nako ang kan-on.", "Kaonon nako ang kan-on.",
  "on_object_voice",
  "سآكل الأرز", "I will eat the rice.",
  "Kaonon nako ang kan-on karon.",
  "سآكل الأرز الآن.",
  "إذا كان المفعول المحدد موضوعاً جاء الفعل بلاحقة المفعول."),
 ("Kaonon nako ang kan-on gahapon.",
  "Gikaon nako ang kan-on gahapon.", "gi_object_perfective",
  "أكلت الأرز أمس", "I ate the rice yesterday.",
  "Gikaon nako ang kan-on gahapon sa gabii.",
  "أكلت الأرز أمس في المساء.",
  "ماضي صيغة المفعول ببادئة خاصة قبل الجذر."),
 ("Ablihon nako ang pultahan.", "Ablihan nako ang pultahan.",
  "an_locative",
  "سأفتح الباب", "I will open the door.",
  "Ablihan nako ang pultahan karon.",
  "سأفتح الباب الآن.",
  "بعض الأفعال تأخذ لاحقة المكان لا لاحقة المفعول."),
 ("Sulaton nako ang lapis.", "Isulat nako ang lapis.",
  "i_instrumental",
  "سأكتب بالقلم الرصاص", "I will write with the pencil.",
  "Isulat nako ang lapis sa papel.",
  "سأكتب بالقلم الرصاص على الورقة.",
  "الأداة موضوعاً ببادئة خاصة قبل الفعل."),
 ("Balay dako kini.", "Dako nga balay kini.", "linker_nga",
  "هذا بيت كبير", "This is a big house.",
  "Dako nga balay kini duol sa merkado.",
  "هذا بيت كبير قرب السوق.",
  "أداة ربط بين الاسم وصفته لا تحذف."),
 ("Bag-o libro kini.", "Bag-ong libro kini.", "linker_ng",
  "هذا كتاب جديد", "This is a new book.",
  "Bag-ong libro kini para nimo.",
  "هذا كتاب جديد لك.",
  "أداة الربط تختصر وتلتصق بما قبلها بعد حرف علة."),
 ("Ang mga akong higala naa dinhi.",
  "Ang akong mga higala naa dinhi.", "possessive_plural_order",
  "أصدقائي هنا", "My friends are here.",
  "Ang akong mga higala naa dinhi karon.",
  "أصدقائي هنا الآن.",
  "المالك قبل علامة الجمع لا بعدها."),
 ("Duha libro ang naa sa lamesa.", "Duha ka libro ang naa sa lamesa.",
  "number_ka",
  "كتابان على الطاولة", "Two books are on the table.",
  "Duha ka libro ang naa sa lamesa karon.",
  "كتابان على الطاولة الآن.",
  "العدد يربط بالمعدود بأداة خاصة وتسقط علامة الجمع."),
 ("Kana nga libro naa sa akong kamot.",
  "Kini nga libro naa sa akong kamot.", "kini_near_speaker",
  "هذا الكتاب في يدي", "This book is in my hand.",
  "Kini nga libro naa sa akong kamot karon.",
  "هذا الكتاب في يدي الآن.",
  "اسم إشارة القريب من المتكلم غير اسم إشارة القريب من المخاطب."),
 ("Kini nga balay layo kaayo didto.",
  "Kadto nga balay layo kaayo didto.", "kadto_far",
  "ذلك البيت بعيد جداً هناك", "That house over there is very far.",
  "Kadto nga balay layo kaayo didto sa bukid.",
  "ذلك البيت بعيد جداً هناك عند الجبل.",
  "اسم إشارة البعيد عن الطرفين له صيغة خاصة."),
 ("Naa siya diri, layo kaayo.", "Naa siya didto, layo kaayo.",
  "didto_far_place",
  "هو هناك بعيد جداً", "He is over there, very far.",
  "Naa siya didto, layo kaayo dinhi.",
  "هو هناك بعيد جداً عن هنا.",
  "ظرف المكان البعيد غير ظرف مكان المتكلم."),
 ("Adunay siya sa balay.", "Naa siya sa balay.", "naa_location",
  "هو في البيت", "He is at home.",
  "Naa siya sa balay karon.",
  "هو في البيت الآن.",
  "أداة المكان للشخص الموجود، وأداة الوجود لشيء موجود."),
 ("Wala tubig dinhi.", "Walay tubig dinhi.", "walay_none",
  "لا يوجد ماء هنا", "There is no water here.",
  "Walay tubig dinhi karon.",
  "لا يوجد ماء هنا الآن.",
  "نفي الوجود بصيغة ملتصقة بأداة الربط."),
 ("Unsa ang tawo nga miabot?", "Kinsa ang tawo nga miabot?",
  "kinsa_who",
  "من الشخص الذي وصل؟", "Who is the person who arrived?",
  "Kinsa ang tawo nga miabot gahapon?",
  "من الشخص الذي وصل أمس؟",
  "أداة سؤال الأشخاص غير أداة سؤال الأشياء."),
 ("Dako kini kaysa kana.", "Mas dako kini kaysa kana.",
  "mas_comparative",
  "هذا أكبر من ذلك", "This is bigger than that.",
  "Mas dako kini nga balay kaysa kana.",
  "هذا البيت أكبر من ذلك.",
  "المقارنة القياسية بأداة قبل الصفة، وحذفها عامي مفهوم."),
 ("Kaayo init karon.", "Init kaayo karon.", "kaayo_position",
  "الجو حار جداً الآن", "It is very hot now.",
  "Init kaayo karon sa hapon.",
  "الجو حار جداً بعد الظهر.",
  "أداة الشدة بعد الصفة لا قبلها."),
 ("Na human ko.", "Human na ko.", "na_already_position",
  "لقد انتهيت", "I am already done.",
  "Human na ko sa akong trabaho.",
  "لقد انتهيت من عملي.",
  "أداة الإتمام بعد الخبر لا قبله."),
 ("Wala ko pa mahuman.", "Wala pa ko mahuman.", "pa_not_yet_order",
  "لم أنته بعد", "I am not done yet.",
  "Wala pa ko mahuman sa akong trabaho.",
  "لم أنته بعد من عملي.",
  "أداة لم بعد قبل الضمير في ترتيب الأدوات الصغيرة."),
 ("Ra duol ang merkado.", "Duol ra ang merkado.", "ra_only_position",
  "السوق قريب فقط", "The market is just near.",
  "Duol ra ang merkado dinhi.",
  "السوق قريب فقط من هنا.",
  "أداة الحصر بعد الخبر لا قبله."),
 ("Gitan-aw nako ako.", "Gitan-aw nako ang akong kaugalingon.",
  "kaugalingon_reflexive",
  "رأيت نفسي", "I saw myself.",
  "Gitan-aw nako ang akong kaugalingon sa samin.",
  "رأيت نفسي في المرآة.",
  "النفس بكلمة خاصة لا بتكرار الضمير وحده."),
 ("Nagtabangay ko.", "Nagtabangay mi.", "ay_reciprocal",
  "نحن نساعد بعضنا بعضاً", "We help each other.",
  "Nagtabangay mi sa trabaho.",
  "نحن نساعد بعضنا بعضاً في العمل.",
  "صيغة التبادل تحتاج جماعة لا مفرداً."),
 ("Gikaon nako ang bata.", "Gipakaon nako ang bata.",
  "pa_causative",
  "أطعمت الطفل", "I fed the child.",
  "Gipakaon nako ang bata karon.",
  "أطعمت الطفل الآن.",
  "بادئة التسبب تجعل الفعل إطعاماً لا أكلاً للطفل."),
 ("Mabasa ko og libro.", "Makabasa ko og libro.", "maka_ability",
  "أستطيع قراءة كتاب", "I can read a book.",
  "Makabasa ko og libro karon.",
  "أستطيع قراءة كتاب الآن.",
  "قدرة الفاعل ببادئة، وقابلية الشيء للفعل بصيغة أخرى."),
 ("Gihulog ang baso.", "Nahulog ang baso.", "na_accidental",
  "سقط الكوب", "The glass fell.",
  "Nahulog ang baso sa salog.",
  "سقط الكوب على الأرضية.",
  "الحدوث غير المقصود ببادئة، وصيغة الإسقاط عمداً صحيحة بمعناها."),
 ("Dako ang bahay.", "Dako ang balay.", "tagalog_bahay",
  "البيت كبير", "The house is big.",
  "Dako ang balay duol sa dalan.",
  "البيت كبير وقرب الطريق.",
  "كلمة البيت في هذه اللغة غير كلمتها في اللغة القريبة."),
 ("Lami ang pagkain.", "Lami ang pagkaon.", "tagalog_pagkain",
  "الطعام لذيذ", "The food is delicious.",
  "Lami ang pagkaon sa lamesa.",
  "الطعام على الطاولة لذيذ.",
  "كلمة الطعام ببادئة ولاحقة مختلفتين عن اللغة القريبة."),
 ("Gusto ko og kanin.", "Gusto ko og kan-on.", "tagalog_kanin",
  "أريد أرزاً مطبوخاً", "I want cooked rice.",
  "Gusto ko og kan-on ug isda.",
  "أريد أرزاً مطبوخاً وسمكاً.",
  "الأرز المطبوخ كلمة خاصة، وغير المطبوخ كلمة أخرى."),
 ("Mopalit ko og gulay.", "Mopalit ko og utanon.", "tagalog_gulay",
  "سأشتري خضاراً", "I will buy vegetables.",
  "Mopalit ko og utanon sa merkado.",
  "سأشتري خضاراً من السوق.",
  "كلمة الخضار مختلفة عن كلمتها في اللغة القريبة."),
 ("Asa ang palengke?", "Asa ang merkado?", "tagalog_palengke",
  "أين السوق؟", "Where is the market?",
  "Asa ang merkado dinhi?",
  "أين السوق هنا؟",
  "كلمة السوق كلمة دخيلة قديمة مستقرة في هذه اللغة."),
 ("Moadto ko sa paaralan.", "Moadto ko sa eskwelahan.",
  "tagalog_paaralan",
  "سأذهب إلى المدرسة", "I will go to school.",
  "Moadto ko sa eskwelahan ugma.",
  "سأذهب إلى المدرسة غداً.",
  "كلمة المدرسة مختلفة عن كلمتها في اللغة القريبة."),
 ("Maayo siya nga kaibigan.", "Maayo siya nga higala.",
  "tagalog_kaibigan",
  "هو صديق جيد", "He is a good friend.",
  "Maayo siya nga higala nako.",
  "هو صديق جيد لي.",
  "كلمة الصديق مختلفة عن كلمتها في اللغة القريبة."),
 ("Duha ang akong kapatid.", "Duha ang akong igsoon.",
  "tagalog_kapatid",
  "عندي أخوان أو أختان", "I have two siblings.",
  "Duha ang akong igsoon sa balay.",
  "عندي أخوان أو أختان في البيت.",
  "كلمة الأخ أو الأخت واحدة لا جنس فيها."),
 ("Lingkod ka sa upuan.", "Lingkod ka sa lingkuranan.",
  "tagalog_upuan",
  "اجلس على الكرسي", "Sit on the chair.",
  "Lingkod ka sa lingkuranan duol sa lamesa.",
  "اجلس على الكرسي قرب الطاولة.",
  "اسم الكرسي مشتق من فعل الجلوس في هذه اللغة."),
 ("Bag-o ang akong damit.", "Bag-o ang akong sinina.",
  "tagalog_damit",
  "ملابسي جديدة", "My clothes are new.",
  "Bag-o ang akong sinina karon.",
  "ملابسي جديدة الآن.",
  "كلمة الملابس مختلفة عن كلمتها في اللغة القريبة."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Maayong buntag!", "greeting", "neutral",
  "صباح الخير", "Good morning!",
  "Maayong buntag, kumusta ka karon?",
  "صباح الخير، كيف حالك اليوم؟",
  "تحية الصباح بصيغة صفة الخير وأداة الربط."),
 ("Maayong hapon!", "greeting", "neutral",
  "طاب بعد ظهرك", "Good afternoon!",
  "Maayong hapon, asa ka moadto?",
  "طاب بعد ظهرك، إلى أين تذهب؟",
  "تحية بعد الظهر بكلمة خاصة لهذا الوقت."),
 ("Maayong gabii!", "greeting", "neutral",
  "مساء الخير", "Good evening!",
  "Maayong gabii, human na ka og kaon?",
  "مساء الخير، هل انتهيت من الأكل؟",
  "تحية المساء والليل بصيغة واحدة."),
 ("Kumusta ka?", "greeting", "neutral",
  "كيف حالك؟", "How are you?",
  "Kumusta ka karon, higala?",
  "كيف حالك اليوم يا صديقي؟",
  "سؤال الحال مشترك مع اللغة القريبة ومستقر هنا."),
 ("Maayong pag-abot!", "greeting", "formal",
  "أهلاً وسهلاً", "Welcome!",
  "Maayong pag-abot sa among balay!",
  "أهلاً وسهلاً في بيتنا!",
  "ترحيب رسمي بصيغة اسم الوصول."),
 ("Magkita ta ugma.", "farewell", "neutral",
  "نلتقي غداً", "See you tomorrow.",
  "Magkita ta ugma sa buntag.",
  "نلتقي غداً في الصباح.",
  "وداع بلقاء قادم وضمير شامل للمخاطب."),
 ("Amping!", "farewell", "informal",
  "انتبه لنفسك", "Take care!",
  "Amping sa dalan, higala!",
  "انتبه لنفسك في الطريق يا صديقي!",
  "وداع ودي قصير بفعل الانتباه."),
 ("Daghang salamat.", "polite", "formal",
  "شكراً جزيلاً", "Thank you very much.",
  "Daghang salamat sa imong tabang.",
  "شكراً جزيلاً على مساعدتك.",
  "شكر رسمي بكلمة الكثرة قبل كلمة الشكر."),
 ("Salamat kaayo.", "polite", "neutral",
  "شكراً كثيراً", "Thanks a lot.",
  "Salamat kaayo sa pagkaon.",
  "شكراً كثيراً على الطعام.",
  "شدة الشكر بأداة الشدة بعد كلمة الشكر."),
 ("Walay sapayan.", "polite", "neutral",
  "على الرحب والسعة", "You are welcome.",
  "Walay sapayan, higala.",
  "على الرحب والسعة يا صديقي.",
  "جواب الشكر بنفي المشكلة أو العائق."),
 ("Palihug.", "polite", "formal",
  "من فضلك", "Please.",
  "Palihug, tabangi ko dinhi.",
  "من فضلك ساعدني هنا.",
  "أداة الطلب المهذب، ولا أداة احترام دخيلة هنا."),
 ("Pasayloa ko.", "polite", "formal",
  "اعذرني", "Excuse me.",
  "Pasayloa ko, asa ang merkado?",
  "اعذرني، أين السوق؟",
  "اعتذار وطلب انتباه بصيغة أمر مهذبة."),
 ("Mahimo ba nga mangutana ko?", "polite", "formal",
  "هل يمكنني أن أسأل؟", "May I ask?",
  "Mahimo ba nga mangutana ko karon?",
  "هل يمكنني أن أسأل الآن؟",
  "طلب إذن بصيغة الإمكان وأداة السؤال."),
 ("Oo.", "basic", "neutral",
  "نعم", "Yes.",
  "Oo, moadto ko ugma.",
  "نعم، سأذهب غداً.",
  "إيجاب قصير مشترك مع اللغة القريبة."),
 ("Dili.", "basic", "neutral",
  "لا", "No.",
  "Dili, dili ko moadto karon.",
  "لا، لن أذهب الآن.",
  "نفي قصير بأداة نفي المستقبل والخبر."),
 ("Tingali.", "basic", "neutral",
  "ربما", "Maybe.",
  "Tingali moulan ugma.",
  "ربما تمطر غداً.",
  "احتمال بكلمة خاصة في أول الجملة."),
 ("Wala ko kabalo.", "basic", "neutral",
  "لا أعرف", "I do not know.",
  "Wala ko kabalo asa siya.",
  "لا أعرف أين هو.",
  "نفي المعرفة بصيغة خاصة لا تتغير."),
 ("Nasabtan nako.", "basic", "neutral",
  "فهمت", "I understand.",
  "Nasabtan nako ang leksyon karon.",
  "فهمت الدرس الآن.",
  "فهم تام بصيغة المفعول التامة."),
 ("Wala ko kasabot.", "basic", "neutral",
  "لم أفهم", "I do not understand.",
  "Wala ko kasabot sa leksyon.",
  "لم أفهم الدرس.",
  "نفي الفهم بصيغة خاصة بعد أداة النفي."),
 ("Palihug hinay-hinay og sulti.", "basic", "formal",
  "تكلم ببطء من فضلك", "Please speak slowly.",
  "Palihug hinay-hinay og sulti karon.",
  "تكلم ببطء من فضلك الآن.",
  "طلب مهذب بتكرار صفة البطء."),
 ("Unsa ni?", "question", "neutral",
  "ما هذا؟", "What is this?",
  "Unsa ni nga butang dinhi?",
  "ما هذا الشيء هنا؟",
  "سؤال الأشياء القريبة من المتكلم."),
 ("Kinsa siya?", "question", "neutral",
  "من هو؟", "Who is he?",
  "Kinsa tong tawhana didto?",
  "من ذلك الشخص هناك؟",
  "سؤال الأشخاص وضمير الغائب بلا جنس."),
 ("Asa ang merkado?", "question", "neutral",
  "أين السوق؟", "Where is the market?",
  "Asa ang merkado dinhi sa lungsod?",
  "أين السوق هنا في البلدة؟",
  "سؤال المكان والاتجاه بأداة واحدة."),
 ("Tagpila ni?", "question", "neutral",
  "كم ثمن هذا؟", "How much is this?",
  "Tagpila ni nga libro?",
  "كم ثمن هذا الكتاب؟",
  "سؤال الثمن بصيغة خاصة قبل اسم الإشارة."),
 ("Mahal kaayo.", "shopping", "neutral",
  "غالي جداً", "Very expensive.",
  "Mahal kaayo ni nga bag.",
  "هذه الحقيبة غالية جداً.",
  "صفة الغلاء مشتركة وأداة الشدة بعدها."),
 ("Barato ra.", "shopping", "neutral",
  "رخيص فقط", "It is just cheap.",
  "Barato ra ni nga pan.",
  "هذا الخبز رخيص فقط.",
  "أداة الحصر تخفف الحكم على الثمن."),
 ("Gusto ko og tubig.", "need", "neutral",
  "أريد ماءً", "I want some water.",
  "Gusto ko og tubig karon, palihug.",
  "أريد ماءً الآن من فضلك.",
  "الرغبة بمفعول غير محدد."),
 ("Kinahanglan nako og tabang.", "need", "neutral",
  "أحتاج إلى مساعدة", "I need help.",
  "Kinahanglan nako og tabang karon.",
  "أحتاج إلى مساعدة الآن.",
  "الحاجة بكلمة خاصة وضمير المالك بعدها."),
 ("Gutom ko.", "feeling", "neutral",
  "أنا جائع", "I am hungry.",
  "Gutom ko karon, mokaon ta.",
  "أنا جائع الآن، لنأكل معاً.",
  "خبر الجوع قبل الضمير بلا فعل كون."),
 ("Uhaw ko.", "feeling", "neutral",
  "أنا عطشان", "I am thirsty.",
  "Uhaw ko, gusto ko og tubig.",
  "أنا عطشان، أريد ماءً.",
  "خبر العطش بصيغة واحدة للجنسين."),
 ("Kapoy ko.", "feeling", "neutral",
  "أنا متعب", "I am tired.",
  "Kapoy ko karon sa trabaho.",
  "أنا متعب اليوم من العمل.",
  "خبر التعب قبل الضمير."),
 ("Tabang palihug!", "need", "neutral",
  "مساعدة من فضلك", "Help, please!",
  "Tabang palihug, bug-at kini!",
  "مساعدة من فضلك، هذا ثقيل!",
  "طلب عاجل مهذب بكلمة المساعدة أولاً."),
 ("Kadali lang.", "basic", "informal",
  "انتظر لحظة", "Wait a moment.",
  "Kadali lang, mobalik ko dayon.",
  "انتظر لحظة، سأعود فوراً.",
  "طلب انتظار قصير ودي."),
 ("Ayaw kabalaka.", "encouragement", "neutral",
  "لا تقلق", "Do not worry.",
  "Ayaw kabalaka, maayo ang tanan.",
  "لا تقلق، كل شيء بخير.",
  "نهي عن القلق بأداة النهي."),
 ("Okay ra ko.", "feeling", "informal",
  "أنا بخير", "I am okay.",
  "Okay ra ko karon, salamat.",
  "أنا بخير اليوم، شكراً.",
  "جواب ودي بأداة الحصر بعد كلمة القبول."),
 ("Dili maayo akong gibati.", "health", "neutral",
  "لا أشعر أنني بخير", "I do not feel well.",
  "Dili maayo akong gibati karon.",
  "لا أشعر أنني بخير اليوم.",
  "نفي حسن الشعور بصيغة المفعول."),
 ("Sakit akong ulo.", "health", "neutral",
  "رأسي يؤلمني", "My head hurts.",
  "Sakit akong ulo karon sa buntag.",
  "رأسي يؤلمني هذا الصباح.",
  "خبر الألم قبل العضو المالك."),
 ("Kinahanglan ko og doktor.", "health", "neutral",
  "أحتاج إلى طبيب", "I need a doctor.",
  "Kinahanglan ko og doktor karon dayon.",
  "أحتاج إلى طبيب الآن فوراً.",
  "حاجة عاجلة بمفعول غير محدد."),
 ("Asa ang ospital?", "health", "neutral",
  "أين المستشفى؟", "Where is the hospital?",
  "Asa ang ospital dinhi sa lungsod?",
  "أين المستشفى هنا في البلدة؟",
  "سؤال مكان بصيغة بسيطة."),
 ("Diretso lang.", "direction", "neutral",
  "مباشرة فقط", "Straight ahead.",
  "Diretso lang sa dalan.",
  "مباشرة فقط في الطريق.",
  "اتجاه بأداة الحصر بعد ظرف الاستقامة."),
 ("Liko sa tuo.", "direction", "neutral",
  "انعطف يميناً", "Turn right.",
  "Liko sa tuo duol sa tindahan.",
  "انعطف يميناً قرب المتجر.",
  "كلمة اليمين خاصة بهذه اللغة."),
 ("Liko sa wala.", "direction", "neutral",
  "انعطف يساراً", "Turn left.",
  "Liko sa wala duol sa eskwelahan.",
  "انعطف يساراً قرب المدرسة.",
  "كلمة اليسار تشبه أداة النفي والسياق يفرق."),
 ("Hunong dinhi palihug.", "direction", "formal",
  "توقف هنا من فضلك", "Stop here, please.",
  "Hunong dinhi palihug duol sa merkado.",
  "توقف هنا من فضلك قرب السوق.",
  "طلب توقف مهذب بظرف مكان المتكلم."),
 ("Duol ra dinhi.", "direction", "neutral",
  "قريب من هنا فقط", "It is just near here.",
  "Duol ra dinhi ang tindahan.",
  "المتجر قريب من هنا فقط.",
  "قرب مخفف بأداة الحصر."),
 ("Layo kaayo.", "direction", "neutral",
  "بعيد جداً", "Very far.",
  "Layo kaayo ang balay didto.",
  "البيت هناك بعيد جداً.",
  "بعد شديد بأداة الشدة بعد الصفة."),
 ("Pila ka minuto?", "time", "neutral",
  "كم دقيقة؟", "How many minutes?",
  "Pila ka minuto ang biyahe?",
  "كم دقيقة تستغرق الرحلة؟",
  "سؤال العدد مع أداة ربط العدد بالمعدود."),
 ("Unsang orasa na?", "time", "neutral",
  "كم الساعة الآن؟", "What time is it now?",
  "Unsang orasa na karon sa buntag?",
  "كم الساعة الآن في الصباح؟",
  "سؤال الوقت بانكماش أداة الربط بعد حرف علة."),
 ("Alas otso na.", "time", "neutral",
  "الساعة الثامنة بالفعل", "It is eight o'clock already.",
  "Alas otso na sa buntag karon.",
  "الساعة الثامنة صباحاً بالفعل.",
  "وقت الساعة بصيغة دخيلة مستقرة وأداة الإتمام."),
 ("Unya na lang.", "time", "informal",
  "لاحقاً إذن", "Later then.",
  "Unya na lang ta magkita.",
  "نلتقي لاحقاً إذن.",
  "تأجيل ودي بأداتي الإتمام والحصر."),
 ("Ugma na lang.", "time", "informal",
  "غداً إذن", "Tomorrow then.",
  "Ugma na lang ta moadto.",
  "نذهب غداً إذن معاً.",
  "تأجيل إلى الغد بصيغة ودية."),
 ("Dali na!", "basic", "informal",
  "أسرع", "Hurry up!",
  "Dali na, ulahi na ta!",
  "أسرع، تأخرنا!",
  "حث ودي بأداة الإتمام."),
 ("Anhi dinhi.", "direction", "neutral",
  "تعال هنا", "Come here.",
  "Anhi dinhi duol nako.",
  "تعال هنا قربي.",
  "فعل المجيء إلى مكان المتكلم غير فعل الذهاب."),
 ("Mobalik ko dayon.", "basic", "neutral",
  "سأعود فوراً", "I will be right back.",
  "Mobalik ko dayon dinhi.",
  "سأعود فوراً إلى هنا.",
  "عودة قريبة بصيغة الحدث المنتظر."),
 ("Andam na ko.", "basic", "neutral",
  "أنا جاهز", "I am ready.",
  "Andam na ko moadto karon.",
  "أنا جاهز للذهاب الآن.",
  "جاهزية بأداة الإتمام بعد الصفة."),
 ("Maayo kaayo!", "encouragement", "neutral",
  "جيد جداً", "Very good!",
  "Maayo kaayo ang imong trabaho!",
  "عملك جيد جداً!",
  "ثناء بصفة الخير وأداة الشدة."),
 ("Nindot kaayo!", "encouragement", "neutral",
  "جميل جداً", "Very nice!",
  "Nindot kaayo ang balay dinhi!",
  "البيت هنا جميل جداً!",
  "صفة الجمال خاصة بهذه اللغة."),
 ("Lami kaayo!", "food", "neutral",
  "لذيذ جداً", "Very delicious!",
  "Lami kaayo ang pagkaon dinhi!",
  "الطعام هنا لذيذ جداً!",
  "صفة اللذة قبل أداة الشدة."),
 ("Pahalipay!", "encouragement", "formal",
  "تهانينا", "Congratulations!",
  "Pahalipay sa imong kalampusan!",
  "تهانينا على نجاحك!",
  "تهنئة رسمية باسم مشتق من صفة الفرح."),
 ("Padayon lang.", "encouragement", "neutral",
  "واصل فقط", "Keep going.",
  "Padayon lang sa imong trabaho.",
  "واصل فقط في عملك.",
  "تشجيع على الاستمرار بأداة الحصر."),
 ("Amping sa biyahe.", "farewell", "neutral",
  "رحلة آمنة", "Safe trip.",
  "Amping sa biyahe ugma, higala.",
  "رحلة آمنة غداً يا صديقي.",
  "وداع سفر بفعل الانتباه لا بتمني الحظ."),
]

# prepositions: (form, construction, register, ar, en, example,
#                example_ar, note)
PREPOSITIONS = [
 ("sa", "preposition_simple", "neutral",
  "في / عند / على / إلى", "in / at / on / to",
  "Naa ang libro sa lamesa.",
  "الكتاب على الطاولة.",
  "أداة المكان والاتجاه العامة قبل الأسماء المشتركة."),
 ("gikan", "preposition_simple", "neutral",
  "من", "from",
  "Gikan ko sa Sugbo.",
  "أنا من سيبو.",
  "أداة المصدر وغالباً تتبعها أداة المكان العامة."),
 ("padulong", "preposition_simple", "neutral",
  "نحو / إلى", "towards",
  "Padulong ko sa merkado karon.",
  "أنا متجه إلى السوق الآن.",
  "أداة الاتجاه قبل اسم المكان."),
 ("hangtod", "preposition_simple", "neutral",
  "حتى", "until",
  "Maghulat ko hangtod ugma.",
  "سأنتظر حتى غداً.",
  "أداة نهاية الزمان أو المكان."),
 ("sukad", "preposition_simple", "neutral",
  "منذ", "since",
  "Sukad gahapon, nagtuon ko.",
  "منذ أمس وأنا أدرس.",
  "أداة بداية الزمان الماضي."),
 ("human", "preposition_simple", "neutral",
  "بعد", "after",
  "Human sa klase, mouli ko.",
  "بعد الدرس سأعود إلى البيت.",
  "أداة ما بعد الحدث وغالباً مع أداة المكان العامة."),
 ("uban", "preposition_simple", "neutral",
  "مع", "with",
  "Uban ko nimo ugma.",
  "سأرافقك غداً.",
  "أداة المرافقة وتستعمل فعلاً أيضاً."),
 ("walay", "preposition_simple", "neutral",
  "بلا / دون", "without",
  "Mokaon ko walay kutsara.",
  "سآكل بلا ملعقة.",
  "صيغة نفي الوجود الملتصقة بمعنى دون."),
 ("para sa", "preposition_compound", "neutral",
  "لأجل / لـ", "for",
  "Kini nga libro para sa bata.",
  "هذا الكتاب للطفل.",
  "أداة المنفعة قبل الاسم المشترك، وقبل الشخص بأداته الخاصة."),
 ("atubangan sa", "preposition_compound", "neutral",
  "أمام", "in front of",
  "Naa ang sakyanan atubangan sa balay.",
  "السيارة أمام البيت.",
  "اسم مكان مركب من الوجه وأداة المكان."),
 ("likod sa", "preposition_compound", "neutral",
  "خلف", "behind",
  "Naa ang tanaman likod sa balay.",
  "الحديقة خلف البيت.",
  "اسم مكان مركب من الظهر وأداة المكان."),
 ("ibabaw sa", "preposition_compound", "neutral",
  "فوق / على", "on top of",
  "Naa ang bag ibabaw sa lamesa.",
  "الحقيبة فوق الطاولة.",
  "اسم مكان مركب لما فوق السطح."),
 ("ilalom sa", "preposition_compound", "neutral",
  "تحت", "under",
  "Naa ang iring ilalom sa lamesa.",
  "القط تحت الطاولة.",
  "اسم مكان مركب لما تحت الشيء."),
 ("sulod sa", "preposition_compound", "neutral",
  "داخل", "inside",
  "Naa ang tubig sulod sa baso.",
  "الماء داخل الكوب.",
  "اسم مكان مركب للداخل."),
 ("gawas sa", "preposition_compound", "neutral",
  "خارج", "outside",
  "Naa ang bata gawas sa balay.",
  "الطفل خارج البيت.",
  "اسم مكان مركب للخارج."),
 ("tupad sa", "preposition_compound", "neutral",
  "بجانب", "beside",
  "Naa ang tindahan tupad sa eskwelahan.",
  "المتجر بجانب المدرسة.",
  "اسم مكان مركب للمجاورة المباشرة."),
 ("duol sa", "preposition_compound", "neutral",
  "قرب", "near",
  "Duol sa merkado ang among balay.",
  "بيتنا قرب السوق.",
  "صفة قرب مركبة مع أداة المكان."),
 ("layo sa", "preposition_compound", "neutral",
  "بعيد عن", "far from",
  "Layo sa lungsod ang bukid.",
  "الجبل بعيد عن البلدة.",
  "صفة بعد مركبة مع أداة المكان."),
 ("taliwala sa", "preposition_compound", "neutral",
  "بين", "between",
  "Naa ang dalan taliwala sa duha ka balay.",
  "الطريق بين بيتين.",
  "اسم مكان مركب لما بين شيئين."),
 ("palibot sa", "preposition_compound", "neutral",
  "حول", "around",
  "Naa ang mga kahoy palibot sa balay.",
  "الأشجار حول البيت.",
  "اسم مكان مركب للإحاطة."),
 ("atbang sa", "preposition_compound", "neutral",
  "مقابل", "across from",
  "Naa ang tindahan atbang sa merkado.",
  "المتجر مقابل السوق.",
  "اسم مكان مركب للمقابلة عبر الطريق."),
 ("daplin sa", "preposition_compound", "neutral",
  "على جانب", "alongside",
  "Naglakaw ko daplin sa dalan.",
  "مشيت على جانب الطريق.",
  "اسم مكان مركب لحافة الشيء وجانبه."),
 ("tungod sa", "preposition_compound", "neutral",
  "بسبب", "because of",
  "Ulahi ko tungod sa ulan.",
  "تأخرت بسبب المطر.",
  "أداة سبب قبل الاسم المشترك."),
 ("tungod kang", "preposition_compound", "neutral",
  "بسبب شخص", "because of a person",
  "Nalipay ko tungod kang Ana.",
  "فرحت بسبب آنا.",
  "أداة سبب قبل اسم الشخص بأداته الخاصة."),
 ("mahitungod sa", "preposition_compound", "neutral",
  "عن / بخصوص", "about",
  "Nagsulti mi mahitungod sa trabaho.",
  "تحدثنا عن العمل.",
  "أداة موضوع الحديث مركبة."),
 ("sumala sa", "preposition_compound", "neutral",
  "وفقاً لـ", "according to",
  "Sumala sa magtutudlo, ugma ang klase.",
  "وفقاً للمعلم الدرس غداً.",
  "أداة مصدر القول أو القاعدة."),
 ("batok sa", "preposition_compound", "neutral",
  "ضد / على", "against",
  "Naa ang lingkuranan batok sa bungbong.",
  "الكرسي على الجدار.",
  "أداة مقابلة واتكاء مركبة."),
 ("pinaagi sa", "preposition_compound", "neutral",
  "بواسطة / عبر", "through / by means of",
  "Nagpadala ko og sulat pinaagi sa higala.",
  "أرسلت رسالة بواسطة صديق.",
  "أداة وسيلة مركبة من صيغة سبب."),
 ("alang sa", "preposition_compound", "formal",
  "لأجل", "for",
  "Kini nga tabang alang sa mga bata.",
  "هذه المساعدة لأجل الأطفال.",
  "صيغة رسمية لأداة المنفعة."),
 ("ngadto sa", "preposition_compound", "neutral",
  "إلى / نحو", "to / towards",
  "Moadto ko ngadto sa lungsod ugma.",
  "سأذهب إلى البلدة غداً.",
  "أداة اتجاه مركبة نحو مكان."),
 ("kilid sa", "preposition_compound", "neutral",
  "جانب", "side of",
  "Naa ang pultahan kilid sa bintana.",
  "الباب بجانب النافذة.",
  "اسم مكان مركب لجانب الشيء."),
 ("tunga sa", "preposition_compound", "neutral",
  "وسط", "middle of",
  "Naa ang lamesa tunga sa lawak.",
  "الطاولة وسط الغرفة.",
  "اسم مكان مركب لوسط المكان."),
 ("unahan sa", "preposition_compound", "neutral",
  "أمام / بعد", "ahead of / beyond",
  "Naa ang merkado unahan sa tulay.",
  "السوق بعد الجسر.",
  "اسم مكان مركب لما يتقدم الشيء."),
 ("ubos sa", "preposition_compound", "neutral",
  "أسفل / أقل من", "below / less than",
  "Ubos sa lamesa ang bag.",
  "الحقيبة أسفل الطاولة.",
  "اسم مكان مركب للمستوى الأدنى."),
 ("sama sa", "preposition_compound", "neutral",
  "مثل", "like / as",
  "Paspas siya sama sa iyang igsoon.",
  "هو سريع مثل أخيه.",
  "أداة تشبيه مركبة مع أداة المكان."),
 ("labaw sa", "preposition_compound", "neutral",
  "أكثر من / فوق", "more than / above",
  "Labaw sa napulo ang mga bata dinhi.",
  "الأطفال هنا أكثر من عشرة.",
  "أداة تجاوز للعدد والمستوى."),
 ("gawas pa sa", "preposition_compound", "neutral",
  "عدا / إضافة إلى", "aside from",
  "Gawas pa sa libro, naa koy papel.",
  "إضافة إلى الكتاب عندي ورقة.",
  "تركيب استثناء وإضافة بأداة الإتمام."),
 ("lakip sa", "preposition_compound", "neutral",
  "بما في ذلك", "including",
  "Tanan miadto, lakip sa magtutudlo.",
  "ذهب الجميع بما في ذلك المعلم.",
  "أداة شمول مركبة، وتستعمل أيضاً مع أداة الموضوع."),
 ("sukwahi sa", "preposition_compound", "neutral",
  "عكس", "contrary to",
  "Sukwahi sa akong gisulti, sayo siya.",
  "عكس ما قلته هو مبكر.",
  "أداة مخالفة مركبة مع أداة المكان."),
 ("sa wala pa", "preposition_compound", "neutral",
  "قبل", "before",
  "Sa wala pa ang klase, nagkaon ko.",
  "قبل الدرس أكلت.",
  "تركيب زماني من أداة المكان ونفي لم بعد."),
]

SCHEMA = """# Schema v1 — ceb mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and the 50/60/40 counts of the previous
24 languages, awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for ceb: Cebuano (standard), Latin script (Latn). Cebuano is
not Tagalog: balay house, pagkaon food, kan-on cooked rice, bugas
uncooked rice, utanon vegetables, merkado market, eskwelahan
school, higala friend, igsoon sibling, lingkuranan chair, sinina
clothes, lamesa table, dalan road, kwarta money, babaye woman,
magtutudlo teacher, tinun-an student, karon now or today, ugma
tomorrow, gahapon yesterday, asa where, ngano why, kanus-a when,
giunsa how, tagpila how much; Tagalog po is not Cebuano, palihug
is please. Case markers: ang common topic, si personal topic, ni
personal genitive and agent, kang personal oblique, sa common
oblique, og indefinite object, ug and, mga plural. kami excludes
the listener, kita includes them; siya is gender-neutral. Negation:
dili future and non-past, wala past, ayaw prohibition, walay none.
Aspect, actor voice: mo- contemplated, mi- perfective, nag-
imperfective (mokaon, mikaon, nagkaon); mag- verbs take mag- and
nag- (magsulat, nagsulat). Object voice -on with gi- perfective
(kaonon, gikaon), locative -an (ablihan), instrumental i-
(isulat), causative pa- (gipakaon fed, against gikaon ate),
ability maka- (makabasa can read, against mabasa can be read),
accidental na- (nahulog fell). Linker nga, contracted -ng after
vowels (bag-ong libro); numbers take ka and drop mga (duha ka
libro). Demonstratives kini near speaker, kana near listener,
kadto far; diri here, diha there near listener, didto far there.
naa marks location, adunay or dunay existence. Particles follow
the predicate: na already, pa still or not yet, ra only, kaayo
very. Reciprocal -ay (nagtabangay), kaugalingon for oneself.
Preposition delta: Cebuano governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government; most relators are sa-compounds
(8 simple, 32 compound in this delivery). Field names use the
_ceb suffix.

Common fields (every record): `id` sequential unique
(CEB-MIS/CEB-PHR/CEB-PREP), `section`, `lang` = "ceb", `script` =
"Latn", `register` (neutral/formal/informal), `ar_meaning`,
`en_meaning`, `example_ceb` (original), `example_ar`, `note_ar`,
`native_reviewed` = false, `proprietary_safe` = true, `source` =
"original_authored_v1".
- mistakes adds: `wrong_ceb`, `correct_ceb`, `error_type`.
- phrases adds: `phrase_ceb`, `category`.
- prepositions adds: `preposition_ceb`, `governed_case` (construction).

Arabic fields contain Arabic script only, with tanwin al-fath on
the alef. Cebuano fields contain standard Cebuano Latin letters
only (a-z plus n-tilde in loans, no Arabic, no IPA — Cebuano is
natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية اللغة السيبوانية — ceb

- التعريف: السيبوانية القياسية، خط Latn. القياسية وحدها في هذا
  التسليم، واللهجات المنطوقة والعاميات غير مغطاة.
- السيبوانية ليست التاغالوغية: البيت والطعام والأرز المطبوخ
  والخضار والسوق والمدرسة والصديق والأخ والكرسي والملابس والطاولة
  والطريق والمال والمرأة والمعلم والطالب كلماتها مختلفة، والآن
  وغداً وأمس وأين ولماذا ومتى وكيف وكم الثمن أدواتها مختلفة،
  وأداة الاحترام الدخيلة لا تستعمل وطلب الأدب بكلمة خاصة.
- أدوات الحالة: أداة عامة للموضوع، وأداة لأسماء الأشخاص، وأداة
  لمالك الشخص وفاعله، وأداة لمتلقي الشخص، وأداة عامة للمكان،
  وأداة للمفعول غير المحدد، وأداة عطف، وعلامة جمع.
- ضمير نحن الشامل للمخاطب غير المستثني له، وضمير الغائب لا جنس
  له. النفي للمستقبل غير نفي الماضي، والنهي بأداته، ونفي الوجود
  بصيغة ملتصقة.
- جوانب الفعل: صيغة للحدث المنتظر، وصيغة للحدث التام، وصيغة
  للحدث الجاري، وأفعال النشاط ببادئة أخرى. صيغة المفعول بلاحقة
  وبادئة ماض، وصيغة المكان بلاحقة، وصيغة الأداة ببادئة، وصيغة
  التسبب تجعل الأكل إطعاماً، وصيغة القدرة للفاعل غير قابلية
  الشيء، وصيغة الحدوث غير المقصود غير الإسقاط المقصود.
- أداة ربط بين الاسم وصفته وتختصر بعد حرف علة، والعدد يربط
  بالمعدود بأداة وتسقط علامة الجمع، والمالك قبل علامة الجمع.
- أسماء الإشارة بحسب القرب من المتكلم أو المخاطب أو البعد عنهما،
  وظروف المكان على المنوال نفسه. أداة المكان للموجود وأداة الوجود
  لشيء موجود.
- الأدوات الصغيرة بعد الخبر: للإتمام، وللم بعد، وللحصر، وللشدة.
  صيغة التبادل للجماعة، وكلمة النفس للانعكاس.
- حروف الجر لا تحكم حالة اسمية، فحقل الحالة يحمل نوع التركيب
  مصرّحاً في المخطط: بسيطة قليلة ومركبة بأداة المكان غالباً.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف أخطاء ceb المتراكم (muse-agent3)

## CEB-ERR-001 — مخطط v1 مقترح لا مخطط أمل
- اللغة: ceb. الوصف: لا مخطط معتمد مشترك ظاهر، فحوفظ على مخطط
  v1 وأعداد اللغات الأربع والعشرين السابقة.
- الدليل الحرفي: حقل المخطط في البيانات يصرح أنه مقترح بانتظار
  اعتماد أمل.
- التصنيف: مخطط وملكية.
- الحل الدائم: لا ادعاء اعتماد، والتحويل ميكانيكي عند فرض مخطط
  آخر. الأثر: أعداد ثابتة خمسون وستون وأربعون.
- حكم أمل:

## CEB-ERR-002 — أشكال تاغالوغية دخيلة محصورة في حقل الخطأ
- اللغة: ceb. الوصف: كلمات اللغة القريبة للبيت والطعام والأرز
  والخضار والسوق والمدرسة والصديق والأخ والكرسي والملابس هي
  الخطأ المدرس في عشرة سجلات، ولا يجوز تسربها إلى الصور الصحيحة
  أو الأمثلة أو العبارات أو حروف الجر.
- الدليل الحرفي: فحص QA آلي للأشكال الدخيلة خارج حقل الخطأ مع
  اختبار سلبي لكل شكل وصفر إصابات على صور سيبوانية بريئة.
- التصنيف: دلتا لهجة وفلتر.
- الحل الدائم: قائمة دخيلة في QA واختبار سلبي وبراءة. الأثر:
  صفر تسرب تاغالوغي في الحقول الصحيحة.
- حكم أمل:

## CEB-ERR-003 — جذور محظورة سيبوانية وبراءة ملتبسة
- اللغة: ceb. الوصف: جذور دينية وأخلاقية سيبوانية أضيفت إلى
  الفلتر، وكلمات بريئة تحوي الجذر صدفة داخلها يجب ألا تصاب.
- الدليل الحرفي: اختبار سلبي بجذر حرفي لكل محظور، وكلمات بريئة
  ملتبسة بصفر إصابات في QA.
- التصنيف: فلتر محظورات.
- الحل الدائم: مطابقة بحدود كلمة لا بمجرد احتواء. الأثر:
  مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## CEB-ERR-004 — حروف جر مركبة بأداة المكان غالباً
- اللغة: ceb. الوصف: أكثر روابط المكان والسبب مركبة بأداة المكان
  العامة، فلا تخترع حروف بسيطة ولا حالة اسمية محكومة.
- الدليل الحرفي: ثمانية أشكال بسيطة واثنان وثلاثون مركباً في
  التسليم، وحقل الحالة يحمل نوع التركيب مصرّحاً.
- التصنيف: دلتا صرفية.
- الحل الدائم: تصريح نوع التركيب في المخطط والبطاقة. الأثر:
  صفر حالة مخترعة.
- حكم أمل:
## CEB-ERR-005 — مراجعة مستقلة ثانية كاملة
- اللغة: ceb. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها فوجد خطأً مؤكداً واحداً: صيغة فعل الكتابة ببادئة الحدث
  المنتظر صحيحة بمعنى حدث محدد، فاستبدل بفعل الطبخ الذي لا يقبل
  تلك البادئة. وطبقت ملاحظات دقة منه: إزالة التباس ضمير الشمول،
  شرح بديل المفعول المحدد، ترجمة خبر البيت، ترتيب الصفة الطبيعي،
  تصريح تفضيل المقارنة القياسية، تصريح دلالية خطأ الإسقاط، مثالا
  البيت والطعام يظهران معنى سجليهما، صيغة إذن أفصح، مثال طلب
  البطء بلا مخاطبة ودية، مثال سؤال الشخص الطبيعي، توحيد ترجمة
  الرخص، سؤال الوقت بانكماشه الأشيع، معنى الإتمام في وقت الساعة،
  معنى على في أداة المكان، تصريح صيغة المنفعة قبل الشخص، وتصريح
  بديل أداة الشمول. صحح الكل في الباني لا في المخرجات، ثم أعيد
  البناء وQA حتى صفر.
- الدليل الحرفي: سجل فعل النشاط المنتظر، وبقية السجلات نظيفة
  عنده والفلاتر نظيفة في المئة والخمسين كلها.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، ولا وسم صيغة
  صحيحة خطأً.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة ceb — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد اللغات
  الأربع والعشرين السابقة (أخطاء 50، عبارات 60، حروف جر 40)
  بانتظار اعتماد أمل، بالسيبوانية القياسية وحدها. دلتا موثقة:
  أدوات حالة للأشخاص والأسماء المشتركة، مفعول غير محدد وعطف،
  ضمير شامل وآخر مستثن، نفي بحسب الزمان والنهي، جوانب فعل
  بثلاث صيغ، صيغ مفعول ومكان وأداة وتسبب وقدرة وحدوث، أداة ربط
  تختصر، عدد بأداة ربط، إشارة ومكان بحسب القرب، أدوات صغيرة بعد
  الخبر، وفروق عن التاغالوغية، ولا حكم حالة بل نوع تركيب مصرّح
  في حقل الحالة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الأشكال التاغالوغية
  الدخيلة محصورة في حقل الخطأ ويفحصها QA آلياً. الاختبار السلبي
  والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال سيبواني أصلي وترجمته العربية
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


def ar(text):
    # Tanwin al-fath on the alef: alef first, then the tanwin mark.
    return text.replace("ًا", "اً")


def base(rid, section, register, ar_meaning, en, example, example_ar, note):
    return {"id": rid, "section": section, "lang": "ceb", "script": "Latn",
            "register": register, "ar_meaning": ar(ar_meaning),
            "en_meaning": en, "example_ceb": example,
            "example_ar": ar(example_ar), "note_ar": ar(note),
            "native_reviewed": False, "proprietary_safe": True,
            "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar_m, en, ex, ex_ar, note) in \
            enumerate(MISTAKES, 1):
        r = base(f"CEB-MIS-{i:03d}", "mistakes", "neutral",
                 ar_m, en, ex, ex_ar, note)
        r.update(wrong_ceb=wrong, correct_ceb=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar_m, en, ex, ex_ar, note) in \
            enumerate(PHRASES, 1):
        r = base(f"CEB-PHR-{i:03d}", "phrases", reg,
                 ar_m, en, ex, ex_ar, note)
        r.update(phrase_ceb=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, reg, ar_m, en, ex, ex_ar, note) in \
            enumerate(PREPOSITIONS, 1):
        r = base(f"CEB-PREP-{i:03d}", "prepositions", reg,
                 ar_m, en, ex, ex_ar, note)
        r.update(preposition_ceb=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and \
        len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_ceb.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "ceb"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "ceb", "language_name": "Cebuano",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_ceb.py").write_bytes(builder_src)
        (folder / "qa_ceb.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-ceb.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_ceb.py", "qa_ceb.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-ceb.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/ceb: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
