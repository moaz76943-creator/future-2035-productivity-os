#!/usr/bin/env python3
"""Builder for es_419 (Latin American Spanish) mistakes/phrases/
prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id/en_GB
counts (50/60/40), awaiting Amal's approval; not claimed to be her
schema. Latin American Spanish only, Latin script (Latn).
Delta es_419: ustedes is the only second-person plural in correct
forms, examples and phrases; vosotros forms and Spain vocabulary
(coche, ordenador, móvil, zumo, patata) appear only inside
wrong_es_419 where they are the taught error, and QA checks that
mechanically with an intruder-form list (vosotros, tenéis, queréis,
podéis, coche, ordenador, móvil, zumo, patata). Latin American
vocabulary: carro, computadora, celular, jugo, papa, manejar,
boleto, departamento for a flat in many countries (regional
variation documented; the word is not uniform across the region),
qué plus noun for exclamation. In everyday speech the pretérito
dominates for a recent finished event (ya comí); the perfecto is
understood and is not an error in Spanish as a whole, so that record
is a preference record and says so. Seseo and yeísmo are documented
spoken features in the language card, with no IPA and no written
pronunciation anywhere. Contractions al and del. No voseo anywhere
in the content (documented in the card as not covered). Register:
usted formal, tú informal. The greeting/ farewell forms with a
religious root and the luck wish are excluded by design under the
filter; hasta luego is used instead. Spanish governs no nominal
case after prepositions, so governed_case carries the construction
type (preposition_simple / preposition_compound), declared here
rather than inventing case government. Run from anywhere:
python3 build_es_419.py regenerates all three es_419 deliveries.
"""
import hashlib
import json
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Yo estoy maestro.", "Yo soy maestro.", "ser_profession",
  "أنا معلم", "I am a teacher.",
  "Mi hermano es médico en esta ciudad.",
  "أخي طبيب في هذه المدينة.",
  "المهنة والهوية والمادة بفعل الكون، لا بفعل الحال والمكان."),
 ("El libro es en la mesa.", "El libro está en la mesa.", "estar_place",
  "الكتاب على الطاولة", "The book is on the table.",
  "Las llaves están en la cocina.",
  "المفاتيح في المطبخ.",
  "مكان الشيء بفعل الحال والمكان، لا بفعل الكون."),
 ("Yo soy cansado hoy.", "Yo estoy cansado hoy.", "estar_state",
  "أنا متعب اليوم", "I am tired today.",
  "Ella está contenta hoy.",
  "هي مسرورة اليوم.",
  "الحالة المؤقتة بفعل الحال، والصفة الثابتة بفعل الكون."),
 ("Para la lluvia, no salimos.", "Por la lluvia, no salimos.",
  "por_cause",
  "بسبب المطر لا نخرج", "Because of the rain, we do not go out.",
  "Llegamos tarde por el tráfico.",
  "وصلنا متأخرين بسبب الازدحام.",
  "السبب بحرف، والغرض والوجهة بحرف آخر."),
 ("La tarea es por mañana.", "La tarea es para mañana.",
  "para_deadline_recipient",
  "موعد الواجب غداً", "The homework is for tomorrow.",
  "Este libro es para mi hermano.",
  "هذا الكتاب لأخي.",
  "الموعد النهائي والمتلقي بحرف الغرض، لا بحرف السبب."),
 ("Pagué veinte dólares para el boleto.",
  "Pagué veinte dólares por el boleto.", "por_exchange_price",
  "دفعت عشرين دولاراً ثمناً للتذكرة",
  "I paid twenty dollars for the ticket.",
  "Cambié el libro viejo por uno nuevo.",
  "استبدلت الكتاب القديم بواحد جديد.",
  "الثمن والمقابل والتبادل بحرف السبب والمقابل."),
 ("Cuando era niño, fui a la escuela cada día.",
  "Cuando era niño, iba a la escuela cada día.", "imperfect_habit",
  "عندما كنت طفلاً كنت أذهب إلى المدرسة كل يوم",
  "When I was a child, I went to school every day.",
  "Antes vivía cerca del mercado y caminaba mucho.",
  "قبلاً كنت أسكن قرب السوق وأمشي كثيراً.",
  "العادة والخلفية في الماضي بالماضي المستمر، وهو المفضّل هنا، والماضي المنتهي مع تكرار داخل فترة محدودة مفهوم وليس خطأ في الإسبانية كلها."),
 ("Anoche yo veía la película completa y después dormía.",
  "Anoche vi la película completa y después dormí.",
  "preterite_completed",
  "الليلة الماضية شاهدت الفيلم كاملاً ثم نمت",
  "Last night I watched the whole film and then slept.",
  "Ayer terminé el trabajo y volví a casa temprano.",
  "أمس أنهيت العمل وعدت إلى البيت باكراً.",
  "الحدث المنتهي المحدد بالماضي البسيط، لا بالماضي المستمر."),
 ("Quiero que tú vienes mañana.", "Quiero que tú vengas mañana.",
  "subjunctive_querer_que",
  "أريد أن تأتي غداً", "I want you to come tomorrow.",
  "Quiero que ustedes lleguen temprano.",
  "أريد أن تصلوا باكراً.",
  "بعد إرادة موجهة إلى شخص آخر تأتي صيغة الاحتمال، لا صيغة الخبر."),
 ("Mañana, cuando llego a casa, te llamo.",
  "Mañana, cuando llegue a casa, te llamo.",
  "subjunctive_cuando_future",
  "غداً عندما أصل إلى البيت أتصل بك",
  "Tomorrow, when I get home, I will call you.",
  "Cuando termine la clase, salimos juntos.",
  "عندما ينتهي الدرس نخرج معاً.",
  "الحدث المستقبلي بعد أداة الزمان بصيغة الاحتمال، والحاضر المعتاد بصيغة الخبر."),
 ("Es importante que tú estudias cada día.",
  "Es importante que tú estudies cada día.",
  "subjunctive_es_importante_que",
  "من المهم أن تدرس كل يوم",
  "It is important that you study every day.",
  "Es importante que ustedes descansen bien.",
  "من المهم أن ترتاحوا جيداً.",
  "التقييم الموجه إلى شخص آخر يطلب صيغة الاحتمال بعده."),
 ("Me gusta los libros.", "Me gustan los libros.", "gustar_agreement",
  "تعجبني الكتب", "I like books.",
  "Me gustan las frutas frescas.",
  "تعجبني الفواكه الطازجة.",
  "فعل الإعجاب يتفق مع الشيء المعجب به جمعاً وإفراداً، لا مع الشخص."),
 ("Yo sé a tu hermano.", "Yo conozco a tu hermano.",
  "conocer_person_saber_fact",
  "أعرف أخاك", "I know your brother.",
  "Ella sabe la respuesta correcta.",
  "هي تعرف الإجابة الصحيحة.",
  "معرفة الأشخاص والأماكن بفعل، ومعرفة الحقائق والمهارات بفعل آخر."),
 ("Pregunto un vaso de agua, por favor.",
  "Pido un vaso de agua, por favor.",
  "pedir_request_preguntar_question",
  "أطلب كوب ماء من فضلك", "I ask for a glass of water, please.",
  "Ella pregunta dónde está la estación.",
  "هي تسأل أين المحطة.",
  "طلب الشيء بفعل، وطرح السؤال بفعل آخر."),
 ("Traigo el libro a la escuela mañana.",
  "Llevo el libro a la escuela mañana.", "llevar_away_traer_here",
  "سآخذ الكتاب إلى المدرسة غداً",
  "I will take the book to school tomorrow.",
  "¿Puedes traerme un vaso de agua aquí?",
  "هل تستطيع أن تحضر لي كوب ماء هنا؟",
  "الأخذ بعيداً عن المتكلم بفعل، والإحضار نحوه بفعل آخر."),
 ("Vengo a la escuela en autobús cada día.",
  "Voy a la escuela en autobús cada día.", "ir_away_venir_toward",
  "أذهب إلى المدرسة بالحافلة كل يوم",
  "I go to school by bus every day.",
  "Mi madre viene a casa a las seis.",
  "أمي تأتي إلى البيت في الساعة السادسة.",
  "الذهاب بعيداً عن موضع المتكلم بفعل، والمجيء نحوه بفعل آخر."),
 ("Yo levanto a las seis cada día.",
  "Yo me levanto a las seis cada día.", "reflexive_levantarse",
  "أنهض في الساعة السادسة كل يوم", "I get up at six every day.",
  "Mi hermano se levanta temprano los lunes.",
  "أخي ينهض باكراً أيام الاثنين.",
  "فعل النهوض انعكاسي ويحتاج ضميراً يعود على الفاعل."),
 ("En esta ciudad habla español.",
  "En esta ciudad se habla español.", "se_impersonal",
  "في هذه المدينة يتكلم الناس الإسبانية",
  "Spanish is spoken in this city.",
  "Aquí se venden boletos.",
  "هنا تباع التذاكر.",
  "الصيغة غير الشخصية بأداة خاصة قبل الفعل المتفق مع المفعول."),
 ("Veo mi hermano en el parque.", "Veo a mi hermano en el parque.",
  "personal_a",
  "أرى أخي في الحديقة", "I see my brother in the park.",
  "Busco a la maestra en la escuela.",
  "أبحث عن المعلمة في المدرسة.",
  "المفعول به الشخص المعرف يسبقه حرف خاص."),
 ("No tengo algo en la bolsa.", "No tengo nada en la bolsa.",
  "double_negative_nada",
  "ليس عندي شيء في الحقيبة", "I have nothing in the bag.",
  "No vi a nadie en la calle.",
  "لم أر أحداً في الشارع.",
  "بعد النفي تستعمل صيغ النفي للشيء والشخص، لا صيغ الإثبات."),
 ("Este libro es más mejor que ese.", "Este libro es mejor que ese.",
  "comparative_irregular_mejor_peor",
  "هذا الكتاب أفضل من ذلك", "This book is better than that one.",
  "Este camino es peor que el otro.",
  "هذا الطريق أسوأ من الآخر.",
  "مقارنة الجودة والسوء بصيغتين شاذتين، لا بأداة الزيادة مع الصفة."),
 ("Estoy mucho cansado.", "Estoy muy cansado.", "muy_before_adjective",
  "أنا متعب جداً", "I am very tired.",
  "La clase es muy interesante.",
  "الدرس مثير للاهتمام جداً.",
  "قبل الصفة والظرف أداة شدة، وقبل الاسم أداة كثرة تتفق معه."),
 ("Tengo muy libros en casa.", "Tengo muchos libros en casa.",
  "mucho_before_noun",
  "عندي كتب كثيرة في البيت", "I have many books at home.",
  "Hay muchas personas en el mercado.",
  "يوجد أشخاص كثيرون في السوق.",
  "أداة الكثرة قبل الاسم تتفق معه جنساً وعدداً."),
 ("¿Hay la estación cerca de aquí?",
  "¿Está la estación cerca de aquí?",
  "estar_specific_place_hay_existence",
  "هل المحطة قرب هنا؟", "Is the station near here?",
  "¿Está el mercado cerca de tu casa?",
  "هل السوق قرب بيتك؟",
  "الشيء المعرف المحدد مكانه بفعل الحال، والوجود غير المحدد بأداة الوجود."),
 ("Llegué desde hace dos días.", "Llegué hace dos días.",
  "hace_time_ago",
  "وصلت قبل يومين", "I arrived two days ago.",
  "Terminé la tarea hace una hora.",
  "أنهيت الواجب قبل ساعة.",
  "المدة المنقضية منذ الحدث بصيغة واحدة، بلا حرف ابتداء قبلها."),
 ("Trabajo aquí desde tres años.",
  "Trabajo aquí desde hace tres años.", "desde_hace_duration",
  "أعمل هنا منذ ثلاث سنوات",
  "I have worked here for three years.",
  "Estudio español desde hace seis meses.",
  "أدرس الإسبانية منذ ستة أشهر.",
  "المدة المستمرة حتى الآن بتركيب حرف الابتداء مع صيغة المدة."),
 ("Acabo llegar a casa.", "Acabo de llegar a casa.",
  "acabar_de_recent",
  "وصلت إلى البيت للتو", "I have just arrived home.",
  "Acabamos de comer en casa.",
  "أكلنا في البيت للتو.",
  "الحدث القريب جداً بفعل الإنهاء مع حرف ومصدر الفعل."),
 ("Vuelvo leer el libro.", "Vuelvo a leer el libro.",
  "volver_a_repeat_dejar_de_stop",
  "أقرأ الكتاب من جديد", "I read the book again.",
  "Dejé de tomar café por la noche.",
  "تركت شرب القهوة ليلاً.",
  "تكرار الفعل بفعل العودة مع حرف ومصدر، وترك الفعل بفعل الترك مع حرف ومصدر."),
 ("Sigo a estudiar español.", "Sigo estudiando español.",
  "seguir_gerund",
  "ما زلت أدرس الإسبانية", "I am still studying Spanish.",
  "Ella sigue trabajando en la misma oficina.",
  "هي ما زالت تعمل في المكتب نفسه.",
  "استمرار الفعل بفعل الاستمرار مع صيغة الحال، لا مع حرف ومصدر."),
 ("Voy a estudio mañana.", "Voy a estudiar mañana.",
  "ir_a_infinitive",
  "سأدرس غداً", "I am going to study tomorrow.",
  "Vamos a viajar la próxima semana.",
  "سنسافر الأسبوع المقبل.",
  "المستقبل القريب بفعل الذهاب مع حرف ومصدر الفعل."),
 ("Hay que yo estudio hoy.", "Tengo que estudiar hoy.",
  "tener_que_personal_hay_que_impersonal",
  "يجب أن أدرس اليوم", "I have to study today.",
  "Hay que llegar temprano a la escuela.",
  "يجب الوصول باكراً إلى المدرسة.",
  "الوجوب الشخصي بفعل الملكية مع حرف، والوجوب العام بأداة الوجود مع حرف ومصدر."),
 ("Yo teno dos hermanos.", "Yo tengo dos hermanos.",
  "yo_irregular_present",
  "عندي أخوان", "I have two brothers.",
  "Salgo de casa a las siete y conozco bien el camino.",
  "أخرج من البيت في الساعة السابعة وأعرف الطريق جيداً.",
  "بعض أفعال المتكلم في الحاضر شاذة الصورة ويجب حفظها كما هي."),
 ("Ayer yo tení mucho trabajo.", "Ayer yo tuve mucho trabajo.",
  "preterite_irregular_tuve_fui",
  "أمس كان عندي عمل كثير", "Yesterday I had a lot of work.",
  "Fui al mercado ayer por la tarde.",
  "ذهبت إلى السوق أمس عصراً.",
  "ماضي بعض الأفعال الشائعة شاذ الجذر، ومنه فعل الذهاب والكون بصورة واحدة."),
 ("Yo hací la tarea anoche.", "Yo hice la tarea anoche.",
  "preterite_irregular_hice_dije",
  "فعلت الواجب الليلة الماضية", "I did the homework last night.",
  "Ella me dijo la verdad.",
  "هي قالت لي الحقيقة.",
  "ماضي فعل الفعل وفعل القول شاذا الصورة في الماضي البسيط."),
 ("De niño, yo ía a la escuela a pie.",
  "De niño, yo iba a la escuela a pie.",
  "imperfect_irregular_iba_era_veia",
  "طفلاً كنت أذهب إلى المدرسة ماشياً",
  "As a child, I used to walk to school.",
  "Cuando era niño, veía a mis abuelos cada domingo.",
  "عندما كنت طفلاً كنت أرى جدي وجدتي كل يوم أحد.",
  "الماضي المستمر شاذ في أفعال قليلة مشهورة، وبقيته قياسي."),
 ("Mañana yo teneré tiempo libre.", "Mañana yo tendré tiempo libre.",
  "future_irregular_tendre",
  "غداً سيكون عندي وقت فراغ", "Tomorrow I will have free time.",
  "El próximo mes tendremos vacaciones.",
  "الشهر المقبل ستكون عندنا عطلة.",
  "مستقبل بعض الأفعال شاذ الجذر قبل لاحقة المستقبل."),
 ("Señor, habla más despacio, por favor.",
  "Señor, hable más despacio, por favor.", "usted_command_formal",
  "سيدي، تكلم ببطء أكثر من فضلك",
  "Sir, please speak more slowly.",
  "Siéntese aquí, por favor.",
  "اجلس هنا من فضلك.",
  "أمر المخاطب الرسمي بصيغة خاصة، وأمر المخاطب الودي بصيغة أخرى."),
 ("Yo le lo di ayer.", "Yo se lo di ayer.",
  "object_pronouns_le_to_se",
  "أعطيته إياه أمس", "I gave it to him yesterday.",
  "Se lo entregué a la maestra esta mañana.",
  "سلمته إلى المعلمة هذا الصباح.",
  "ضمير المفعول غير المباشر يتحول قبل ضمير المفعول المباشر، والترتيب ثابت."),
 ("Este libro es mi y ese es tu.", "Este libro es mío y ese es tuyo.",
  "possessive_stressed",
  "هذا الكتاب لي وذلك لك", "This book is mine and that one is yours.",
  "Aquella casa es suya.",
  "ذلك البيت له أو لها أو لك بصيغة رسمية.",
  "الملكية بعد فعل الكون بصيغة مشددة، وقبل الاسم بصيغة قصيرة."),
 ("La problema es difícil.", "El problema es difícil.",
  "gender_irregular_problema_mapa_mano_foto",
  "المشكلة صعبة", "The problem is difficult.",
  "El mapa y la foto están en la pared.",
  "الخريطة والصورة على الجدار.",
  "بعض الأسماء المنتهية بحرف الألف مذكرة، وبعض المختصرة مؤنثة، والجنس يحفظ مع الكلمة."),
 ("¿Como estás?", "¿Cómo estás?", "accent_question_words",
  "كيف حالك؟", "How are you?",
  "Sí, este libro es más grande que esta mesa.",
  "نعم، هذا الكتاب أكبر من هذه الطاولة.",
  "النبرة المكتوبة في أدوات السؤال وكلمات التأكيد والزيادة تغير المعنى، وغيابها في غيرها مقصود."),
 ("¿Porque no vienes hoy?", "¿Por qué no vienes hoy?",
  "por_que_question_porque_answer",
  "لماذا لا تأتي اليوم؟", "Why do you not come today?",
  "No voy porque estoy cansado.",
  "لا أذهب لأني متعب.",
  "أداة السؤال عن السبب كلمتان منبورتان، وأداة التعليل في الجواب كلمة واحدة."),
 ("No quiero té, pero café.", "No quiero té, sino café.",
  "sino_after_negation_pero_contrast",
  "لا أريد شاياً بل قهوة", "I do not want tea, but coffee.",
  "Yo también quiero ir, pero él no quiere.",
  "أنا أيضاً أريد الذهاب، لكنه لا يريد.",
  "التصحيح بعد النفي قبل عنصر بديل بأداة خاصة، والمقابلة بين جملتين كاملتين بأداة أخرى وهي مقبولة، والإضافة في الإثبات بأداة ثالثة وللنفي صورتها."),
 ("¿Vosotros tenéis tiempo hoy?", "¿Ustedes tienen tiempo hoy?",
  "latin_american_ustedes",
  "هل عندكم وقت اليوم؟", "Do you all have time today?",
  "Ustedes pueden entrar ahora.",
  "تستطيعون الدخول الآن.",
  "جمع المخاطبين في أمريكا اللاتينية بضمير واحد رسمي الصورة لكل المواقف، والصورة الأخرى مفهومة لكنها ليست المستعملة هنا."),
 ("Mi coche es nuevo.", "Mi carro es nuevo.", "latin_american_carro",
  "سيارتي جديدة", "My car is new.",
  "El carro de mi hermano es blanco.",
  "سيارة أخي بيضاء.",
  "كلمة السيارة المستعملة في أمريكا اللاتينية غير كلمة إسبانيا، والصورة الأخرى مفهومة لكنها ليست المستعملة هنا."),
 ("Mi ordenador es rápido.", "Mi computadora es rápida.",
  "latin_american_computadora",
  "حاسوبي سريع", "My computer is fast.",
  "Trabajo con la computadora en casa.",
  "أعمل بالحاسوب في البيت.",
  "كلمة الحاسوب المستعملة في أمريكا اللاتينية مؤنثة، وكلمة إسبانيا مذكرة ومفهومة لكنها ليست المستعملة هنا."),
 ("Mi móvil está en la mesa.", "Mi celular está en la mesa.",
  "latin_american_celular",
  "هاتفي المحمول على الطاولة", "My cell phone is on the table.",
  "Llamé a mi madre por el celular.",
  "اتصلت بأمي بالهاتف المحمول.",
  "كلمة الهاتف المحمول المستعملة في أمريكا اللاتينية غير كلمة إسبانيا، والصورة الأخرى مفهومة لكنها ليست المستعملة هنا."),
 ("Quiero un zumo y una patata.", "Quiero un jugo y una papa.",
  "latin_american_jugo_papa",
  "أريد عصيراً وبطاطس واحدة", "I want a juice and a potato.",
  "El jugo de naranja y las papas están en la mesa.",
  "عصير البرتقال والبطاطس على الطاولة.",
  "كلمتا العصير والبطاطس في أمريكا اللاتينية غير كلمتي إسبانيا، والصورتان الأخريان مفهومتان لكنهما ليستا المستعملتين هنا."),
 ("Conduzco al trabajo cada día.", "Manejo al trabajo cada día.",
  "latin_american_manejar_preference",
  "أقود إلى العمل كل يوم", "I drive to work every day.",
  "Ella maneja con cuidado en la ciudad.",
  "هي تقود بحذر في المدينة.",
  "فعل القيادة الغالب في أمريكا اللاتينية صورة، والصورة الأخرى مفهومة وليست خطأ في الإسبانية كلها."),
 ("Ya he comido, gracias.", "Ya comí, gracias.",
  "latin_american_preterite_preference",
  "لقد أكلت بالفعل، شكراً", "I already ate, thank you.",
  "Ya terminé la tarea esta mañana.",
  "أنهيت الواجب بالفعل هذا الصباح.",
  "في الكلام اليومي اللاتيني يغلب الماضي البسيط للحدث القريب المنتهي، والصورة المركبة مفهومة وليست خطأ في الإسبانية كلها."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("¡Hola!", "greeting", "neutral", "مرحباً", "Hello!",
  "¡Hola! Buenos días a todos.", "مرحباً، صباح الخير للجميع.",
  "تحية عامة في كل وقت."),
 ("Buenos días.", "greeting", "neutral", "صباح الخير", "Good morning.",
  "Buenos días, señora. ¿Cómo está usted?",
  "صباح الخير سيدتي، كيف حالك؟",
  "تحية الصباح حتى الظهر تقريباً."),
 ("Buenas tardes.", "greeting", "neutral", "مساء الخير بعد الظهر",
  "Good afternoon.",
  "Buenas tardes a todos.", "مساء الخير للجميع.",
  "تحية ما بعد الظهر حتى المساء."),
 ("Buenas noches.", "greeting", "neutral", "مساء الخير ليلاً",
  "Good evening.",
  "Buenas noches, hasta mañana.", "مساء الخير، إلى الغد.",
  "تحية الليل وعند الوداع ليلاً أيضاً."),
 ("¿Cómo está usted?", "greeting", "formal",
  "كيف حالك بصيغة رسمية", "How are you? (formal)",
  "¿Cómo está usted hoy, señor?", "كيف حالك اليوم سيدي؟",
  "ضمير المخاطب الرسمي مع فعل الحال."),
 ("¿Cómo estás?", "greeting", "informal",
  "كيف حالك بصيغة ودية", "How are you? (informal)",
  "¡Hola! ¿Cómo estás hoy?", "مرحباً، كيف حالك اليوم؟",
  "صيغة المخاطب الودي للأصدقاء والأسرة."),
 ("Muy bien, gracias.", "greeting", "neutral",
  "بخير جداً، شكراً", "Very well, thank you.",
  "Muy bien, gracias. ¿Y usted?", "بخير جداً، شكراً. وأنت؟",
  "جواب مهذب عن سؤال الحال مع رد السؤال رسمياً."),
 ("¿Y tú?", "greeting", "informal", "وأنت؟", "And you?",
  "Yo estoy bien, ¿y tú?", "أنا بخير، وأنت؟",
  "رد السؤال على المخاطب الودي."),
 ("Hasta luego.", "farewell", "neutral", "إلى اللقاء", "See you later.",
  "Hasta luego, nos vemos mañana.", "إلى اللقاء، نلتقي غداً.",
  "وداع عام يستعمل في كل وقت."),
 ("Hasta mañana.", "farewell", "neutral", "إلى الغد",
  "See you tomorrow.",
  "Hasta mañana en la escuela.", "إلى الغد في المدرسة.",
  "وداع عند لقاء متوقع في اليوم التالي."),
 ("Nos vemos pronto.", "farewell", "informal", "نلتقي قريباً",
  "See you soon.",
  "Nos vemos pronto en el parque.", "نلتقي قريباً في الحديقة.",
  "وداع ودي عند لقاء قريب متوقع."),
 ("Cuídate mucho.", "farewell", "informal", "اعتن بنفسك جيداً",
  "Take good care of yourself.",
  "Cuídate mucho en el viaje.", "اعتن بنفسك جيداً في الرحلة.",
  "وداع ودي بصيغة أمر انعكاسية."),
 ("Que tenga un buen día.", "farewell", "formal",
  "أتمنى لك يوماً طيباً", "Have a nice day. (formal)",
  "Gracias por su ayuda. Que tenga un buen día.",
  "شكراً على مساعدتك. أتمنى لك يوماً طيباً.",
  "تمني مهذب للمخاطب الرسمي بصيغة الاحتمال."),
 ("Me llamo Saleem.", "introduction", "neutral", "اسمي سليم",
  "My name is Saleem.",
  "Me llamo Saleem y soy de Amán.", "اسمي سليم وأنا من عمان.",
  "التعريف بالنفس بفعل انعكاسي حرفياً معناه أنادي نفسي."),
 ("Mucho gusto.", "introduction", "neutral", "سعيد بلقائك",
  "Nice to meet you.",
  "Mucho gusto, soy Saleem.", "سعيد بلقائك، أنا سليم.",
  "رد قصير عند التعارف الأول."),
 ("Encantado de conocerlo.", "introduction", "formal",
  "سعيد بمعرفتك بصيغة رسمية", "Pleased to meet you. (formal)",
  "Encantado de conocerlo, señor.", "سعيد بمعرفتك سيدي.",
  "صيغة المتكلم المذكر والمخاطب الرسمي المذكر."),
 ("¿De dónde es usted?", "introduction", "formal",
  "من أين أنت بصيغة رسمية", "Where are you from? (formal)",
  "¿De dónde es usted, señora?", "من أين أنت سيدتي؟",
  "سؤال الأصل بفعل الكون والمخاطب الرسمي."),
 ("Soy de Amán.", "introduction", "neutral", "أنا من عمان",
  "I am from Amman.",
  "Soy de Amán, una ciudad grande.", "أنا من عمان، وهي مدينة كبيرة.",
  "الأصل بفعل الكون مع حرف الابتداء."),
 ("¿A qué se dedica?", "introduction", "formal",
  "ما عملك بصيغة رسمية", "What do you do for work? (formal)",
  "¿A qué se dedica usted ahora?", "ما عملك الآن؟",
  "سؤال المهنة المهذب بصيغة انعكاسية."),
 ("Muchas gracias.", "thanks", "neutral", "شكراً جزيلاً",
  "Thank you very much.",
  "Muchas gracias por todo.", "شكراً جزيلاً على كل شيء.",
  "شكر مضاعف، وسببه يذكر بعده بحرف المقابل."),
 ("De nada.", "thanks", "neutral", "عفواً", "You are welcome.",
  "De nada, fue un placer.", "عفواً، كان ذلك من دواعي سروري.",
  "رد الشكر الشائع القصير."),
 ("Perdón.", "apology", "neutral", "آسف", "Sorry.",
  "Perdón, llegué tarde hoy.", "آسف، وصلت متأخراً اليوم.",
  "اعتذار قصير ولفت انتباه مهذب."),
 ("Lo siento mucho.", "apology", "neutral", "أنا آسف جداً",
  "I am very sorry.",
  "Lo siento mucho, fue mi error.", "أنا آسف جداً، كان ذلك خطئي.",
  "اعتذار أقوى عن خطأ واضح."),
 ("Disculpe.", "politeness", "formal", "عفواً بصيغة رسمية",
  "Excuse me. (formal)",
  "Disculpe, ¿dónde está la estación?", "عفواً، أين المحطة؟",
  "لفت انتباه المخاطب الرسمي قبل السؤال."),
 ("Con permiso.", "politeness", "neutral", "اسمح لي",
  "Excuse me, may I pass?",
  "Con permiso, necesito pasar.", "اسمح لي، أحتاج إلى المرور.",
  "طلب الإذن بالمرور بين الناس."),
 ("Por favor.", "politeness", "neutral", "من فضلك", "Please.",
  "Un vaso de agua, por favor.", "كوب ماء من فضلك.",
  "أداة الطلب المهذب في أول الكلام أو آخره."),
 ("Pase, por favor.", "politeness", "formal", "تفضل بالدخول",
  "Please come in. (formal)",
  "Pase, por favor, la puerta está abierta.",
  "تفضل بالدخول، الباب مفتوح.",
  "دعوة المخاطب الرسمي إلى الدخول."),
 ("¿Puede ayudarme?", "request", "formal",
  "هل تستطيع مساعدتي بصيغة رسمية", "Can you help me? (formal)",
  "¿Puede ayudarme con esta bolsa, por favor?",
  "هل تستطيع مساعدتي في حمل هذه الحقيبة من فضلك؟",
  "طلب المساعدة من المخاطب الرسمي."),
 ("¿Puedes ayudarme?", "request", "informal",
  "هل تستطيع مساعدتي بصيغة ودية", "Can you help me? (informal)",
  "¿Puedes ayudarme con la tarea?",
  "هل تستطيع مساعدتي في الواجب؟",
  "طلب المساعدة من المخاطب الودي."),
 ("¿Quieres un vaso de agua?", "request", "informal",
  "هل تريد كوب ماء؟", "Do you want a glass of water?",
  "¿Quieres un vaso de agua fría?", "هل تريد كوب ماء بارد؟",
  "عرض ودي بسيط."),
 ("Espera un momento.", "request", "informal", "انتظر لحظة",
  "Wait a moment.",
  "Espera un momento, por favor.", "انتظر لحظة من فضلك.",
  "أمر ودي مهذب بأداة الطلب."),
 ("¿Dónde está el baño?", "question", "neutral", "أين الحمام؟",
  "Where is the bathroom?",
  "Disculpe, ¿dónde está el baño?", "عفواً، أين الحمام؟",
  "سؤال مكان شيء محدد بفعل الحال."),
 ("No entiendo.", "language", "neutral", "لا أفهم",
  "I do not understand.",
  "No entiendo esta palabra.", "لا أفهم هذه الكلمة.",
  "إعلان عدم الفهم بلا ضمير فاعل ظاهر."),
 ("¿Puede repetir, por favor?", "language", "formal",
  "هل تستطيع التكرار من فضلك؟", "Can you repeat, please? (formal)",
  "¿Puede repetir la pregunta, por favor?",
  "هل تستطيع تكرار السؤال من فضلك؟",
  "طلب تكرار مهذب من المخاطب الرسمي."),
 ("¿Cuánto cuesta esto?", "shopping", "neutral", "كم سعر هذا؟",
  "How much does this cost?",
  "¿Cuánto cuesta el boleto de autobús?",
  "كم سعر تذكرة الحافلة؟",
  "سؤال السعر بأداة منبورة وفعل الكلفة، وكلمة التذكرة لاتينية الاستعمال."),
 ("Es muy caro.", "shopping", "neutral", "إنه غالٍ جداً",
  "It is very expensive.",
  "Es muy caro para mí.", "إنه غالٍ جداً عليّ.",
  "وصف السعر المرتفع بأداة الشدة."),
 ("¿Tiene algo más barato?", "shopping", "formal",
  "هل عندك شيء أرخص؟", "Do you have something cheaper? (formal)",
  "¿Tiene algo más barato en la tienda?",
  "هل عندك شيء أرخص في المتجر؟",
  "سؤال البائع الرسمي عن بديل أرخص."),
 ("Quiero esto, por favor.", "shopping", "neutral",
  "أريد هذا من فضلك", "I want this, please.",
  "Quiero esto, por favor. ¿Cuánto es?",
  "أريد هذا من فضلك. كم سعره؟",
  "إرادة شراء شيء قريب بأداة إشارة."),
 ("¿Aceptan tarjeta?", "shopping", "neutral", "هل تقبلون البطاقة؟",
  "Do you accept card?",
  "¿Aceptan tarjeta o solo efectivo?",
  "هل تقبلون البطاقة أم النقد فقط؟",
  "سؤال طريقة الدفع بصيغة جمع المخاطبين."),
 ("¿Cómo llego a la estación?", "directions", "neutral",
  "كيف أصل إلى المحطة؟", "How do I get to the station?",
  "¿Cómo llego a la estación desde aquí?",
  "كيف أصل إلى المحطة من هنا؟",
  "سؤال الطريق بفعل الوصول وحرف الاتجاه."),
 ("Siga derecho.", "directions", "formal", "امض مستقيماً",
  "Go straight. (formal)",
  "Siga derecho hasta la esquina.", "امض مستقيماً حتى الزاوية.",
  "اتجاه مستقيم شائع في أمريكا اللاتينية بصيغة رسمية."),
 ("Doble a la izquierda.", "directions", "formal", "انعطف يساراً",
  "Turn left. (formal)",
  "Doble a la izquierda en la próxima calle.",
  "انعطف يساراً في الشارع التالي.",
  "فعل الانعطاف الشائع في أمريكا اللاتينية."),
 ("Doble a la derecha.", "directions", "formal", "انعطف يميناً",
  "Turn right. (formal)",
  "Doble a la derecha después del puente.",
  "انعطف يميناً بعد الجسر.",
  "اتجاه اليمين، وفي المثال انكماش حرف مع أداة التعريف."),
 ("Está cerca de aquí.", "directions", "neutral", "إنه قرب هنا",
  "It is near here.",
  "El mercado está cerca de aquí.", "السوق قرب هنا.",
  "قرب المكان بتركيب حرفي مركب."),
 ("Está lejos de aquí.", "directions", "neutral", "إنه بعيد من هنا",
  "It is far from here.",
  "La estación está lejos de aquí.", "المحطة بعيدة من هنا.",
  "بعد المكان بتركيب حرفي مركب."),
 ("¿Qué hora es?", "time", "neutral", "كم الساعة؟",
  "What time is it?",
  "¿Qué hora es ahora?", "كم الساعة الآن؟",
  "سؤال الوقت بأداة منبورة وفعل الكون."),
 ("Son las tres.", "time", "neutral", "الساعة الثالثة",
  "It is three o'clock.",
  "Son las tres de la tarde.", "الساعة الثالثة بعد الظهر.",
  "ذكر الساعة بصيغة الجمع إلا الواحدة."),
 ("¿A qué hora empieza?", "time", "neutral", "في أي ساعة يبدأ؟",
  "At what time does it start?",
  "¿A qué hora empieza la clase?", "في أي ساعة يبدأ الدرس؟",
  "سؤال موعد البدء بحرف الاتجاه وأداة الساعة."),
 ("Sin embargo", "discourse", "neutral", "مع ذلك", "However",
  "Sin embargo, el precio es alto.", "مع ذلك، السعر مرتفع.",
  "رابط يعارض ما قبله بلطف."),
 ("Además", "discourse", "neutral", "علاوة على ذلك",
  "Besides / Moreover",
  "Además, el lugar es tranquilo.", "علاوة على ذلك، المكان هادئ.",
  "رابط يضيف معلومة جديدة."),
 ("Por eso", "discourse", "neutral", "لذلك", "That is why",
  "Por eso estudio cada día.", "لذلك أدرس كل يوم.",
  "رابط يبين نتيجة ما قبله."),
 ("Es decir", "discourse", "neutral", "أي بمعنى آخر",
  "That is to say",
  "Es decir, empezamos mañana.", "أي أننا نبدأ غداً.",
  "رابط يوضح المعنى بصورة أخرى."),
 ("Por ejemplo", "discourse", "neutral", "على سبيل المثال",
  "For example",
  "Por ejemplo, el lunes trabajo en casa.",
  "على سبيل المثال، يوم الاثنين أعمل في البيت.",
  "رابط يقدم مثالاً على ما قبله."),
 ("Al final", "discourse", "neutral", "في النهاية", "In the end",
  "Al final, todo salió bien.", "في النهاية، سار كل شيء جيداً.",
  "رابط ختامي، وفيه انكماش حرف مع أداة التعريف."),
 ("Mientras tanto", "discourse", "neutral", "في أثناء ذلك",
  "Meanwhile",
  "Mientras tanto, preparo la comida.", "في أثناء ذلك، أعد الطعام.",
  "رابط يبين حدثاً موازياً في الزمن."),
 ("De repente", "discourse", "neutral", "فجأة", "Suddenly",
  "De repente, empezó a llover.", "فجأة، بدأ المطر ينزل.",
  "رابط يبين حدثاً مفاجئاً غير متوقع."),
 ("Poco a poco", "discourse", "neutral", "شيئاً فشيئاً",
  "Little by little",
  "Poco a poco aprendo español.", "شيئاً فشيئاً أتعلم الإسبانية.",
  "رابط يبين التدرج البطيء."),
 ("De vez en cuando", "discourse", "neutral", "من حين إلى آخر",
  "From time to time",
  "De vez en cuando visito a mis abuelos.",
  "من حين إلى آخر أزور جدي وجدتي.",
  "رابط يبين تكراراً متباعداً."),
 ("¡Qué día tan bonito!", "exclamation", "neutral",
  "يا له من يوم جميل", "What a beautiful day!",
  "¡Qué día tan bonito para caminar!",
  "يا له من يوم جميل للمشي!",
  "تعجب بأداة منبورة قبل الاسم مع صفة مشددة."),
 ("No se preocupe.", "response", "formal", "لا تقلق بصيغة رسمية",
  "Do not worry. (formal)",
  "No se preocupe, todo está bien.", "لا تقلق، كل شيء بخير.",
  "طمأنة المخاطب الرسمي بصيغة نهي انعكاسية."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("a", "preposition_simple", "إلى", "to",
  "Voy a la escuela en carro.", "أذهب إلى المدرسة بالسيارة.",
  "حرف الاتجاه والهدف، وينكمش مع أداة التعريف المذكرة في صورة واحدة."),
 ("ante", "preposition_simple", "أمام / بحضور", "before / in front of",
  "Habló ante la clase con calma.", "تكلم أمام الفصل بهدوء.",
  "حرف رسمي للمثول والحضور."),
 ("bajo", "preposition_simple", "تحت", "under",
  "El gato duerme bajo la mesa.", "القط ينام تحت الطاولة.",
  "حرف الأسفل المباشر."),
 ("con", "preposition_simple", "مع / بواسطة", "with",
  "Viajo con mi familia.", "أسافر مع أسرتي.",
  "حرف المصاحبة والأداة."),
 ("contra", "preposition_simple", "ضد / ملاصقاً", "against",
  "La bicicleta está contra la pared.", "الدراجة ملاصقة للجدار.",
  "حرف المقابلة والالتصاق والضدية بحسب السياق."),
 ("de", "preposition_simple", "من / لـ", "of / from",
  "El libro de mi hermano está aquí.", "كتاب أخي هنا.",
  "حرف الملكية والمصدر والمادة، وينكمش مع أداة التعريف المذكرة في صورة واحدة."),
 ("desde", "preposition_simple", "منذ / من", "since / from",
  "Trabajo desde casa los viernes.", "أعمل من البيت أيام الجمعة.",
  "حرف ابتداء المكان أو الزمان."),
 ("durante", "preposition_simple", "خلال", "during",
  "Durante la clase tomo notas.", "خلال الدرس أدون ملاحظات.",
  "حرف مدة الحدث."),
 ("en", "preposition_simple", "في / على", "in / on / at",
  "Vivo en una ciudad grande.", "أسكن في مدينة كبيرة.",
  "حرف المكان الثابت والزمان غير المحدد بساعة."),
 ("entre", "preposition_simple", "بين", "between",
  "La tienda está entre la escuela y el mercado.",
  "المتجر بين المدرسة والسوق.",
  "حرف البينية بين شيئين."),
 ("hacia", "preposition_simple", "نحو", "toward",
  "Caminamos hacia el parque.", "نمشي نحو الحديقة.",
  "حرف الاتجاه العام غير الوصول."),
 ("hasta", "preposition_simple", "حتى", "until / up to",
  "Trabajo hasta las cinco.", "أعمل حتى الساعة الخامسة.",
  "حرف انتهاء الزمان أو المكان."),
 ("mediante", "preposition_simple", "بواسطة", "by means of",
  "Aprendí mediante la práctica diaria.",
  "تعلمت بواسطة الممارسة اليومية.",
  "حرف وسيلة رسمي."),
 ("para", "preposition_simple", "لأجل / إلى", "for",
  "Este regalo es para mi madre.", "هذه الهدية لأمي.",
  "حرف الغرض والمتلقي والموعد."),
 ("por", "preposition_simple", "بسبب / عبر / مقابل",
  "because of / through / for",
  "Camino por el parque cada mañana.", "أمشي عبر الحديقة كل صباح.",
  "حرف السبب والمرور والمقابل بحسب السياق."),
 ("según", "preposition_simple", "وفقاً لـ", "according to",
  "Según la maestra, la clase empieza temprano.",
  "وفقاً للمعلمة، يبدأ الدرس باكراً.",
  "حرف النقل عن مصدر أو رأي."),
 ("sin", "preposition_simple", "بدون", "without",
  "Salí sin mi celular.", "خرجت بدون هاتفي المحمول.",
  "حرف الخلو والغياب."),
 ("sobre", "preposition_simple", "فوق / عن", "on / about",
  "El libro está sobre la mesa.", "الكتاب فوق الطاولة.",
  "حرف العلو والموضوع بحسب السياق."),
 ("tras", "preposition_simple", "بعد / خلف", "after / behind",
  "Tras la clase, volvemos a casa.", "بعد الدرس نعود إلى البيت.",
  "حرف رسمي للترتيب الزماني أو المكاني."),
 ("acerca de", "preposition_compound", "عن / حول", "about",
  "Hablamos acerca de la ciudad.", "نتكلم عن المدينة.",
  "تركيب حرفي للموضوع."),
 ("a causa de", "preposition_compound", "بسبب", "because of",
  "No salimos a causa de la lluvia.", "لا نخرج بسبب المطر.",
  "تركيب حرفي صريح للسبب."),
 ("a favor de", "preposition_compound", "لصالح", "in favor of",
  "Estoy a favor de la idea.", "أنا لصالح الفكرة.",
  "تركيب حرفي للتأييد."),
 ("a pesar de", "preposition_compound", "رغم", "in spite of",
  "Salimos a pesar de la lluvia.", "خرجنا رغم المطر.",
  "تركيب حرفي للمقابلة والتنازل."),
 ("a través de", "preposition_compound", "عبر / من خلال", "through",
  "Miré a través de la ventana.", "نظرت من خلال النافذة.",
  "تركيب حرفي للعبور والوساطة."),
 ("al lado de", "preposition_compound", "بجانب", "beside",
  "La tienda está al lado de la escuela.", "المتجر بجانب المدرسة.",
  "تركيب حرفي للجانب، وأوله انكماش حرف مع أداة التعريف."),
 ("antes de", "preposition_compound", "قبل", "before",
  "Como antes de salir de casa.", "آكل قبل الخروج من البيت.",
  "تركيب حرفي للتقدم، ويليه مصدر عند اتحاد الفاعل."),
 ("cerca de", "preposition_compound", "قرب", "near",
  "Vivo en un departamento cerca de la escuela.",
  "أسكن في شقة قرب المدرسة.",
  "تركيب حرفي للقرب، وكلمة الشقة في المثال شائعة في بلدان كثيرة وتختلف بحسب البلد."),
 ("debajo de", "preposition_compound", "تحت", "under",
  "El gato está debajo de la mesa.", "القط تحت الطاولة.",
  "تركيب حرفي للأسفل."),
 ("delante de", "preposition_compound", "أمام", "in front of",
  "El carro está delante de la casa.", "السيارة أمام البيت.",
  "تركيب حرفي للأمام."),
 ("dentro de", "preposition_compound", "داخل", "inside",
  "El libro está dentro de la bolsa.", "الكتاب داخل الحقيبة.",
  "تركيب حرفي للداخل."),
 ("después de", "preposition_compound", "بعد", "after",
  "Después de la clase, estudio en casa.",
  "بعد الدرس أدرس في البيت.",
  "تركيب حرفي للتأخر الزماني أو المكاني."),
 ("detrás de", "preposition_compound", "خلف", "behind",
  "El parque está detrás de la escuela.", "الحديقة خلف المدرسة.",
  "تركيب حرفي للخلف."),
 ("encima de", "preposition_compound", "فوق", "on top of",
  "La computadora está encima de la mesa.", "الحاسوب فوق الطاولة.",
  "تركيب حرفي للعلو المباشر."),
 ("enfrente de", "preposition_compound", "مقابل",
  "opposite / in front of",
  "La farmacia está enfrente de la escuela.",
  "الصيدلية مقابل المدرسة.",
  "تركيب حرفي للمقابلة المكانية."),
 ("frente a", "preposition_compound", "مقابل", "facing",
  "La tienda está frente a la plaza.", "المتجر مقابل الساحة.",
  "تركيب حرفي للمقابلة والمواجهة."),
 ("fuera de", "preposition_compound", "خارج", "outside",
  "Los niños juegan fuera de la casa.", "الأطفال يلعبون خارج البيت.",
  "تركيب حرفي للخارج."),
 ("junto a", "preposition_compound", "بجانب", "next to",
  "La silla está junto a la ventana.", "الكرسي بجانب النافذة.",
  "تركيب حرفي للملاصقة الجانبية."),
 ("lejos de", "preposition_compound", "بعيداً عن", "far from",
  "Mi casa está lejos de la escuela.", "بيتي بعيد عن المدرسة.",
  "تركيب حرفي للبعد."),
 ("por medio de", "preposition_compound", "بواسطة", "by means of",
  "Envié la foto por medio de la computadora.",
  "أرسلت الصورة بواسطة الحاسوب.",
  "تركيب حرفي للوسيلة."),
 ("rumbo a", "preposition_compound", "في الطريق إلى", "heading to",
  "Salimos rumbo a la ciudad temprano.",
  "خرجنا في الطريق إلى المدينة باكراً.",
  "تركيب حرفي لاتجاه السفر."),
]

SCHEMA = """# Schema v1 — es_419 mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id/en_GB
counts (mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for es_419: Latin American Spanish, Latin script (Latn).
ustedes is the only second-person plural in correct forms, examples
and phrases; vosotros forms (vosotros, tenéis, queréis, podéis) and
Spain vocabulary (coche, ordenador, móvil, zumo, patata) appear only
inside wrong_es_419 where they are the taught error, and QA checks
that mechanically with an intruder-form list. Latin American
vocabulary: carro, computadora, celular, jugo, papa, manejar,
boleto, departamento for a flat in many countries (regional
variation documented: the word is not uniform across the region),
qué plus noun for exclamation. In everyday speech the pretérito
dominates for a recent finished event (ya comí); the perfecto is
understood and is not an error in Spanish as a whole, so that record
is a preference record and says so. Seseo and yeísmo are documented
spoken features in the language card, with no IPA and no written
pronunciation. Contractions al and del. No voseo in the content
(documented in the card as not covered). Register: usted formal,
tú informal. The greeting/farewell forms with a religious root and
the luck wish are excluded by design under the filter; hasta luego
is used instead. Preposition delta: Spanish governs no nominal
case, so `governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _es_419 suffix.

Common fields (every record): `id` sequential unique
(ES419-MIS/ES419-PHR/ES419-PREP), `section`, `lang` = "es_419",
`script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_es_419` (original),
`example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_es_419`, `correct_es_419`, `error_type`.
- phrases adds: `phrase_es_419`, `category`.
- prepositions adds: `preposition_es_419`, `governed_case` (construction).

Arabic fields contain Arabic script only. Spanish fields contain
standard Spanish letters only (a-z, áéíóúüñ, ¡¿; no Arabic, no IPA).
Frequency is editorial judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية الإسبانية اللاتينية الأمريكية — es_419

- التعريف: إسبانية أمريكا اللاتينية، خط Latn. صورة محايدة واسعة
  الانتشار في هذا التسليم، والتباين الإقليمي داخل أمريكا اللاتينية
  غير مغطى كلياً.
- جمع المخاطبين بصيغة واحدة دائماً: ustedes للرسمي والودي معاً،
  وصيغ vosotros لا تظهر إلا في حقل الخطأ حيث هي الخطأ المدرّس،
  وQA يفحص ذلك آلياً بقائمة أشكال دخيلة. المفرد المخاطب: usted
  رسمي وtú ودي.
- مفردات لاتينية: carro للسيارة، computadora للحاسوب، celular
  للهاتف المحمول، jugo للعصير، papa للبطاطس، manejar للقيادة،
  boleto للتذكرة، departamento للشقة في بلدان كثيرة مع تباين
  إقليمي موثق فالكلمة ليست موحدة في المنطقة كلها. كلمات إسبانيا
  المقابلة تظهر فقط في حقل الخطأ.
- الماضي البسيط هو الغالب في الكلام اليومي لحدث منتهٍ قريب،
  والصورة المركبة مفهومة وليست خطأ في الإسبانية كلها، وسجلها
  سجل تفضيل يصرح بذلك.
- سمتان منطوقتان موثقتان بلا نطق مكتوب: seseo حيث ينطق حرفا
  الصفير صوتاً واحداً، وyeísmo حيث يقترب نطق حرفين من صوت واحد
  في بلدان كثيرة. لا IPA ولا رومنة في أي ملف.
- انكماشا al وdel: حرف الاتجاه وحرف الملكية يندمجان مع أداة
  التعريف المذكرة في كلمة واحدة.
- صيغ voseo غير مستعملة في هذا المحتوى وغير مغطاة، رغم انتشارها
  في بلدان لاتينية عدة.
- التعجب بأداة منبورة قبل الاسم: qué مع اسم وصفة مشددة.
- التحية والوداع ذوا الجذر الديني وتمني الحظ استبعدت من التصميم
  واستعمل الوداع المحايد hasta luego.
- حروف الجر لا تحكم حالة اسمية، فحقل الحالة يحمل نوع التركيب
  مصرّحاً في المخطط: بسيطة ومركبة.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (es_419)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## ES419-ERR-001 — وداع وتمنٍّ حدوديا الفلتر استبعدا من التصميم
- اللغة: es_419. الوصف: الوداع الشائع adiós وتمني ojalá وعبارة
  buena suerte تحمل دلالات حدودية للفلتر، فلم تدخل المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منها، واستعمل
  hasta luego وداعاً محايداً، وجذورها في حظر QA باختبار سلبي.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء الجذور في حظر QA.
  الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## ES419-ERR-002 — صيغ إسبانيا لا تظهر إلا في حقل الخطأ
- اللغة: es_419. الوصف: صيغ vosotros ومفردات coche وordenador
  وmóvil وzumo وpatata لو تسربت إلى الصيغ الصحيحة أو الأمثلة
  لأفسدت دلتا اللاتينية.
- الدليل الحرفي: سجلات الدلتا السبعة تضعها في wrong_es_419 فقط،
  وQA يفحص قائمة الأشكال الدخيلة خارج ذلك الحقل باختبار سلبي
  لكل شكل وصفر إصابات على الصور اللاتينية البريئة.
- التصنيف: خصوصية لغة/فحص آلي.
- الحل الدائم: فحص دخيل آلي في QA لا يعتمد على المراجعة البصرية.
- حكم أمل:

## ES419-ERR-003 — سجلا تفضيل لا خطأ مطلق
- اللغة: es_419. الوصف: الماضي المركب وفعل القيادة البديل
  مفهومان وليسا خطأ في الإسبانية كلها، فتقديمهما خطأ مطلقاً
  كان سيزيف الحكم.
- الدليل الحرفي: سجلا ya comí وmanejar يصرحان في ملاحظتهما أن
  الصورة الأخرى مفهومة وليست خطأ في الإسبانية كلها.
- التصنيف: خصوصية لغة.
- الحل الدائم: وسم سجلات التفضيل وتصريح حدودها في الملاحظة.
- حكم أمل:

## ES419-ERR-004 — لا حكم حالة لحروف الجر
- اللغة: es_419. الوصف: لا توجد حالة اسمية تحكمها حروف الجر،
  فاختراع قيم حالة كان سيزيف بنية اللغة.
- الدليل الحرفي: سجلات القسم الأربعون بأنواع تركيب مصرّحة:
  بسيطة 19 ومركبة 21، والدلتا موثقة في المخطط والبطاقة.
- التصنيف: مخطط/خصوصية لغة.
- الحل الدائم: تسجيل نوع التركيب بدل الحالة المخترعة، مع فحص
  آلي لقيمه وبنية كل نوع ووجود الصيغة في مثالها.
- حكم أمل:

## ES419-ERR-005 — تباين إقليمي ونطق غير مغطيين كلياً
- اللغة: es_419. الوصف: كلمة الشقة departamento شائعة في بلدان
  كثيرة لا كلها، وصيغ voseo منتشرة وغير مستعملة هنا، وسمتا
  seseo وyeísmo منطوقتان لا تكتبان.
- الدليل الحرفي: التصريح في البطاقة والمخطط وملاحظة سجل حرف
  القرب، وصفر نطق مكتوب في المحتوى كله.
- التصنيف: حدود تغطية UNKNOWN.
- الحل الدائم: توثيق الحدود بدل ادعاء تغطية المنطقة كلها.
- حكم أمل:

## ES419-ERR-006 — أخطاء المراجعة المستقلة (Dual-Pass)
- اللغة: es_419. الوصف: مراجع مستقل راجع الـ150 كلها فوجد
  5 أخطاء مؤكدة: صيغة مقابلة بجملة كاملة قُدّمت خطأً وهي
  مقبولة، وترجمة مساعدة الحقيبة، واسم منقوص بلا تنوين كسر،
  وجنس القط في مثالين. و6 مشكوك فيها عولجت بتصريح تفضيل
  وصيغة خطأ أنظف وصورة اسم مدينة مفضّلة.
- الدليل الحرفي: معرّفات ES419-MIS-043 وES419-PHR-028
  وES419-PHR-036 وES419-PREP-003 وES419-PREP-028 قبل الإصلاح.
- التصنيف: خطأ مؤكد في المحتوى والترجمة العربية.
- الحل الدائم: إصلاح في الباني لا في المخرجات، وإعادة بناء
  وQA حتى صفر.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة es_419 — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد اللغات
  السابقة (أخطاء 50، عبارات 60، حروف جر 40) بانتظار اعتماد أمل،
  بالإسبانية اللاتينية الأمريكية وحدها. دلتا موثقة: ustedes جمعاً
  وحيداً للمخاطبين وصيغ إسبانيا في حقل الخطأ فقط بفحص دخيل آلي،
  مفردات لاتينية، ماضٍ بسيط غالب لحدث قريب مع تصريح أن المركب
  مفهوم، سمتا نطق موثقتان بلا نطق مكتوب، انكماشان، لا voseo،
  ولا حكم حالة بل نوع تركيب مصرّح في حقل الحالة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة. توزيع register في العبارات:
  {reg_counts}. الأخطاء وحروف الجر neutral.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الوداع والتمني الحدوديان
  استبعدا من التصميم وموثقان في ERRORS.md. الاختبار السلبي
  والبراءة وفحص الأشكال الدخيلة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال إسباني أصلي وترجمته العربية
  وملاحظة، native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، التباين الإقليمي داخل
  أمريكا اللاتينية غير مغطى كلياً، voseo غير مستعمل، الشيوع حكم
  تحريري بلا إحصاء، اعتماد المخطط معلق عند أمل. QA الآلي يثبت
  الشكل والفلتر والأعداد والمعرفات لا الصحة الدلالية الكاملة.

## بصمات SHA-256 (كل ملفات التسليم عدا هذا التقرير نفسه)
| الملف | الحجم بالبايت | SHA-256 |
|---|---:|---|
{rows}

بصمة REPORT.md نفسه تحسب خارجياً بعد التوليد وتذكر في تقرير التسليم،
لأن الملف لا يستطيع تضمين بصمته الذاتية.
"""


def base(rid, section, register, ar, en, example, example_ar, note):
    return {"id": rid, "section": section, "lang": "es_419",
            "script": "Latn", "register": register, "ar_meaning": ar,
            "en_meaning": en, "example_es_419": example,
            "example_ar": example_ar, "note_ar": note,
            "native_reviewed": False, "proprietary_safe": True,
            "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in \
            enumerate(MISTAKES, 1):
        r = base(f"ES419-MIS-{i:03d}", "mistakes", "neutral", ar, en,
                 ex, ex_ar, note)
        r.update(wrong_es_419=wrong, correct_es_419=correct,
                 error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in \
            enumerate(PHRASES, 1):
        r = base(f"ES419-PHR-{i:03d}", "phrases", reg, ar, en, ex,
                 ex_ar, note)
        r.update(phrase_es_419=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in \
            enumerate(PREPOSITIONS, 1):
        r = base(f"ES419-PREP-{i:03d}", "prepositions", "neutral",
                 ar, en, ex, ex_ar, note)
        r.update(preposition_es_419=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and \
        len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    reg = Counter(p[2] for p in PHRASES)
    reg_counts = (f"neutral {reg['neutral']}، formal {reg['formal']}، "
                  f"informal {reg['informal']}")
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_es_419.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "es_419"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "es_419",
                   "language_name": "Latin American Spanish",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_es_419.py").write_bytes(builder_src)
        (folder / "qa_es_419.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-es_419.md").write_text(
            CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_es_419.py",
                     "qa_es_419.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-es_419.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               reg_counts=reg_counts,
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/es_419: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
