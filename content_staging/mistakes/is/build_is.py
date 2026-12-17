#!/usr/bin/env python3
"""Builder for is (Icelandic) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps the muse-agent3 schema v1 and sq/bs/mk/be counts (50/60/40),
awaiting Amal's approval; not claimed to be her schema. Standard Icelandic
only. Run from anywhere: python3 build_is.py -> regenerates all three is
deliveries (data, schema, language card, errors, reports with hashes).
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Ég er fara í búðina.", "Ég er að fara í búðina.", "vera_ad_infinitive",
  "أنا ذاهب إلى المتجر", "I am going to the shop.",
  "Ég er að fara í búðina eftir vinnu.", "أنا ذاهب إلى المتجر بعد العمل.",
  "للتعبير عن فعل جار الآن تستعمل صيغة الكينونة مع أداة المصدر ثم المصدر."),
 ("Ég líka þessa bók.", "Mér líkar þessi bók.", "lika_dative_subject",
  "يعجبني هذا الكتاب", "I like this book.",
  "Mér líkar þessi bók mjög vel.", "يعجبني هذا الكتاب كثيراً.",
  "فعل الإعجاب يضع المعجب في حالة المقصود والشيء المعجب به فاعلاً في الرفع."),
 ("Ég vantar peninga.", "Mig vantar peninga.", "vanta_accusative_subject",
  "ينقصني المال", "I need money.",
  "Mig vantar peninga í miðann.", "ينقصني مال لشراء التذكرة.",
  "فعل الحاجة والافتقار يضع الشخص في حالة النصب لا الرفع."),
 ("Ég er kaldur í dag.", "Mér er kalt í dag.", "feeling_cold_dative",
  "أشعر بالبرد اليوم", "I feel cold today.",
  "Mér er kalt í dag, ég ætla að klæða mig vel.",
  "أشعر بالبرد اليوم وسأرتدي ملابس دافئة.",
  "الإحساس بالبرد يقال بالمقصود مع صفة محايدة، والصفة المذكرة تصف الشيء البارد نفسه."),
 ("Ég fer heima núna.", "Ég fer heim núna.", "heim_vs_heima",
  "أذهب إلى البيت الآن", "I am going home now.",
  "Ég fer heim núna eftir skólann.", "أذهب إلى البيت الآن بعد المدرسة.",
  "كلمة الاتجاه إلى البيت غير كلمة الوجود في البيت، والخلط بينهما خطأ شائع."),
 ("Ég á tveir bræður.", "Ég á tvo bræður.", "eiga_accusative",
  "عندي أخوان", "I have two brothers.",
  "Ég á tvo bræður og eina systur.", "عندي أخوان وأخت واحدة.",
  "المملوك بعد فعل الامتلاك في النصب، والعدد يوافقه في النصب أيضاً."),
 ("Hún er eldri en mig.", "Hún er eldri en ég.", "comparative_nominative",
  "هي أكبر مني سناً", "She is older than me.",
  "Hún er eldri en ég um tvö ár.", "هي أكبر مني بسنتين.",
  "بعد أداة المقارنة يبقى الضمير في الرفع لأنه فاعل مقدر."),
 ("Ég faraði í skólann.", "Ég fór í skólann.", "strong_past_fara",
  "ذهبت إلى المدرسة", "I went to school.",
  "Ég fór í skólann snemma í morgun.", "ذهبت إلى المدرسة باكراً هذا الصباح.",
  "ماضي فعل الذهاب قوي يتغير جذره، ولا يبنى بنهاية ضعيفة."),
 ("Ég tala íslenska.", "Ég tala íslensku.", "language_accusative",
  "أتكلم الآيسلندية", "I speak Icelandic.",
  "Ég tala íslensku á hverjum degi.", "أتكلم الآيسلندية كل يوم.",
  "اسم اللغة مفعول في النصب، ونهايته المؤنثة تتغير عن صورة الرفع."),
 ("Ég bý á Reykjavík.", "Ég bý í Reykjavík.", "i_with_city",
  "أسكن في ريكيافيك", "I live in Reykjavik.",
  "Ég bý í Reykjavík nálægt miðbænum.", "أسكن في ريكيافيك قرب وسط المدينة.",
  "اختيار حرف الجر مع أسماء الأماكن اصطلاحي يحفظ مع الاسم؛ مع هذه المدينة حرف الداخل، ومدن أخرى تأخذ حرف السطح."),
 ("Ég bý í Íslandi.", "Ég bý á Íslandi.", "a_with_iceland",
  "أسكن في آيسلندا", "I live in Iceland.",
  "Ég bý á Íslandi allt árið.", "أسكن في آيسلندا طوال السنة.",
  "اسم البلد الجزيرة يأخذ حرف السطح مع حالة المقصود للثبات."),
 ("Bókin er nýr.", "Bókin er ný.", "feminine_adjective",
  "الكتاب جديد", "The book is new.",
  "Bókin er ný og skemmtileg.", "الكتاب جديد وممتع.",
  "اسم الكتاب مؤنث، فتوافقه الصفة في التأنيث لا التذكير."),
 ("Þetta er stór hús.", "Þetta er stórt hús.", "neuter_adjective",
  "هذا بيت كبير", "This is a big house.",
  "Þetta er stórt hús með garði.", "هذا بيت كبير وله حديقة.",
  "اسم البيت محايد، فتأخذ الصفة قبله نهاية المحايد."),
 ("Stórt húsið er gamalt.", "Stóra húsið er gamalt.", "weak_adjective_definite",
  "البيت الكبير قديم", "The big house is old.",
  "Stóra húsið er gamalt en fallegt.", "البيت الكبير قديم لكنه جميل.",
  "مع الاسم المعرف تأخذ الصفة الصيغة الضعيفة قبل الاسم."),
 ("Mín bókin er hér.", "Bókin mín er hér.", "possessive_postposed",
  "كتابي هنا", "My book is here.",
  "Bókin mín er hér á borðinu.", "كتابي هنا على الطاولة.",
  "لا يجتمع تقديم ضمير الملك مع أداة التعريف اللاحقة؛ في الكلام المحايد يأتي بعد الاسم المعرف."),
 ("Einn bók er á borðinu.", "Ein bók er á borðinu.", "one_feminine",
  "كتاب واحد على الطاولة", "One book is on the table.",
  "Ein bók er á borðinu við gluggann.", "كتاب واحد على الطاولة قرب النافذة.",
  "العدد واحد يوافق الاسم المؤنث في صورته المؤنثة."),
 ("Tveir bækur eru hér.", "Tvær bækur eru hér.", "two_feminine",
  "كتابان هنا", "Two books are here.",
  "Tvær bækur eru hér á hillunni.", "كتابان هنا على الرف.",
  "العدد اثنان له صورة مؤنثة خاصة قبل الأسماء المؤنثة."),
 ("Þrír konur vinna hér.", "Þrjár konur vinna hér.", "three_feminine",
  "ثلاث نساء يعملن هنا", "Three women work here.",
  "Þrjár konur vinna hér á skrifstofunni.", "ثلاث نساء يعملن هنا في المكتب.",
  "العدد ثلاثة له صورة مؤنثة خاصة أيضاً."),
 ("Klukkan er þrír.", "Klukkan er þrjú.", "clock_neuter",
  "الساعة الثالثة", "It is three o'clock.",
  "Klukkan er þrjú og við förum heim.", "الساعة الثالثة وسنذهب إلى البيت.",
  "ساعات اليوم تقال بصورة العدد المحايدة."),
 ("Ég er tuttugu ár.", "Ég er tuttugu ára.", "age_genitive",
  "عمري عشرون سنة", "I am twenty years old.",
  "Ég er tuttugu ára og bý í bænum.", "عمري عشرون سنة وأسكن في المدينة.",
  "العمر يقال بصيغة الإضافة من كلمة السنة بعد العدد."),
 ("Ég langar í kaffi.", "Mig langar í kaffi.", "langa_accusative_subject",
  "أشتهي القهوة", "I would like some coffee.",
  "Mig langar í kaffi eftir matinn.", "أشتهي القهوة بعد الطعام.",
  "فعل الرغبة يضع الشخص في النصب مثل فعل الافتقار."),
 ("Ég finnst þetta gott.", "Mér finnst þetta gott.", "finnast_dative",
  "يبدو لي هذا جيداً", "I think this is good.",
  "Mér finnst þetta gott og einfalt.", "يبدو لي هذا جيداً وبسيطاً.",
  "فعل الانطباع يضع صاحب الرأي في حالة المقصود."),
 ("Ég hlakka til ferðina.", "Ég hlakka til ferðarinnar.", "hlakka_til_genitive",
  "أتطلع إلى الرحلة", "I am looking forward to the trip.",
  "Ég hlakka til ferðarinnar í sumar.", "أتطلع إلى الرحلة في الصيف.",
  "حرف الاتجاه هنا يحكم حالة الإضافة حتى مع التطلع المستقبلي."),
 ("Ég bíð eftir rútuna.", "Ég bíð eftir rútunni.", "bida_eftir_dative",
  "أنتظر الحافلة", "I am waiting for the bus.",
  "Ég bíð eftir rútunni við stöðina.", "أنتظر الحافلة عند المحطة.",
  "الانتظار مع حرف البعد يحكم حالة المقصود لا النصب."),
 ("Hún leitar að lyklana.", "Hún leitar að lyklunum.", "leita_ad_dative",
  "تبحث عن المفاتيح", "She is looking for the keys.",
  "Hún leitar að lyklunum í töskunni.", "تبحث عن المفاتيح في الحقيبة.",
  "البحث عن شيء يطلب حالة المقصود بعد حرف الاتجاه."),
 ("Ég hlusta á fréttunum.", "Ég hlusta á fréttirnar.", "hlusta_a_accusative",
  "أستمع إلى الأخبار", "I listen to the news.",
  "Ég hlusta á fréttirnar á morgnana.", "أستمع إلى الأخبار في الصباح.",
  "الاستماع إلى شيء يحكم النصب لأنه توجه انتباه لا ثبات مكان."),
 ("Við horfum á myndinni.", "Við horfum á myndina.", "horfa_a_accusative",
  "نشاهد الفيلم", "We are watching the film.",
  "Við horfum á myndina í kvöld.", "نشاهد الفيلم هذا المساء.",
  "النظر إلى شيء يحكم النصب مع حرف السطح."),
 ("Takk fyrir hjálpinni.", "Takk fyrir hjálpina.", "thakka_fyrir_accusative",
  "شكراً على المساعدة", "Thank you for the help.",
  "Takk fyrir hjálpina í dag.", "شكراً على المساعدة اليوم.",
  "الشكر على شيء يحكم النصب بعد حرف المقابل."),
 ("Geturðu hjálpað mig?", "Geturðu hjálpað mér?", "hjalpa_dative",
  "هل تستطيع مساعدتي؟", "Can you help me?",
  "Geturðu hjálpað mér með töskuna?", "هل تستطيع مساعدتي في الحقيبة؟",
  "فعل المساعدة يحكم حالة المقصود للشخص المساعد."),
 ("Hann svaraði mig.", "Hann svaraði mér.", "svara_dative",
  "أجابني", "He answered me.",
  "Hann svaraði mér strax.", "أجابني فوراً.",
  "فعل الإجابة يحكم حالة المقصود للشخص المجاب."),
 ("Hún fylgir mig.", "Hún fylgir mér.", "fylgja_dative",
  "هي تتبعني", "She follows me.",
  "Hún fylgir mér heim í kvöld.", "هي ترافقني إلى البيت هذا المساء.",
  "فعل الاتباع والمرافقة يحكم حالة المقصود."),
 ("Ég gleymdi lyklana.", "Ég gleymdi lyklunum.", "gleyma_dative",
  "نسيت المفاتيح", "I forgot the keys.",
  "Ég gleymdi lyklunum heima.", "نسيت المفاتيح في البيت.",
  "فعل النسيان يحكم حالة المقصود للشيء المنسي."),
 ("Ég sakna þig.", "Ég sakna þín.", "sakna_genitive",
  "أشتاق إليك", "I miss you.",
  "Ég sakna þín mikið.", "أشتاق إليك كثيراً.",
  "فعل الاشتياق يحكم حالة الإضافة للشخص المشتاق إليه."),
 ("Ég þarf fara núna.", "Ég þarf að fara núna.", "thurfa_ad",
  "أحتاج أن أذهب الآن", "I need to go now.",
  "Ég þarf að fara núna til vinnu.", "أحتاج أن أذهب الآن إلى العمل.",
  "فعل الحاجة قبل المصدر يحتاج أداة المصدر بينهما."),
 ("Ég ætla fara á morgun.", "Ég ætla að fara á morgun.", "aetla_ad",
  "أنوي الذهاب غداً", "I intend to go tomorrow.",
  "Ég ætla að fara á morgun snemma.", "أنوي الذهاب غداً باكراً.",
  "فعل النية يتبع بأداة المصدر ثم المصدر."),
 ("Ég get að hjálpað þér.", "Ég get hjálpað þér.", "geta_no_ad",
  "أستطيع مساعدتك", "I can help you.",
  "Ég get hjálpað þér í dag.", "أستطيع مساعدتك اليوم.",
  "فعل الاستطاعة يتبع بصيغة خاصة من الفعل تنتهي غالباً بحرف الأسنان، لا بالمصدر ولا بأداة المصدر."),
 ("Ég vil að kaupa bók.", "Ég vil kaupa bók.", "vilja_no_ad",
  "أريد شراء كتاب", "I want to buy a book.",
  "Ég vil kaupa bók um Ísland.", "أريد شراء كتاب عن آيسلندا.",
  "فعل الإرادة يتبع بالمصدر مباشرة دون أداة مصدر."),
 ("Má ég að fara?", "Má ég fara?", "mega_no_ad",
  "هل يجوز لي الذهاب؟", "May I go?",
  "Má ég fara heim núna?", "هل يجوز لي الذهاب إلى البيت الآن؟",
  "فعل الإذن يتبع بالمصدر مباشرة."),
 ("Ég á fara núna.", "Ég á að fara núna.", "eiga_ad_obligation",
  "يجب أن أذهب الآن", "I have to go now.",
  "Ég á að fara núna í skólann.", "يجب أن أذهب الآن إلى المدرسة.",
  "فعل الوجوب بصيغة الامتلاك يحتاج أداة المصدر."),
 ("Í dag ég fer í skólann.", "Í dag fer ég í skólann.", "verb_second",
  "اليوم أذهب إلى المدرسة", "Today I am going to school.",
  "Í dag fer ég í skólann með rútu.", "اليوم أذهب إلى المدرسة بالحافلة.",
  "الفعل المصرف يأتي ثانياً في الجملة حتى بعد ظرف مقدم."),
 ("Ég ekki fer í skólann.", "Ég fer ekki í skólann.", "main_negation",
  "لا أذهب إلى المدرسة", "I am not going to school.",
  "Ég fer ekki í skólann í dag.", "لا أذهب إلى المدرسة اليوم.",
  "أداة النفي تأتي بعد الفعل المصرف في الجملة الرئيسة."),
 ("Við hittum á morgun.", "Við hittumst á morgun.", "middle_voice_meet",
  "سنلتقي غداً", "We will meet tomorrow.",
  "Við hittumst á morgun við skólann.", "سنلتقي غداً عند المدرسة.",
  "الالتقاء المتبادل يقال بصيغة الوسط المنتهية بحرف خاص."),
 ("Hann tók bókina hans.", "Hann tók bókina sína.", "reflexive_possessive",
  "أخذ كتابه", "He took his book.",
  "Hann tók bókina sína og fór heim.", "أخذ كتابه وذهب إلى البيت.",
  "ملك الفاعل نفسه يقال بالضمير الانعكاسي، وغيره يفهم لشخص آخر."),
 ("Þessi hús er stórt.", "Þetta hús er stórt.", "demonstrative_neuter",
  "هذا البيت كبير", "This house is big.",
  "Þetta hús er stórt og bjart.", "هذا البيت كبير ومضيء.",
  "اسم الإشارة يوافق الاسم المحايد في صورته المحايدة."),
 ("Hvar ferðu?", "Hvert ferðu?", "hvar_vs_hvert",
  "إلى أين تذهب؟", "Where are you going?",
  "Hvert ferðu eftir vinnu?", "إلى أين تذهب بعد العمل؟",
  "سؤال الاتجاه غير سؤال المكان الثابت."),
 ("Ég fer þaðan á morgun.", "Ég fer þangað á morgun.", "thadan_vs_thangad",
  "سأذهب إلى هناك غداً", "I will go there tomorrow.",
  "Ég fer þangað á morgun með vini mínum.",
  "سأذهب إلى هناك غداً مع صديقي.",
  "كلمة الاتجاه إلى هناك غير كلمة المجيء من هناك."),
 ("Ég er í miðbærinn.", "Ég er í miðbænum.", "location_dative",
  "أنا في وسط المدينة", "I am downtown.",
  "Ég er í miðbænum núna.", "أنا في وسط المدينة الآن.",
  "الثبات داخل مكان يحكم حالة المقصود مع حرف الداخل."),
 ("Ég fer í miðbænum.", "Ég fer í miðbæinn.", "motion_accusative",
  "أذهب إلى وسط المدينة", "I am going downtown.",
  "Ég fer í miðbæinn eftir hádegi.", "أذهب إلى وسط المدينة بعد الظهر.",
  "الحركة إلى داخل مكان تحكم النصب، وهو حس الثبات والحركة."),
 ("Við farum heim.", "Við förum heim.", "u_mutation_plural",
  "نذهب إلى البيت", "We are going home.",
  "Við förum heim saman í kvöld.", "نذهب إلى البيت معاً هذا المساء.",
  "حركة الجذر تتغير في صيغة الجمع بفعل نهاية الجمع."),
 ("Hann er kennari góður.", "Hann er góður kennari.", "adjective_before_noun",
  "هو معلم جيد", "He is a good teacher.",
  "Hann er góður kennari og þolinmóður.", "هو معلم جيد وصبور.",
  "الصفة الوصفية تسبق الاسم عادة في الآيسلندية."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Góðan daginn.", "greeting", "neutral", "نهارك سعيد", "Good day.",
  "Góðan daginn, hvernig hefurðu það?", "نهارك سعيد، كيف حالك؟",
  "تحية النهار الشائعة، وصيغتها المختصرة تسمع أيضاً في الكلام اليومي."),
 ("Gott kvöld.", "greeting", "neutral", "مساء الخير", "Good evening.",
  "Gott kvöld, velkomin heim.", "مساء الخير، مرحباً بعودتك إلى البيت.",
  "تحية المساء، وصيغة الترحيب في المثال للمخاطبة المؤنثة وتتغير للمذكر والجمع."),
 ("Góða nótt.", "greeting", "neutral", "ليلة سعيدة", "Good night.",
  "Góða nótt, sjáumst á morgun.", "ليلة سعيدة، أراك غداً.",
  "تقال عند الذهاب إلى النوم أو الوداع ليلاً."),
 ("Komdu sæll.", "greeting", "informal", "مرحباً بك", "Hello and welcome.",
  "Komdu sæll, gaman að sjá þig.", "مرحباً بك، سعيد برؤيتك.",
  "صيغة المخاطب المذكر، وللمؤنث نهاية مختلفة."),
 ("Hvað segirðu gott?", "greeting", "informal", "ما أخبارك؟", "How are things?",
  "Hvað segirðu gott í dag?", "ما أخبارك اليوم؟",
  "سؤال ودي عن الحال، والضمير يلتصق بالفعل في الكلام."),
 ("Allt gott, takk.", "greeting", "neutral", "كل شيء بخير، شكراً", "All good, thanks.",
  "Allt gott, takk. En þú?", "كل شيء بخير، شكراً. وأنت؟",
  "جواب قصير شائع عن سؤال الحال."),
 ("Hvernig hefurðu það?", "greeting", "neutral", "كيف حالك؟", "How are you?",
  "Hvernig hefurðu það í dag?", "كيف حالك اليوم؟",
  "سؤال الحال العام، والضمير ملتصق بنهاية الفعل."),
 ("Hvað heitirðu?", "introduction", "neutral", "ما اسمك؟", "What is your name?",
  "Hvað heitirðu og hvaðan ertu?", "ما اسمك ومن أين أنت؟",
  "سؤال الاسم، والضمير ملتصق بالفعل."),
 ("Ég heiti Anna.", "introduction", "neutral", "اسمي آنا", "My name is Anna.",
  "Ég heiti Anna og bý í bænum.", "اسمي آنا وأسكن في المدينة.",
  "فعل التسمية يستعمل للتعريف بالنفس، والاسم مثال فقط."),
 ("Hvaðan ertu?", "introduction", "neutral", "من أين أنت؟", "Where are you from?",
  "Hvaðan ertu og hvar býrðu?", "من أين أنت وأين تسكن؟",
  "سؤال الأصل، ويجاب عنه ببلد أو مدينة."),
 ("Ég er frá Íslandi.", "introduction", "neutral", "أنا من آيسلندا", "I am from Iceland.",
  "Ég er frá Íslandi en bý erlendis.", "أنا من آيسلندا لكني أسكن في الخارج.",
  "حرف المجيء يحكم حالة المقصود في اسم البلد."),
 ("Hvar býrðu?", "introduction", "neutral", "أين تسكن؟", "Where do you live?",
  "Hvar býrðu núna?", "أين تسكن الآن؟",
  "سؤال السكن الثابت، لا الاتجاه."),
 ("Ég bý í bænum.", "introduction", "neutral", "أسكن في المدينة", "I live in town.",
  "Ég bý í bænum nálægt skólanum.", "أسكن في المدينة قرب المدرسة.",
  "الثبات داخل المدينة بحالة المقصود."),
 ("Takk fyrir.", "politeness", "neutral", "شكراً لك", "Thank you.",
  "Takk fyrir hjálpina.", "شكراً على المساعدة.",
  "صيغة الشكر العامة، وتتبع بسبب الشكر في النصب."),
 ("Gjörðu svo vel.", "politeness", "neutral", "تفضل", "Here you are / please go ahead.",
  "Gjörðu svo vel, hér er kaffið.", "تفضل، ها هي القهوة.",
  "تقال عند تقديم شيء أو السماح بالمرور."),
 ("Afsakið.", "politeness", "formal", "عذراً", "Excuse me.",
  "Afsakið, hvar er stöðin?", "عذراً، أين المحطة؟",
  "صيغة مهذبة للفت الانتباه أو الاعتذار الخفيف."),
 ("Fyrirgefðu.", "politeness", "neutral", "سامحني", "Forgive me / sorry.",
  "Fyrirgefðu, ég sá þig ekki.", "سامحني، لم أرك.",
  "اعتذار شخصي مباشر، والضمير ملتصق بالفعل."),
 ("Geturðu hjálpað mér?", "help", "neutral", "هل تستطيع مساعدتي؟", "Can you help me?",
  "Geturðu hjálpað mér með þetta?", "هل تستطيع مساعدتي في هذا؟",
  "طلب مساعدة مهذب، والشخص المساعد في المقصود."),
 ("Ég skil ekki.", "language", "neutral", "لا أفهم", "I do not understand.",
  "Ég skil ekki, geturðu endurtekið þetta?", "لا أفهم، هل تستطيع تكرار هذا؟",
  "جملة أساسية للمتعلم عند عدم الفهم."),
 ("Geturðu endurtekið þetta?", "language", "neutral", "هل تستطيع تكرار هذا؟",
  "Can you repeat that?",
  "Geturðu endurtekið þetta hægar?", "هل تستطيع تكرار هذا ببطء أكبر؟",
  "طلب التكرار، ويضاف ظرف البطء عند الحاجة."),
 ("Talarðu ensku?", "language", "neutral", "هل تتكلم الإنجليزية؟", "Do you speak English?",
  "Talarðu ensku eða dönsku?", "هل تتكلم الإنجليزية أو الدنماركية؟",
  "اسم اللغة في النصب بعد فعل الكلام."),
 ("Ég tala svolitla íslensku.", "language", "neutral", "أتكلم قليلاً من الآيسلندية",
  "I speak a little Icelandic.",
  "Ég tala svolitla íslensku en er að læra.", "أتكلم قليلاً من الآيسلندية لكني أتعلم.",
  "صفة القلة توافق اسم اللغة المؤنث في النصب."),
 ("Hvað þýðir þetta orð?", "language", "neutral", "ما معنى هذه الكلمة؟",
  "What does this word mean?",
  "Hvað þýðir þetta orð á ensku?", "ما معنى هذه الكلمة بالإنجليزية؟",
  "سؤال المعنى، واللغة المقصودة بعد حرف السطح."),
 ("Hvernig stafarðu það?", "language", "neutral", "كيف تهجي ذلك؟", "How do you spell that?",
  "Hvernig stafarðu það nafn?", "كيف تهجي ذلك الاسم؟",
  "سؤال التهجئة، والضمير ملتصق بالفعل."),
 ("Geturðu skrifað það niður?", "language", "neutral", "هل تستطيع كتابة ذلك؟",
  "Can you write it down?",
  "Geturðu skrifað það niður fyrir mig?", "هل تستطيع كتابة ذلك لي؟",
  "طلب الكتابة، وحرف الاتجاه الأسفل جزء من التعبير."),
 ("Ég er að læra íslensku.", "language", "neutral", "أنا أتعلم الآيسلندية",
  "I am learning Icelandic.",
  "Ég er að læra íslensku á hverjum degi.", "أنا أتعلم الآيسلندية كل يوم.",
  "صيغة الفعل الجاري مع أداة المصدر."),
 ("Hvað er klukkan?", "time", "neutral", "كم الساعة؟", "What time is it?",
  "Hvað er klukkan núna?", "كم الساعة الآن؟",
  "سؤال الوقت، وكلمة الساعة معرفة بالأداة اللاحقة."),
 ("Klukkan er þrjú.", "time", "neutral", "الساعة الثالثة", "It is three o'clock.",
  "Klukkan er þrjú og fundurinn byrjar.", "الساعة الثالثة ويبدأ الاجتماع.",
  "العدد بصورته المحايدة في إخبار الوقت."),
 ("Hvað kostar þetta?", "shopping", "neutral", "كم يكلف هذا؟", "How much does this cost?",
  "Hvað kostar þetta í búðinni?", "كم يكلف هذا في المتجر؟",
  "سؤال السعر الأساسي عند الشراء."),
 ("Ég ætla að kaupa miða.", "travel", "neutral", "سأشتري تذكرة", "I am going to buy a ticket.",
  "Ég ætla að kaupa miða í rútuna.", "سأشتري تذكرة للحافلة.",
  "فعل النية مع أداة المصدر، والتذكرة في النصب."),
 ("Einn miða, takk.", "travel", "neutral", "تذكرة واحدة، من فضلك", "One ticket, please.",
  "Einn miða, takk, til bæjarins.", "تذكرة واحدة إلى المدينة، من فضلك.",
  "العدد يوافق اسم التذكرة المذكر في النصب."),
 ("Hvenær fer rútan?", "travel", "neutral", "متى تغادر الحافلة؟", "When does the bus leave?",
  "Hvenær fer rútan til bæjarins?", "متى تغادر الحافلة إلى المدينة؟",
  "سؤال موعد المغادرة، والحافلة معرفة."),
 ("Hvar er rútustöðin?", "travel", "neutral", "أين محطة الحافلات؟", "Where is the bus station?",
  "Hvar er rútustöðin hér í bænum?", "أين محطة الحافلات هنا في المدينة؟",
  "سؤال المكان الثابت، واسم المحطة مركب معرف."),
 ("Hvar er salernið?", "travel", "neutral", "أين الحمام؟", "Where is the toilet?",
  "Hvar er salernið á stöðinni?", "أين الحمام في المحطة؟",
  "سؤال مكان عملي، واسم الحمام محايد معرف."),
 ("Góða ferð!", "travel", "neutral", "رحلة سعيدة", "Have a good trip!",
  "Góða ferð og sjáumst fljótlega!", "رحلة سعيدة، أراك قريباً!",
  "تمني رحلة طيبة عند الوداع."),
 ("Mig langar í mat.", "food", "neutral", "أشتهي الطعام", "I would like some food.",
  "Mig langar í mat eftir gönguna.", "أشتهي الطعام بعد المشي.",
  "فعل الرغبة يضع الشخص في النصب."),
 ("Mig þyrstir.", "food", "neutral", "أنا عطشان", "I am thirsty.",
  "Mig þyrstir, má ég fá vatn?", "أنا عطشان، هل أستطيع الحصول على ماء؟",
  "العطش يقال بفعل غير شخصي يضع الشخص في النصب."),
 ("Má ég fá vatn?", "food", "neutral", "هل أستطيع الحصول على ماء؟", "May I have some water?",
  "Má ég fá vatn með matnum?", "هل أستطيع الحصول على ماء مع الطعام؟",
  "طلب مهذب بفعل الإذن والمصدر مباشرة."),
 ("Reikninginn, takk.", "food", "neutral", "الحساب، من فضلك", "The bill, please.",
  "Reikninginn, takk, við erum búin.", "الحساب من فضلك، لقد انتهينا.",
  "طلب الحساب، والاسم معرف في النصب."),
 ("Ég er með ofnæmi fyrir hnetum.", "health", "neutral", "عندي حساسية من المكسرات",
  "I am allergic to nuts.",
  "Ég er með ofnæmi fyrir hnetum og mjólk.", "عندي حساسية من المكسرات والحليب.",
  "تعبير الحساسية، والمسبب بعد حرف المقابل في المقصود."),
 ("Hringdu á sjúkrabíl!", "health", "neutral", "اتصل بسيارة إسعاف!", "Call an ambulance!",
  "Hringdu á sjúkrabíl strax!", "اتصل بسيارة إسعاف فوراً!",
  "أمر طارئ، والاتصال بحرف السطح والنصب."),
 ("Hjálp!", "health", "neutral", "النجدة!", "Help!",
  "Hjálp! Maðurinn féll niður.", "النجدة! سقط الرجل.",
  "نداء استغاثة قصير عند الخطر."),
 ("Varúð!", "health", "neutral", "احذر!", "Watch out!",
  "Varúð! Bíllinn kemur.", "احذر! السيارة قادمة.",
  "تحذير فوري من خطر قريب."),
 ("Bíddu augnablik.", "politeness", "informal", "انتظر لحظة", "Wait a moment.",
  "Bíddu augnablik, ég kem strax.", "انتظر لحظة، سآتي فوراً.",
  "أمر ودي، وكلمة اللحظة في النصب."),
 ("Komdu inn.", "politeness", "informal", "ادخل", "Come in.",
  "Komdu inn og sestu niður.", "ادخل واجلس.",
  "دعوة للدخول، والضمير ملتصق بفعل المجيء."),
 ("Sestu niður.", "politeness", "informal", "اجلس", "Sit down.",
  "Sestu niður hér við borðið.", "اجلس هنا عند الطاولة.",
  "أمر الجلوس بصيغة الوسط."),
 ("Gangi þér vel!", "wishes", "neutral", "بالتوفيق لك", "Best wishes to you!",
  "Gangi þér vel á prófinu!", "بالتوفيق لك في الامتحان!",
  "تمني نجاح في مهمة، والمخاطب في المقصود."),
 ("Til hamingju!", "wishes", "neutral", "تهانينا", "Congratulations!",
  "Til hamingju með afmælið!", "تهانينا بعيد ميلادك!",
  "تهنئة عامة، والمناسبة بعد حرف المرافقة."),
 ("Góða helgi!", "wishes", "neutral", "عطلة نهاية أسبوع سعيدة", "Have a good weekend!",
  "Góða helgi, sjáumst á mánudaginn!", "عطلة سعيدة، أراك يوم الاثنين!",
  "تمني نهاية أسبوع طيبة، ويقال عادة عند وداع آخر يوم عمل."),
 ("Sjáumst á morgun.", "farewell", "neutral", "أراك غداً", "See you tomorrow.",
  "Sjáumst á morgun í skólanum.", "أراك غداً في المدرسة.",
  "وداع بصيغة الوسط المتبادلة."),
 ("Sjáumst síðar.", "farewell", "informal", "أراك لاحقاً", "See you later.",
  "Sjáumst síðar í dag.", "أراك لاحقاً اليوم.",
  "وداع ودي دون موعد محدد."),
 ("Hafðu það gott.", "farewell", "neutral", "اعتن بنفسك", "Take care.",
  "Hafðu það gott og farðu varlega.", "اعتن بنفسك واذهب بحذر.",
  "وداع لطيف، والضمير ملتصق بالفعل."),
 ("Ég er sammála.", "opinion", "neutral", "أنا موافق", "I agree.",
  "Ég er sammála þér um þetta.", "أنا موافق معك على هذا.",
  "الموافقة صفة، والشخص الموافق معه في المقصود."),
 ("Ég er ósammála.", "opinion", "neutral", "أنا غير موافق", "I disagree.",
  "Ég er ósammála þessu mati.", "أنا غير موافق على هذا التقييم.",
  "صفة عدم الموافقة ببادئة نفي."),
 ("Það er rétt.", "opinion", "neutral", "هذا صحيح", "That is right.",
  "Það er rétt, svarið er gott.", "هذا صحيح، الجواب جيد.",
  "تأكيد صحة قول أو جواب."),
 ("Auðvitað.", "opinion", "neutral", "بالطبع", "Of course.",
  "Auðvitað get ég hjálpað þér.", "بالطبع أستطيع مساعدتك.",
  "تأكيد ودي للموافقة أو الإمكان."),
 ("Það skiptir ekki máli.", "opinion", "neutral", "لا يهم ذلك", "It does not matter.",
  "Það skiptir ekki máli, við reynum aftur.", "لا يهم ذلك، سنحاول مرة أخرى.",
  "تعبير لتهوين أمر أو خطأ بسيط."),
 ("Ég veit ekki.", "opinion", "neutral", "لا أعرف", "I do not know.",
  "Ég veit ekki hvar hann er.", "لا أعرف أين هو.",
  "نفي المعرفة، وأداة النفي بعد الفعل."),
 ("Ég man ekki.", "opinion", "neutral", "لا أتذكر", "I do not remember.",
  "Ég man ekki nafnið hans.", "لا أتذكر اسمه.",
  "نفي التذكر، والاسم المنسي في النصب."),
 ("Þetta er fallegt.", "opinion", "neutral", "هذا جميل", "This is beautiful.",
  "Þetta er fallegt landslag.", "هذا منظر طبيعي جميل.",
  "وصف محايد لشيء أو منظر جميل."),
]

# prepositions: (prep, governed_case, ar, en, example, example_ar, note)
# accusative_or_dative = motion (accusative) vs location (dative).
PREPOSITIONS = [
 ("á", "accusative_or_dative", "على أو إلى سطح", "on / onto",
  "Bókin er á borðinu.", "الكتاب على الطاولة.",
  "الثبات على سطح بالمقصود، والحركة إليه بالنصب، وهو حس الثبات والحركة."),
 ("í", "accusative_or_dative", "في أو إلى داخل", "in / into",
  "Hún er í skólanum.", "هي في المدرسة.",
  "الثبات داخل مكان بالمقصود، والدخول إليه بالنصب."),
 ("til", "genitive", "إلى", "to",
  "Við förum til bæjarins.", "نذهب إلى المدينة.",
  "الاتجاه إلى مكان أو شخص يحكم حالة الإضافة دائماً."),
 ("frá", "dative", "من", "from",
  "Hann kemur frá Íslandi.", "هو يأتي من آيسلندا.",
  "المجيء من مكان يحكم حالة المقصود."),
 ("með", "accusative_or_dative", "مع أو بواسطة", "with",
  "Ég fer með vini mínum.", "أذهب مع صديقي.",
  "المرافقة بالمقصود غالباً، وبعض التراكيب بالنصب مثل الحمل والاتجاه."),
 ("án", "genitive", "دون", "without",
  "Ég fer án töskunnar.", "أذهب دون الحقيبة.",
  "الغياب والاستغناء يحكمان حالة الإضافة."),
 ("um", "accusative", "عن أو حول أو في وقت", "about / around / at",
  "Við tölum um veðrið.", "نتكلم عن الطقس.",
  "الموضوع والزمن المحدد بالنصب مع هذا الحرف."),
 ("yfir", "accusative_or_dative", "فوق أو عبر", "over / above",
  "Lampinn er yfir borðinu.", "المصباح فوق الطاولة.",
  "الثبات فوق شيء بالمقصود، والعبور فوقه بالنصب."),
 ("undir", "accusative_or_dative", "تحت", "under",
  "Kötturinn er undir borðinu.", "القط تحت الطاولة.",
  "الثبات تحت شيء بالمقصود، والحركة إلى تحته بالنصب."),
 ("fyrir", "accusative_or_dative", "لأجل أو أمام أو قبل", "for / in front of / before",
  "Þetta er fyrir þig.", "هذا لك.",
  "المستفيد بالنصب، والثبات أمام شيء بالمقصود في تراكيب مكانية."),
 ("eftir", "accusative_or_dative", "بعد أو خلف", "after / behind",
  "Við förum eftir matinn.", "نذهب بعد الطعام.",
  "الزمن بعد حدث بالنصب، والانتظار والبحث بالمقصود."),
 ("við", "accusative", "عند أو بجانب أو مع", "at / by / with",
  "Húsið er við ána.", "البيت بجانب النهر.",
  "المجاورة والملامسة بالنصب مع هذا الحرف."),
 ("hjá", "dative", "عند شخص أو لديه", "at someone's place / by",
  "Ég er hjá vini mínum.", "أنا عند صديقي.",
  "الوجود عند شخص يحكم حالة المقصود."),
 ("gegn", "dative", "ضد", "against",
  "Við spilum gegn öðru liði.", "نلعب ضد فريق آخر.",
  "المواجهة والمقاومة تحكمان حالة المقصود."),
 ("milli", "genitive", "بين", "between",
  "Húsið er milli trjánna.", "البيت بين الأشجار.",
  "الوقوع بين شيئين يحكم حالة الإضافة."),
 ("vegna", "genitive", "بسبب", "because of",
  "Ferðin seinkaði vegna veðursins.", "تأخرت الرحلة بسبب الطقس.",
  "السبب يحكم حالة الإضافة."),
 ("samkvæmt", "dative", "وفقاً ل", "according to",
  "Samkvæmt áætluninni förum við snemma.", "وفقاً للخطة نذهب باكراً.",
  "المطابقة لمصدر أو خطة تحكم حالة المقصود."),
 ("handa", "dative", "لأجل شخص", "for (a person)",
  "Bókin er handa þér.", "الكتاب لك.",
  "المستفيد الشخصي يحكم حالة المقصود."),
 ("nærri", "dative", "قرب", "near",
  "Skólinn er nærri heimili mínu.", "المدرسة قرب بيتي.",
  "القرب المكاني يحكم حالة المقصود."),
 ("fjarri", "dative", "بعيداً عن", "far from",
  "Bærinn er fjarri ströndinni.", "المدينة بعيدة عن الساحل.",
  "البعد المكاني يحكم حالة المقصود."),
 ("á móti", "dative", "مقابل أو ضد", "opposite / against",
  "Búðin er á móti skólanum.", "المتجر مقابل المدرسة.",
  "المقابلة المكانية تحكم حالة المقصود."),
 ("á undan", "dative", "قبل في الترتيب أو أمام", "before / ahead of",
  "Hann gekk á undan mér.", "مشى قبلي.",
  "التقدم في الترتيب يحكم حالة المقصود."),
 ("á eftir", "dative", "بعد في الترتيب أو خلف", "after / behind",
  "Hún kom á eftir mér.", "جاءت بعدي.",
  "التأخر في الترتيب يحكم حالة المقصود."),
 ("fyrir framan", "accusative", "أمام", "in front of",
  "Bíllinn er fyrir framan húsið.", "السيارة أمام البيت.",
  "الموقع الأمامي في هذا التركيب يحكم النصب."),
 ("fyrir aftan", "accusative", "خلف", "behind",
  "Garðurinn er fyrir aftan húsið.", "الحديقة خلف البيت.",
  "الموقع الخلفي في هذا التركيب يحكم النصب."),
 ("fyrir ofan", "accusative", "فوق", "above",
  "Myndin er fyrir ofan sófann.", "الصورة فوق الأريكة.",
  "الموقع العلوي في هذا التركيب يحكم النصب."),
 ("fyrir neðan", "accusative", "أسفل", "below",
  "Kassinn er fyrir neðan borðið.", "الصندوق أسفل الطاولة.",
  "الموقع السفلي في هذا التركيب يحكم النصب."),
 ("fyrir utan", "accusative", "خارج", "outside",
  "Börnin leika sér fyrir utan húsið.", "الأطفال يلعبون خارج البيت.",
  "الخارج في هذا التركيب يحكم النصب."),
 ("innan", "genitive", "داخل حدود", "within / inside",
  "Allt er innan hússins.", "كل شيء داخل البيت.",
  "الداخل بمعنى الحدود يحكم حالة الإضافة."),
 ("utan", "genitive", "خارج حدود", "outside / beyond",
  "Hann býr utan bæjarins.", "يسكن خارج المدينة.",
  "الخارج بمعنى تجاوز الحدود يحكم حالة الإضافة."),
 ("meðal", "genitive", "بين جماعة أو من بين", "among",
  "Hún er meðal bestu nemendanna.", "هي من بين أفضل الطلاب.",
  "الانتماء إلى جماعة يحكم حالة الإضافة."),
 ("sakir", "genitive", "بسبب", "because of",
  "Fundurinn féll niður sakir veikinda.", "ألغي الاجتماع بسبب المرض.",
  "سبب رسمي الأسلوب يحكم حالة الإضافة."),
 ("sökum", "genitive", "بسبب", "because of",
  "Ferðin tafðist sökum snjósins.", "تأخرت الرحلة بسبب الثلج.",
  "صيغة سببية أخرى تحكم حالة الإضافة."),
 ("í gegnum", "accusative", "عبر خلال", "through",
  "Við göngum í gegnum skóginn.", "نمشي عبر الغابة.",
  "العبور خلال مكان يحكم النصب."),
 ("í kringum", "accusative", "حول", "around",
  "Börnin sitja í kringum borðið.", "الأطفال يجلسون حول الطاولة.",
  "الإحاطة حول شيء تحكم النصب."),
 ("nálægt", "dative", "قريباً من", "close to",
  "Húsið er nálægt ánni.", "البيت قريب من النهر.",
  "القرب في هذا التركيب يحكم حالة المقصود."),
 ("andspænis", "dative", "قبالة", "facing / opposite",
  "Búðin er andspænis stöðinni.", "المتجر قبالة المحطة.",
  "المقابلة وجها لوجه تحكم حالة المقصود."),
 ("gagnvart", "dative", "تجاه أو مقابل", "towards / in relation to",
  "Hann er vingjarnlegur gagnvart gestunum.", "هو ودود تجاه الضيوف.",
  "الاتجاه المعنوي نحو أشخاص يحكم حالة المقصود."),
 ("þrátt fyrir", "accusative", "رغم", "despite",
  "Við fórum þrátt fyrir rigninguna.", "ذهبنا رغم المطر.",
  "الاستدراك رغم عائق يحكم النصب."),
 ("í stað", "genitive", "بدلاً من", "instead of",
  "Ég fór í stað hans.", "ذهبت بدلاً منه.",
  "الاستبدال يحكم حالة الإضافة."),
]

SCHEMA = """# Schema v1 — is mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for is: standard Icelandic, Latin script (Latn) with þ/ð/æ/ö and
acute vowels á/é/í/ó/ú/ý. No c/q/w/z in native words. Nouns decline for
four cases (nominative/accusative/dative/genitive), so `governed_case`
carries the real governed case; `accusative_or_dative` marks the
motion (accusative) vs location (dative) distinction. Field names use
the _is suffix.

Common fields (every record): `id` sequential unique (IS-MIS/IS-PHR/
IS-PREP), `section`, `lang` = "is", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_is`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_is`, `correct_is`, `error_type`.
- phrases adds: `phrase_is`, `category`.
- prepositions adds: `preposition_is`, `governed_case`.

Arabic fields contain Arabic script only. Icelandic fields contain
standard Icelandic letters only (incl. þ/ð/æ/ö and acute vowels; no
Arabic, no IPA/romanization; ð is an Icelandic letter, not IPA here).
Frequency is editorial judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية اللغة الآيسلندية — is

- التعريف: Íslenska، خط Latn. القياسية الحديثة وحدها في هذا
  التسليم؛ اللهجات المنطوقة غير مغطاة.
- الأبجدية 32 حرفاً: a á b d ð e é f g h i í j k l m n o ó p r s t u
  ú v x y ý þ æ ö. الحروف الخاصة: þ في أول الكلمات غالباً وð في
  وسطها وآخرها، وæ وö صوتان مستقلان، والحركات الحادة أصوات
  مختلفة لا مجرد نبر. لا حروف c وq وw وz في الكلمات الأصلية.
- الإعراب أربع حالات: رفع ونصب ومقصود وإضافة. ثلاثة أجناس: مذكر
  ومؤنث ومحايد. أداة التعريف لاحقة تلتصق بآخر الاسم، والصفة قبل
  الاسم المعرف بصيغتها الضعيفة، وضمير الملك بعد الاسم المعرف.
- حروف الجر تحكم حالات بعينها، وبعضها يفرق بين الثبات والحركة:
  الثبات بحالة المقصود والحركة إلى المكان بالنصب مع حرفي السطح
  والداخل وأشباههما. أفعال كثيرة تحكم حالات خاصة: الإعجاب
  والمساعدة والإجابة بالمقصود، الافتقار والرغبة بنصب الشخص،
  الاشتياق بالإضافة.
- الفعل: ماض قوي يتغير جذره وماض ضعيف بنهاية، وصيغة وسط منتهية
  بحرف خاص للتبادل والانعكاس، والضمير المخاطب يلتصق بالفعل في
  الأسئلة والكلام اليومي. ترتيب الجملة: الفعل المصرف ثانياً دائماً
  حتى بعد ظرف مقدم.
- register: لا صيغة احترام ضميرية منفصلة شائعة؛ التهذيب بصيغ
  الطلب والأمر المهذب، والمخاطبة المباشرة هي الأصل. تحية الوداع
  الشائعة ذات جذر مباركة استبعدت من التصميم التزاماً بالفلتر،
  واستعملت صيغ لقاء قريب نظيفة.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (is)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## IS-ERR-001 — تحية وداع حدودية الفلتر استبعدت من التصميم
- اللغة: is. الوصف: تحية الوداع الأكثر شيوعاً جذرها المباركة،
  فهي حدودية لفئة صفر دلالة دينية ولم تدخل المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منها، واستعملت صيغ
  لقاء غداً ولاحقاً واعتن بنفسك بدلاً منها.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء جذور الفئات في حظر QA
  مع اختبار سلبي حرفي. الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## IS-ERR-002 — حرف آيسلندي أصلي يشبه رمزاً صوتياً
- اللغة: is. الوصف: حرف آيسلندي أصلي في وسط الكلمات يطابق شكله
  رمزاً في الأبجدية الصوتية، ففحص حظر الرموز الصوتية العام كان
  سيصيب كل كلمة آيسلندية صحيحة.
- الدليل الحرفي: مجموعة حروف QA الآيسلندية تتضمنه حرفاً أصلياً،
  وقائمة الرموز الصوتية المحظورة تستثنيه صراحة.
- التصنيف: فحص أبجدية/تسرب.
- الحل الدائم: فرض مجموعة الحروف الآيسلندية القياسية وحدها على
  الحقول الآيسلندية، وحظر بقية الرموز الصوتية. الأثر: صفر إصابات
  كاذبة وصفر رومنة.
- حكم أمل:

## IS-ERR-003 — حس الثبات والحركة في حروف الجر
- اللغة: is. الوصف: حروف جر مكانية تحكم المقصود للثبات والنصب
  للحركة، وتسجيل حالة واحدة لها يمحو الفرق التعليمي الأهم.
- الدليل الحرفي: قيمة حالة مزدوجة مصرّحة في المخطط، وشرح الثبات
  والحركة في ملاحظة كل حرف مزدوج وفي بطاقة الخصوصية.
- التصنيف: مخطط/خصوصية لغة.
- الحل الدائم: قيمة governed_case مزدوجة موثقة بدل اختراع سجلين.
  الأثر: كل حرف مزدوج موصوف بدقة دون تضخيم العدد.
- حكم أمل:

## IS-ERR-004 — مراجعة مستقلة ثانية كاملة
- اللغة: is. الوصف: مراجع مستقل راجع السجلات المئة
  والخمسين كلها فوجد أربعة أخطاء مؤكدة: صيغتا أسلوب موسومتان
  خطأً، وشرح مصطلحي لصيغة فعل الاستطاعة، وتعميم قاعدة حرف جر
  المدن. صححت كلها في الباني لا في المخرجات، مع تحسينات أسلوبية
  في ثلاث عبارات، ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: السجلات المصححة هي أخطاء الملكية والنفي
  والاستطاعة وحرف جر المدينة، وبقية السجلات نظيفة عنده.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة is — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe (أخطاء 50، عبارات 60، حروف جر 40) بانتظار اعتماد أمل،
  بالآيسلندية القياسية وحدها.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. تحية الوداع الحدودية
  استبعدت من التصميم وموثقة في ERRORS.md. الاختبار السلبي
  والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال آيسلندي أصلي وترجمته العربية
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
    return {"id": rid, "section": section, "lang": "is", "script": "Latn",
            "register": register, "ar_meaning": ar, "en_meaning": en,
            "example_is": example, "example_ar": example_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(MISTAKES, 1):
        r = base(f"IS-MIS-{i:03d}", "mistakes", "neutral", ar, en, ex, ex_ar, note)
        r.update(wrong_is=wrong, correct_is=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in enumerate(PHRASES, 1):
        r = base(f"IS-PHR-{i:03d}", "phrases", reg, ar, en, ex, ex_ar, note)
        r.update(phrase_is=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (prep, case, ar, en, ex, ex_ar, note) in enumerate(PREPOSITIONS, 1):
        reg = "formal" if prep in ("sakir", "sökum", "samkvæmt") else "neutral"
        r = base(f"IS-PREP-{i:03d}", "prepositions", reg, ar, en, ex, ex_ar, note)
        r.update(preposition_is=prep, governed_case=case)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and len(PREPOSITIONS) == 40
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_is.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "is"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "is", "language_name": "Íslenska",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_is.py").write_bytes(builder_src)
        (folder / "qa_is.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-is.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_is.py", "qa_is.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-is.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/is: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
