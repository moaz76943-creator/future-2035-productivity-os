#!/usr/bin/env python3
"""Builder for sq (Albanian) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Schema v1 is defined here explicitly because no schema existed in claude-dev;
it awaits Amal's approval and is not claimed to be her schema.
Run from anywhere: python3 build_sq.py  -> regenerates all three data.json
files and REPORT.md (with SHA-256 hashes) under content_staging/.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]  # content_staging/
SECTIONS = ("mistakes", "phrases", "prepositions")

# --- mistakes: (wrong_sq, correct_sq, error_type, ar_meaning, en_meaning,
#                example_sq, example_ar, note_ar) ---
MISTAKES = [
 ("Shtepi", "Shtëpi", "missing_diacritic_e", "بيت أو منزل", "house / home",
  "Shtëpia është e madhe.", "البيت كبير.",
  "حرف العلة المميز في وسط الكلمة جزء من الإملاء الصحيح وحذفه خطأ شائع."),
 ("Celes", "Çelës", "missing_diacritic_c", "مفتاح", "key",
  "Çelësi është mbi tavolinë.", "المفتاح فوق الطاولة.",
  "الحرف ذو العلامة السفلية صوت مستقل عن الحرف العادي ولا يجوز إسقاط علامته."),
 ("Dua një qaj.", "Dua një çaj.", "q_vs_c_cedilla", "أريد شاياً", "I want a tea.",
  "Dua një çaj të ngrohtë.", "أريد شاياً دافئاً.",
  "الخلط بين الحرفين يغيّر المعنى تماماً فأحدهما يعني البكاء والآخر يعني الشاي."),
 ("Guha shqipe", "Gjuha shqipe", "gj_digraph", "اللغة الألبانية", "the Albanian language",
  "Gjuha shqipe ka shumë tinguj.", "في اللغة الألبانية أصوات كثيرة.",
  "الثنائي الحرفي صوت واحد مستقل ولا يُستبدل بحرف مفرد."),
 ("Xam", "Xham", "xh_digraph", "زجاج", "glass (material)",
  "Xhami i dritares është i pastër.", "زجاج النافذة نظيف.",
  "الثنائي الحرفي صوت واحد ويختلف عن الحرف المفرد الذي يدل على صوت آخر."),
 ("Domë", "Dhomë", "dh_digraph", "غرفة", "room",
  "Dhoma është e ndritshme.", "الغرفة مضيئة.",
  "الثنائي الحرفي صوت مجهور مستقل وحذف حرف منه يفسد الكلمة."),
 ("Tikë", "Thikë", "th_digraph", "سكين", "knife",
  "Thika është në kuzhinë.", "السكين في المطبخ.",
  "الثنائي الحرفي صوت مهموس مستقل ولا يُكتب بحرف واحد."),
 ("Skollë", "Shkollë", "sh_digraph", "مدرسة", "school",
  "Shkolla hapet në orën tetë.", "تُفتح المدرسة في الساعة الثامنة.",
  "الثنائي الحرفي صوت واحد يقابل صوت الشين في العربية تقريباً."),
 ("Zurmë", "Zhurmë", "zh_digraph", "ضجيج", "noise",
  "Zhurma jashtë është e fortë.", "الضجيج في الخارج قوي.",
  "الثنائي الحرفي صوت مجهور مستقل عن الصوت المهموس المقابل له."),
 ("Ne libër", "Një libër", "nj_digraph", "كتاب واحد", "one book / a book",
  "Kam një libër të ri.", "عندي كتاب جديد.",
  "الثنائي الحرفي في كلمة العدد يميزها عن ضمير الجمع الذي يشبهها بلا هذا الحرف."),
 ("Molë", "Mollë", "ll_digraph", "تفاحة", "apple",
  "Molla është e kuqe.", "التفاحة حمراء.",
  "الثنائي الحرفي صوت مفخم مستقل عن الحرف المفرد وحذفه يغيّر الكلمة."),
 ("Rugë", "Rrugë", "rr_digraph", "طريق أو شارع", "road / street",
  "Rruga është e gjatë.", "الطريق طويل.",
  "الثنائي الحرفي صوت مكرر قوي يختلف عن الحرف المفرد الخفيف."),
 ("Si", "Sy", "y_vs_i", "عين", "eye",
  "Syri i majtë më dhemb.", "عيني اليسرى تؤلمني.",
  "الحرف المدور الشفتين صوت مستقل عن حرف العلة الأمامي والخلط بينهما يغيّر المعنى."),
 ("Libër është mbi tavolinë.", "Libri është mbi tavolinë.", "definite_subject",
  "الكتاب فوق الطاولة", "The book is on the table.",
  "Libri është mbi tavolinë, pranë lapsit.", "الكتاب فوق الطاولة، قرب قلم الرصاص.",
  "الفاعل المعروف يأخذ صيغة التعريف الملتصقة بآخر الاسم."),
 ("Shtëpi i madh", "Shtëpi e madhe", "gender_agreement_feminine",
  "بيت كبير", "a big house",
  "Kjo është një shtëpi e madhe.", "هذا بيت كبير.",
  "الصفة تتبع الاسم المؤنث في أداة الربط وفي نهايتها معاً."),
 ("Libër e ri", "Libër i ri", "gender_agreement_masculine",
  "كتاب جديد", "a new book",
  "Ky është një libër i ri.", "هذا كتاب جديد.",
  "الصفة تتبع الاسم المذكر في أداة الربط وفي نهايتها معاً."),
 ("Im libri", "Libri im", "possessive_order", "كتابي", "my book",
  "Libri im është në çantë.", "كتابي في الحقيبة.",
  "ضمير الملكية يأتي بعد الاسم المعرف لا قبله في الصياغة القياسية."),
 ("Motra im", "Motra ime", "possessive_gender", "أختي", "my sister",
  "Motra ime banon afër.", "أختي تسكن قريباً.",
  "ضمير الملكية يطابق جنس الاسم المملوك لا جنس المالك."),
 ("Kjo libër", "Ky libër", "demonstrative_gender", "هذا الكتاب", "this book",
  "Ky libër është i dobishëm.", "هذا الكتاب مفيد.",
  "اسم الإشارة يطابق جنس الاسم المذكر ويختلف عن صيغة المؤنث."),
 ("Në shtëpia", "Në shtëpi", "case_after_ne",
  "في البيت أو إلى البيت", "in / to the house",
  "Jam në shtëpi tani.", "أنا في البيت الآن.",
  "حرف الجر هذا يحكم حالة النصب فلا تأتي صيغة الرفع المعرفة بعده."),
 ("Me motra", "Me motrën", "case_after_me", "مع الأخت", "with the sister",
  "Flas me motrën çdo ditë.", "أتحدث مع أختي كل يوم.",
  "حرف الجر هذا يحكم حالة النصب وتظهر النهاية المعرفة على الاسم."),
 ("Pa ujit", "Pa ujë", "case_after_pa", "دون ماء", "without water",
  "Nuk dal pa ujë.", "لا أخرج دون ماء.",
  "حرف الجر هذا يحكم حالة النصب لا حالة الإضافة أو الجر."),
 ("Për unë", "Për mua", "pronoun_accusative",
  "لي أو من أجلي", "for me",
  "Ky libër është për mua.", "هذا الكتاب لي.",
  "الضمير بعد حرف الجر يأتي بصيغة المفعول لا بصيغة الفاعل."),
 ("Me ti", "Me ty", "pronoun_accusative_ty", "معك", "with you (informal)",
  "Vij me ty nesër.", "آتي معك غداً.",
  "صيغة المفعول من ضمير المخاطب المفرد تختلف عن صيغة الفاعل."),
 ("Nga qytetin", "Nga qyteti", "case_after_nga",
  "من المدينة", "from the city",
  "Vij nga qyteti sot.", "آتي من المدينة اليوم.",
  "حرف الجر هذا يحكم حالة الرفع وهي خصوصية ألبانية تخالف كثيراً من اللغات."),
]
MISTAKES += [
 ("Te shkollën", "Te shkolla", "case_after_te", "عند المدرسة أو إلى المدرسة",
  "at / to the school",
  "Prit te shkolla.", "انتظر عند المدرسة.",
  "حرف الجر هذا يحكم حالة الرفع فلا تأتي نهاية النصب بعده."),
 ("Pas derën", "Pas derës", "case_after_pas", "خلف الباب", "behind the door",
  "Çanta është pas derës.", "الحقيبة خلف الباب.",
  "حرف الجر هذا يحكم حالة الجر الابتدائي وتظهر نهايتها على الاسم المعرف."),
 ("Para shtëpinë", "Para shtëpisë", "case_after_para",
  "أمام البيت", "in front of the house",
  "Makina ndaloi para shtëpisë.", "توقفت السيارة أمام البيت.",
  "حرف الجر هذا يحكم حالة الجر الابتدائي لا حالة النصب."),
 ("Unë je student.", "Unë jam student.", "verb_jam_conjugation",
  "أنا طالب", "I am a student.",
  "Unë jam student i ri.", "أنا طالب جديد.",
  "صيغة فعل الكينونة مع المتكلم تختلف عن صيغته مع المخاطب."),
 ("Unë ke një libër.", "Unë kam një libër.", "verb_kam_conjugation",
  "عندي كتاب", "I have a book.",
  "Unë kam një libër të mirë.", "عندي كتاب جيد.",
  "صيغة فعل الامتلاك مع المتكلم تختلف عن صيغته مع المخاطب."),
 ("Unë do ujë.", "Unë dua ujë.", "verb_dua_conjugation",
  "أريد ماءً", "I want water.",
  "Unë dua ujë të ftohtë.", "أريد ماءً بارداً.",
  "صيغة فعل الإرادة مع المتكلم تختلف عن صيغة الغائب التي تستعمل أيضاً للمستقبل."),
 ("Unë shkon në shkollë.", "Unë shkoj në shkollë.", "verb_present_oj",
  "أذهب إلى المدرسة", "I go to school.",
  "Unë shkoj në shkollë herët.", "أذهب إلى المدرسة مبكراً.",
  "نهاية الفعل في المضارع مع المتكلم تختلف عن نهايته مع الغائب."),
 ("Unë flet shqip.", "Unë flas shqip.", "verb_present_irregular",
  "أتكلم الألبانية", "I speak Albanian.",
  "Unë flas pak shqip.", "أتكلم قليلاً من الألبانية.",
  "هذا الفعل شاذ التصريف فصيغة المتكلم لا تشبه صيغة الغائب."),
 ("Jo e di.", "Nuk e di.", "negation_nuk", "لا أعرف", "I do not know.",
  "Nuk e di përgjigjen.", "لا أعرف الإجابة.",
  "نفي الفعل في الخبر يكون بأداة النفي الخاصة بالأفعال لا بكلمة الرفض المستقلة."),
 ("Nuk fol!", "Mos fol!", "negation_imperative", "لا تتكلم", "Do not speak!",
  "Mos fol me zë të lartë!", "لا تتكلم بصوت مرتفع!",
  "نهي الأمر يكون بأداة خاصة تختلف عن أداة نفي الخبر."),
 ("Dje shkoj në treg.", "Dje shkova në treg.", "past_aorist",
  "ذهبت أمس إلى السوق", "Yesterday I went to the market.",
  "Dje shkova në treg me motrën.", "ذهبت أمس إلى السوق مع أختي.",
  "الحدث المنقضي في الماضي يأخذ صيغة الماضي البسيط لا صيغة المضارع."),
 ("Jam shkuar në qytet.", "Kam shkuar në qytet.", "perfect_auxiliary",
  "قد ذهبت إلى المدينة", "I have gone to the city.",
  "Kam shkuar në qytet dy herë.", "ذهبت إلى المدينة مرتين.",
  "الفعل المساعد في صيغة التمام هو فعل الامتلاك حتى مع أفعال الحركة."),
 ("Për mësoj shqip", "Për të mësuar shqip", "infinitive_per_te",
  "لتعلم الألبانية", "in order to learn Albanian",
  "Studioj për të mësuar shqip.", "أدرس لتعلم الألبانية.",
  "المصدر القياسي يبنى بأداة خاصة تسبق اسم المفعول من الفعل."),
 ("Dua shkoj.", "Dua të shkoj.", "subjunctive_te", "أريد أن أذهب",
  "I want to go.",
  "Dua të shkoj në shtëpi.", "أريد أن أذهب إلى البيت.",
  "الفعل الثاني بعد فعل الإرادة يأتي في صيغة الالتماس مسبوقاً بأداتها."),
 ("Mund vij nesër.", "Mund të vij nesër.", "modal_mund",
  "أستطيع أن آتي غداً", "I can come tomorrow.",
  "Mund të vij nesër në mëngjes.", "أستطيع أن آتي غداً في الصباح.",
  "فعل الاستطاعة يتبعه فعل في صيغة الالتماس مع أداتها."),
 ("Duhet shkoj tani.", "Duhet të shkoj tani.", "modal_duhet",
  "يجب أن أذهب الآن", "I must go now.",
  "Duhet të shkoj tani në punë.", "يجب أن أذهب الآن إلى العمل.",
  "فعل الوجوب غير الشخصي يتبعه فعل في صيغة الالتماس مع أداتها."),
 ("Flet shqip a?", "A flet shqip?", "question_particle_a",
  "هل تتكلم الألبانية", "Do you speak Albanian?",
  "A flet shqip mirë?", "هل تتكلم الألبانية جيداً؟",
  "أداة الاستفهام تأتي في أول الجملة لا في آخرها في الصياغة القياسية."),
 ("E madhe shtëpi", "Shtëpi e madhe", "adjective_order",
  "بيت كبير", "a big house",
  "Pashë një shtëpi të madhe.", "رأيت بيتاً كبيراً.",
  "الصفة تأتي بعد الاسم مع أداة الربط بينهما لا قبل الاسم."),
 ("Dy libër", "Dy libra", "number_plural_masculine", "كتابان",
  "two books",
  "Kam dy libra të rinj.", "عندي كتابان جديدان.",
  "الاسم بعد العدد يأتي بصيغة الجمع ويتغير آخره بحسب نوع جمعه."),
 ("Tri shtëpia", "Tri shtëpi", "number_plural_feminine",
  "ثلاثة بيوت", "three houses",
  "Në rrugë janë tri shtëpi.", "في الشارع ثلاثة بيوت.",
  "الاسم بعد العدد يأتي جمعاً نكرة لا معرفاً بصيغة الرفع."),
 ("Shumë libër", "Shumë libra", "quantifier_shume", "كتب كثيرة",
  "many books",
  "Ajo ka shumë libra.", "عندها كتب كثيرة.",
  "أداة الكثرة مع الأسماء المعدودة يتبعها جمع نكرة."),
 ("Më madh se unë", "Më i madh se unë", "comparative",
  "أكبر مني", "bigger than me",
  "Ai është më i madh se unë.", "هو أكبر مني.",
  "صيغة التفضيل تحتاج أداة الربط المطابقة للاسم قبل الصفة."),
 ("E shoh ai.", "E shoh atë.", "pronoun_object_ate", "أراه", "I see him.",
  "E shoh atë çdo mëngjes.", "أراه كل صباح.",
  "ضمير الغائب في موضع المفعول يختلف عن صيغته في موضع الفاعل."),
 ("Flas Shqip.", "Flas shqip.", "capitalization_language",
  "أتكلم الألبانية", "I speak Albanian.",
  "Flas shqip dhe anglisht.", "أتكلم الألبانية والإنجليزية.",
  "أسماء اللغات في وسط الجملة تكتب بحرف صغير في الإملاء الألباني."),
 ("Këta libër", "Këta libra", "demonstrative_plural",
  "هذه الكتب", "these books",
  "Këta libra janë të rinj.", "هذه الكتب جديدة.",
  "اسم الإشارة للجمع المذكر يتبعه اسم جمع لا مفرد."),
]

# --- phrases: (phrase_sq, register, category, ar_meaning, en_meaning,
#               example_sq, example_ar, note_ar) ---
PHRASES = [
 ("Përshëndetje!", "neutral", "greeting", "مرحباً", "Hello!",
  "Përshëndetje, si jeni?", "مرحباً، كيف حالك بصيغة الاحترام؟",
  "تحية عامة آمنة في كل الأوقات ومع كل الأشخاص."),
 ("Mirëmëngjes!", "neutral", "greeting", "صباح الخير", "Good morning!",
  "Mirëmëngjes, a jeni gati?", "صباح الخير، هل أنت مستعد بصيغة الاحترام؟",
  "تستعمل في الصباح حتى قرب الظهر."),
 ("Mirëdita!", "neutral", "greeting", "نهارك سعيد", "Good day!",
  "Mirëdita, mirë se vini!", "نهارك سعيد، مرحباً بقدومك بصيغة الاحترام!",
  "تحية نهارية رسمية نسبياً وتستعمل عند الدخول إلى مكان عمل."),
 ("Mirëmbrëma!", "neutral", "greeting", "مساء الخير", "Good evening!",
  "Mirëmbrëma, si kaluat sot?", "مساء الخير، كيف كان يومك بصيغة الاحترام؟",
  "تستعمل من بعد العصر حتى الليل."),
 ("Natën e mirë!", "neutral", "greeting", "تصبح على خير", "Good night!",
  "Natën e mirë, shihemi nesër!", "تصبح على خير، أراك غداً!",
  "تقال عند الوداع ليلاً أو قبل النوم لا عند اللقاء."),
 ("Si jeni?", "formal", "greeting", "كيف حالك بصيغة الاحترام",
  "How are you? (formal or plural)",
  "Si jeni sot?", "كيف حالك اليوم بصيغة الاحترام؟",
  "صيغة الجمع تستعمل للاحترام مع شخص واحد أيضاً."),
 ("Si je?", "informal", "greeting", "كيف حالك", "How are you? (informal)",
  "Si je sot, mik?", "كيف حالك اليوم يا صديقي؟",
  "للمقربين ومن هم في سنك أو أصغر منك."),
 ("Jam mirë, faleminderit.", "neutral", "greeting",
  "أنا بخير، شكراً", "I am well, thank you.",
  "Jam mirë, faleminderit. Po ju?", "أنا بخير، شكراً. وأنت بصيغة الاحترام؟",
  "رد مهذب كامل ويمكن أن تتبعه إعادة السؤال إلى الطرف الآخر."),
 ("Po ju?", "formal", "greeting", "وأنت بصيغة الاحترام",
  "And you? (formal or plural)",
  "Po ju, si jeni?", "وأنت بصيغة الاحترام، كيف حالك؟",
  "صيغة مختصرة لإعادة السؤال السابق إلى المخاطب."),
 ("Faleminderit shumë.", "neutral", "courtesy", "شكراً جزيلاً",
  "Thank you very much.",
  "Faleminderit shumë për ndihmën.", "شكراً جزيلاً على المساعدة.",
  "يمكن إضافة سبب الشكر بعد حرف الجر المناسب."),
 ("Ju lutem.", "formal", "courtesy", "من فضلك بصيغة الاحترام",
  "Please. (formal or plural)",
  "Një gotë ujë, ju lutem.", "كوباً من الماء، من فضلك بصيغة الاحترام.",
  "تستعمل أيضاً رداً مهذباً على الشكر بمعنى العفو بحسب السياق."),
 ("Të lutem.", "informal", "courtesy", "من فضلك", "Please. (informal)",
  "Më ndihmo, të lutem.", "ساعدني، من فضلك.",
  "للمقربين فقط ولا تناسب المواقف الرسمية."),
 ("Më falni.", "formal", "courtesy", "عذراً بصيغة الاحترام",
  "Excuse me. (formal or plural)",
  "Më falni, ku është stacioni?", "عذراً بصيغة الاحترام، أين المحطة؟",
  "لجذب الانتباه أو الاعتذار في المواقف الرسمية."),
 ("Më fal.", "informal", "courtesy", "عذراً", "Excuse me. (informal)",
  "Më fal, a ke një laps?", "عذراً، هل عندك قلم؟",
  "للمقربين عند الاعتذار الخفيف أو طلب شيء بسيط."),
 ("Po.", "neutral", "agreement", "نعم", "Yes.",
  "Po, jam gati.", "نعم، أنا مستعد.",
  "جواب إثبات قصير ويكمل غالباً بجملة توضيحية."),
 ("Jo.", "neutral", "agreement", "لا", "No.",
  "Jo, nuk jam gati.", "لا، لست مستعداً.",
  "كلمة رفض مستقلة ولا تنفي الفعل داخل الجملة."),
 ("Ndoshta.", "neutral", "agreement", "ربما", "Maybe.",
  "Ndoshta vij nesër.", "ربما آتي غداً.",
  "تفيد الاحتمال دون التزام قاطع."),
 ("Sigurisht.", "neutral", "agreement", "بالتأكيد", "Certainly.",
  "Sigurisht, mund të hyni.", "بالتأكيد، تستطيع أن تدخل بصيغة الاحترام.",
  "جواب مؤكد ومهذب عند منح الإذن."),
 ("Patjetër.", "neutral", "agreement", "حتماً أو طبعاً", "Of course.",
  "Patjetër, do të ndihmoj.", "حتماً، سأساعدك.",
  "تفيد القبول الحاسم دون تردد."),
 ("Me kënaqësi.", "neutral", "courtesy", "بكل سرور", "With pleasure.",
  "Me kënaqësi, e bëj tani.", "بكل سرور، أفعله الآن.",
  "رد لطيف عند قبول طلب أو دعوة."),
 ("Mirë se vini!", "formal", "greeting",
  "مرحباً بقدومك بصيغة الاحترام", "Welcome! (formal or plural)",
  "Mirë se vini në shtëpinë tonë!", "مرحباً بقدومك إلى بيتنا بصيغة الاحترام!",
  "ترحيب رسمي أو لجماعة من القادمين."),
 ("Mirë se erdhe!", "informal", "greeting", "مرحباً بقدومك",
  "Welcome! (informal)",
  "Mirë se erdhe, ulu këtu!", "مرحباً بقدومك، اجلس هنا!",
  "ترحيب ودي بشخص واحد مقرب."),
 ("Mirupafshim!", "neutral", "farewell", "إلى اللقاء", "Goodbye!",
  "Mirupafshim, kujdesuni për veten!", "إلى اللقاء، اعتن بنفسك بصيغة الاحترام!",
  "وداع عام مهذب في كل المواقف."),
 ("Shihemi më vonë!", "informal", "farewell", "أراك لاحقاً",
  "See you later!",
  "Shihemi më vonë në park!", "أراك لاحقاً في الحديقة!",
  "وداع ودي عند توقع لقاء قريب في اليوم نفسه."),
 ("Shihemi nesër!", "informal", "farewell", "أراك غداً",
  "See you tomorrow!",
  "Shihemi nesër në shkollë!", "أراك غداً في المدرسة!",
  "وداع ودي عند تحديد لقاء في اليوم التالي."),
 ("Urime!", "neutral", "wishes", "تهانينا", "Congratulations!",
  "Urime për suksesin!", "تهانينا على النجاح!",
  "تقال عند نجاح أو إنجاز أو مناسبة سارة."),
 ("Gëzuar ditëlindjen!", "neutral", "wishes", "عيد ميلاد سعيد",
  "Happy birthday!",
  "Gëzuar ditëlindjen, shëndet dhe gëzim!",
  "عيد ميلاد سعيد، صحة وفرح!",
  "تهنئة عيد الميلاد القياسية دون أي دلالة أخرى."),
 ("Suksese!", "neutral", "wishes", "أتمنى لك النجاح",
  "Wishing you success!",
  "Suksese në provim!", "أتمنى لك النجاح في الامتحان!",
  "تمنيات بالنجاح قبل مهمة أو امتحان."),
 ("Të shkuara!", "neutral", "wishes", "سلامتك وشفاؤك",
  "Get well soon!",
  "Të shkuara, pushoni mirë!", "سلامتك، استرح جيداً بصيغة الاحترام!",
  "تقال للمريض أو لمن تعافى حديثاً من تعب."),
 ("Si quheni?", "formal", "introduction",
  "ما اسمك بصيغة الاحترام", "What is your name? (formal or plural)",
  "Si quheni, ju lutem?", "ما اسمك بصيغة الاحترام، من فضلك؟",
  "سؤال تعارف رسمي بصيغة الجمع للاحترام."),
]
PHRASES += [
 ("Si quhesh?", "informal", "introduction", "ما اسمك",
  "What is your name? (informal)",
  "Si quhesh ti?", "ما اسمك أنت؟",
  "سؤال تعارف ودي بين المقربين أو الشباب."),
 ("Quhem ...", "neutral", "introduction", "اسمي ...", "My name is ...",
  "Quhem Luan.", "اسمي لوان.",
  "يذكر الاسم مباشرة بعد الفعل دون أداة إضافية."),
 ("Nga jeni?", "formal", "introduction",
  "من أين أنت بصيغة الاحترام", "Where are you from? (formal or plural)",
  "Nga jeni ju?", "من أين أنت بصيغة الاحترام؟",
  "سؤال عن البلد أو المدينة في التعارف الرسمي."),
 ("Jam nga ...", "neutral", "introduction", "أنا من ...", "I am from ...",
  "Jam nga Jordania.", "أنا من الأردن.",
  "يذكر اسم البلد بصيغة الرفع المعرفة بعد حرف الجر."),
 ("Flas pak shqip.", "neutral", "language",
  "أتكلم قليلاً من الألبانية", "I speak a little Albanian.",
  "Flas pak shqip, por mësoj çdo ditë.",
  "أتكلم قليلاً من الألبانية، لكنني أتعلم كل يوم.",
  "عبارة صادقة تخفف توقع الطرف الآخر وتفتح باب المساعدة."),
 ("A flisni anglisht?", "formal", "language",
  "هل تتكلم الإنجليزية بصيغة الاحترام",
  "Do you speak English? (formal or plural)",
  "A flisni anglisht këtu?", "هل تتكلم الإنجليزية هنا بصيغة الاحترام؟",
  "اسم اللغة يكتب بحرف صغير في وسط الجملة."),
 ("Nuk kuptoj.", "neutral", "language", "لا أفهم", "I do not understand.",
  "Nuk kuptoj këtë fjali.", "لا أفهم هذه الجملة.",
  "يمكن أن تتبعها طلب إعادة أو شرح أبسط."),
 ("A mund ta përsëritni?", "formal", "language",
  "هل تستطيع أن تعيد بصيغة الاحترام",
  "Can you repeat it? (formal or plural)",
  "A mund ta përsëritni ngadalë?",
  "هل تستطيع أن تعيد ببطء بصيغة الاحترام؟",
  "طلب مهذب لإعادة كلام لم يسمع أو لم يفهم."),
 ("Më ngadalë, ju lutem.", "formal", "language",
  "ببطء أكثر، من فضلك بصيغة الاحترام",
  "More slowly, please. (formal)",
  "Flisni më ngadalë, ju lutem.",
  "تكلم ببطء أكثر، من فضلك بصيغة الاحترام.",
  "مفيدة جداً للمتعلم عند سماع كلام سريع."),
 ("Çfarë do të thotë kjo?", "neutral", "language",
  "ماذا يعني هذا", "What does this mean?",
  "Çfarë do të thotë kjo fjalë?", "ماذا تعني هذه الكلمة؟",
  "سؤال أساسي عن معنى كلمة أو عبارة جديدة."),
 ("Si thuhet ... në shqip?", "neutral", "language",
  "كيف يقال ... بالألبانية", "How do you say ... in Albanian?",
  "Si thuhet kjo në shqip?", "كيف يقال هذا بالألبانية؟",
  "توضع الكلمة المطلوبة مكان النقاط في السؤال."),
 ("Ku është ...?", "neutral", "directions", "أين ...", "Where is ...?",
  "Ku është stacioni?", "أين المحطة؟",
  "يذكر المكان بصيغة الرفع المعرفة بعد فعل الكينونة."),
 ("Sa kushton?", "neutral", "shopping", "كم ثمنه",
  "How much does it cost?",
  "Sa kushton ky libër?", "كم ثمن هذا الكتاب؟",
  "سؤال السعر الأساسي في السوق والمحلات."),
 ("Sa kushton kjo?", "neutral", "shopping", "كم ثمن هذا",
  "How much is this?",
  "Sa kushton kjo çantë?", "كم ثمن هذه الحقيبة؟",
  "اسم الإشارة للمؤنث يطابق الاسم الذي يشير إليه."),
 ("Dua këtë, ju lutem.", "formal", "shopping",
  "أريد هذا، من فضلك بصيغة الاحترام",
  "I want this, please. (formal)",
  "Dua këtë libër, ju lutem.",
  "أريد هذا الكتاب، من فضلك بصيغة الاحترام.",
  "صيغة طلب مهذبة عند الشراء أو في المطعم."),
 ("A keni ...?", "formal", "shopping",
  "هل عندك ... بصيغة الاحترام", "Do you have ...? (formal or plural)",
  "A keni ujë të ftohtë?", "هل عندك ماء بارد بصيغة الاحترام؟",
  "سؤال عن توفر شيء عند البائع أو المضيف."),
 ("Kam nevojë për ndihmë.", "neutral", "help",
  "أحتاج إلى مساعدة", "I need help.",
  "Kam nevojë për ndihmë tani.", "أحتاج إلى مساعدة الآن.",
  "عبارة واضحة عند الحاجة الفعلية إلى عون."),
 ("Ndihmë!", "neutral", "help", "النجدة أو ساعدوني", "Help!",
  "Ndihmë! Thirrni mjekun!", "النجدة! اتصل بالطبيب بصيغة الاحترام!",
  "نداء قصير لحالات الطوارئ الحقيقية فقط."),
 ("Kujdes!", "neutral", "help", "انتبه أو احذر", "Be careful! / Watch out!",
  "Kujdes, rruga është e lagur!", "انتبه، الطريق مبلل!",
  "تحذير سريع من خطر قريب."),
 ("Prisni pak, ju lutem.", "formal", "courtesy",
  "انتظر قليلاً، من فضلك بصيغة الاحترام",
  "Wait a moment, please. (formal)",
  "Prisni pak, ju lutem, po vij.",
  "انتظر قليلاً، من فضلك بصيغة الاحترام، أنا قادم.",
  "طلب مهذب للانتظار القصير في المواقف الرسمية."),
 ("Një moment, ju lutem.", "formal", "courtesy",
  "لحظة، من فضلك بصيغة الاحترام", "One moment, please. (formal)",
  "Një moment, ju lutem, po kontrolloj.",
  "لحظة، من فضلك بصيغة الاحترام، أنا أتحقق.",
  "تقال عند الحاجة إلى وقت قصير لإتمام شيء."),
 ("Sa është ora?", "neutral", "time", "كم الساعة",
  "What time is it?",
  "Sa është ora tani?", "كم الساعة الآن؟",
  "سؤال الوقت اليومي الأساسي."),
 ("Është ora tetë.", "neutral", "time", "الساعة الثامنة",
  "It is eight o'clock.",
  "Është ora tetë në mëngjes.", "الساعة الثامنة صباحاً.",
  "يذكر العدد بعد كلمة الساعة المعرفة مباشرة."),
 ("Sot është e hënë.", "neutral", "time", "اليوم الاثنين",
  "Today is Monday.",
  "Sot është e hënë, fillon java.",
  "اليوم الاثنين، يبدأ الأسبوع.",
  "اسم يوم الاثنين يأتي بصيغة معرفة بعد فعل الكينونة."),
 ("Nesër në mëngjes.", "neutral", "time", "غداً في الصباح",
  "Tomorrow morning.",
  "Nesër në mëngjes nisemi herët.", "غداً في الصباح ننطلق مبكراً.",
  "ظرف زمان مركب يحدد موعداً قريباً بدقة."),
 ("Më vonë sot.", "neutral", "time", "لاحقاً اليوم", "Later today.",
  "Më vonë sot ju telefonoj.", "لاحقاً اليوم أتصل بك بصيغة الاحترام هاتفياً.",
  "تحديد مرن لموعد في بقية اليوم نفسه."),
 ("Ku është tualeti?", "neutral", "directions", "أين دورة المياه",
  "Where is the toilet?",
  "Më falni, ku është tualeti?",
  "عذراً بصيغة الاحترام، أين دورة المياه؟",
  "سؤال عملي يسبق عادة بصيغة اعتذار مهذبة."),
 ("A është larg?", "neutral", "directions", "هل هو بعيد", "Is it far?",
  "A është larg stacioni?", "هل المحطة بعيدة؟",
  "سؤال عن المسافة قبل الانطلاق إلى مكان."),
 ("Është afër.", "neutral", "directions", "إنه قريب", "It is near.",
  "Është afër, pesë minuta në këmbë.",
  "إنه قريب، خمس دقائق مشياً.",
  "جواب مطمئن عن قرب مكان ما."),
 ("Gjithë të mirat!", "neutral", "wishes",
  "كل الخير وأطيب التمنيات", "All the best!",
  "Gjithë të mirat për ju!", "كل الخير وأطيب التمنيات لك بصيغة الاحترام!",
  "تمنيات عامة لطيفة عند الوداع أو في الرسائل."),
]

# --- prepositions: (preposition_sq, governed_case, ar_meaning, en_meaning,
#                    example_sq, example_ar, note_ar) ---
PREPOSITIONS = [
 ("në", "accusative", "في أو إلى", "in / at / to",
  "Jam në shtëpi.", "أنا في البيت.",
  "يحكم حالة النصب ويستعمل للمكان والاتجاه معاً."),
 ("me", "accusative", "مع أو بواسطة", "with / by means of",
  "Shkruaj me laps.", "أكتب بقلم رصاص.",
  "يحكم حالة النصب ويفيد المصاحبة أو الأداة."),
 ("pa", "accusative", "دون أو بلا", "without",
  "Nuk dal pa çelës.", "لا أخرج دون مفتاح.",
  "يحكم حالة النصب ويفيد غياب الشيء أو الشخص."),
 ("për", "accusative", "لأجل أو عن", "for / about",
  "Ky libër është për ty.", "هذا الكتاب لك.",
  "يحكم حالة النصب ويفيد الغرض أو الموضوع أو المستفيد."),
 ("mbi", "accusative", "فوق أو على", "on / above",
  "Libri është mbi tavolinë.", "الكتاب فوق الطاولة.",
  "يحكم حالة النصب ويفيد العلو مع التماس أو دونه."),
 ("nën", "accusative", "تحت", "under",
  "Macja fle nën karrige.", "القطة تنام تحت الكرسي.",
  "يحكم حالة النصب ويفيد الانخفاض تحت شيء ما."),
 ("ndër", "accusative", "بين أو وسط", "among / between",
  "Ndër libra gjeta një letër.", "وجدت رسالة بين الكتب.",
  "يحكم حالة النصب ويستعمل غالباً مع جمع نكرة."),
 ("nëpër", "accusative", "عبر أو في أنحاء", "through / throughout",
  "Ecëm nëpër park.", "مشينا عبر الحديقة.",
  "يحكم حالة النصب ويفيد الحركة داخل مكان واسع."),
 ("nga", "nominative", "من", "from",
  "Vij nga qyteti.", "آتي من المدينة.",
  "يحكم حالة الرفع وهي خصوصية ألبانية مهمة للمتعلم."),
 ("te", "nominative", "عند أو إلى", "at / to",
  "Shkoj te mjeku.", "أذهب إلى الطبيب.",
  "يحكم حالة الرفع ويستعمل مع الأشخاص والأماكن المعروفة."),
 ("tek", "nominative", "عند أو إلى", "at / to (before a vowel or pronoun)",
  "Eja tek unë.", "تعال إليّ.",
  "صورة من حرف الجر السابق تظهر قبل الضمائر والأصوات المتحركة."),
 ("prej", "ablative", "من أو مصنوع من", "from / made of",
  "Tavolina është prej druri.", "الطاولة مصنوعة من الخشب.",
  "يحكم حالة الجر الابتدائي ويفيد المصدر أو المادة."),
 ("pas", "ablative", "بعد أو خلف", "after / behind",
  "Pas mësimit pushojmë.", "بعد الدرس نستريح.",
  "يحكم حالة الجر الابتدائي ويفيد الزمان أو المكان الخلفي."),
 ("para", "ablative", "قبل أو أمام", "before / in front of",
  "Para shtëpisë ka një pemë.", "أمام البيت شجرة.",
  "يحكم حالة الجر الابتدائي ويفيد التقدم زماناً أو مكاناً."),
 ("gjatë", "ablative", "أثناء أو خلال", "during",
  "Gjatë ditës punoj.", "أثناء النهار أعمل.",
  "يحكم حالة الجر الابتدائي ويفيد امتداد الحدث في زمن ما."),
 ("brenda", "ablative", "داخل", "inside",
  "Libri është brenda çantës.", "الكتاب داخل الحقيبة.",
  "يحكم حالة الجر الابتدائي ويفيد الاحتواء الداخلي."),
 ("jashtë", "ablative", "خارج", "outside",
  "Fëmijët luajnë jashtë shtëpisë.", "الأطفال يلعبون خارج البيت.",
  "يحكم حالة الجر الابتدائي وهو عكس حرف الداخل."),
 ("afër", "ablative", "قرب", "near",
  "Banoj afër parkut.", "أسكن قرب الحديقة.",
  "يحكم حالة الجر الابتدائي ويفيد القرب المكاني."),
 ("larg", "ablative", "بعيداً عن", "far from",
  "Shkolla është larg qytetit.", "المدرسة بعيدة عن المدينة.",
  "يحكم حالة الجر الابتدائي ويفيد البعد المكاني."),
 ("rreth", "ablative", "حول أو بشأن", "around / about",
  "Ulemi rreth tavolinës.", "نجلس حول الطاولة.",
  "يحكم حالة الجر الابتدائي ويفيد الإحاطة أو الموضوع التقريبي."),
 ("mes", "ablative", "وسط أو بين", "in the middle of / among",
  "Mes librave është një fletore.", "بين الكتب دفتر.",
  "يحكم حالة الجر الابتدائي ويستعمل غالباً مع الجمع."),
 ("midis", "ablative", "بين", "between",
  "Midis dy pemëve është një stol.", "بين شجرتين مقعد.",
  "يحكم حالة الجر الابتدائي ويفيد التوسط بين طرفين أو أكثر."),
 ("përballë", "ablative", "مقابل أو تجاه", "opposite / facing",
  "Shkolla është përballë parkut.", "المدرسة مقابل الحديقة.",
  "يحكم حالة الجر الابتدائي ويفيد المواجهة المكانية."),
 ("sipas", "ablative", "بحسب أو وفقاً ل", "according to",
  "Sipas planit, nisemi nesër.", "بحسب الخطة، ننطلق غداً.",
  "يحكم حالة الجر الابتدائي ويفيد الاستناد إلى مصدر أو خطة."),
 ("përveç", "ablative", "باستثناء أو إضافة إلى", "except / besides",
  "Të gjithë erdhën përveç meje.", "جاء الجميع باستثنائي.",
  "يحكم حالة الجر الابتدائي ويفيد الاستثناء من مجموعة."),
 ("drejt", "ablative", "نحو أو باتجاه", "towards",
  "Ecëm drejt parkut.", "مشينا نحو الحديقة.",
  "يحكم حالة الجر الابتدائي ويفيد اتجاه الحركة."),
 ("kundrejt", "ablative", "تجاه", "towards (in attitude or relation)",
  "Ai është i sjellshëm kundrejt të tjerëve.", "هو مهذب تجاه الآخرين.",
  "يحكم حالة الجر الابتدائي ويستعمل غالباً للعلاقة والمعاملة."),
 ("përmes", "ablative", "عبر أو بواسطة", "through / by means of",
  "Kaluan përmes parkut.", "مروا عبر الحديقة.",
  "يحكم حالة الجر الابتدائي ويفيد العبور أو الوسيلة."),
 ("nëpërmjet", "ablative", "بواسطة أو عن طريق", "via / through",
  "Folëm nëpërmjet telefonit.", "تحدثنا بواسطة الهاتف.",
  "يحكم حالة الجر الابتدائي ويفيد الوسيلة أو القناة."),
 ("përgjatë", "ablative", "على طول", "along",
  "Ecëm përgjatë lumit.", "مشينا على طول النهر.",
  "يحكم حالة الجر الابتدائي ويفيد الامتداد الموازي لشيء طويل."),
 ("anës", "ablative", "بجانب أو على حافة", "beside / along the edge of",
  "Shtëpia është anës rrugës.", "البيت بجانب الطريق.",
  "يحكم حالة الجر الابتدائي ويفيد المجاورة الجانبية."),
 ("buzë", "ablative", "على ضفة أو حافة", "at the bank / edge of",
  "Ulemi buzë liqenit.", "نجلس على ضفة البحيرة.",
  "يحكم حالة الجر الابتدائي ويستعمل مع الماء والطرق والحواف."),
 ("përpara", "ablative", "أمام أو قبل", "in front of / before",
  "Përpara derës ka këpucë.", "أمام الباب أحذية.",
  "يحكم حالة الجر الابتدائي وهو صورة مؤكدة لحرف الأمام."),
 ("prapa", "ablative", "خلف", "behind",
  "Kopshti është prapa shtëpisë.", "الحديقة خلف البيت.",
  "يحكم حالة الجر الابتدائي ويفيد الموضع الخلفي."),
 ("përreth", "ablative", "حول", "around",
  "Ka pemë përreth kopshtit.", "توجد أشجار حول الحديقة.",
  "يحكم حالة الجر الابتدائي ويفيد الإحاطة من كل الجهات."),
 ("sipër", "ablative", "فوق", "above / on top of",
  "Llampa është sipër tavolinës.", "المصباح فوق الطاولة.",
  "يحكم حالة الجر الابتدائي بخلاف حرف العلو الذي يحكم النصب."),
 ("poshtë", "ablative", "تحت أو أسفل", "under / below",
  "Uji rrjedh poshtë urës.", "الماء يجري تحت الجسر.",
  "يحكم حالة الجر الابتدائي بخلاف حرف التحت الذي يحكم النصب."),
 ("pranë", "ablative", "قرب أو بجوار", "near / beside",
  "Uluni pranë dritares.", "اجلس قرب النافذة بصيغة الاحترام.",
  "يحكم حالة الجر الابتدائي ويفيد القرب المباشر."),
 ("deri te", "nominative", "حتى أو إلى حد", "as far as / up to",
  "Ecëm deri te stacioni.", "مشينا حتى المحطة.",
  "حرف مركب والاسم بعده في حالة الرفع بحكم جزئه الثاني."),
 ("për shkak të", "ablative", "بسبب", "because of",
  "U vonuam për shkak të shiut.", "تأخرنا بسبب المطر.",
  "حرف مركب والاسم بعده في حالة الجر الابتدائي."),
]

SCHEMA_MD = """# Schema v1 — sq mistakes / phrases / prepositions (awaiting Amal approval)

No schema or `content_staging/` existed in `claude-dev` when checked, so this
explicit v1 schema was defined by muse-agent3 for this delivery. It is **not**
claimed to be Amal's schema; it awaits her independent approval.

Common fields (every record): `id` (SQ-MIS-001 / SQ-PHR-001 / SQ-PREP-001,
sequential, unique), `section`, `lang` = "sq", `script` = "Latn",
`register` (neutral/formal/informal), `ar_meaning`, `en_meaning`,
`example_sq` (original), `example_ar`, `note_ar`,
`native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".

- mistakes adds: `wrong_sq`, `correct_sq`, `error_type`.
- phrases adds: `phrase_sq`, `category`.
- prepositions adds: `preposition_sq`, `governed_case`
  (nominative / accusative / ablative as used with the cited form).

Arabic fields contain Arabic script only (no Latin target letters).
Albanian fields contain Albanian Latin script only (no Arabic, no IPA).
English fields contain no Arabic. Counts: mistakes 50, phrases 60,
prepositions 40. Frequency/commonness is an editorial judgement, not a
corpus statistic.
"""

CARD_MD = """# بطاقة خصوصية اللغة الألبانية — sq

- التعريف في مصدر المشروع: Shqip، خط Latn، reviewed=false. الألبانية
  القياسية مبنية غالباً على لهجات الجنوب، وتختلف اللهجات الشمالية المنطوقة
  في أصوات وصيغ (منها المصدر)؛ هذه التسليمة قياسية فقط وحدود اللهجات
  UNKNOWN وغير مغطاة.
- الأبجدية 36 حرفاً منها ثنائيات تعد حروفاً مستقلة: dh, gj, ll, nj, rr, sh,
  th, xh, zh، وحرفا ë وç أساسيان في الإملاء ولا يسقطان.
- الحالات خمس في الوصف القياسي: الرفع، الإضافة، المفعول غير المباشر،
  النصب، الجر الابتدائي. التعريف لاحقة تلتصق بآخر الاسم وتتغير بحسب
  الحالة والجنس والعدد، والصفة تسبقها أداة ربط تطابق الاسم.
- حروف الجر تحكم حالات مختلفة: النصب مع në, me, pa, për, mbi, nën, ndër,
  nëpër؛ الرفع مع nga, te, tek (خصوصية ألبانية)؛ الجر الابتدائي مع أغلب
  الباقي مثل pas, para, gjatë, brenda, jashtë, afër, larg, sipas.
  في هذه الدفعة: نصب 8، رفع 4 (منها مركب واحد)، جر ابتدائي 28.
- الضمائر: صيغة الفاعل تختلف عن صيغة المفعول (unë/mua, ti/ty, ai/atë)،
  وصيغة الجمع ju تستعمل للاحترام مع شخص واحد، ومنها فرق formal/informal
  في العبارات (Si jeni? مقابل Si je?).
- النفي: nuk للخبر، mos للنهي، jo كلمة رفض مستقلة. المصدر القياسي
  për të + اسم المفعول، وبعد أفعال الإرادة والاستطاعة والوجوب تأتي صيغة
  الالتماس مع të.
- ترتيب الجملة الأساسي فاعل فعل مفعول مع مرونة، والصفة بعد الاسم.
  أسماء اللغات بحرف صغير وسط الجملة. لا مراجعة ناطق أصلي حتى الآن:
  native_reviewed=false لكل سجل.
"""

ERRORS_MD = """# ملف الأخطاء المتراكم — sq (muse-agent3)

كل بند: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره بالأرقام،
خانة حكم أمل (فارغة حتى فحصها المستقل).

## SQ-ERR-001 — غياب المخطط في الفرع
- اللغة: sq. الوصف: لا مخطط ولا مجلد تسليم في claude-dev عند الفحص.
- الدليل الحرفي: بحث content_staging أعاد صفر نتائج.
- التصنيف: BLOCKED أصلي حُل بتعريف صريح.
- الحل الدائم: مخطط v1 موثق داخل التسليم بانتظار اعتماد أمل، دون ادعاء
  أنه مخططها. الأثر: 150 سجلاً بحقول موحدة قابلة للفحص الآلي.
- حكم أمل:

## SQ-ERR-002 — التباس كلمة بريئة مع جذر محظور
- اللغة: sq. الوصف: كلمة الزجاج البريئة تشبه بداية كلمة محظورة في الفلتر.
- الدليل الحرفي: xham (زجاج) مقابل الصيغة المحظورة الكاملة في قائمة الفلتر.
- التصنيف: خطر إصابة كاذبة في QA.
- الحل الدائم: مطابقة بحدود كلمة كاملة لا بجزء من كلمة، واختبار سلبي
  بجذر حرفي واختبار براءة للكلمة الملتبسة. الأثر: صفر إصابات كاذبة
  في اختبارات البراءة، وكل الجذور المحظورة ممسوكة في الاختبار السلبي.
- حكم أمل:

## SQ-ERR-003 — تصحيحات مراجعة ثانية قبل التسليم
- اللغة: sq. الوصف: أداة ربط صفة في النصب، وترتيب كلمة الكمية، ومثال
  مكرر حرفياً، وسجل مهنة كان حكمه أسلوبياً لا خطأ قاطعاً، وطلب ماء
  بصيغة معرفة غير طبيعية، ونداء نجدة مركب بغير موضعه.
- الدليل الحرفي: Pashë një shtëpi e madhe / Flas shqip pak /
  Jam një mësues / Uji, ju lutem.
- التصنيف: أخطاء دلالية وأسلوبية مؤكدة في Dual-Pass.
- الحل الدائم: صححت في الباني لا في المخرجات، واستبدل سجل المهنة بسجل
  اسم إشارة جمع قاطع، ثم أعيد البناء وQA. الأثر: 6 سجلات مصححة من 150.
- حكم أمل:

## SQ-ERR-004 — عيب في فحص التنوين داخل QA
- اللغة: sq. الوصف: الفحص الأول أبلغ عن تنوين مفقود وهو موجود، لأن
  علامة التنوين ليست حرف كلمة في التعبير النمطي، ورفض تنوين الهمزة.
- الدليل الحرفي: 44 بلاغاً كاذباً في أول تشغيل رغم وجود العلامة.
- التصنيف: عيب أداة فحص لا عيب بيانات.
- الحل الدائم: اشتراط غياب العلامة صراحة وقبولها بعد الألف والتاء
  المربوطة والهمزة. الأثر: QA صفر أخطاء دون تخفيف أي قاعدة.
- حكم أمل:

## SQ-ERR-005 — مراجعة مستقلة ثانية كاملة
- اللغة: sq. الوصف: مراجع مستقل راجع السجلات المئة والخمسين كلها
  وأبلغ عن عشر ملاحظات، منها ثلاث كانت مصححة أصلاً في مراجعة ذاتية
  سابقة وسبع جديدة: وصف موضع حرف في ملاحظة، وصيغة سؤال الساعة
  الاصطلاحية، وأربع صيغ مخاطب مفرد غير موسومة داخل أمثلة محايدة،
  وملاحظة داخلية لا تصلح للدارس.
- الدليل الحرفي: أرقام السجلات المبلغة محفوظة في تقرير المراجعة،
  وصححت كلها في الباني لا في المخرجات.
- التصنيف: أخطاء لغوية ووسم سجل مؤكدة أو مرجحة بقوة.
- الحل الدائم: صيغ احترام في الأمثلة المحايدة، وصيغة سؤال ساعة
  اصطلاحية، وملاحظة تعليمية بدل الداخلية، ثم إعادة بناء وQA.
  الأثر: سبعة سجلات إضافية مصححة، والمجموع ثلاث عشرة من مئة وخمسين.
- حكم أمل:
"""


def base(section, idx, register, ar, en, example, example_ar, note):
    prefix = {"mistakes": "SQ-MIS", "phrases": "SQ-PHR",
              "prepositions": "SQ-PREP"}[section]
    return {
        "id": f"{prefix}-{idx:03d}", "section": section, "lang": "sq",
        "script": "Latn", "register": register, "ar_meaning": ar,
        "en_meaning": en, "example_sq": example, "example_ar": example_ar,
        "note_ar": note, "native_reviewed": False,
        "proprietary_safe": True, "source": "original_authored_v1",
    }


def records():
    out = {"mistakes": [], "phrases": [], "prepositions": []}
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(
            MISTAKES, 1):
        r = base("mistakes", i, "neutral", ar, en, ex, ex_ar, note)
        r.update({"wrong_sq": wrong, "correct_sq": correct,
                  "error_type": etype})
        out["mistakes"].append(r)
    for i, (phrase, register, cat, ar, en, ex, ex_ar, note) in enumerate(
            PHRASES, 1):
        r = base("phrases", i, register, ar, en, ex, ex_ar, note)
        r.update({"phrase_sq": phrase, "category": cat})
        out["phrases"].append(r)
    for i, (prep, case, ar, en, ex, ex_ar, note) in enumerate(
            PREPOSITIONS, 1):
        r = base("prepositions", i, "neutral", ar, en, ex, ex_ar, note)
        r.update({"preposition_sq": prep, "governed_case": case})
        out["prepositions"].append(r)
    return out


def sha256(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def main():
    data = records()
    counts = {k: len(v) for k, v in data.items()}
    assert counts == {"mistakes": 50, "phrases": 60, "prepositions": 40}, counts
    for section in SECTIONS:
        folder = STAGING / section / "sq"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {
            "lang": "sq", "language_name": "Shqip", "script": "Latn",
            "section": section, "schema": "v1-awaiting-amal-approval",
            "native_reviewed": False, "proprietary_safe": True,
            "count": counts[section], "records": data[section],
        }
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8")
        (folder / "SCHEMA-v1.md").write_text(SCHEMA_MD, encoding="utf-8")
        (folder / "LANGUAGE-CARD-sq.md").write_text(CARD_MD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS_MD, encoding="utf-8")
    # REPORT.md per section, hashes of every delivery file except itself.
    for section in SECTIONS:
        folder = STAGING / section / "sq"
        names = [f"{section}.json", "build_sq.py", "qa_sq.py",
                 "SCHEMA-v1.md", "LANGUAGE-CARD-sq.md", "ERRORS.md"]
        rows = []
        for name in names:
            p = folder / name
            rows.append(f"| {name} | {p.stat().st_size} | {sha256(p)} |"
                        if p.exists() else f"| {name} | MISSING | MISSING |")
        report = f"""# تقرير لغة sq — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 معرف هنا صراحة لغيابه في
  claude-dev، وبانتظار اعتماد أمل، وليس مخططها المدعى.
- الأعداد الفعلية: أخطاء 50، عبارات 60، حروف جر 40، المجموع 150 سجلاً.
  هذا القسم: {counts[section]} سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الموضوعات المحظورة استبعدت من
  التصميم أصلاً دون ادعاء عدد مرشحات. الاختبار السلبي والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال ألباني أصلي وترجمته العربية وملاحظة،
  native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة غير مغطاة،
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
