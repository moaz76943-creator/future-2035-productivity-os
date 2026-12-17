#!/usr/bin/env python3
"""Builder for eu (Basque, Batua) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is counts (50/60/40),
awaiting Amal's approval; not claimed to be her schema. Basque is
agglutinative with nominal cases and locative suffixes/postpositions
instead of separate prepositions, so the prepositions section carries
the functional equivalents (case suffixes and postpositions) with a
documented delta; no prepositions are invented. Run from anywhere:
python3 build_eu.py -> regenerates all three eu deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Ni liburua irakurri dut.", "Nik liburua irakurri dut.", "ergative_k",
  "قرأت الكتاب", "I read the book.",
  "Nik liburua irakurri dut arratsaldean.", "قرأت الكتاب في المساء.",
  "فاعل الفعل المتعدي يأخذ علامة الفاعلية في آخر الضمير، فلا يبقى بصورته المطلقة."),
 ("Nik etorri naiz.", "Ni etorri naiz.", "intransitive_absolutive",
  "جئت", "I came.",
  "Ni etorri naiz goizean.", "جئت في الصباح.",
  "فاعل الفعل اللازم يبقى في الحالة المطلقة، ولا يأخذ علامة الفاعلية."),
 ("Handia etxea ikusi dut.", "Etxe handia ikusi dut.", "adjective_after_noun",
  "رأيت بيتاً كبيراً", "I saw a big house.",
  "Etxe handia ikusi dut mendian.", "رأيت بيتاً كبيراً في الجبل.",
  "الصفة تأتي بعد الاسم، وأداة التعريف تلتصق بآخر المجموعة كلها."),
 ("Etxe handia dira.", "Etxe handiak dira.", "plural_article_on_adjective",
  "البيوت كبيرة", "The houses are big.",
  "Etxe handiak dira herri honetan.", "البيوت كبيرة في هذه القرية.",
  "علامة الجمع تلتصق بآخر عنصر في المجموعة الاسمية، وهو الصفة هنا."),
 ("Bi liburuak ditut.", "Bi liburu ditut.", "numeral_bare_noun",
  "عندي كتابان", "I have two books.",
  "Bi liburu ditut poltsan.", "عندي كتابان في الحقيبة.",
  "بعد العدد يبقى الاسم مجرداً من أداة التعريف حين يكون غير معين."),
 ("Bat liburua dut.", "Liburu bat dut.", "bat_after_noun",
  "عندي كتاب واحد", "I have one book.",
  "Liburu bat dut mahaian.", "عندي كتاب واحد على الطاولة.",
  "كلمة الواحد بمعنى النكرة تأتي بعد الاسم، بخلاف بقية الأعداد."),
 ("Etxea nirea handia da.", "Nire etxea handia da.", "possessive_before_noun",
  "بيتي كبير", "My house is big.",
  "Nire etxea handia da eta argitsua.", "بيتي كبير ومضيء.",
  "ضمير الملكية يسبق الاسم المعرف، ولا يأتي بعده بصورة مستقلة."),
 ("Zu etorri duzu.", "Zu etorri zara.", "intransitive_auxiliary",
  "جئت أنت", "You came.",
  "Zu etorri zara garaiz.", "جئت أنت في الوقت المناسب.",
  "الفعل اللازم يستعمل فعل الكينونة مساعداً، لا فعل الامتلاك."),
 ("Liburua gustatzen dut.", "Liburua gustatzen zait.", "gustatu_dative",
  "يعجبني الكتاب", "I like the book.",
  "Liburua gustatzen zait asko.", "يعجبني الكتاب كثيراً.",
  "الشيء المعجب به فاعل مطلق، والمعجب يظهر في صورة المقصود داخل الفعل المساعد."),
 ("Behar naiz ura.", "Ura behar dut.", "behar_transitive",
  "أحتاج إلى الماء", "I need water.",
  "Ura behar dut orain.", "أحتاج إلى الماء الآن.",
  "الحاجة إلى شيء تركيب متعد، فالشخص فاعل بعلامة الفاعلية والمساعد متعد."),
 ("Nahi naiz kafea.", "Kafea nahi dut.", "nahi_transitive",
  "أريد القهوة", "I want coffee.",
  "Kafea nahi dut goizean.", "أريد القهوة في الصباح.",
  "الرغبة في شيء تركيب متعد أيضاً، لا فعل كينونة."),
 ("Ahal dut etorri.", "Etorri ahal naiz.", "ahal_intransitive",
  "أستطيع المجيء", "I can come.",
  "Etorri ahal naiz bihar.", "أستطيع المجيء غداً.",
  "مع فعل لازم تبقى الاستطاعة بمساعد الكينونة، ويتقدم الفعل الرئيسي."),
 ("Ezin dut etorri.", "Ezin naiz etorri.", "ezin_intransitive",
  "لا أستطيع المجيء", "I cannot come.",
  "Ezin naiz etorri gaur.", "لا أستطيع المجيء اليوم.",
  "نفي الاستطاعة مع فعل لازم يأخذ مساعد الكينونة أيضاً."),
 ("Irakurtzen dut ari.", "Irakurtzen ari naiz.", "ari_progressive",
  "أنا أقرأ الآن", "I am reading now.",
  "Irakurtzen ari naiz gelan.", "أنا أقرأ الآن في الغرفة.",
  "الاستمرار يبنى بصيغة الفعل الناقص ثم كلمة الانشغال ثم مساعد الكينونة."),
 ("Bihar etorri naiz.", "Bihar etorriko naiz.", "future_ko",
  "سآتي غداً", "I will come tomorrow.",
  "Bihar etorriko naiz goizean.", "سآتي غداً في الصباح.",
  "المستقبل يبنى بلاحقة تلتصق بصيغة الفعل المنجز، ثم المساعد."),
 ("Atzo etorriko nintzen.", "Atzo etorri nintzen.", "past_auxiliary",
  "جئت أمس", "I came yesterday.",
  "Atzo etorri nintzen etxera.", "جئت أمس إلى البيت.",
  "الماضي بصيغة الفعل المنجز ومساعد ماض، دون لاحقة المستقبل."),
 ("Mahaia gainean dago liburua.", "Liburua mahaiaren gainean dago.",
  "postposition_genitive",
  "الكتاب على الطاولة", "The book is on the table.",
  "Liburua mahaiaren gainean dago orain.", "الكتاب على الطاولة الآن.",
  "الأداة اللاحقة المكانية تطلب الاسم قبلها في حالة الملكية."),
 ("Eskola joan naiz.", "Eskolara joan naiz.", "allative_ra",
  "ذهبت إلى المدرسة", "I went to school.",
  "Eskolara joan naiz oinez.", "ذهبت إلى المدرسة مشياً.",
  "الاتجاه إلى مكان يقال بلاحقة الاتجاه تلتصق بالاسم."),
 ("Eskola etorri naiz.", "Eskolatik etorri naiz.", "ablative_tik",
  "جئت من المدرسة", "I came from school.",
  "Eskolatik etorri naiz arratsaldean.", "جئت من المدرسة في المساء.",
  "الابتعاد عن مكان يقال بلاحقة الانطلاق تلتصق بالاسم."),
 ("Eman dut zuri liburua.", "Liburua eman dizut.", "dative_agreement",
  "أعطيتك الكتاب", "I gave you the book.",
  "Liburua eman dizut goizean.", "أعطيتك الكتاب في الصباح.",
  "المساعد نفسه يحمل علامات المفعول والمقصود والفاعل، فلا يبقى بسيطاً."),
 ("Esan dut hari.", "Hari esan diot.", "dative_third_person",
  "قلت له", "I told him.",
  "Hari esan diot egia.", "قلت له الحقيقة.",
  "المقصود الغائب يظهر داخل المساعد، والضمير المنفصل قبله للتوكيد."),
 ("Non zoaz orain?", "Nora zoaz orain?", "nora_vs_non",
  "إلى أين تذهب الآن؟", "Where are you going now?",
  "Nora zoaz orain lagunarekin?", "إلى أين تذهب الآن مع صديقك؟",
  "سؤال الاتجاه غير سؤال المكان الثابت، ولكل منهما كلمة خاصة."),
 ("Non zatoz?", "Nondik zatoz?", "nondik_origin",
  "من أين تأتي؟", "Where do you come from?",
  "Nondik zatoz gaur goizean?", "من أين تأتي هذا الصباح؟",
  "سؤال المنشأ والانطلاق يبنى بلاحقة الانطلاق على كلمة المكان."),
 ("Zenbat urte zara?", "Zenbat urte dituzu?", "age_have",
  "كم عمرك؟", "How old are you?",
  "Zenbat urte dituzu zuk?", "كم عمرك أنت؟",
  "العمر يقال بفعل الامتلاك مع كلمة السنين جمعاً، لا بفعل الكينونة."),
 ("Ez dut liburua.", "Ez dut libururik.", "partitive_negation",
  "ليس عندي كتاب", "I do not have a book.",
  "Ez dut libururik etxean.", "ليس عندي كتاب في البيت.",
  "الاسم النكرة في النفي يأخذ لاحقة التبعيض بدل أداة التعريف."),
 ("Ni baino handia da.", "Ni baino handiagoa da.", "comparative_ago",
  "هو أكبر مني", "He is bigger than me.",
  "Ni baino handiagoa da anaia.", "أخي أكبر مني.",
  "المقارنة تحتاج لاحقة التفضيل على الصفة، وكلمة المقارنة قبلها."),
 ("Handiena etxea da.", "Etxerik handiena da.", "superlative_rik",
  "هو أكبر بيت", "It is the biggest house.",
  "Etxerik handiena da kalean.", "هو أكبر بيت في الشارع.",
  "التفضيل المطلق يطلب الاسم بلاحقة التبعيض قبل الصفة المفضلة."),
 ("Handia bezain zu naiz.", "Ni zu bezain handia naiz.", "bezain_order",
  "أنا كبير مثلك", "I am as big as you.",
  "Ni zu bezain handia naiz orain.", "أنا كبير مثلك الآن.",
  "كلمة المساواة تأتي بعد الطرف الثاني وقبل الصفة."),
 ("Irakurri gustatzen zait.", "Irakurtzea gustatzen zait.", "nominalization_tzea",
  "تعجبني القراءة", "I like reading.",
  "Irakurtzea gustatzen zait gauean.", "تعجبني القراءة في الليل.",
  "الفعل حين يكون فاعلاً معنوياً يأخذ صيغة الاسم المصدري المعرف."),
 ("Ikusi dut liburua ona da.", "Ikusi dudan liburua ona da.", "relative_n",
  "الكتاب الذي رأيته جيد", "The book I saw is good.",
  "Ikusi dudan liburua oso ona da.", "الكتاب الذي رأيته جيد جداً.",
  "جملة الصلة تلتصق لاحقتها بالفعل المساعد قبل الاسم الموصوف."),
 ("Esan du etorriko da.", "Esan du etorriko dela.", "reported_la",
  "قال إنه سيأتي", "He said he will come.",
  "Esan du bihar etorriko dela.", "قال إنه سيأتي غداً.",
  "الكلام المنقول تلتصق لاحقته بمساعد الجملة المنقولة."),
 ("Ikasi etorri naiz.", "Ikasteko etorri naiz.", "purpose_tzeko",
  "جئت لأتعلم", "I came to learn.",
  "Ikasteko etorri naiz hirira.", "جئت إلى المدينة لأتعلم.",
  "الغاية تبنى بالمصدر مع لاحقة الاتجاه الغائي."),
 ("Nekatuta nago, asko lan egin dut delako.",
  "Nekatuta nago, asko lan egin dudalako.", "because_lako",
  "أنا متعب لأنني عملت كثيراً", "I am tired because I worked a lot.",
  "Nekatuta nago gaur, asko lan egin dudalako.",
  "أنا متعب اليوم لأنني عملت كثيراً.",
  "التعليل لاحقة تلتصق بمساعد جملة السبب، لا كلمة منفصلة بعدها."),
 ("Etxera iristen naiz, deituko dizut.",
  "Etxera iristen naizenean, deituko dizut.", "when_nean",
  "عندما أصل إلى البيت سأتصل بك", "When I get home, I will call you.",
  "Etxera iristen naizenean, deituko dizut berehala.",
  "عندما أصل إلى البيت سأتصل بك فوراً.",
  "الزمن التابع يبنى بلاحقة الظرفية على مساعد الجملة التابعة."),
 ("Euria egiten du bihar, etxean geratuko naiz.",
  "Euria egiten badu bihar, etxean geratuko naiz.", "conditional_ba",
  "إذا أمطرت غداً سأبقى في البيت", "If it rains tomorrow, I will stay home.",
  "Euria egiten badu bihar goizean, etxean geratuko naiz.",
  "إذا أمطرت غداً في الصباح سأبقى في البيت.",
  "الشرط بادئة تلتصق بمساعد جملة الشرط في أولها."),
 ("Inor etorri da.", "Ez da inor etorri.", "inor_negation",
  "لم يأت أحد", "Nobody came.",
  "Ez da inor etorri gaur.", "لم يأت أحد اليوم.",
  "كلمة أحد لا تستعمل إلا في سياق النفي أو السؤال، والنفي يسبق المساعد."),
 ("Ezer ikusi dut.", "Ez dut ezer ikusi.", "ezer_negation",
  "لم أر شيئاً", "I did not see anything.",
  "Ez dut ezer ikusi kalean.", "لم أر شيئاً في الشارع.",
  "كلمة شيء في النفي تبقى مع أداة النفي قبل المساعد المتعدي."),
 ("Goiza jaiki naiz.", "Goizean jaiki naiz.", "time_inessive",
  "استيقظت في الصباح", "I got up in the morning.",
  "Goizean jaiki naiz goiz.", "استيقظت باكراً في الصباح.",
  "زمن اليوم يقال بلاحقة الظرفية المكانية على اسم الوقت."),
 ("Hiru orduetan lan egin dut.", "Hiru orduz lan egin dut.", "duration_z",
  "عملت ثلاث ساعات", "I worked for three hours.",
  "Hiru orduz lan egin dut gaur.", "عملت ثلاث ساعات اليوم.",
  "مدة العمل تقال بلاحقة الوسيلة على العدد والاسم، لا بلاحقة المكان."),
 ("Autobusean etorri naiz.", "Autobusez etorri naiz.", "transport_z",
  "جئت بالحافلة", "I came by bus.",
  "Autobusez etorri naiz hirira.", "جئت بالحافلة إلى المدينة.",
  "وسيلة النقل تقال بلاحقة الوسيلة، لا بلاحقة الوجود داخل الشيء."),
 ("Euskara hitz egiten dut.", "Euskaraz hitz egiten dut.", "language_z",
  "أتكلم الباسكية", "I speak Basque.",
  "Euskaraz hitz egiten dut egunero.", "أتكلم الباسكية كل يوم.",
  "لغة الكلام تقال بلاحقة الوسيلة على اسم اللغة."),
 ("Nora bizi zara?", "Non bizi zara?", "non_residence",
  "أين تسكن؟", "Where do you live?",
  "Non bizi zara orain?", "أين تسكن الآن؟",
  "السكن ثبات في مكان، فيسأل عنه بكلمة المكان لا كلمة الاتجاه."),
 ("Gizonak ikusi dute.", "Gizonek ikusi dute.", "ergative_plural_ek",
  "الرجال رأوه", "The men saw it.",
  "Gizonek ikusi dute etxea.", "الرجال رأوا البيت.",
  "فاعل الجمع المتعدي لاحقته خاصة تختلف عن صورة المفرد والجمع المطلق."),
 ("Lagunari eman diet.", "Lagunei eman diet.", "dative_plural_ei",
  "أعطيته للأصدقاء", "I gave it to the friends.",
  "Lagunei eman diet liburua.", "أعطيت الكتاب للأصدقاء.",
  "المقصود الجمع لاحقته مختلفة عن المفرد، والمساعد يوافق الجمع."),
 ("Lagunaren etxea handia da.", "Lagunen etxea handia da.", "genitive_plural_en",
  "بيت الأصدقاء كبير", "The friends' house is big.",
  "Lagunen etxea handia da oso.", "بيت الأصدقاء كبير جداً.",
  "ملكية الجمع لاحقتها أقصر من ملكية المفرد المعرف."),
 ("Atzo ogia jan dut.", "Atzoko ogia jan dut.", "locative_genitive_ko",
  "أكلت خبز أمس", "I ate yesterday's bread.",
  "Atzoko ogia jan dut goizean.", "أكلت خبز أمس في الصباح.",
  "الانتماء الزمني والمكاني يقال بلاحقة النسبة المكانية على الظرف."),
 ("Dirua gabe atera naiz.", "Dirurik gabe atera naiz.", "gabe_partitive",
  "خرجت دون مال", "I went out without money.",
  "Dirurik gabe atera naiz etxetik.", "خرجت من البيت دون مال.",
  "الغياب مع اسم نكرة يطلب لاحقة التبعيض قبل كلمة دون."),
 ("Lana bila nabil.", "Lanaren bila nabil.", "bila_genitive",
  "أبحث عن عمل", "I am looking for work.",
  "Lanaren bila nabil hirian.", "أبحث عن عمل في المدينة.",
  "أداة البحث اللاحقة تطلب الاسم قبلها في حالة الملكية."),
 ("Gaia buruz hitz egin dugu.", "Gaiari buruz hitz egin dugu.", "buruz_dative",
  "تكلمنا عن الموضوع", "We talked about the topic.",
  "Gaiari buruz hitz egin dugu gaur.", "تكلمنا عن الموضوع اليوم.",
  "أداة الموضوع اللاحقة تطلب الاسم قبلها في حالة المقصود، خلافاً لأدوات مكانية كثيرة."),
 ("Zuk ikusi dut.", "Zuk ikusi nauzu.", "nor_agreement_me",
  "رأيتني", "You saw me.",
  "Zuk ikusi nauzu kalean.", "رأيتني في الشارع.",
  "المفعول المتكلم يظهر داخل المساعد نفسه، فلا يكفي مساعد الغائب."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Kaixo!", "greeting", "informal", "مرحباً", "Hello!",
  "Kaixo, lagun! Zer moduz?", "مرحباً يا صديقي! كيف حالك؟",
  "تحية يومية ودودة تستعمل في كل الأوقات تقريباً."),
 ("Egun on!", "greeting", "neutral", "صباح الخير أو نهارك سعيد", "Good morning / good day!",
  "Egun on, irakasle!", "صباح الخير أيها المعلم!",
  "تحية النهار الرسمية واليومية معاً."),
 ("Arratsalde on!", "greeting", "neutral", "مساء الخير", "Good afternoon / evening!",
  "Arratsalde on denoi!", "مساء الخير للجميع!",
  "تحية ما بعد الظهر والمساء المبكر."),
 ("Agur!", "farewell", "neutral", "إلى اللقاء", "Goodbye!",
  "Agur, bihar arte!", "إلى اللقاء، حتى غداً!",
  "كلمة الوداع العامة، وتستعمل تحية في بعض المناطق أيضاً."),
 ("Gero arte!", "farewell", "informal", "أراك لاحقاً", "See you later!",
  "Gero arte, lagun!", "أراك لاحقاً يا صديقي!",
  "وداع قصير حين يكون اللقاء قريباً في اليوم نفسه."),
 ("Bihar arte!", "farewell", "neutral", "حتى غداً", "Until tomorrow!",
  "Bihar arte, ondo lo egin!", "حتى غداً، نم جيداً!",
  "وداع يحدد موعد اللقاء في الغد."),
 ("Eskerrik asko!", "thanks", "neutral", "شكراً جزيلاً", "Thank you very much!",
  "Eskerrik asko laguntzagatik!", "شكراً جزيلاً على المساعدة!",
  "صيغة الشكر الكاملة، وسبب الشكر يأتي بلاحقة السبب."),
 ("Mesedez.", "politeness", "neutral", "من فضلك", "Please.",
  "Ura, mesedez.", "الماء، من فضلك.",
  "كلمة التلطف ترافق الطلب القصير."),
 ("Barkatu.", "politeness", "neutral", "عذراً أو آسف", "Excuse me / sorry.",
  "Barkatu, non dago geltokia?", "عذراً، أين المحطة؟",
  "تستعمل للاعتذار ولفت الانتباه بأدب."),
 ("Ez horregatik.", "thanks", "neutral", "لا شكر على واجب", "You are welcome.",
  "Ez horregatik, lagun.", "لا شكر على واجب يا صديقي.",
  "الرد المعتاد على الشكر."),
 ("Zorionak!", "congratulations", "neutral", "مبارك أو تهانينا", "Congratulations!",
  "Zorionak, lan ona egin duzu!", "تهانينا، قمت بعمل جيد!",
  "تهنئة عامة بالإنجاز، وتقال في أعياد الميلاد أيضاً."),
 ("Ondo izan!", "farewell", "neutral", "كن بخير", "Take care!",
  "Ondo izan eta deitu gero!", "كن بخير واتصل لاحقاً!",
  "وداع ودود يتمنى السلامة."),
 ("On egin!", "food", "neutral", "بالهناء والشفاء", "Enjoy your meal!",
  "On egin denoi!", "بالهناء والشفاء للجميع!",
  "تقال قبل الأكل أو أثناءه."),
 ("Bai.", "answer", "neutral", "نعم", "Yes.",
  "Bai, ados nago.", "نعم، أنا موافق.",
  "جواب الإثبات القصير."),
 ("Ez.", "answer", "neutral", "لا", "No.",
  "Ez, gaur ezin dut.", "لا، لا أستطيع اليوم.",
  "جواب النفي القصير، وأداة النفي نفسها قبل المساعد."),
 ("Agian.", "answer", "neutral", "ربما", "Maybe.",
  "Agian bihar etorriko naiz.", "ربما سآتي غداً.",
  "كلمة الاحتمال تسبق الجملة غالباً."),
 ("Noski!", "answer", "neutral", "بالطبع", "Of course!",
  "Noski, lagunduko dizut!", "بالطبع، سأساعدك!",
  "تأكيد ودود على الطلب أو السؤال."),
 ("Ados.", "agreement", "neutral", "موافق أو اتفقنا", "Agreed / okay.",
  "Ados, bihar goizean.", "اتفقنا، غداً في الصباح.",
  "كلمة قبول الاتفاق على موعد أو خطة."),
 ("Ulertzen dut.", "understanding", "neutral", "أفهم", "I understand.",
  "Ulertzen dut orain.", "أفهم الآن.",
  "إعلان الفهم بعد الشرح."),
 ("Ez dut ulertzen.", "understanding", "neutral", "لا أفهم", "I do not understand.",
  "Ez dut ulertzen galdera.", "لا أفهم السؤال.",
  "نفي الفهم بمساعد متعد، ويجوز حذف المفعول حين يعرف من السياق."),
 ("Astiroago, mesedez.", "understanding", "neutral", "ببطء أكثر، من فضلك",
  "More slowly, please.",
  "Astiroago, mesedez, ikasten ari naiz.", "ببطء أكثر من فضلك، أنا أتعلم.",
  "طلب مهذب لإبطاء الكلام."),
 ("Errepika dezakezu?", "understanding", "neutral", "هل تستطيع التكرار؟",
  "Can you repeat that?",
  "Errepika dezakezu, mesedez?", "هل تستطيع التكرار من فضلك؟",
  "طلب التكرار بصيغة الاستطاعة المحتملة."),
 ("Nola esaten da hau euskaraz?", "language", "neutral",
  "كيف يقال هذا بالباسكية؟", "How do you say this in Basque?",
  "Nola esaten da hau euskaraz, mesedez?", "كيف يقال هذا بالباسكية من فضلك؟",
  "سؤال التعلم الأساسي، واسم اللغة بلاحقة الوسيلة."),
 ("Zer esan nahi du honek?", "language", "neutral", "ماذا يعني هذا؟",
  "What does this mean?",
  "Zer esan nahi du hitz honek?", "ماذا تعني هذه الكلمة؟",
  "سؤال المعنى بتركيب القصد مع الفاعلية."),
 ("Non dago geltokia?", "directions", "neutral", "أين المحطة؟",
  "Where is the station?",
  "Non dago geltokia, mesedez?", "أين المحطة من فضلك؟",
  "سؤال المكان الثابت عن مكان معرف."),
 ("Nora zoaz?", "directions", "neutral", "إلى أين تذهب؟", "Where are you going?",
  "Nora zoaz orain?", "إلى أين تذهب الآن؟",
  "سؤال الاتجاه بصيغة فعل الذهاب المصرفة."),
 ("Nondik zatoz?", "origin", "neutral", "من أين تأتي؟", "Where do you come from?",
  "Nondik zatoz zu?", "من أين تأتي أنت؟",
  "سؤال المنشأ بلاحقة الانطلاق."),
 ("Non bizi zara?", "personal", "neutral", "أين تسكن؟", "Where do you live?",
  "Non bizi zara orain?", "أين تسكن الآن؟",
  "سؤال السكن بكلمة المكان الثابت."),
 ("Nola duzu izena?", "personal", "neutral", "ما اسمك؟", "What is your name?",
  "Nola duzu izena, lagun?", "ما اسمك يا صديقي؟",
  "الاسم يقال بفعل الامتلاك مع كلمة كيف."),
 ("Zenbat urte dituzu?", "personal", "neutral", "كم عمرك؟", "How old are you?",
  "Zenbat urte dituzu zuk?", "كم عمرك أنت؟",
  "العمر بفعل الامتلاك وكلمة السنين."),
 ("Zer ordu da?", "time", "neutral", "كم الساعة؟", "What time is it?",
  "Zer ordu da orain?", "كم الساعة الآن؟",
  "سؤال الوقت بكلمة الساعة مفردة."),
 ("Zenbat balio du?", "shopping", "neutral", "كم ثمنه؟", "How much does it cost?",
  "Zenbat balio du liburuak?", "كم ثمن الكتاب؟",
  "الثمن بفعل القيمة وفاعله بعلامة الفاعلية."),
 ("Lagunduko didazu?", "request", "neutral", "هل ستساعدني؟", "Will you help me?",
  "Lagunduko didazu, mesedez?", "هل ستساعدني من فضلك؟",
  "طلب المساعدة بالمستقبل مع علامة المقصود المتكلم."),
 ("Itxaron pixka bat.", "request", "neutral", "انتظر قليلاً", "Wait a moment.",
  "Itxaron pixka bat, mesedez.", "انتظر قليلاً من فضلك.",
  "طلب الانتظار القصير بأمر مهذب."),
 ("Aurrera, mesedez.", "politeness", "neutral", "تفضل بالدخول", "Come in, please.",
  "Aurrera, mesedez, sartu.", "تفضل بالدخول، ادخل.",
  "دعوة الدخول بكلمة التقدم إلى الأمام."),
 ("Kontuz!", "warning", "neutral", "انتبه أو احذر", "Careful!",
  "Kontuz, autoa dator!", "انتبه، سيارة قادمة!",
  "تحذير قصير من خطر قريب."),
 ("Lasai.", "calm", "informal", "اهدأ أو لا بأس", "Relax / take it easy.",
  "Lasai, dena ondo dago.", "اهدأ، كل شيء على ما يرام.",
  "كلمة تهدئة يومية."),
 ("Ez kezkatu.", "calm", "neutral", "لا تقلق", "Do not worry.",
  "Ez kezkatu, lagunduko dizut.", "لا تقلق، سأساعدك.",
  "طمأنة بصيغة النهي عن القلق."),
 ("Ondo nago.", "feelings", "neutral", "أنا بخير", "I am well.",
  "Ondo nago gaur, eskerrik asko.", "أنا بخير اليوم، شكراً جزيلاً.",
  "جواب السؤال عن الحال."),
 ("Nekatuta nago.", "feelings", "neutral", "أنا متعب", "I am tired.",
  "Nekatuta nago lanaren ondoren.", "أنا متعب بعد العمل.",
  "التعب حالة بصيغة اسم المفعول مع الكينونة."),
 ("Gose naiz.", "feelings", "neutral", "أنا جائع", "I am hungry.",
  "Gose naiz, bazkalduko dugu?", "أنا جائع، هل سنتغدى؟",
  "الجوع يقال باسم الجوع مع الكينونة."),
 ("Egarri naiz.", "feelings", "neutral", "أنا عطشان", "I am thirsty.",
  "Egarri naiz, ura nahi dut.", "أنا عطشان، أريد ماء.",
  "العطش يقال باسم العطش مع الكينونة."),
 ("Pozik nago.", "feelings", "neutral", "أنا سعيد", "I am happy.",
  "Pozik nago zurekin.", "أنا سعيد معك.",
  "السعادة حالة بلاحقة الحال على اسم الفرح، لا بلاحقة الوسيلة."),
 ("Berandu da.", "time", "neutral", "الوقت متأخر", "It is late.",
  "Berandu da, joan behar dut.", "الوقت متأخر، يجب أن أذهب.",
  "وصف الوقت بالتأخر."),
 ("Goiz da.", "time", "neutral", "الوقت مبكر", "It is early.",
  "Goiz da oraindik.", "ما زال الوقت مبكراً.",
  "وصف الوقت بالتبكير."),
 ("Orain joan behar dut.", "plans", "neutral", "يجب أن أذهب الآن",
  "I have to go now.",
  "Orain joan behar dut etxera.", "يجب أن أذهب الآن إلى البيت.",
  "الوجوب بتركيب الحاجة مع الفعل الرئيسي."),
 ("Bihar ikusiko dugu elkar.", "plans", "neutral", "سنلتقي غداً",
  "We will see each other tomorrow.",
  "Bihar ikusiko dugu elkar plazan.", "سنلتقي غداً في الساحة.",
  "اللقاء المتبادل بكلمة بعضنا مع فعل الرؤية."),
 ("Deitu gero.", "request", "informal", "اتصل لاحقاً", "Call later.",
  "Deitu gero, mesedez.", "اتصل لاحقاً من فضلك.",
  "طلب الاتصال المؤجل."),
 ("Idatzi mezu bat.", "request", "neutral", "اكتب رسالة", "Write a message.",
  "Idatzi mezu bat gaur.", "اكتب رسالة اليوم.",
  "طلب الكتابة مع النكرة بعد الاسم."),
 ("Non erosi dezaket ogia?", "shopping", "neutral", "أين أستطيع شراء الخبز؟",
  "Where can I buy bread?",
  "Non erosi dezaket ogia hemen?", "أين أستطيع شراء الخبز هنا؟",
  "سؤال الشراء بصيغة الاستطاعة المحتملة."),
 ("Irekita dago?", "shopping", "neutral", "هل هو مفتوح؟", "Is it open?",
  "Denda irekita dago?", "هل المتجر مفتوح؟",
  "حال الفتح بصيغة اسم المفعول مع الكينونة."),
 ("Itxita dago.", "shopping", "neutral", "إنه مغلق", "It is closed.",
  "Denda itxita dago gaur.", "المتجر مغلق اليوم.",
  "حال الإغلاق بصيغة مقابلة لصيغة الفتح."),
 ("Urruti dago?", "directions", "neutral", "هل هو بعيد؟", "Is it far?",
  "Geltokia urruti dago?", "هل المحطة بعيدة؟",
  "سؤال المسافة بكلمة البعيد."),
 ("Hurbil dago.", "directions", "neutral", "إنه قريب", "It is near.",
  "Parkea hurbil dago.", "الحديقة قريبة.",
  "وصف القرب المكاني."),
 ("Ezkerretara jo.", "directions", "neutral", "انعطف يساراً", "Turn left.",
  "Ezkerretara jo kale honetan.", "انعطف يساراً في هذا الشارع.",
  "الاتجاه بلاحقة الاتجاه على كلمة اليسار."),
 ("Eskuinera jo.", "directions", "neutral", "انعطف يميناً", "Turn right.",
  "Eskuinera jo zubiaren ondoren.", "انعطف يميناً بعد الجسر.",
  "الاتجاه بلاحقة الاتجاه على كلمة اليمين."),
 ("Zuzen joan.", "directions", "neutral", "امض مباشرة", "Go straight.",
  "Zuzen joan plazara arte.", "امض مباشرة حتى الساحة.",
  "إرشاد الطريق بكلمة الاستقامة."),
 ("Hemen gelditu.", "directions", "neutral", "توقف هنا", "Stop here.",
  "Hemen gelditu, mesedez.", "توقف هنا من فضلك.",
  "طلب التوقف في المكان الحالي."),
 ("Eguraldi ona dago.", "weather", "neutral", "الطقس جيد", "The weather is good.",
  "Eguraldi ona dago gaur.", "الطقس جيد اليوم.",
  "وصف الطقس بصفة بعد الاسم ومساعد الوجود."),
 ("Euria egiten du.", "weather", "neutral", "إنها تمطر", "It is raining.",
  "Euria egiten du kanpoan.", "إنها تمطر في الخارج.",
  "المطر يقال بفعل الصنع مع اسم المطر."),
]

# prepositions (functional equivalents): (form, attach_type, ar, en,
# example, example_ar, note). Basque has no separate prepositions in
# general: case suffixes and postpositions carry these meanings.
PREPOSITIONS = [
 ("-an", "case_suffix_inessive", "في أو على مكان ثابت", "in / at (location)",
  "Etxean nago orain.", "أنا في البيت الآن.",
  "لاحقة الظرفية المكانية للمفرد المعرف، وتفيد الثبات في المكان أو الوقت."),
 ("-ra", "case_suffix_allative", "إلى مكان", "to (direction)",
  "Eskolara joan naiz.", "ذهبت إلى المدرسة.",
  "لاحقة الاتجاه للمفرد المعرف، وتفيد الحركة نحو المكان."),
 ("-tik", "case_suffix_ablative", "من مكان أو منذ", "from / since",
  "Eskolatik etorri naiz.", "جئت من المدرسة.",
  "لاحقة الانطلاق، وتفيد الابتعاد عن المكان أو بداية الزمن."),
 ("-raino", "case_suffix_terminative", "حتى مكان", "as far as / until",
  "Etxeraino lagundu dit.", "رافقني حتى البيت.",
  "لاحقة الغاية المكانية، وتفيد نهاية الحركة عند حد بعينه."),
 ("-rantz", "case_suffix_directional", "نحو أو باتجاه", "towards",
  "Mendirantz joan gara.", "ذهبنا باتجاه الجبل.",
  "لاحقة الاتجاه العام دون بلوغ الغاية بالضرورة."),
 ("-ko", "case_suffix_locative_genitive", "الخاص بمكان أو وقت", "of (place/time)",
  "Etxeko atea irekita dago.", "باب البيت مفتوح.",
  "لاحقة النسبة المكانية والزمنية، وتربط الاسم بمكانه أو وقته."),
 ("-rekin", "case_suffix_comitative", "مع", "with (company)",
  "Lagunarekin joan naiz.", "ذهبت مع صديقي.",
  "لاحقة المصاحبة للمفرد المعرف، وتفيد المرافقة."),
 ("-arentzat", "case_suffix_benefactive", "لأجل أو لصالح", "for (beneficiary)",
  "Liburu hau zuretzat da.", "هذا الكتاب لك.",
  "لاحقة المستفيد للمفرد المعرف، وصورتها مع الضمائر مختلفة كما في المثال."),
 ("-gatik", "case_suffix_causal", "بسبب", "because of",
  "Euriarengatik berandu iritsi gara.", "وصلنا متأخرين بسبب المطر.",
  "لاحقة السبب تلتصق بعد صورة الملكية من الاسم المعرف."),
 ("-z", "case_suffix_instrumental", "بواسطة أو بلغة أو لمدة", "by / with / for (duration)",
  "Autobusez etorri naiz.", "جئت بالحافلة.",
  "لاحقة الوسيلة، وتفيد الأداة واللغة ومدة الزمن."),
 ("gabe", "postposition_partitive", "دون أو بلا", "without",
  "Dirurik gabe atera naiz.", "خرجت دون مال.",
  "أداة لاحقة للغياب، ويسبقها الاسم النكرة بلاحقة التبعيض."),
 ("gainean", "postposition_genitive", "على أو فوق", "on / above",
  "Liburua mahaiaren gainean dago.", "الكتاب على الطاولة.",
  "أداة لاحقة مكانية تطلب الاسم قبلها في حالة الملكية."),
 ("azpian", "postposition_genitive", "تحت", "under",
  "Liburua mahaiaren azpian dago.", "الكتاب تحت الطاولة.",
  "أداة لاحقة مكانية تطلب الملكية قبلها."),
 ("aurrean", "postposition_genitive", "أمام", "in front of",
  "Eskolaren aurrean plaza bat dago.", "أمام المدرسة ساحة.",
  "أداة لاحقة مكانية تطلب الملكية قبلها."),
 ("atzean", "postposition_genitive", "خلف أو وراء", "behind",
  "Etxearen atzean lorategia dago.", "خلف البيت حديقة.",
  "أداة لاحقة مكانية تطلب الملكية قبلها."),
 ("ondoan", "postposition_genitive", "بجانب أو قرب", "beside / next to",
  "Eskolaren ondoan denda bat dago.", "بجانب المدرسة متجر.",
  "أداة لاحقة مكانية تطلب الملكية قبلها."),
 ("inguruan", "postposition_genitive", "حول أو في محيط", "around",
  "Etxearen inguruan zuhaitzak daude.", "حول البيت أشجار.",
  "أداة لاحقة مكانية تطلب الملكية قبلها، وتفيد الإحاطة."),
 ("artean", "postposition_genitive", "بين", "between / among",
  "Bi etxeen artean parke bat dago.", "بين البيتين حديقة.",
  "أداة لاحقة تطلب ملكية الجمع قبلها غالباً."),
 ("barruan", "postposition_genitive", "داخل", "inside",
  "Katua etxearen barruan dago.", "القط داخل البيت.",
  "أداة لاحقة مكانية تطلب الملكية قبلها، وتؤكد الداخل."),
 ("kanpoan", "postposition_adverb", "خارج أو في الخارج", "outside",
  "Haurrak kanpoan jolasten ari dira.", "الأطفال يلعبون في الخارج.",
  "ظرف مكان مستقل، والخروج من مكان يقال بلاحقة الانطلاق على اسم المكان ثم كلمة الخارج."),
 ("eskuinean", "postposition_adverb", "على اليمين", "on the right",
  "Denda eskuinean dago.", "المتجر على اليمين.",
  "ظرف جهة يقال وحده أو بعد اسم في الملكية."),
 ("ezkerrean", "postposition_adverb", "على اليسار", "on the left",
  "Parkea ezkerrean dago.", "الحديقة على اليسار.",
  "ظرف جهة يقابل ظرف اليمين."),
 ("aurka", "postposition_genitive", "ضد", "against",
  "Haizearen aurka ibili gara.", "مشينا ضد الريح.",
  "أداة لاحقة للمواجهة تطلب الملكية قبلها."),
 ("alde", "postposition_genitive", "لصالح أو مع طرف", "in favour of",
  "Taldearen alde nago.", "أنا مع الفريق.",
  "أداة لاحقة للتأييد تطلب الملكية قبلها، وتقابل أداة الضد."),
 ("bila", "postposition_genitive", "بحثاً عن", "looking for",
  "Lanaren bila nabil.", "أبحث عن عمل.",
  "أداة لاحقة للبحث تطلب الملكية قبلها مع فعل المشي والانشغال."),
 ("buruz", "postposition_dative", "عن أو بشأن", "about",
  "Gaiari buruz hitz egin dugu.", "تكلمنا عن الموضوع.",
  "أداة لاحقة للموضوع تطلب حالة المقصود قبلها، لا الملكية."),
 ("esker", "postposition_dative", "بفضل", "thanks to",
  "Zuri esker, garaiz iritsi naiz.", "بفضلك وصلت في الوقت المناسب.",
  "أداة لاحقة للفضل تطلب حالة المقصود قبلها."),
 ("ordez", "postposition_genitive", "بدلاً من", "instead of",
  "Nire ordez, laguna joan da.", "ذهب صديقي بدلاً مني.",
  "أداة لاحقة للاستبدال تطلب الملكية قبلها."),
 ("truke", "postposition_genitive", "مقابل أو عوضاً عن", "in exchange for",
  "Liburuaren truke, koadernoa eman dit.", "أعطاني دفتراً مقابل الكتاب.",
  "أداة لاحقة للمبادلة تطلب الملكية قبلها."),
 ("zain", "postposition_genitive", "في انتظار", "waiting for",
  "Autobusaren zain nago.", "أنا في انتظار الحافلة.",
  "أداة لاحقة للانتظار تطلب الملكية قبلها مع الكينونة."),
 ("menpe", "postposition_genitive", "تحت سلطة أو بإشراف", "under (authority)",
  "Zuzendariaren menpe dago taldea.", "الفريق تحت إشراف المدير.",
  "أداة لاحقة للتبعية تطلب الملكية قبلها."),
 ("zehar", "postposition_inessive", "عبر أو خلال", "through / during",
  "Kalean zehar ibili gara.", "مشينا عبر الشارع.",
  "أداة لاحقة تطلب الاسم قبلها بلاحقة الظرفية المكانية، وتفيد العبور والمدة."),
 ("arabera", "postposition_genitive", "وفقاً ل أو بحسب", "according to",
  "Arauen arabera, goizean hasiko gara.", "وفقاً للقواعد سنبدأ في الصباح.",
  "أداة لاحقة للمطابقة تطلب ملكية الجمع قبلها غالباً."),
 ("aurretik", "postposition_genitive", "قبل", "before",
  "Bileraren aurretik kafea hartu dugu.", "شربنا القهوة قبل الاجتماع.",
  "أداة لاحقة زمنية تطلب الملكية قبلها، وأصلها مكاني."),
 ("ondoren", "postposition_genitive", "بعد", "after",
  "Bazkariaren ondoren paseatu gara.", "تنزهنا بعد الغداء.",
  "أداة لاحقة زمنية تطلب الملكية قبلها."),
 ("bitartean", "postposition_genitive", "أثناء أو خلال", "during / while",
  "Bileraren bitartean, telefonoa itzalita egon da.",
  "أثناء الاجتماع كان الهاتف مغلقاً.",
  "أداة لاحقة للمدة المتزامنة تطلب الملكية قبلها."),
 ("bidez", "postposition_genitive", "بواسطة أو عن طريق", "by means of",
  "Interneten bidez erosi dut liburua.", "اشتريت الكتاب عن طريق الشبكة.",
  "أداة لاحقة للوسيلة تطلب الملكية قبلها."),
 ("gainetik", "postposition_genitive", "من فوق أو عبر الأعلى", "over (passing)",
  "Zubiaren gainetik pasa gara.", "مررنا من فوق الجسر.",
  "أداة لاحقة للعبور العلوي تطلب الملكية قبلها."),
 ("azpitik", "postposition_genitive", "من تحت", "under (passing)",
  "Katua mahaiaren azpitik pasa da.", "مر القط من تحت الطاولة.",
  "أداة لاحقة للعبور السفلي تطلب الملكية قبلها."),
 ("gora", "postposition_allative", "صعوداً أو إلى أعلى", "up / upwards",
  "Mendira gora joan gara.", "صعدنا إلى الجبل.",
  "أداة اتجاه علوي يسبقها الاسم بلاحقة الاتجاه، ويقابلها النزول إلى أسفل."),
]

SCHEMA = """# Schema v1 — eu mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for eu: Basque (Euskara), unified Batua, Latin script (Latn).
Basque is agglutinative and ergative-absolutive: nominal cases are
suffixes on the noun phrase, and spatial relations are carried by
case suffixes (inessive -an, allative -ra, ablative -tik, terminative
-raino, directional -rantz, locative genitive -ko, comitative -rekin,
benefactive -arentzat, causal -gatik, instrumental -z) and by
postpositions after a genitive (gainean, azpian, aurrean, atzean,
ondoan, inguruan, artean, barruan, aurka, alde, bila, ordez, truke,
zain, menpe, arabera, aurretik, ondoren, bitartean, bidez, gainetik,
azpitik), a dative (buruz, esker), a partitive (gabe), an inessive
(zehar) or an allative (gora). There are no separate prepositions to
list, so the prepositions section records these functional
equivalents; `preposition_eu` carries the suffix or postposition form
and `governed_case` carries its attachment type (case_suffix_* or
postposition_*), declared here rather than inventing prepositions.
Field names use the _eu suffix.

Common fields (every record): `id` sequential unique (EU-MIS/EU-PHR/
EU-PREP), `section`, `lang` = "eu", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_eu`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_eu`, `correct_eu`, `error_type`.
- phrases adds: `phrase_eu`, `category`.
- prepositions adds: `preposition_eu`, `governed_case` (attachment type).

Arabic fields contain Arabic script only. Basque fields contain
standard Batua letters only (a b d e f g h i j k l m n ñ o p r s t u x z
and digraphs dd ll rr ts tt tx tz; no Arabic, no IPA/romanization;
c/q/v/w/y occur only in foreign words and names and are not used).
Frequency is editorial judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية اللغة الباسكية — eu

- التعريف: Euskara، خط Latn. الباسكية الموحدة Batua وحدها في هذا
  التسليم؛ اللهجات المنطوقة غير مغطاة.
- الأبجدية: a b d e f g h i j k l m n ñ o p r s t u x z، مع ثنائيات
  حرفية تعد أصواتاً واحدة في النطق والترتيب. حروف أجنبية أخرى لا
  تظهر إلا في كلمات دخيلة وأسماء، ولم تستعمل هنا.
- لغة إلصاقية فاعلية: فاعل المتعدي بعلامة فاعلية، وفاعل اللازم
  والمفعول في الحالة المطلقة. أداة التعريف لاحقة في آخر المجموعة
  الاسمية كلها، والصفة بعد الاسم، والعدد قبل الاسم مجرداً منه،
  وكلمة الواحد النكرة بعد الاسم.
- الحالات لواحق: مطلقة، فاعلية، مقصود، ملكية، نسبة مكانية،
  ظرفية مكانية، اتجاه، انطلاق، غاية، اتجاه عام، مصاحبة، مستفيد،
  سبب، وسيلة، تبعيض. العلاقات المكانية بلواحق وأدوات لاحقة بعد
  الملكية غالباً، وبعد المقصود في الموضوع والفضل، وبعد التبعيض في
  الغياب، وبعد الظرفية في العبور، وبعد الاتجاه في الصعود.
- الفعل المساعد يحمل علامات المفعول والمقصود والفاعل معاً،
  والفعل الرئيسي بصيغة منجزة أو ناقصة أو مستقبلية قبل المساعد.
  النفي قبل المساعد، والاستمرار بكلمة الانشغال، والاستطاعة ونفيها
  بمساعد يوافق لزوم الفعل أو تعديه. ترتيب الجملة مرن والبؤرة قبل
  الفعل مباشرة.
- اللواحق التابعة تلتصق بالمساعد: صلة، كلام منقول، تعليل، ظرفية،
  وشرط بادئة على المساعد. الغاية بالمصدر مع لاحقة الاتجاه الغائي.
- register: صيغة المخاطب المحايدة هي الأصل هنا، وصيغة الألفة
  الخاصة باللهجات والأقران لم تستعمل، والتهذيب بكلمات التلطف
  وصيغ الطلب. تحيات ذات جذور حدودية للفلتر استبعدت من التصميم.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (eu)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## EU-ERR-001 — لا حروف جر منفصلة في الباسكية
- اللغة: eu. الوصف: العلاقات المكانية والوظيفية تحملها لواحق
  حالة وأدوات لاحقة، فاختراع حروف جر منفصلة لقسم حروف الجر كان
  سيزيف بنية اللغة.
- الدليل الحرفي: سجلات القسم الأربعون كلها لواحق حالة أو أدوات
  لاحقة بأنواع التصاق مصرّحة، والدلتا موثقة في المخطط والبطاقة.
- التصنيف: مخطط/خصوصية لغة.
- الحل الدائم: تسجيل المقابلات الوظيفية بدل الحروف المخترعة، مع
  نوع الالتصاق في حقل الحالة. الأثر: أربعون سجلاً صادق البنية.
- حكم أمل:

## EU-ERR-002 — أدوات لاحقة لا تطلب الملكية
- اللغة: eu. الوصف: تعميم قاعدة الملكية قبل كل أداة لاحقة خطأ،
  فالموضوع والفضل يطلبان المقصود، والغياب التبعيض، والعبور
  الظرفية، والصعود الاتجاه.
- الدليل الحرفي: سجلات أخطاء مستقلة لكل نوع، وأنواع التصاق
  مميزة في قسم المقابلات الوظيفية.
- التصنيف: خصوصية لغة.
- الحل الدائم: نوع التصاق مصرّح لكل سجل وفحص آلي لقيمه.
- حكم أمل:

## EU-ERR-003 — تحيات حدودية الفلتر استبعدت من التصميم
- اللغة: eu. الوصف: تحية الليل الشائعة تحمل أيضاً معنى عيد
  حدودي للفلتر، وصيغ الحظ حدودية لفئة المحظورات، فلم تدخل
  المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منها، واستعملت صيغ
  وداع ولقاء قريب نظيفة بدلاً منها.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء جذور الفئات في حظر
  QA مع اختبار سلبي حرفي. الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## EU-ERR-004 — مراجعة مستقلة ثانية كاملة
- اللغة: eu. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها فوجد ثلاثة أخطاء مؤكدة: صيغة خاطئة مزعومة كانت سليمة
  بمعنى نفسه فاستبدلت بصيغة مطلقة قبل الأداة اللاحقة، وموضع
  أداة درجة في مثال، وتحليل صرفي خاطئ للاحقة الحال. صححت كلها
  في الباني لا في المخرجات، مع ثلاث توضيحات أسلوبية، ثم أعيد
  البناء وQA حتى صفر.
- الدليل الحرفي: سجلات خطأ الأداة المكانية وصلة الرؤية وعبارة
  السعادة، وبقية السجلات نظيفة عنده وقسم المقابلات الوظيفية
  كله بلا خطأ مؤكد.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة eu — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe وis (أخطاء 50، عبارات 60، مقابلات وظيفية لحروف الجر 40)
  بانتظار اعتماد أمل، بالباسكية الموحدة وحدها. دلتا موثقة: لا حروف
  جر منفصلة، بل لواحق حالة وأدوات لاحقة بأنواع التصاق مصرّحة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. التحيات الحدودية استبعدت
  من التصميم وموثقة في ERRORS.md. الاختبار السلبي والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال باسكي أصلي وترجمته العربية
  وملاحظة، native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة غير مغطاة
  (موحدة فقط)، الشيوع حكم تحريري بلا إحصاء، اعتماد المخطط معلق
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
    return {"id": rid, "section": section, "lang": "eu", "script": "Latn",
            "register": register, "ar_meaning": ar, "en_meaning": en,
            "example_eu": example, "example_ar": example_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(MISTAKES, 1):
        r = base(f"EU-MIS-{i:03d}", "mistakes", "neutral", ar, en, ex, ex_ar, note)
        r.update(wrong_eu=wrong, correct_eu=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in enumerate(PHRASES, 1):
        r = base(f"EU-PHR-{i:03d}", "phrases", reg, ar, en, ex, ex_ar, note)
        r.update(phrase_eu=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, attach, ar, en, ex, ex_ar, note) in enumerate(PREPOSITIONS, 1):
        r = base(f"EU-PREP-{i:03d}", "prepositions", "neutral", ar, en, ex, ex_ar, note)
        r.update(preposition_eu=form, governed_case=attach)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and len(PREPOSITIONS) == 40
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_eu.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "eu"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "eu", "language_name": "Euskara",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_eu.py").write_bytes(builder_src)
        (folder / "qa_eu.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-eu.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_eu.py", "qa_eu.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-eu.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/eu: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
