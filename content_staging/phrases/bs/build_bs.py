#!/usr/bin/env python3
"""Builder for bs (Bosnian) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Schema decision: PR #630 (muse-agent1, pt-BR) was inspected read-only on
2026-12-17; it explicitly states SCHEMA_UNKNOWN_PENDING_AMAL with its own
section names (common_errors/idioms/prepositions) and counts (100/200/67),
so no approved shared schema exists. This delivery therefore keeps the
muse-agent3 schema v1 and sq counts (50/60/40), awaiting Amal's approval,
with the delta documented in SCHEMA-v1.md. Run from anywhere:
python3 build_bs.py -> regenerates all three bs deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("kuca", "kuća", "c_vs_c_acute", "بيت", "house",
  "Moja kuća je blizu škole.", "بيتي قرب المدرسة.",
  "الحرف ذو العلامة الحادة صوت مستقل عن الحرف العادي وإسقاط علامته خطأ إملائي."),
 ("skola", "škola", "missing_caron_s", "مدرسة", "school",
  "Škola počinje u osam sati.", "تبدأ المدرسة في الساعة الثامنة.",
  "علامة السقف فوق الحرف جزء من الحرف نفسه وليست زخرفة اختيارية."),
 ("covjek", "čovjek", "missing_caron_c", "رجل أو إنسان", "man / person",
  "Ovaj čovjek je učitelj.", "هذا الرجل معلم.",
  "الحرف ذو علامة السقف يختلف صوتاً وكتابة عن الحرف العادي."),
 ("zivot", "život", "missing_caron_z", "حياة", "life",
  "Život u malom gradu je miran.", "الحياة في مدينة صغيرة هادئة.",
  "إسقاط علامة السقف يغيّر الحرف ويجعل الكلمة غير قياسية."),
 ("djak", "đak", "dj_vs_d_stroke", "تلميذ", "pupil",
  "Svaki đak ima svoju knjigu.", "لكل تلميذ كتابه.",
  "الحرف المشطوب صوت واحد مستقل ولا يُستبدل بحرفين في الكتابة القياسية."),
 ("dzep", "džep", "dz_vs_dz_caron", "جيب", "pocket",
  "Ključ je u džepu.", "المفتاح في الجيب.",
  "الثنائي ذو علامة السقف صوت واحد ويختلف عن الحرفين المنفصلين."),
 ("mljeko", "mlijeko", "ijekavian_ije", "حليب", "milk",
  "Kupio sam svježe mlijeko.", "اشتريت حليباً طازجاً.",
  "الصيغة القياسية البوسنية تستعمل المقطع الطويل في هذه الكلمة."),
 ("vreme", "vrijeme", "ijekavian_vrijeme", "وقت أو طقس", "time / weather",
  "Vrijeme je danas lijepo.", "الطقس اليوم جميل.",
  "الصيغة القياسية البوسنية بالمقطع الطويل لا بالصيغة القصيرة."),
 ("gde", "gdje", "ijekavian_gdje", "أين", "where",
  "Gdje je autobuska stanica?", "أين محطة الحافلات؟",
  "كلمة الاستفهام القياسية بالمقطع القصير بعد الحرف الأول."),
 ("lepo", "lijepo", "ijekavian_lijepo", "جميل", "beautiful / nicely",
  "Grad izgleda lijepo ujutro.", "تبدو المدينة جميلة في الصباح.",
  "الصيغة القياسية البوسنية بالمقطع الطويل في جذر هذه الكلمة."),
 ("Ja sam iz Sarajevo.", "Ja sam iz Sarajeva.", "genitive_after_iz",
  "أنا من سراييفو", "I am from Sarajevo.",
  "Ja sam iz Sarajeva, a živim u Mostaru.",
  "أنا من سراييفو وأعيش في موستار.",
  "حرف الجر الدال على الأصل يحكم حالة الإضافة فتتغير نهاية الاسم."),
 ("Idem u škola.", "Idem u školu.", "accusative_motion_u",
  "أذهب إلى المدرسة", "I am going to school.",
  "Idem u školu svaki dan.", "أذهب إلى المدرسة كل يوم.",
  "حرف الجر مع فعل حركة يدل على اتجاه ويحكم حالة النصب."),
 ("Ja sam u školu.", "Ja sam u školi.", "locative_place_u",
  "أنا في المدرسة", "I am at school.",
  "Ja sam u školi do dva sata.", "أنا في المدرسة حتى الساعة الثانية.",
  "حرف الجر نفسه مع معنى الثبات في المكان يحكم حالة المكان."),
 ("Knjiga je na sto.", "Knjiga je na stolu.", "locative_na",
  "الكتاب على الطاولة", "The book is on the table.",
  "Knjiga je na stolu pored lampe.", "الكتاب على الطاولة قرب المصباح.",
  "الثبات فوق سطح يأخذ حالة المكان لا حالة النصب."),
 ("Stavljam knjigu na stolu.", "Stavljam knjigu na sto.",
  "accusative_motion_na", "أضع الكتاب على الطاولة",
  "I am putting the book on the table.",
  "Stavljam knjigu na sto i sjedam.", "أضع الكتاب على الطاولة وأجلس.",
  "الحركة نحو سطح تأخذ حالة النصب بخلاف الثبات فوقه."),
 ("Govorim s prijatelj.", "Govorim s prijateljem.",
  "instrumental_s", "أتحدث مع صديق", "I am talking with a friend.",
  "Govorim s prijateljem o poslu.", "أتحدث مع صديق عن العمل.",
  "حرف الجر الدال على المصاحبة يحكم حالة الأداة."),
 ("Pišem s olovkom.", "Pišem olovkom.", "instrumental_no_preposition",
  "أكتب بقلم رصاص", "I am writing with a pencil.",
  "Pišem olovkom u svesku.", "أكتب بقلم رصاص في الدفتر.",
  "الأداة وحدها تأتي في حالة الأداة دون حرف مصاحبة."),
 ("Idem kod doktora sutra u jutro.", "Idem kod doktora sutra ujutro.",
  "adverb_ujutro", "أذهب إلى الطبيب غداً صباحاً",
  "I am going to the doctor tomorrow morning.",
  "Idem kod doktora sutra ujutro u devet.",
  "أذهب إلى الطبيب غداً صباحاً في الساعة التاسعة.",
  "ظرف الصباح كلمة واحدة في الكتابة القياسية."),
 ("Ovo je knjiga od mog brata.", "Ovo je knjiga mog brata.",
  "possessive_genitive", "هذا كتاب أخي", "This is my brother's book.",
  "Ovo je knjiga mog brata, a ono je moja.",
  "هذا كتاب أخي وتلك لي.",
  "الملكية تظهر بحالة الإضافة وحدها دون حرف جر في الصياغة القياسية."),
 ("Dajem knjigu prijatelja.", "Dajem knjigu prijatelju.",
  "dative_recipient", "أعطي الكتاب للصديق",
  "I am giving the book to a friend.",
  "Dajem knjigu prijatelju danas.", "أعطي الكتاب للصديق اليوم.",
  "المتلقي يأتي في حالة المفعول غير المباشر لا حالة الإضافة."),
 ("Vidim čovjeka i žena.", "Vidim čovjeka i ženu.",
  "accusative_feminine", "أرى رجلاً وامرأة", "I see a man and a woman.",
  "Vidim čovjeka i ženu na ulici.", "أرى رجلاً وامرأة في الشارع.",
  "المفعول المؤنث تتغير نهايته في حالة النصب."),
 ("Nemam vremena i novac.", "Nemam vremena ni novca.",
  "genitive_negation", "ليس عندي وقت ولا مال",
  "I have neither time nor money.",
  "Nemam vremena ni novca za putovanje.",
  "ليس عندي وقت ولا مال للسفر.",
  "بعد النفي يأتي المنفي الثاني في حالة الإضافة مع أداة نفي خاصة."),
 ("On je više visok od mene.", "On je viši od mene.",
  "comparative_form", "هو أطول مني", "He is taller than me.",
  "On je viši od mene, ali je mlađi.", "هو أطول مني لكنه أصغر سناً.",
  "صيغة المقارنة تبنى بتغيير نهاية الصفة لا بكلمة إضافية قبلها."),
 ("Ovo je naj dobar grad.", "Ovo je najbolji grad.",
  "superlative_form", "هذه أفضل مدينة", "This is the best city.",
  "Ovo je najbolji grad za život.", "هذه أفضل مدينة للعيش.",
  "صيغة التفضيل تلتصق بالصفة المقارنة في كلمة واحدة."),
 ("Ja ne znam ništa ne.", "Ja ne znam ništa.", "double_negation",
  "لا أعرف شيئاً", "I do not know anything.",
  "Ja ne znam ništa o tome.", "لا أعرف شيئاً عن ذلك.",
  "النفي يظهر في الفعل وكلمة النفي معاً دون تكرار ثالث."),
 ("Sutra ću ići u grad jučer.", "Sutra ću ići u grad.",
  "time_adverb_conflict", "غداً سأذهب إلى المدينة",
  "Tomorrow I will go to the city.",
  "Sutra ću ići u grad s bratom.", "غداً سأذهب إلى المدينة مع أخي.",
  "ظرف الغد لا يجتمع مع ظرف الأمس في جملة واحدة."),
 ("Mi smo išli u kino sinoć i gledali film je dobar.",
  "Mi smo išli u kino sinoć i gledali dobar film.", "adjective_order",
  "ذهبنا إلى السينما الليلة الماضية وشاهدنا فيلماً جيداً",
  "We went to the cinema last night and watched a good film.",
  "Mi smo išli u kino sinoć i gledali dobar film.",
  "ذهبنا إلى السينما الليلة الماضية وشاهدنا فيلماً جيداً.",
  "الصفة تسبق الاسم الذي تصفه في الصياغة العادية."),
 ("Moja sestra je učitelj.", "Moja sestra je učiteljica.",
  "feminine_profession", "أختي معلمة", "My sister is a teacher.",
  "Moja sestra je učiteljica u osnovnoj školi.",
  "أختي معلمة في مدرسة ابتدائية.",
  "اسم المهنة له صيغة مؤنثة قياسية تستعمل للمرأة."),
 ("Dijete igra se u parku.", "Dijete se igra u parku.",
  "clitic_position", "الطفل يلعب في الحديقة",
  "The child is playing in the park.",
  "Dijete se igra u parku svaki dan.", "الطفل يلعب في الحديقة كل يوم.",
  "الضمير الانعكاسي القصير يأتي في الموضع الثاني من الجملة غالباً."),
 ("Ja sam ga vidio jučer u grad.", "Ja sam ga vidio jučer u gradu.",
  "locative_grad", "رأيته أمس في المدينة",
  "I saw him yesterday in the city.",
  "Ja sam ga vidio jučer u gradu kod pijace.",
  "رأيته أمس في المدينة قرب السوق.",
  "المكان الثابت بعد حرف الجر يأخذ حالة المكان."),
 ("Hvala puno za pomoć.", "Hvala puno na pomoći.",
  "hvala_na_locative", "شكراً جزيلاً على المساعدة",
  "Thank you very much for the help.",
  "Hvala puno na pomoći i strpljenju.",
  "شكراً جزيلاً على المساعدة والصبر.",
  "الشكر على شيء يأتي بحرف خاص وحالة المكان في الصياغة القياسية."),
 ("Čekam autobus već pola sat.", "Čekam autobus već pola sata.",
  "genitive_after_pola", "أنتظر الحافلة منذ نصف ساعة",
  "I have been waiting for the bus for half an hour.",
  "Čekam autobus već pola sata na stanici.",
  "أنتظر الحافلة منذ نصف ساعة في المحطة.",
  "بعد كلمة النصف يأتي الاسم في حالة الإضافة."),
 ("Imam dva knjige.", "Imam dvije knjige.", "numeral_gender_dva",
  "عندي كتابان", "I have two books.",
  "Imam dvije knjige i jednu svesku.", "عندي كتابان ودفتر واحد.",
  "عدد الاثنين يطابق جنس الاسم المؤنث بصيغة خاصة."),
 ("Imam pet knjiga i tri olovka.", "Imam pet knjiga i tri olovke.",
  "paucal_after_tri", "عندي خمسة كتب وثلاثة أقلام",
  "I have five books and three pencils.",
  "Imam pet knjiga i tri olovke na stolu.",
  "عندي خمسة كتب وثلاثة أقلام على الطاولة.",
  "بعد أعداد اثنين وثلاثة وأربعة تأتي صيغة جمع خاصة."),
 ("Svaki dan ustajem u šest sat.", "Svaki dan ustajem u šest sati.",
  "genitive_plural_sati", "أستيقظ كل يوم في الساعة السادسة",
  "I get up at six o'clock every day.",
  "Svaki dan ustajem u šest sati ujutro.",
  "أستيقظ كل يوم في الساعة السادسة صباحاً.",
  "بعد العدد خمسة فأكثر يأتي الاسم في إضافة الجمع."),
 ("Ona radi kao doktora.", "Ona radi kao doktorica.",
  "kao_nominative", "هي تعمل طبيبة", "She works as a doctor.",
  "Ona radi kao doktorica u bolnici.", "هي تعمل طبيبة في المستشفى.",
  "بعد كلمة بوصفه يبقى اسم المهنة في حالة الرفع."),
 ("Bojim se od psa.", "Bojim se psa.", "genitive_fear",
  "أخاف من الكلب", "I am afraid of the dog.",
  "Bojim se psa, ali volim mačke.", "أخاف من الكلب لكني أحب القطط.",
  "فعل الخوف الانعكاسي يحكم حالة الإضافة دون حرف جر."),
 ("Sjećam se na taj dan.", "Sjećam se tog dana.",
  "genitive_memory", "أتذكر ذلك اليوم", "I remember that day.",
  "Sjećam se tog dana vrlo dobro.", "أتذكر ذلك اليوم جيداً جداً.",
  "فعل التذكر الانعكاسي يحكم حالة الإضافة."),
 ("Zavisi od vremena sutra.", "Zavisi od vremena.", "zavisi_od",
  "يعتمد على الطقس", "It depends on the weather.",
  "Sve zavisi od vremena i tvog rasporeda.",
  "كل شيء يعتمد على الطقس وجدولك.",
  "فعل الاعتماد يأتي مع حرف الأصل وحالة الإضافة."),
 ("Interesuje me za historiju.", "Interesuje me historija.",
  "interest_subject", "يهمني التاريخ", "History interests me.",
  "Interesuje me historija ovog grada.", "يهمني تاريخ هذه المدينة.",
  "الشيء المثير للاهتمام فاعل في حالة الرفع والشخص مفعول."),
 ("Ja nedostajem porodici.", "Nedostaje mi porodica.",
  "missing_subject_dative", "أفتقد عائلتي", "I miss my family.",
  "Nedostaje mi porodica svaki dan.", "أفتقد عائلتي كل يوم.",
  "الشيء المفتقد فاعل في حالة الرفع والشخص في حالة المفعول غير المباشر."),
 ("Idem na posao autobusom svaki dan u jutru.",
  "Idem na posao autobusom svako jutro.", "time_expression_jutro",
  "أذهب إلى العمل بالحافلة كل صباح",
  "I go to work by bus every morning.",
  "Idem na posao autobusom svako jutro.", "أذهب إلى العمل بالحافلة كل صباح.",
  "التكرار الصباحي يعبر عنه بصيغة نصب زمنية قصيرة."),
 ("On govori bosanski vrlo dobro i engleski isto.",
  "On vrlo dobro govori i bosanski i engleski.",
  "word_order_također", "هو يتحدث البوسنية جيداً جداً والإنجليزية أيضاً",
  "He speaks Bosnian very well, and English too.",
  "On vrlo dobro govori i bosanski i engleski.",
  "هو يتحدث البوسنية والإنجليزية جيداً جداً.",
  "كلمة أيضاً لا تأتي في آخر الجملة بهذه الصورة في الصياغة الطبيعية."),
 ("Možeš li mi reći gdje je pošta je?", "Možeš li mi reći gdje je pošta?",
  "embedded_question", "هل يمكنك أن تخبرني أين مكتب البريد؟",
  "Can you tell me where the post office is?",
  "Možeš li mi reći gdje je pošta?", "هل يمكنك أن تخبرني أين مكتب البريد؟",
  "السؤال المضمن لا يكرر فعل الكينونة في آخره."),
 ("Želim da idem kući sada odmah brzo.", "Želim ići kući odmah.",
  "infinitive_after_zelim", "أريد الذهاب إلى البيت فوراً",
  "I want to go home right away.",
  "Želim ići kući odmah jer sam umoran.",
  "أريد الذهاب إلى البيت فوراً لأني متعب.",
  "تركيب دا مع المضارع قياسي أيضاً في البوسنية، والمصدر هنا أختصر ويزيل الحشو."),
 ("Moram da učim večeras za ispit sutra ujutro rano.",
  "Moram učiti večeras za sutrašnji ispit.", "infinitive_after_moram",
  "يجب أن أدرس الليلة لامتحان الغد", "I must study tonight for tomorrow's exam.",
  "Moram učiti večeras za sutrašnji ispit.",
  "يجب أن أدرس الليلة لامتحان الغد.",
  "تركيب دا مع المضارع قياسي أيضاً في البوسنية، والمصدر هنا أختصر وصفة الغد تختصر العبارة."),
 ("On je došao prije dva dana u grad naš.",
  "On je došao u naš grad prije dva dana.", "possessive_before_noun",
  "جاء إلى مدينتنا قبل يومين", "He came to our city two days ago.",
  "On je došao u naš grad prije dva dana.", "جاء إلى مدينتنا قبل يومين.",
  "ضمير الملكية يسبق الاسم في البوسنية بخلاف العربية."),
 ("Kupio sam novi auto crveni.", "Kupio sam novi crveni auto.",
  "adjective_sequence", "اشتريت سيارة حمراء جديدة",
  "I bought a new red car.",
  "Kupio sam novi crveni auto prošle sedmice.",
  "اشتريت سيارة حمراء جديدة الأسبوع الماضي.",
  "الصفات كلها تسبق الاسم ولا تأتي واحدة بعده."),
 ("Idem u Zenica.", "Idem u Zenicu.", "accusative_city",
  "أذهب إلى زينيتسا", "I am going to Zenica.",
  "Idem u Zenicu vozom sutra.", "أذهب إلى زينيتسا بالقطار غداً.",
  "اسم المدينة المؤنث تتغير نهايته في حالة النصب بعد حرف الاتجاه."),
 ("Svi studenti su došli na vrijeme osim jedan.",
  "Svi studenti su došli na vrijeme osim jednog.",
  "genitive_osim", "جاء كل الطلاب في الوقت عدا واحد",
  "All the students arrived on time except one.",
  "Svi studenti su došli na vrijeme osim jednog.",
  "جاء كل الطلاب في الوقت عدا واحد.",
  "حرف الاستثناء يحكم حالة الإضافة."),
]

# phrases: (phrase, register, category, ar, en, example, example_ar, note)
PHRASES = [
 ("Dobar dan!", "neutral", "greeting", "نهارك سعيد", "Good day!",
  "Dobar dan, kako ste?", "نهارك سعيد، كيف حالك بصيغة الاحترام؟",
  "تحية نهارية عامة آمنة مع الجميع."),
 ("Dobro jutro!", "neutral", "greeting", "صباح الخير", "Good morning!",
  "Dobro jutro, jeste li dobro spavali?", "صباح الخير، هل نمت جيداً؟",
  "تحية صباحية قياسية."),
 ("Dobra večer!", "neutral", "greeting", "مساء الخير", "Good evening!",
  "Dobra večer, izvolite sjesti.", "مساء الخير، تفضل بالجلوس.",
  "تحية مسائية قياسية."),
 ("Kako ste?", "formal", "greeting", "كيف حالك بصيغة الاحترام؟",
  "How are you? (formal)", "Kako ste danas?", "كيف حالك اليوم بصيغة الاحترام؟",
  "صيغة الجمع تستعمل للاحترام مع شخص واحد."),
 ("Kako si?", "informal", "greeting", "كيف حالك؟", "How are you? (informal)",
  "Kako si, prijatelju?", "كيف حالك يا صديقي؟",
  "صيغة المفرد للأصدقاء والمقربين."),
 ("Dobro sam, hvala.", "neutral", "reply", "أنا بخير، شكراً",
  "I am well, thank you.", "Dobro sam, hvala na pitanju.",
  "أنا بخير، شكراً على السؤال.", "رد عام مهذب على السؤال عن الحال."),
 ("Drago mi je.", "neutral", "introduction", "يسرني لقاؤك",
  "Nice to meet you.", "Drago mi je što smo se upoznali.",
  "يسرني أننا تعرفنا.", "عبارة تعارف أولى."),
 ("Kako se zovete?", "formal", "introduction", "ما اسمك بصيغة الاحترام؟",
  "What is your name? (formal)", "Kako se zovete, molim vas?",
  "ما اسمك من فضلك بصيغة الاحترام؟", "سؤال الاسم بصيغة الاحترام."),
 ("Zovem se Amir.", "neutral", "introduction", "اسمي أمير",
  "My name is Amir.", "Zovem se Amir i dolazim iz Tuzle.",
  "اسمي أمير وأنا من توزلا.", "تقديم الاسم بصيغة انعكاسية."),
 ("Odakle ste?", "formal", "introduction", "من أين أنت بصيغة الاحترام؟",
  "Where are you from? (formal)", "Odakle ste, ako smijem pitati?",
  "من أين أنت إن جاز لي السؤال؟", "سؤال الأصل بصيغة الاحترام."),
 ("Hvala lijepa.", "neutral", "thanks", "شكراً جزيلاً", "Thank you very much.",
  "Hvala lijepa na svemu.", "شكراً جزيلاً على كل شيء.",
  "صيغة شكر دافئة شائعة."),
 ("Nema na čemu.", "neutral", "reply", "لا شكر على واجب",
  "You are welcome.", "Nema na čemu, uvijek rado pomažem.",
  "لا شكر على واجب، يسعدني المساعدة دائماً.", "رد مهذب على الشكر."),
 ("Molim vas.", "formal", "politeness", "من فضلك بصيغة الاحترام",
  "Please. (formal)", "Molim vas, ponovite to sporije.",
  "من فضلك، كرر ذلك ببطء أكثر.", "طلب مهذب بصيغة الاحترام."),
 ("Izvolite.", "formal", "politeness", "تفضل", "Here you are / please go ahead.",
  "Izvolite, ovo je vaše.", "تفضل، هذا لك.", "عند تقديم شيء أو الإذن بالدخول."),
 ("Izvinite.", "formal", "apology", "عذراً بصيغة الاحترام",
  "Excuse me / sorry. (formal)", "Izvinite, gdje je izlaz?",
  "عذراً، أين المخرج؟", "لفت انتباه أو اعتذار خفيف بصيغة الاحترام."),
 ("Žao mi je.", "neutral", "apology", "أنا آسف", "I am sorry.",
  "Žao mi je zbog kašnjenja.", "أنا آسف على التأخير.",
  "اعتذار عن خطأ أو تأخير."),
 ("Nije problem.", "informal", "reply", "لا مشكلة", "No problem.",
  "Nije problem, riješit ćemo to.", "لا مشكلة، سنحل ذلك.",
  "طمأنة يومية خفيفة."),
 ("Vidimo se sutra.", "neutral", "farewell", "أراك غداً", "See you tomorrow.",
  "Vidimo se sutra u devet.", "أراك غداً في الساعة التاسعة.",
  "وداع مع موعد قريب."),
 ("Doviđenja!", "formal", "farewell", "إلى اللقاء", "Goodbye!",
  "Doviđenja i hvala na posjeti.", "إلى اللقاء وشكراً على الزيارة.",
  "وداع رسمي مهذب."),
 ("Ćao!", "informal", "farewell", "مرحباً أو إلى اللقاء بين الأصدقاء",
  "Hi / bye! (informal)", "Ćao, vidimo se uskoro!",
  "إلى اللقاء، أراك قريباً!", "تحية ووداع للأصدقاء فقط."),
 ("Koliko košta?", "neutral", "shopping", "كم الثمن؟", "How much does it cost?",
  "Koliko košta ova knjiga?", "كم ثمن هذا الكتاب؟", "سؤال السعر الأساسي."),
 ("Može li jeftinije?", "neutral", "shopping", "هل يمكن أرخص؟",
  "Can it be cheaper?", "Može li malo jeftinije?", "هل يمكن أرخص قليلاً؟",
  "مساومة خفيفة في السوق."),
 ("Samo gledam, hvala.", "neutral", "shopping", "أتصفح فقط، شكراً",
  "I am just looking, thank you.", "Samo gledam, hvala, javit ću se ako treba.",
  "أتصفح فقط، شكراً، سأخبرك إن احتجت.", "رد مهذب في متجر."),
 ("Račun, molim vas.", "formal", "restaurant", "الحساب من فضلك",
  "The bill, please.", "Račun, molim vas, kad budete mogli.",
  "الحساب من فضلك عندما تستطيع.", "طلب الحساب بأدب."),
 ("Bez šećera, molim vas.", "formal", "restaurant", "دون سكر من فضلك",
  "Without sugar, please.", "Čaj bez šećera, molim vas.",
  "شاي دون سكر من فضلك.", "تحديد طلب مشروب."),
 ("Gdje je toalet?", "neutral", "directions", "أين الحمام؟",
  "Where is the toilet?", "Izvinite, gdje je toalet?", "عذراً، أين الحمام؟",
  "سؤال عملي أساسي."),
 ("Kako doći do centra?", "neutral", "directions", "كيف أصل إلى المركز؟",
  "How do I get to the centre?", "Kako doći do centra pješice?",
  "كيف أصل إلى المركز مشياً؟", "سؤال اتجاهات عام."),
 ("Idite pravo pa skrenite lijevo.", "formal", "directions",
  "اذهب مستقيماً ثم انعطف يساراً", "Go straight, then turn left.",
  "Idite pravo pa skrenite lijevo kod banke.",
  "اذهب مستقيماً ثم انعطف يساراً عند المصرف.", "إرشاد طريق بصيغة الاحترام."),
 ("Koliko je sati?", "neutral", "time", "كم الساعة؟", "What time is it?",
  "Izvinite, koliko je sati?", "عذراً، كم الساعة؟", "سؤال الوقت القياسي."),
 ("U koliko sati počinje?", "neutral", "time", "في أي ساعة يبدأ؟",
  "At what time does it start?", "U koliko sati počinje predavanje?",
  "في أي ساعة تبدأ المحاضرة؟", "سؤال موعد بداية."),
 ("Kasnim malo.", "neutral", "time", "أنا متأخر قليلاً", "I am running a little late.",
  "Kasnim malo, stižem za deset minuta.",
  "سأتأخر قليلاً، أصل بعد عشر دقائق.", "إخبار عن تأخير قصير."),
 ("Ne razumijem.", "neutral", "language", "لا أفهم", "I do not understand.",
  "Ne razumijem, možete li ponoviti?", "لا أفهم، هل يمكنك التكرار؟",
  "عبارة أساسية للدارس."),
 ("Govorite li engleski?", "formal", "language",
  "هل تتحدث الإنجليزية بصيغة الاحترام؟", "Do you speak English? (formal)",
  "Govorite li engleski ili njemački?", "هل تتحدث الإنجليزية أو الألمانية؟",
  "سؤال لغة بصيغة الاحترام."),
 ("Učim bosanski.", "neutral", "language", "أتعلم البوسنية",
  "I am learning Bosnian.", "Učim bosanski svaki dan pomalo.",
  "أتعلم البوسنية كل يوم قليلاً.", "تقديم مستوى الدارس."),
 ("Kako se kaže ovo na bosanskom?", "neutral", "language",
  "كيف يقال هذا بالبوسنية؟", "How do you say this in Bosnian?",
  "Kako se kaže ovo na bosanskom, molim vas?",
  "كيف يقال هذا بالبوسنية من فضلك؟", "سؤال مفردة جديد."),
 ("Polako, molim vas.", "formal", "language", "ببطء من فضلك",
  "Slowly, please.", "Govorite polako, molim vas.", "تحدث ببطء من فضلك.",
  "طلب إبطاء الكلام."),
 ("Trebam pomoć.", "neutral", "help", "أحتاج مساعدة", "I need help.",
  "Trebam pomoć oko ovog zadatka.", "أحتاج مساعدة في هذه المهمة.",
  "طلب مساعدة مباشر."),
 ("Možete li mi pomoći?", "formal", "help",
  "هل يمكنك مساعدتي بصيغة الاحترام؟", "Can you help me? (formal)",
  "Možete li mi pomoći oko prtljaga?", "هل يمكنك مساعدتي في الأمتعة؟",
  "طلب مساعدة مهذب."),
 ("Pazite!", "formal", "warning", "انتبه بصيغة الاحترام",
  "Watch out! (formal)", "Pazite, stepenica je visoka!",
  "انتبه، الدرجة عالية!", "تحذير بصيغة الاحترام."),
 ("Sretan rođendan!", "neutral", "wishes", "عيد ميلاد سعيد",
  "Happy birthday!", "Sretan rođendan i sve najbolje!",
  "عيد ميلاد سعيد وكل التوفيق!", "تهنئة عيد ميلاد قياسية."),
 ("Čestitam!", "neutral", "wishes", "مبارك أو تهانينا",
  "Congratulations!", "Čestitam na novom poslu!", "مبارك العمل الجديد!",
  "تهنئة عامة بنجاح أو مناسبة."),
 ("Puno uspjeha!", "neutral", "wishes", "كل النجاح", "Wishing you every success!",
  "Puno uspjeha na ispitu sutra!", "كل النجاح في امتحان الغد!",
  "تمني نجاح صريح قبل مهمة دون دلالة حظ."),
 ("Dobar tek!", "neutral", "restaurant", "بالهناء", "Enjoy your meal!",
  "Dobar tek svima za stolom!", "بالهناء للجميع على الطاولة!",
  "عبارة قبل الأكل."),
 ("Prijatno!", "neutral", "restaurant", "بالهناء والراحة",
  "Enjoy!", "Prijatno i hvala na večeri!", "بالهناء وشكراً على العشاء!",
  "عبارة لطيفة عند تقديم الطعام أو الشراب عموماً."),
 ("Umoran sam.", "neutral", "feelings", "أنا متعب (للمذكر)", "I am tired. (male)",
  "Umoran sam i idem rano spavati.", "أنا متعب وسأنام مبكراً.",
  "صفة التعب تطابق جنس المتكلم."),
 ("Umorna sam.", "neutral", "feelings", "أنا متعبة (للمؤنث)",
  "I am tired. (female)", "Umorna sam poslije dugog dana.",
  "أنا متعبة بعد يوم طويل.", "صيغة المؤنث من صفة التعب."),
 ("Gladan sam.", "neutral", "feelings", "أنا جائع (للمذكر)",
  "I am hungry. (male)", "Gladan sam, idemo jesti.", "أنا جائع، لنذهب للأكل.",
  "صفة الجوع للمذكر."),
 ("Žedan sam.", "neutral", "feelings", "أنا عطشان (للمذكر)",
  "I am thirsty. (male)", "Žedan sam, daj mi vode, molim te.",
  "أنا عطشان، أعطني ماء من فضلك.", "صفة العطش للمذكر."),
 ("Boli me glava.", "neutral", "health", "يؤلمني رأسي", "My head hurts.",
  "Boli me glava od jutra.", "يؤلمني رأسي منذ الصباح.",
  "عضو الألم فاعل والشخص مفعول."),
 ("Treba mi doktor.", "neutral", "health", "أحتاج طبيباً", "I need a doctor.",
  "Treba mi doktor što prije.", "أحتاج طبيباً في أقرب وقت.",
  "طلب طبي عاجل بصيغة بسيطة."),
 ("Nazovite hitnu pomoć!", "formal", "emergency", "اتصل بالإسعاف",
  "Call an ambulance!", "Nazovite hitnu pomoć odmah!", "اتصل بالإسعاف فوراً!",
  "طلب طارئ بصيغة الاحترام والجمع."),
 ("Izgubio sam se.", "neutral", "travel", "ضللت الطريق (للمذكر)",
  "I am lost. (male)", "Izgubio sam se u starom gradu.",
  "ضللت الطريق في المدينة القديمة.", "صيغة الماضي تطابق جنس المتكلم."),
 ("Kada polazi autobus?", "neutral", "travel", "متى تنطلق الحافلة؟",
  "When does the bus leave?", "Kada polazi autobus za Zenicu?",
  "متى تنطلق الحافلة إلى زينيتسا؟", "سؤال موعد انطلاق."),
 ("Jednu kartu, molim vas.", "formal", "travel", "تذكرة واحدة من فضلك",
  "One ticket, please.", "Jednu kartu do Mostara, molim vas.",
  "تذكرة واحدة إلى موستار من فضلك.", "شراء تذكرة سفر."),
 ("Može li ovdje stati?", "formal", "travel", "هل يمكن التوقف هنا؟",
  "Can we stop here?", "Može li ovdje stati, molim vas?",
  "هل يمكن التوقف هنا من فضلك؟", "طلب توقف قصير."),
 ("Slažem se.", "neutral", "opinion", "أوافق", "I agree.",
  "Slažem se s tobom u potpunosti.", "أوافقك تماماً.", "إبداء موافقة."),
 ("Ne slažem se.", "neutral", "opinion", "لا أوافق", "I disagree.",
  "Ne slažem se, ali razumijem te.", "لا أوافق لكني أفهمك.",
  "اختلاف مهذب."),
 ("Mislim da da.", "neutral", "opinion", "أظن نعم", "I think so.",
  "Mislim da da, provjerit ću.", "أظن نعم، سأتحقق.", "جواب احتمالي يومي."),
 ("Možda sutra.", "informal", "time", "ربما غداً", "Maybe tomorrow.",
  "Možda sutra, javit ću ti se.", "ربما غداً، سأخبرك.", "تأجيل غير مؤكد."),
 ("Naravno!", "neutral", "reply", "طبعاً", "Of course!",
  "Naravno, nema problema!", "طبعاً، لا مشكلة!", "موافقة واثقة."),
]

# prepositions: (prep, governed_case, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("u", "locative", "في (ثبات)", "in / at (place)",
  "Živim u Sarajevu.", "أعيش في سراييفو.",
  "الثبات داخل مكان يأخذ حالة المكان."),
 ("u", "accusative", "إلى داخل (حركة)", "into / to (motion)",
  "Idem u grad danas.", "أذهب إلى المدينة اليوم.",
  "الحركة نحو الداخل تأخذ حالة النصب."),
 ("na", "locative", "على (ثبات)", "on (place)",
  "Knjiga je na stolu.", "الكتاب على الطاولة.",
  "الثبات فوق سطح يأخذ حالة المكان."),
 ("na", "accusative", "إلى على (حركة)", "onto (motion)",
  "Stavljam knjigu na sto.", "أضع الكتاب على الطاولة.",
  "الحركة نحو سطح تأخذ حالة النصب."),
 ("o", "locative", "عن (موضوع)", "about",
  "Govorimo o poslu.", "نتحدث عن العمل.",
  "موضوع الكلام يأتي في حالة المكان."),
 ("po", "locative", "حسب أو على امتداد", "according to / along",
  "Po mom mišljenju, to je dobro.", "في رأيي، هذا جيد.",
  "يدل على الأساس أو الانتشار ويحكم حالة المكان."),
 ("pri", "locative", "عند أو لدى", "at / by",
  "Sjedim pri prozoru.", "أجلس عند النافذة.",
  "القرب المباشر يأخذ حالة المكان."),
 ("prema", "dative", "نحو", "toward",
  "Idemo prema centru.", "نذهب نحو المركز.",
  "الاتجاه العام يحكم حالة المفعول غير المباشر."),
 ("ka", "dative", "إلى نحو", "toward / to",
  "Okrenuo se ka meni.", "التفت نحوي.",
  "صيغة أطول قبل بعض الحروف وتحكم الحالة نفسها."),
 ("k", "dative", "إلى نحو", "toward / to",
  "Idi k vratima.", "اذهب نحو الباب.",
  "صيغة قصيرة شائعة قبل أغلب الكلمات."),
 ("s", "instrumental", "مع", "with",
  "Dolazim s bratom.", "آتي مع أخي.",
  "المصاحبة تحكم حالة الأداة."),
 ("sa", "instrumental", "مع", "with",
  "Razgovaram sa sestrom.", "أتحدث مع أختي.",
  "الصيغة الأطول قبل أصوات معينة تسهيلاً للنطق."),
 ("za", "accusative", "لأجل أو مقابل", "for",
  "Ovo je poklon za tebe.", "هذه هدية لك.",
  "الغرض والمستفيد يأتيان في حالة النصب."),
 ("kroz", "accusative", "عبر أو خلال", "through",
  "Prolazimo kroz park.", "نمر عبر الحديقة.",
  "العبور من طرف إلى طرف يحكم حالة النصب."),
 ("niz", "accusative", "نزولاً على امتداد", "down along",
  "Idemo niz ulicu.", "نسير نزولاً على امتداد الشارع.",
  "الحركة المنحدرة على امتداد شيء تأخذ حالة النصب."),
 ("uz", "accusative", "صعوداً أو بجانب", "up along / beside",
  "Penjemo se uz brdo.", "نصعد على التل.",
  "الحركة الصاعدة على امتداد شيء تأخذ حالة النصب."),
 ("pred", "instrumental", "أمام (ثبات)", "in front of (place)",
  "Auto je pred kućom.", "السيارة أمام البيت.",
  "الثبات أمام شيء يأخذ حالة الأداة."),
 ("pod", "instrumental", "تحت (ثبات)", "under (place)",
  "Mačka spava pod stolom.", "القطة تنام تحت الطاولة.",
  "الثبات تحت شيء يأخذ حالة الأداة."),
 ("nad", "instrumental", "فوق (ثبات)", "above (place)",
  "Lampa visi nad stolom.", "المصباح يتدلى فوق الطاولة.",
  "الثبات فوق شيء دون ملامسة يأخذ حالة الأداة."),
 ("među", "instrumental", "بين (ثبات)", "between / among (place)",
  "Sjedim među prijateljima.", "أجلس بين الأصدقاء.",
  "الثبات بين أشخاص أو أشياء يأخذ حالة الأداة."),
 ("između", "genitive", "بين", "between",
  "Kuća je između škole i parka.", "البيت بين المدرسة والحديقة.",
  "الصيغة المركبة تحكم حالة الإضافة."),
 ("iz", "genitive", "من داخل", "from / out of",
  "Dolazim iz Mostara.", "آتي من موستار.",
  "الأصل والخروج من داخل يحكمان حالة الإضافة."),
 ("od", "genitive", "من", "from",
  "Pismo je od sestre.", "الرسالة من أختي.",
  "المصدر والابتعاد يحكمان حالة الإضافة."),
 ("do", "genitive", "حتى أو إلى حد", "until / up to",
  "Radim do pet sati.", "أعمل حتى الساعة الخامسة.",
  "الحد الزمني أو المكاني يحكم حالة الإضافة."),
 ("bez", "genitive", "دون", "without",
  "Ne idem bez kaputa.", "لا أذهب دون معطف.",
  "الغياب يحكم حالة الإضافة."),
 ("kod", "genitive", "عند أو لدى شخص", "at someone's place",
  "Bio sam kod prijatelja.", "كنت عند صديق.",
  "الوجود عند شخص يحكم حالة الإضافة."),
 ("pored", "genitive", "بجانب", "beside / next to",
  "Stojim pored vrata.", "أقف بجانب الباب.",
  "المجاورة تحكم حالة الإضافة."),
 ("blizu", "genitive", "قرب", "near",
  "Živim blizu škole.", "أعيش قرب المدرسة.",
  "القرب المكاني يحكم حالة الإضافة."),
 ("iznad", "genitive", "فوق", "above",
  "Slika visi iznad kreveta.", "الصورة معلقة فوق السرير.",
  "العلو فوق شيء يحكم حالة الإضافة."),
 ("ispod", "genitive", "تحت", "below / under",
  "Ključ je ispod knjige.", "المفتاح تحت الكتاب.",
  "الوجود أسفل شيء يحكم حالة الإضافة."),
 ("ispred", "genitive", "أمام", "in front of",
  "Čekam ispred škole.", "أنتظر أمام المدرسة.",
  "المقدمة المكانية تحكم حالة الإضافة."),
 ("iza", "genitive", "خلف أو بعد", "behind / after",
  "Vrt je iza kuće.", "الحديقة خلف البيت.",
  "الخلف المكاني أو الزمني يحكم حالة الإضافة."),
 ("oko", "genitive", "حول أو نحو (تقريب)", "around / about",
  "Šetamo oko jezera.", "نتنزه حول البحيرة.",
  "الإحاطة أو التقريب يحكمان حالة الإضافة."),
 ("duž", "genitive", "على طول", "along",
  "Hodamo duž rijeke.", "نسير على طول النهر.",
  "الامتداد بمحاذاة شيء يحكم حالة الإضافة."),
 ("zbog", "genitive", "بسبب", "because of",
  "Kasnim zbog saobraćaja.", "تأخرت بسبب حركة المرور.",
  "السبب يحكم حالة الإضافة."),
 ("radi", "genitive", "لأجل غرض", "for the sake of",
  "Učim radi posla.", "أتعلم لأجل العمل.",
  "الغرض الرسمي يحكم حالة الإضافة."),
 ("nakon", "genitive", "بعد", "after",
  "Nakon ručka odmaram.", "بعد الغداء أستريح.",
  "التعاقب الزمني يحكم حالة الإضافة."),
 ("prije", "genitive", "قبل", "before",
  "Prije posla pijem čaj.", "قبل العمل أشرب الشاي.",
  "السبق الزمني يحكم حالة الإضافة."),
 ("tokom", "genitive", "خلال أو أثناء", "during",
  "Tokom dana radim mnogo.", "خلال النهار أعمل كثيراً.",
  "المدة الزمنية تحكم حالة الإضافة."),
 ("umjesto", "genitive", "بدلاً من", "instead of",
  "Umjesto kafe pijem čaj.", "بدلاً من القهوة أشرب الشاي.",
  "الاستبدال يحكم حالة الإضافة."),
]

SCHEMA_MD = """# Schema v1 — bs mistakes / phrases / prepositions (awaiting Amal approval)

Schema decision (2026-12-17): PR #630 (muse-agent1, pt-BR) was inspected
read-only. It explicitly states `SCHEMA_UNKNOWN_PENDING_AMAL`: its schema
is designed, not approved or shared, with section names
common_errors/idioms/prepositions and counts 100/200/67. Therefore no
approved shared schema exists to align to. muse-agent3 keeps its schema v1
and sq counts (mistakes 50, phrases 60, prepositions 40) for group
consistency, awaiting Amal's approval; not claimed to be her schema.

Delta vs agent1 pt (mechanically convertible): our sections are
mistakes/phrases (not common_errors/idioms; phrases are everyday phrases,
not idiom-only), ids BS-MIS/BS-PHR/BS-PREP (theirs pt-ce/pt-id/pt-pr),
flat payload header (theirs meta wrapper), en_meaning included (theirs
Arabic only), governed_case per preposition record (theirs uses list),
no arabic_equivalent_ar field (phrases carry ar_meaning only, no
equivalent claimed).

Common fields (every record): `id` sequential unique, `section`,
`lang` = "bs", `script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_bs` (original), `example_ar`,
`note_ar`, `native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_bs`, `correct_bs`, `error_type`.
- phrases adds: `phrase_bs`, `category`.
- prepositions adds: `preposition_bs`, `governed_case` (genitive / dative /
  accusative / instrumental / locative as used with the cited sense;
  u/na appear twice for place vs motion senses).

Arabic fields contain Arabic script only. Bosnian fields contain Bosnian
Latin script only (no Arabic, no IPA). Frequency is editorial judgement,
not a corpus statistic.
"""

CARD_MD = """# بطاقة خصوصية اللغة البوسنية — bs

- التعريف في مصدر المشروع: Bosanski، خط Latn، reviewed=false. القياسية
  البوسنية إيكافية (mlijeko, vrijeme, gdje, lijepo) وتكتب باللاتينية
  رسمياً مع وجود السيريلية في البلد؛ هذه التسليمة لاتينية فقط كما في
  تعريف المشروع، وحدود الاستعمال السيريلي UNKNOWN وغير مغطاة.
- الأبجدية 30 حرفاً منها č ć ž š đ وثنائيات dž lj nj تعد حروفاً مستقلة.
  الفرق بين č وć وبين dž وđ صوتي وإملائي ولا تسقط العلامات.
- الحالات السبع: الرفع، الإضافة، المفعول غير المباشر، النصب، النداء،
  الأداة، المكان. لا أداة تعريف؛ الجنس مذكر ومؤنث ومحايد ويظهر في
  نهايات الصفة والفعل الماضي.
- حروف الجر تحكم حالات: الإضافة مع iz, od, do, bez, kod, pored, blizu,
  iznad, ispod, ispred, iza, oko, duž, zbog, radi, nakon, prije, tokom,
  umjesto, između؛ المفعول غير المباشر مع prema, ka, k؛ النصب مع za,
  kroz, niz, uz ومع u/na عند الحركة؛ الأداة مع s/sa ومع pred, pod, nad,
  među عند الثبات؛ المكان مع o, po, pri ومع u/na عند الثبات. في هذه
  الدفعة: إضافة 20، نصب 6، مكان 5، أداة 6، مفعول غير مباشر 3.
- الضمائر القصيرة (المتصلة) تأتي في الموضع الثاني غالباً: sam, si, je,
  smo, ste, su وse وضمائر المفعول القصيرة. صيغة Vi للاحترام مع شخص
  واحد ومنها فرق formal/informal في العبارات (Kako ste? مقابل Kako si?).
- النفي: ne قبل الفعل، وni- في كلمات النفي (ništa, niko) مع بقاء نفي
  الفعل. المصدر ينتهي غالباً بـti، وبعد أفعال الإرادة والوجوب يأتي
  المصدر أو تركيب دا مع المضارع وكلاهما قياسي في البوسنية.
- ترتيب الجملة الأساسي فاعل فعل مفعول مع مرونة، والصفة قبل الاسم.
  أسماء اللغات بحرف صغير وسط الجملة. لا مراجعة ناطق أصلي:
  native_reviewed=false لكل سجل.
"""

ERRORS_MD = """# ملف الأخطاء المتراكم — muse-agent3 (bs)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## BS-ERR-001 — قرار المخطط بعد فحص PR #630
- اللغة: bs. الوصف: فُحص تسليم muse-agent1 في PR #630 قراءةً فقط قبل
  الإنتاج؛ صرّح بنفسه أن مخططه غير معتمد وبانتظار أمل، بأسماء أقسام
  وأعداد مختلفة عن مجموعة agent3.
- الدليل الحرفي: نص PR يقول SCHEMA_UNKNOWN_PENDING_AMAL وأعداده
  100 و200 و67 وأقسامه common_errors وidioms وprepositions.
- التصنيف: مخطط/تنسيق بين الوكلاء.
- الحل الدائم: البقاء على مخطط v1 وأعداد sq لمجموعة agent3 وتوثيق
  الدلتا وقابلية التحويل الآلي في SCHEMA-v1.md. الأثر: 150 سجلاً
  باتساق داخلي، وصفر ادعاء اعتماد مشترك غير موجود.
- حكم أمل:

## BS-ERR-002 — عبارتان حدوديتا الفلتر استبدلتا قبل البناء
- اللغة: bs. الوصف: عبارة تمني بصيغة الحظ وعبارة رفع كأس اجتماعية
  حدوديتان لفئات الفلتر، فاستبدلتا بصياغتين نظيفتين صريحتين.
- الدليل الحرفي: مسودة العبارات الأولى قبل أول بناء.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبدال في مصدر الباني قبل الإنتاج وإبقاء جذور الفئات
  في قائمة حظر QA. الأثر: سجلان من 60، ومستبعدات نهائية صفر.
- حكم أمل:

## BS-ERR-003 — مراجعة مستقلة ثانية كاملة
- اللغة: bs. الوصف: مراجع مستقل راجع السجلات المئة والخمسين كلها
  فوجد أربعة أخطاء مؤكدة وأربعة مرجحة: عبارة تمني غير طبيعية لا
  يحتويها مثالها، وخطأ جنس عربي، وتناقض وسم سجل، وانزياح زمني،
  وقاعدة مضللة عن تركيب دا مع المضارع، وصيغة عامية، وصيغة ركيكة،
  ووسما سجل لعبارتين محايدتين. قسم حروف الجر نظيف كاملاً عنده.
- الدليل الحرفي: معرّفات السجلات المبلغة محفوظة في تقرير المراجعة،
  وصححت كلها في الباني لا في المخرجات.
- التصنيف: أخطاء لغوية ووسم سجل مؤكدة أو مرجحة بقوة.
- الحل الدائم: إصلاح كل موضع في مصدر الباني وبطاقة اللغة ثم إعادة
  بناء وQA. الأثر: عشرة سجلات وموضع بطاقة مصححة من مئة وخمسين.
- حكم أمل:
"""


def base(section, idx, register, ar, en, example, example_ar, note):
    prefix = {"mistakes": "BS-MIS", "phrases": "BS-PHR",
              "prepositions": "BS-PREP"}[section]
    return {
        "id": f"{prefix}-{idx:03d}", "section": section, "lang": "bs",
        "script": "Latn", "register": register, "ar_meaning": ar,
        "en_meaning": en, "example_bs": example, "example_ar": example_ar,
        "note_ar": note, "native_reviewed": False,
        "proprietary_safe": True, "source": "original_authored_v1",
    }


def records():
    out = {"mistakes": [], "phrases": [], "prepositions": []}
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(
            MISTAKES, 1):
        r = base("mistakes", i, "neutral", ar, en, ex, ex_ar, note)
        r.update({"wrong_bs": wrong, "correct_bs": correct,
                  "error_type": etype})
        out["mistakes"].append(r)
    for i, (phrase, register, cat, ar, en, ex, ex_ar, note) in enumerate(
            PHRASES, 1):
        r = base("phrases", i, register, ar, en, ex, ex_ar, note)
        r.update({"phrase_bs": phrase, "category": cat})
        out["phrases"].append(r)
    for i, (prep, case, ar, en, ex, ex_ar, note) in enumerate(
            PREPOSITIONS, 1):
        r = base("prepositions", i, "neutral", ar, en, ex, ex_ar, note)
        r.update({"preposition_bs": prep, "governed_case": case})
        out["prepositions"].append(r)
    return out


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    data = records()
    counts = {k: len(v) for k, v in data.items()}
    assert counts == {"mistakes": 50, "phrases": 60,
                      "prepositions": 40}, counts
    for section in SECTIONS:
        folder = STAGING / section / "bs"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {
            "lang": "bs", "language_name": "Bosanski", "script": "Latn",
            "section": section, "schema": "v1-awaiting-amal-approval",
            "native_reviewed": False, "proprietary_safe": True,
            "count": counts[section], "records": data[section],
        }
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8")
        (folder / "SCHEMA-v1.md").write_text(SCHEMA_MD, encoding="utf-8")
        (folder / "LANGUAGE-CARD-bs.md").write_text(CARD_MD,
                                                    encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS_MD, encoding="utf-8")
    for section in SECTIONS:
        folder = STAGING / section / "bs"
        names = [f"{section}.json", "build_bs.py", "qa_bs.py",
                 "SCHEMA-v1.md", "LANGUAGE-CARD-bs.md", "ERRORS.md"]
        rows = []
        for name in names:
            p = folder / name
            rows.append(f"| {name} | {p.stat().st_size} | {sha256(p)} |"
                        if p.exists() else f"| {name} | MISSING | MISSING |")
        report = f"""# تقرير لغة bs — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). قرار المخطط: فُحص PR #630
  (muse-agent1) قراءةً فقط فصرّح SCHEMA_UNKNOWN_PENDING_AMAL بأعداد
  وأسماء أقسام مختلفة، فلا مخطط مشترك معتمد؛ بقي مخطط v1 وأعداد sq
  لمجموعة agent3 مع توثيق الدلتا في SCHEMA-v1.md.
- الأعداد الفعلية: أخطاء 50، عبارات 60، حروف جر 40، المجموع 150 سجلاً.
  هذا القسم: {counts[section]} سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. عبارتان حدوديتان استبدلتا قبل
  البناء وموثقتان في ERRORS.md. الاختبار السلبي والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال بوسني أصلي وترجمته العربية وملاحظة،
  native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، الاستعمال السيريلي غير مغطى،
  الشيوع حكم تحريري بلا إحصاء، اعتماد المخطط معلق عند أمل. QA الآلي
  يثبت الشكل والفلتر والأعداد والمعرفات لا الصحة الدلالية الكاملة.

## بصمات SHA-256 (كل ملفات التسليم عدا هذا التقرير نفسه)
| الملف | الحجم بالبايت | SHA-256 |
|---|---:|---|
{chr(10).join(rows)}

بصمة REPORT.md نفسه تحسب خارجياً بعد التوليد وتذكر في تقرير التسليم،
لأن الملف لا يستطيع تضمين بصمته الذاتية.
"""
        (folder / "REPORT.md").write_text(report, encoding="utf-8")
    print("BUILT", counts)


if __name__ == "__main__":
    main()
