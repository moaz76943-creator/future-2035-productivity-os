#!/usr/bin/env python3
"""Builder for gl (Galician, Galego) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu counts (50/60/40),
awaiting Amal's approval; not claimed to be her schema. Standard
Galician only (not Portuguese, not Spanish): articles o/a/os/as with
contractions ao/aos, á/ás, do/da, no/na, polo/pola, co/coa, nunha;
clitic placement and infinitive+clitic forms; ser son/es/é/somos/
sodes/son, ter teño/tes/ten. Galician has no nominal case government
for prepositions, so governed_case carries the construction type
(simple/compound preposition or contraction behaviour), declared in
the schema delta. Run from anywhere: python3 build_gl.py regenerates
all three gl deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Me chamo Ana.", "Chámome Ana.", "clitic_enclisis",
  "اسمي آنا", "My name is Ana.",
  "Chámome Ana e son de Vigo.", "اسمي آنا وأنا من فيغو.",
  "الضمير المتصل يلتصق بآخر الفعل في الجملة المثبتة المستقلة، لا يتقدمه."),
 ("Vivo en unha casa.", "Vivo nunha casa.", "contraction_nunha",
  "أسكن في بيت", "I live in a house.",
  "Vivo nunha casa pequena preto do río.", "أسكن في بيت صغير قرب النهر.",
  "حرف الجر بمعنى في يندمج مع أداة النكرة المؤنثة في صورة واحدة."),
 ("Vou a o mercado.", "Vou ao mercado.", "contraction_ao",
  "أذهب إلى السوق", "I am going to the market.",
  "Vou ao mercado pola mañá.", "أذهب إلى السوق في الصباح.",
  "حرف الاتجاه يندمج مع أداة التعريف المذكرة المفردة."),
 ("Vou a a escola.", "Vou á escola.", "contraction_a_fem",
  "أذهب إلى المدرسة", "I am going to school.",
  "Vou á escola a pé todos os días.", "أذهب إلى المدرسة مشياً كل يوم.",
  "حرف الاتجاه يندمج مع أداة التعريف المؤنثة المفردة مع علامة نبر."),
 ("O libro está en a mesa.", "O libro está na mesa.", "contraction_na",
  "الكتاب على الطاولة", "The book is on the table.",
  "O libro está na mesa do cuarto.", "الكتاب على طاولة الغرفة.",
  "حرف المكان يندمج مع أداة التعريف المؤنثة في صورة واحدة."),
 ("Falo con o profesor.", "Falo co profesor.", "contraction_co",
  "أتكلم مع المعلم", "I am speaking with the teacher.",
  "Falo co profesor despois da clase.", "أتكلم مع المعلم بعد الدرس.",
  "حرف المصاحبة يندمج مع أداة التعريف المذكرة."),
 ("Falo con a profesora.", "Falo coa profesora.", "contraction_coa",
  "أتكلم مع المعلمة", "I am speaking with the teacher.",
  "Falo coa profesora pola tarde.", "أتكلم مع المعلمة في المساء.",
  "حرف المصاحبة يندمج مع أداة التعريف المؤنثة."),
 ("O libro é de o alumno.", "O libro é do alumno.", "contraction_do",
  "الكتاب للطالب", "The book is the student's.",
  "O libro é do alumno novo.", "الكتاب للطالب الجديد.",
  "حرف الملكية يندمج مع أداة التعريف المذكرة."),
 ("A casa é de a miña nai.", "A casa é da miña nai.", "contraction_da",
  "البيت لأمي", "The house is my mother's.",
  "A casa é da miña nai e do meu pai.", "البيت لأمي وأبي.",
  "حرف الملكية يندمج مع أداة التعريف المؤنثة، والملكية تسبق الاسم."),
 ("Paso por o parque.", "Paso polo parque.", "contraction_polo",
  "أمر بالحديقة", "I pass through the park.",
  "Paso polo parque cando vou á escola.", "أمر بالحديقة حين أذهب إلى المدرسة.",
  "حرف المرور يندمج مع أداة التعريف المذكرة في صورة خاصة."),
 ("Paso por a ponte.", "Paso pola ponte.", "contraction_pola",
  "أعبر الجسر", "I cross the bridge.",
  "Paso pola ponte vella sobre o río.", "أعبر الجسر القديم فوق النهر.",
  "الجسر مؤنث هنا، وحرف المرور يندمج مع أداته المؤنثة."),
 ("Non sei o.", "Non o sei.", "clitic_proclisis_negation",
  "لا أعرف ذلك", "I do not know it.",
  "Non o sei aínda, pregúntallo a ela.", "لا أعرف ذلك بعد، اسألها عنه.",
  "مع النفي يتقدم الضمير المتصل على الفعل، لا يلتصق بآخره."),
 ("Quero ver o.", "Quero velo.", "infinitive_clitic",
  "أريد أن أراه", "I want to see it.",
  "Quero velo mañá na casa.", "أريد أن أراه غداً في البيت.",
  "الضمير يلتصق بالمصدر ويتغير آخر المصدر معه في صورة واحدة."),
 ("Ela me dixo onte.", "Ela díxome onte.", "clitic_enclisis_past",
  "قالت لي أمس", "She told me yesterday.",
  "Ela díxome a verdade onte á noite.", "قالت لي الحقيقة أمس في الليل.",
  "في الجملة المثبتة يلتصق الضمير بآخر الفعل الماضي مع نبرة مكتوبة."),
 ("Ti eres de Vigo.", "Ti es de Vigo.", "ser_second_person",
  "أنت من فيغو", "You are from Vigo.",
  "Ti es de Vigo e eu son de Lugo.", "أنت من فيغو وأنا من لوغو.",
  "صيغة المخاطب المفرد من فعل الكينونة قصيرة هنا، لا على صورة اللغة المجاورة."),
 ("Eu soy estudante.", "Eu son estudante.", "ser_first_person",
  "أنا طالب", "I am a student.",
  "Eu son estudante de linguas.", "أنا طالب لغات.",
  "صيغة المتكلم من فعل الكينونة تنتهي بحرف مختلف عن اللغة المجاورة."),
 ("Vós sois amigos.", "Vós sodes amigos.", "ser_second_plural",
  "أنتم أصدقاء", "You are friends.",
  "Vós sodes amigos desde a escola.", "أنتم أصدقاء منذ المدرسة.",
  "صيغة المخاطبين من فعل الكينونة خاصة بهذه اللغة."),
 ("Eu tengo un libro.", "Eu teño un libro.", "ter_first_person",
  "عندي كتاب", "I have a book.",
  "Eu teño un libro novo na mochila.", "عندي كتاب جديد في الحقيبة.",
  "صيغة المتكلم من فعل الامتلاك تحمل حرفاً أنفياً خاصاً."),
 ("Ti tienes tempo.", "Ti tes tempo.", "ter_second_person",
  "عندك وقت", "You have time.",
  "Ti tes tempo para descansar hoxe.", "عندك وقت للراحة اليوم.",
  "صيغة المخاطب من فعل الامتلاك قصيرة بلا نبرة مكتوبة."),
 ("Ela tiene fame.", "Ela ten fame.", "ter_third_person",
  "هي جائعة", "She is hungry.",
  "Ela ten fame e sede despois do camiño.", "هي جائعة وعطشى بعد الطريق.",
  "الجوع والعطش يقالان بفعل الامتلاك، وصيغة الغائب قصيرة."),
 ("Están moitos nenos na clase.", "Hai moitos nenos na clase.",
  "existential_hai",
  "يوجد أطفال كثيرون في الصف", "There are many children in the class.",
  "Hai moitos nenos na clase este ano.", "يوجد أطفال كثيرون في الصف هذا العام.",
  "الوجود يقال بصيغة ثابتة من فعل آخر، لا بفعل الحال."),
 ("Onte estou cansada.", "Onte estaba cansada.", "estar_past",
  "كنت متعبة أمس", "I was tired yesterday.",
  "Onte estaba cansada despois do traballo.", "كنت متعبة أمس بعد العمل.",
  "حال الأمس يحتاج صيغة ماضية ناقصة من فعل الحال."),
 ("Onte vou ao mercado.", "Onte fun ao mercado.", "ir_preterite",
  "ذهبت إلى السوق أمس", "I went to the market yesterday.",
  "Onte fun ao mercado coa miña irmá.", "ذهبت إلى السوق أمس مع أختي.",
  "ماضي فعل الذهاب صيغة خاصة قصيرة تشارك فعل الكينونة."),
 ("Ti fuche á escola onte.", "Ti fuches á escola onte.", "ir_second_preterite",
  "ذهبت إلى المدرسة أمس", "You went to school yesterday.",
  "Ti fuches á escola onte pola mañá.", "ذهبت إلى المدرسة أمس في الصباح.",
  "صيغة المخاطب في الماضي تنتهي بحرف صفيري مكتوب."),
 ("Eu hice os deberes.", "Fixen os deberes.", "facer_preterite",
  "أنجزت الواجبات", "I did the homework.",
  "Fixen os deberes antes da cea.", "أنجزت الواجبات قبل العشاء.",
  "ماضي فعل العمل صيغة خاصة تبدأ بحرف مختلف عن اللغة المجاورة."),
 ("Ela dijo a verdade.", "Ela dixo a verdade.", "dicir_preterite",
  "قالت الحقيقة", "She told the truth.",
  "Ela dixo a verdade sen medo.", "قالت الحقيقة دون خوف.",
  "ماضي فعل القول يحمل حرفاً صفيرياً خاصاً في وسطه."),
 ("Eu puedo axudar.", "Eu podo axudar.", "poder_first_person",
  "أستطيع المساعدة", "I can help.",
  "Eu podo axudar mañá pola tarde.", "أستطيع المساعدة غداً في المساء.",
  "صيغة المتكلم من فعل الاستطاعة بلا ازدحام صوتي في وسطها."),
 ("Quero que vés mañá.", "Quero que veñas mañá.", "subjunctive_after_querer",
  "أريد أن تأتي غداً", "I want you to come tomorrow.",
  "Quero que veñas mañá á miña casa.", "أريد أن تأتي غداً إلى بيتي.",
  "بعد فعل الإرادة مع فاعل آخر تأتي صيغة الالتزام لا صيغة الخبر."),
 ("Cando chego mañá, chamareite.", "Cando chegue, chamareite.",
  "subjunctive_after_cando",
  "حين أصل سأتصل بك", "When I arrive, I will call you.",
  "Cando chegue á casa, chamareite enseguida.",
  "حين أصل إلى البيت سأتصل بك فوراً.",
  "الحدث المستقبلي بعد أداة الزمن يقال بصيغة الالتزام."),
 ("Se choverá mañá, quedo na casa.", "Se chove mañá, quedo na casa.",
  "conditional_se_present",
  "إن أمطرت غداً أبقى في البيت", "If it rains tomorrow, I will stay home.",
  "Se chove mañá, quedo na casa a ler.", "إن أمطرت غداً أبقى في البيت للقراءة.",
  "الشرط الحقيقي المستقبلي يبقى بصيغة الحاضر بعد أداة الشرط."),
 ("Me gustaría viaxar.", "Gustaríame viaxar.", "conditional_clitic",
  "يروق لي أن أسافر", "I would like to travel.",
  "Gustaríame viaxar a Galicia no verán.", "يروق لي أن أسافر إلى غاليسيا في الصيف.",
  "في صيغة التمني المهذبة يلتصق الضمير بآخر الفعل."),
 ("Eu gusto o café.", "Gústame o café.", "gustar_dative",
  "تعجبني القهوة", "I like coffee.",
  "Gústame o café con leite pola mañá.", "تعجبني القهوة بالحليب في الصباح.",
  "الشيء المعجب به فاعل، والمعجب يظهر ضميراً متصلاً بالفعل."),
 ("Doe me a cabeza.", "Dóeme a cabeza.", "doer_clitic",
  "يؤلمني رأسي", "My head hurts.",
  "Dóeme a cabeza desde a mañá.", "يؤلمني رأسي منذ الصباح.",
  "ضمير المتألم يلتصق بآخر فعل الألم مع نبرة مكتوبة."),
 ("Está frío hoxe.", "Fai frío hoxe.", "weather_facer",
  "الجو بارد اليوم", "It is cold today.",
  "Fai frío hoxe e fai vento.", "الجو بارد اليوم والريح تهب.",
  "أحوال الطقس تقال بفعل العمل، لا بفعل الحال."),
 ("Desde fai dous anos vivo aquí.", "Fai dous anos que vivo aquí.",
  "duration_fai_que",
  "أسكن هنا منذ سنتين", "I have lived here for two years.",
  "Fai dous anos que vivo aquí coa familia.", "أسكن هنا مع العائلة منذ سنتين.",
  "المدة الماضية حتى الآن تبنى بصيغة ثابتة ثم أداة وصل ثم الفعل."),
 ("A casa é máis grande de a túa.", "A casa é máis grande que a túa.",
  "comparative_que",
  "البيت أكبر من بيتك", "The house is bigger than yours.",
  "A casa é máis grande que a túa, pero máis vella.",
  "البيت أكبر من بيتك لكنه أقدم.",
  "المقارنة تصل الطرف الثاني بأداة خاصة، لا بحرف الملكية."),
 ("O máis bo libro.", "O mellor libro.", "superlative_mellor",
  "أفضل كتاب", "The best book.",
  "O mellor libro da casa está na mesa.", "أفضل كتاب في البيت على الطاولة.",
  "تفضيل الجيد صيغة خاصة واحدة، لا تركيب من أداة الدرجة والصفة."),
 ("Estou moito ben.", "Estou moi ben.", "moi_vs_moito",
  "أنا بخير جداً", "I am very well.",
  "Estou moi ben despois de descansar.", "أنا بخير جداً بعد الراحة.",
  "أداة الدرجة قبل الحال قصيرة، والصورة الطويلة للكمية مع الأسماء والأفعال."),
 ("Teño moi libros.", "Teño moitos libros.", "moitos_quantity",
  "عندي كتب كثيرة", "I have many books.",
  "Teño moitos libros no cuarto.", "عندي كتب كثيرة في الغرفة.",
  "الكمية الكبيرة مع اسم جمع مذكر توافق الاسم في العدد والجنس."),
 ("Non hai alguén na casa.", "Non hai ninguén na casa.", "ninguen_negation",
  "لا يوجد أحد في البيت", "There is nobody at home.",
  "Non hai ninguén na casa agora.", "لا يوجد أحد في البيت الآن.",
  "في النفي تستعمل كلمة النفي الخاصة بالأشخاص."),
 ("Non vexo algo na rúa.", "Non vexo nada na rúa.", "nada_negation",
  "لا أرى شيئاً في الشارع", "I do not see anything in the street.",
  "Non vexo nada na rúa escura.", "لا أرى شيئاً في الشارع المظلم.",
  "في النفي تستعمل كلمة النفي الخاصة بالأشياء."),
 ("Cada nenos teñen un libro.", "Cada neno ten un libro.", "cada_singular",
  "لكل طفل كتاب", "Each child has a book.",
  "Cada neno ten un libro e un lapis.", "لكل طفل كتاب وقلم.",
  "أداة التوزيع تطلب اسماً مفرداً وفعلاً مفرداً."),
 ("Os nenos están xogar.", "Os nenos están a xogar.", "estar_gerund",
  "الأطفال يلعبون", "The children are playing.",
  "Os nenos están a xogar no parque.", "الأطفال يلعبون في الحديقة.",
  "الاستمرار يبنى بفعل الحال ثم حرف اتجاه ثم مصدر الفعل الرئيسي."),
 ("Acabo chegar.", "Acabo de chegar.", "acabar_de",
  "وصلت للتو", "I have just arrived.",
  "Acabo de chegar á estación.", "وصلت للتو إلى المحطة.",
  "تركيب القرب الزمني يحتاج حرفاً بين الفعلين."),
 ("Volto ler o libro.", "Volto a ler o libro.", "volver_a",
  "أعود لقراءة الكتاب", "I read the book again.",
  "Volto a ler o libro cada ano.", "أعود لقراءة الكتاب كل عام.",
  "تركيب التكرار يحتاج حرف اتجاه بين الفعلين."),
 ("Parou chover.", "Parou de chover.", "parar_de",
  "توقف المطر", "It stopped raining.",
  "Parou de chover pola tarde.", "توقف المطر في المساء.",
  "تركيب التوقف عن فعل يحتاج حرفاً بين الفعلين."),
 ("Antes saír, pecha a porta.", "Antes de saír, pecha a porta.",
  "antes_de_infinitive",
  "قبل الخروج أغلق الباب", "Before leaving, close the door.",
  "Antes de saír, pecha a porta e a fiestra.",
  "قبل الخروج أغلق الباب والنافذة.",
  "ظرف القبلية مع المصدر يحتاج حرفاً يصله به."),
 ("A ciudad é grande.", "A cidade é grande.", "orthography_cidade",
  "المدينة كبيرة", "The city is big.",
  "A cidade é grande e ten un río.", "المدينة كبيرة وفيها نهر.",
  "نهاية الاسم المؤنث هنا بصورة خاصة تختلف عن اللغة المجاورة."),
 ("Hoy é luns.", "Hoxe é luns.", "orthography_hoxe",
  "اليوم الاثنين", "Today is Monday.",
  "Hoxe é luns e mañá é martes.", "اليوم الاثنين وغداً الثلاثاء.",
  "كلمة اليوم تحمل حرفاً صفيرياً خاصاً في وسطها."),
 ("Mañana vou á escola.", "Mañá vou á escola.", "orthography_mana",
  "غداً أذهب إلى المدرسة", "Tomorrow I go to school.",
  "Mañá vou á escola cedo.", "غداً أذهب إلى المدرسة باكراً.",
  "كلمة الغد قصيرة ومنبورة في آخرها، لا على صورة اللغة المجاورة."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Ola!", "greeting", "neutral", "مرحباً", "Hello!",
  "Ola, como estás hoxe?", "مرحباً، كيف حالك اليوم؟",
  "تحية عامة قصيرة تصلح في أغلب المواقف اليومية."),
 ("Bos días", "greeting", "neutral", "صباح الخير", "Good morning",
  "Bos días, benvido á escola.", "صباح الخير، أهلاً بك في المدرسة.",
  "تحية الصباح بصيغة جمع ثابتة."),
 ("Boas tardes", "greeting", "neutral", "مساء الخير", "Good afternoon",
  "Boas tardes, pasa e senta.", "مساء الخير، تفضل واجلس.",
  "تحية ما بعد الظهر بصيغة جمع ثابتة."),
 ("Boas noites", "greeting", "neutral", "طابت ليلتك", "Good night",
  "Boas noites, ata mañá.", "طابت ليلتك، إلى الغد.",
  "تحية الليل والوداع المسائي بصيغة جمع ثابتة."),
 ("Ata logo", "farewell", "neutral", "إلى اللقاء قريباً", "See you soon",
  "Ata logo, chámote pola tarde.", "إلى اللقاء قريباً، سأتصل بك في المساء.",
  "وداع قصير يعني اللقاء بعد وقت قريب."),
 ("Ata mañá", "farewell", "neutral", "إلى الغد", "See you tomorrow",
  "Ata mañá na escola.", "إلى الغد في المدرسة.",
  "وداع يحدد اللقاء في اليوم التالي."),
 ("Grazas", "courtesy", "neutral", "شكراً", "Thank you",
  "Grazas pola túa axuda.", "شكراً على مساعدتك.",
  "كلمة الشكر تحمل حرفاً صفيرياً خاصاً في وسطها."),
 ("Moitas grazas", "courtesy", "neutral", "شكراً جزيلاً", "Thank you very much",
  "Moitas grazas por todo.", "شكراً جزيلاً على كل شيء.",
  "صيغة شكر أقوى بكلمة الكثرة المؤنثة الجمع."),
 ("De nada", "courtesy", "neutral", "عفواً", "You are welcome",
  "De nada, foi un pracer.", "عفواً، كان ذلك سروراً لي.",
  "رد ثابت على الشكر."),
 ("Por favor", "courtesy", "neutral", "من فضلك", "Please",
  "Podes axudarme, por favor?", "هل تستطيع مساعدتي من فضلك؟",
  "أداة التلطف في الطلب اليومي والرسمي معاً."),
 ("Perdón", "courtesy", "neutral", "عذراً", "Excuse me",
  "Perdón, onde está a saída?", "عذراً، أين المخرج؟",
  "تقال للفت الانتباه أو الاعتذار الخفيف."),
 ("Síntoo moito", "courtesy", "neutral", "آسف جداً", "I am very sorry",
  "Síntoo moito, cheguei tarde.", "آسف جداً، وصلت متأخراً.",
  "اعتذار صريح مع ضمير متصل بآخر الفعل."),
 ("Como estás?", "greeting", "informal", "كيف حالك؟", "How are you?",
  "Como estás despois da viaxe?", "كيف حالك بعد السفر؟",
  "سؤال الحال للمخاطب المفرد القريب."),
 ("Estou ben", "greeting", "neutral", "أنا بخير", "I am well",
  "Estou ben, grazas por preguntar.", "أنا بخير، شكراً على السؤال.",
  "جواب قصير عن الحال بفعل الحال."),
 ("Como te chamas?", "introduction", "informal", "ما اسمك؟",
  "What is your name?",
  "Como te chamas, amigo?", "ما اسمك يا صديقي؟",
  "سؤال الاسم بضمير متصل قبل الفعل بعد أداة السؤال."),
 ("Chámome Ana", "introduction", "neutral", "اسمي آنا", "My name is Ana",
  "Chámome Ana e teño vinte anos.", "اسمي آنا وعمري عشرون عاماً.",
  "تقديم الاسم بضمير متصل بآخر الفعل."),
 ("De onde es?", "introduction", "informal", "من أين أنت؟",
  "Where are you from?",
  "De onde es, de Lugo ou de Ourense?", "من أين أنت، من لوغو أم من أورينسي؟",
  "سؤال المنشأ بحرف ثم أداة مكان ثم فعل الكينونة."),
 ("Son de Galicia", "introduction", "neutral", "أنا من غاليسيا",
  "I am from Galicia",
  "Son de Galicia e falo galego.", "أنا من غاليسيا وأتكلم الجاليكية.",
  "جواب المنشأ بفعل الكينونة وحرف الانتماء."),
 ("Onde vives?", "introduction", "informal", "أين تسكن؟", "Where do you live?",
  "Onde vives agora, na cidade ou na aldea?",
  "أين تسكن الآن، في المدينة أم في القرية؟",
  "سؤال السكن بأداة مكان وفعل السكن."),
 ("Vivo en Vigo", "introduction", "neutral", "أسكن في فيغو",
  "I live in Vigo",
  "Vivo en Vigo preto do mar.", "أسكن في فيغو قرب البحر.",
  "جواب السكن بحرف مكان قبل اسم المدينة."),
 ("Cantos anos tes?", "introduction", "informal", "كم عمرك؟",
  "How old are you?",
  "Cantos anos tes, dez ou once?", "كم عمرك، عشر سنوات أم إحدى عشرة؟",
  "العمر يسأل عنه بفعل الامتلاك وكلمة السنين."),
 ("Teño vinte anos", "introduction", "neutral", "عمري عشرون عاماً",
  "I am twenty years old",
  "Teño vinte anos e estudo linguas.", "عمري عشرون عاماً وأدرس اللغات.",
  "جواب العمر بفعل الامتلاك لا بفعل الكينونة."),
 ("Que fas?", "daily", "informal", "ماذا تفعل؟", "What are you doing?",
  "Que fas esta tarde na casa?", "ماذا تفعل هذا المساء في البيت؟",
  "سؤال النشاط اليومي بأداة سؤال بلا نبرة مكتوبة."),
 ("Estudo galego", "study", "neutral", "أدرس الجاليكية", "I study Galician",
  "Estudo galego todos os días un pouco.", "أدرس الجاليكية كل يوم قليلاً.",
  "اسم اللغة يأتي بعد فعل الدراسة دون أداة تعريف."),
 ("Falo un pouco de galego", "study", "neutral", "أتكلم قليلاً من الجاليكية",
  "I speak a little Galician",
  "Falo un pouco de galego coa miña avoa.", "أتكلم قليلاً من الجاليكية مع جدتي.",
  "الكمية القليلة تصل باسم اللغة بحرف."),
 ("Non entendo", "study", "neutral", "لا أفهم", "I do not understand",
  "Non entendo esta palabra nova.", "لا أفهم هذه الكلمة الجديدة.",
  "نفي الفهم بأداة نفي قبل الفعل."),
 ("Podes repetir?", "study", "informal", "هل تستطيع التكرار؟",
  "Can you repeat?",
  "Podes repetir a pregunta, por favor?", "هل تستطيع تكرار السؤال من فضلك؟",
  "طلب التكرار بفعل الاستطاعة ثم المصدر."),
 ("Máis amodo, por favor", "study", "neutral", "ببطء أكثر من فضلك",
  "More slowly, please",
  "Fala máis amodo, por favor, que aprendo.",
  "تكلم ببطء أكثر من فضلك، فأنا أتعلم.",
  "أداة الدرجة مع ظرف البطء الخاص بهذه اللغة."),
 ("Que significa isto?", "study", "neutral", "ماذا يعني هذا؟",
  "What does this mean?",
  "Que significa isto en galego?", "ماذا يعني هذا بالجاليكية؟",
  "سؤال المعنى باسم إشارة محايد."),
 ("Onde está a estación?", "travel", "neutral", "أين المحطة؟",
  "Where is the station?",
  "Onde está a estación de autobuses?", "أين محطة الحافلات؟",
  "سؤال المكان بفعل الحال وأداة تعريف مؤنثة."),
 ("Canto custa?", "shopping", "neutral", "كم يكلف؟", "How much does it cost?",
  "Canto custa este libro de contos?", "كم يكلف كتاب القصص هذا؟",
  "سؤال الثمن بأداة كمية وفعل الكلفة."),
 ("É moi caro", "shopping", "neutral", "إنه غال جداً", "It is very expensive",
  "É moi caro para min agora.", "إنه غال جداً علي الآن.",
  "وصف الثمن بأداة درجة قصيرة قبل الصفة."),
 ("Quero isto", "shopping", "neutral", "أريد هذا", "I want this",
  "Quero isto e tamén aquilo.", "أريد هذا وذلك أيضاً.",
  "طلب الشراء باسم إشارة محايد قريب."),
 ("Tes algo máis barato?", "shopping", "informal", "عندك شيء أرخص؟",
  "Do you have something cheaper?",
  "Tes algo máis barato ca isto?", "عندك شيء أرخص من هذا؟",
  "سؤال البديل الأرخص بصيغة مقارنة."),
 ("A conta, por favor", "shopping", "neutral", "الحساب من فضلك",
  "The bill, please",
  "A conta, por favor, temos présa.", "الحساب من فضلك، نحن على عجلة.",
  "طلب الحساب في مكان الطعام بأداة تعريف مؤنثة."),
 ("Que hora é?", "time", "neutral", "كم الساعة؟", "What time is it?",
  "Que hora é agora na túa cidade?", "كم الساعة الآن في مدينتك؟",
  "سؤال الوقت بكلمة الساعة وفعل الكينونة."),
 ("Son as tres", "time", "neutral", "الساعة الثالثة", "It is three o'clock",
  "Son as tres e media da tarde.", "الساعة الثالثة والنصف بعد الظهر.",
  "الوقت يقال بفعل الكينونة الجمع وأداة تعريف مؤنثة جمع."),
 ("A que hora abre?", "time", "neutral", "في أي ساعة يفتح؟",
  "At what time does it open?",
  "A que hora abre a tenda mañá?", "في أي ساعة يفتح المتجر غداً؟",
  "سؤال ساعة الفتح بحرف اتجاه ثم كلمة الساعة."),
 ("Hoxe é luns", "time", "neutral", "اليوم الاثنين", "Today is Monday",
  "Hoxe é luns e traballo cedo.", "اليوم الاثنين وأعمل باكراً.",
  "اسم اليوم يأتي دون أداة تعريف بعد فعل الكينونة."),
 ("Que tempo fai?", "weather", "neutral", "كيف الطقس؟",
  "What is the weather like?",
  "Que tempo fai hoxe na costa?", "كيف الطقس اليوم على الساحل؟",
  "سؤال الطقس بفعل العمل لا بفعل الحال."),
 ("Fai sol", "weather", "neutral", "الجو مشمس", "It is sunny",
  "Fai sol e imos ao parque.", "الجو مشمس وسنذهب إلى الحديقة.",
  "وصف الشمس بفعل العمل وكلمة الشمس."),
 ("Chove", "weather", "neutral", "تمطر", "It is raining",
  "Chove moito este inverno.", "تمطر كثيراً هذا الشتاء.",
  "فعل المطر وحده يكفي لوصف الحال."),
 ("Teño fame", "daily", "neutral", "أنا جائع", "I am hungry",
  "Teño fame despois da clase.", "أنا جائع بعد الدرس.",
  "الجوع يقال بفعل الامتلاك وكلمة الجوع المؤنثة."),
 ("Teño sede", "daily", "neutral", "أنا عطشان", "I am thirsty",
  "Teño sede, quero auga fresca.", "أنا عطشان، أريد ماء منعشاً.",
  "العطش يقال بفعل الامتلاك وكلمة العطش المؤنثة."),
 ("Necesito axuda", "daily", "neutral", "أحتاج إلى مساعدة", "I need help",
  "Necesito axuda con esta caixa pesada.", "أحتاج إلى مساعدة في هذا الصندوق الثقيل.",
  "طلب الحاجة بفعل الحاجة ثم اسم المساعدة."),
 ("Podes axudarme?", "daily", "informal", "هل تستطيع مساعدتي؟",
  "Can you help me?",
  "Podes axudarme coa mochila?", "هل تستطيع مساعدتي في الحقيبة؟",
  "الضمير يلتصق بالمصدر بعد فعل الاستطاعة."),
 ("Onde hai unha farmacia?", "health", "neutral", "أين توجد صيدلية؟",
  "Where is there a pharmacy?",
  "Onde hai unha farmacia aberta agora?", "أين توجد صيدلية مفتوحة الآن؟",
  "سؤال الوجود بصيغة ثابتة وأداة نكرة مؤنثة."),
 ("Dóeme a cabeza", "health", "neutral", "يؤلمني رأسي", "My head hurts",
  "Dóeme a cabeza e quero descansar.", "يؤلمني رأسي وأريد أن أرتاح.",
  "الألم بفعل خاص وضمير متصل وعضو معرف."),
 ("Teño febre", "health", "neutral", "عندي حمى", "I have a fever",
  "Teño febre desde onte á noite.", "عندي حمى منذ أمس في الليل.",
  "الحمى تقال بفعل الامتلاك وكلمة الحمى المؤنثة."),
 ("Imos!", "daily", "informal", "هيا بنا", "Let us go!",
  "Imos, que o autobús chega xa!", "هيا بنا، فالحافلة تصل الآن!",
  "دعوة للانطلاق بصيغة جمع المتكلمين."),
 ("Claro!", "opinion", "neutral", "طبعاً", "Of course!",
  "Claro, podes vir comigo!", "طبعاً، تستطيع المجيء معي!",
  "جواب تأكيد قصير شائع في الكلام اليومي."),
 ("Por suposto", "opinion", "neutral", "بالتأكيد", "Of course",
  "Por suposto, axúdote agora mesmo.", "بالتأكيد، أساعدك الآن فوراً.",
  "تأكيد مهذب بصيغة ثابتة من حرف واسم."),
 ("De acordo", "opinion", "neutral", "موافق", "Agreed",
  "De acordo, vémonos mañá.", "موافق، نلتقي غداً.",
  "إعلان الموافقة بصيغة ثابتة قصيرة."),
 ("Non sei", "opinion", "neutral", "لا أعرف", "I do not know",
  "Non sei onde está a chave.", "لا أعرف أين المفتاح.",
  "نفي المعرفة بأداة نفي قبل الفعل."),
 ("Quizais", "opinion", "neutral", "ربما", "Maybe",
  "Quizais veña mañá pola tarde.", "ربما يأتي غداً في المساء.",
  "أداة الاحتمال تطلب صيغة الالتزام بعدها غالباً."),
 ("Que ben!", "opinion", "neutral", "رائع", "How nice!",
  "Que ben que chegaches cedo!", "رائع أنك وصلت باكراً!",
  "تعجب إيجابي بأداة تعجب وكلمة الحسن."),
 ("Que pena!", "opinion", "neutral", "يا للأسف", "What a pity!",
  "Que pena que non poidas vir!", "يا للأسف أنك لا تستطيع المجيء!",
  "تعجب أسف بأداة تعجب وكلمة الأسف."),
 ("Parabéns!", "courtesy", "neutral", "تهانينا", "Congratulations!",
  "Parabéns polo teu traballo novo!", "تهانينا على عملك الجديد!",
  "تهنئة عامة بصيغة جمع ثابتة."),
 ("Feliz aniversario!", "courtesy", "neutral", "عيد ميلاد سعيد",
  "Happy birthday!",
  "Feliz aniversario, que teñas un bo día!",
  "عيد ميلاد سعيد، أتمنى لك يوماً طيباً!",
  "تهنئة يوم الميلاد بصفة السعادة واسم الذكرى السنوية."),
 ("Boa viaxe!", "travel", "neutral", "رحلة طيبة", "Have a good trip!",
  "Boa viaxe e ata a volta!", "رحلة طيبة وإلى العودة!",
  "تمني سلامة السفر بصفة مؤنثة توافق اسم الرحلة."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("a", "preposition_simple", "إلى", "to",
  "Vou a pé á escola.", "أذهب مشياً إلى المدرسة.",
  "حرف الاتجاه والغاية، ويندمج مع أدوات التعريف والضمائر."),
 ("ante", "preposition_simple", "أمام", "before, in front of",
  "Estou ante a porta da casa.", "أقف أمام باب البيت.",
  "حرف مكان رسمي نسبياً بمعنى قبالة الشيء."),
 ("baixo", "preposition_simple", "تحت", "under",
  "O gato dorme baixo a mesa.", "القط ينام تحت الطاولة.",
  "حرف مكان بمعنى أسفل الشيء مباشرة."),
 ("con", "preposition_simple", "مع", "with",
  "Veño co meu irmán hoxe.", "آتي مع أخي اليوم.",
  "حرف المصاحبة والوسيلة، ويندمج مع أدوات التعريف."),
 ("contra", "preposition_simple", "ضد أو نحو", "against",
  "A escada está contra a parede.", "السلم مسند إلى الجدار.",
  "حرف يفيد المقابلة أو الاتكاء على الشيء."),
 ("de", "preposition_simple", "من أو لِـ", "of, from",
  "Veño de Lugo en autobús.", "آتي من لوغو بالحافلة.",
  "حرف الملكية والمنشأ والمادة، ويندمج مع أدوات التعريف."),
 ("desde", "preposition_simple", "منذ أو من", "from, since",
  "Estudo desde as nove da mañá.", "أدرس منذ التاسعة صباحاً.",
  "حرف بداية الزمن أو المكان."),
 ("durante", "preposition_simple", "خلال", "during",
  "Durante a clase escoito ben.", "خلال الدرس أصغي جيداً.",
  "حرف امتداد زمني داخل مدة محددة."),
 ("en", "preposition_simple", "في", "in, at",
  "Vivo en Galicia desde neno.", "أسكن في غاليسيا منذ الصغر.",
  "حرف المكان والزمان، ويندمج مع أدوات التعريف والنكرة."),
 ("entre", "preposition_simple", "بين", "between",
  "A tenda está entre a escola e o parque.", "المتجر بين المدرسة والحديقة.",
  "حرف موقع وسط شيئين أو جماعة."),
 ("ata", "preposition_simple", "حتى", "until, up to",
  "Traballo ata as seis da tarde.", "أعمل حتى السادسة مساء.",
  "حرف نهاية الزمن أو المكان."),
 ("cara a", "preposition_compound", "نحو", "towards",
  "Camiño cara ao río amodo.", "أمشي نحو النهر ببطء.",
  "تركيب اتجاهي من اسم وجهة وحرف اتجاه."),
 ("xunto a", "preposition_compound", "بجوار", "next to",
  "Sento xunto á fiestra.", "أجلس بجوار النافذة.",
  "تركيب قرب مكاني مباشر من الشيء."),
 ("a carón de", "preposition_compound", "بجانب", "beside",
  "A caixa está a carón da porta.", "الصندوق بجانب الباب.",
  "تركيب مكاني شائع بمعنى ملاصقة الجانب."),
 ("diante de", "preposition_compound", "أمام", "in front of",
  "O coche para diante da escola.", "السيارة تقف أمام المدرسة.",
  "تركيب موقع أمام الشيء مع حرف ملكية بعده."),
 ("detrás de", "preposition_compound", "خلف", "behind",
  "O xardín está detrás da casa.", "الحديقة خلف البيت.",
  "تركيب موقع خلف الشيء مع حرف ملكية بعده."),
 ("debaixo de", "preposition_compound", "أسفل", "underneath",
  "Os zapatos están debaixo da cama.", "الأحذية أسفل السرير.",
  "تركيب مكان أسفل الشيء مع حرف ملكية بعده."),
 ("enriba de", "preposition_compound", "فوق", "on top of",
  "O libro está enriba da mesa.", "الكتاب فوق الطاولة.",
  "تركيب مكان أعلى الشيء مع حرف ملكية بعده."),
 ("preto de", "preposition_compound", "قرب", "near",
  "Vivo preto da estación.", "أسكن قرب المحطة.",
  "تركيب قرب مكاني مع حرف ملكية بعده."),
 ("lonxe de", "preposition_compound", "بعيداً عن", "far from",
  "A aldea está lonxe da cidade.", "القرية بعيدة عن المدينة.",
  "تركيب بعد مكاني مع حرف ملكية بعده."),
 ("arredor de", "preposition_compound", "حول", "around",
  "Camiñamos arredor do lago.", "نمشي حول البحيرة.",
  "تركيب إحاطة مكانية مع حرف ملكية بعده."),
 ("a través de", "preposition_compound", "عبر", "through",
  "Pasamos a través do bosque.", "نمر عبر الغابة.",
  "تركيب عبور من داخل الشيء إلى خارجه."),
 ("por", "preposition_simple", "بواسطة أو عبر", "by, through, for",
  "Falo por teléfono coa miña nai.", "أتكلم بالهاتف مع أمي.",
  "حرف الوسيلة والمرور والسبب، ويندمج مع أدوات التعريف."),
 ("para", "preposition_simple", "لأجل أو إلى", "for, to",
  "Este agasallo é para ti.", "هذه الهدية لك.",
  "حرف الغاية والمستفيد والاتجاه المقصود."),
 ("sen", "preposition_simple", "دون", "without",
  "Saio sen paraugas hoxe.", "أخرج دون مظلة اليوم.",
  "حرف الغياب والاستثناء من المصاحبة."),
 ("sobre", "preposition_simple", "على أو عن", "on, about",
  "Falo sobre o libro novo.", "أتكلم عن الكتاب الجديد.",
  "حرف سطح الشيء أو موضوع الكلام."),
 ("tras", "preposition_simple", "بعد أو خلف", "after, behind",
  "Tras a clase vou á casa.", "بعد الدرس أذهب إلى البيت.",
  "حرف تتابع زمني أو موقع خلفي."),
 ("segundo", "preposition_simple", "حسب", "according to",
  "Segundo o mapa, o río está preto.", "حسب الخريطة النهر قريب.",
  "حرف نسبة القول أو الحكم إلى مصدره."),
 ("mediante", "preposition_simple", "بواسطة", "by means of",
  "Aprendo mediante exemplos claros.", "أتعلم بواسطة أمثلة واضحة.",
  "حرف وسيلة رسمي نسبياً في الكتابة."),
 ("agás", "preposition_simple", "عدا", "except",
  "Veñen todos agás o meu irmán.", "يأتي الجميع عدا أخي.",
  "حرف استثناء من مجموعة مذكورة."),
 ("malia", "preposition_simple", "رغم", "despite",
  "Malia a chuvia, saímos a camiñar.", "رغم المطر خرجنا للمشي.",
  "حرف تنازل يفيد وقوع الأمر مع وجود عائق."),
 ("pese a", "preposition_compound", "رغم", "in spite of",
  "Pese ao frío, xogamos fóra.", "رغم البرد نلعب في الخارج.",
  "تركيب تنازل مع حرف اتجاه بعده."),
 ("grazas a", "preposition_compound", "بفضل", "thanks to",
  "Grazas á túa axuda, rematei cedo.", "بفضل مساعدتك أنهيت باكراً.",
  "تركيب سبب إيجابي مع حرف اتجاه بعده."),
 ("debido a", "preposition_compound", "بسبب", "due to",
  "Debido á chuvia, a clase atrasase.", "بسبب المطر يتأخر الدرس.",
  "تركيب سبب مع حرف اتجاه بعده."),
 ("a pesar de", "preposition_compound", "على الرغم من", "despite",
  "A pesar do cansazo, sigo a ler.", "على الرغم من التعب أواصل القراءة.",
  "تركيب تنازل كامل مع حرف ملكية في آخره."),
 ("en lugar de", "preposition_compound", "بدلاً من", "instead of",
  "En lugar de té, quero auga.", "بدلاً من الشاي أريد ماء.",
  "تركيب استبدال شيء بشيء آخر."),
 ("en vez de", "preposition_compound", "بدلاً من", "instead of",
  "En vez de autobús, vou a pé.", "بدلاً من الحافلة أذهب مشياً.",
  "تركيب استبدال شائع في الكلام اليومي."),
 ("ademais de", "preposition_compound", "فضلاً عن", "besides",
  "Ademais de libros, teño cadernos.", "فضلاً عن الكتب عندي دفاتر.",
  "تركيب إضافة شيء إلى شيء مذكور."),
 ("antes de", "preposition_compound", "قبل", "before",
  "Antes da cea, leo un pouco.", "قبل العشاء أقرأ قليلاً.",
  "تركيب سبق زمني مع اسم أو مصدر بعده."),
 ("despois de", "preposition_compound", "بعد", "after",
  "Despois da clase, descanso na casa.", "بعد الدرس أرتاح في البيت.",
  "تركيب لحاق زمني مع اسم أو مصدر بعده."),
]

SCHEMA = """# Schema v1 — gl mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for gl: Galician (Galego), standard norm, Latin script (Latn),
not Portuguese and not Spanish. Articles o/a/os/as contract with
prepositions (ao/aos, á/ás, do/da/dos/das, no/na/nos/nas, polo/pola,
co/coa, nun/nunha). Clitics follow the verb in affirmative main
clauses (chámome, díxome, gustaríame), precede it under negation and
after question words (non o sei, como te chamas), and attach to
infinitives with form change (velo). Ser: son/es/é/somos/sodes/son.
Ter: teño/tes/ten/temos/tedes/teñen. Galician prepositions govern no
nominal case, so `governed_case` carries the construction type
(preposition_simple or preposition_compound), declared here rather
than inventing case government. Field names use the _gl suffix.

Common fields (every record): `id` sequential unique (GL-MIS/GL-PHR/
GL-PREP), `section`, `lang` = "gl", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_gl`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_gl`, `correct_gl`, `error_type`.
- phrases adds: `phrase_gl`, `category`.
- prepositions adds: `preposition_gl`, `governed_case` (construction).

Arabic fields contain Arabic script only. Galician fields contain
standard Galician letters only (a-z, á é í ó ú ü ñ; no Arabic, no
IPA/romanization). Frequency is editorial judgement, not a corpus
statistic.
"""

CARD = """# بطاقة خصوصية اللغة الجاليكية — gl

- التعريف: Galego، خط Latn. الجاليكية القياسية وحدها في هذا
  التسليم، لا البرتغالية ولا الإسبانية، واللهجات المنطوقة غير
  مغطاة.
- الأبجدية لاتينية مع حروف منبورة وحرف أنفي خاص. ثنائيات حرفية
  مهمة في الكتابة، وحرف صفيري خاص يظهر في كلمات اليوم والشعب
  والشكر، ونهايات مؤنثة خاصة في أسماء مثل المدينة.
- أدوات التعريف أربعة بحسب الجنس والعدد، وتندمج مع حروف الجر في
  صور واحدة للاتجاه والملكية والمكان والمرور والمصاحبة، وتندمج
  أداة النكرة مع حرف المكان أيضاً.
- الضمائر المتصلة تلتصق بآخر الفعل في الجملة المثبتة المستقلة
  وصيغة التمني، وتتقدم الفعل مع النفي وبعد أدوات السؤال، وتلتصق
  بالمصدر مع تغير آخره. ضمير المخاطب القريب هو الأصل هنا، وصيغة
  الاحترام موجودة في اللغة ولم تستعمل في العبارات اليومية.
- فعلا الكينونة والحال منفصلان، والوجود بصيغة ثابتة، والطقس
  والجوع والعطش والحمى والعمر بتراكيب خاصة لا تقاس على لغات
  مجاورة. صيغة الالتزام بعد الإرادة وأداة الزمن المستقبلي
  والاحتمال، والشرط الحقيقي بصيغة الحاضر.
- register: العبارات موسومة محايدة أو قريبة بحسب المخاطب،
  والرسمية الطبيعية بصيغ الطلب والتلطف. تحية الوداع ذات الجذر
  الحدودي للفلتر استبعدت من التصميم واستعملت صيغ اللقاء القريب.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (gl)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## GL-ERR-001 — لا حكم حالة لحروف الجر
- اللغة: gl. الوصف: حروف الجر لا تحكم حالة اسمية، فاختراع قيم
  حالة في حقل الحالة كان سيزيف بنية اللغة.
- الدليل الحرفي: سجلات القسم الأربعون كلها بأنواع تركيب مصرّحة،
  والدلتا موثقة في المخطط والبطاقة.
- التصنيف: مخطط/خصوصية لغة.
- الحل الدائم: تسجيل نوع التركيب بدل الحالة المخترعة، مع فحص
  آلي لقيمه. الأثر: أربعون سجلاً صادق البنية.
- حكم أمل:

## GL-ERR-002 — اندماج حروف الجر مع الأدوات
- اللغة: gl. الوصف: كتابة حرف الجر وأداة التعريف منفصلين خطأ
  متكرر عند المتعلمين، والصور المندمجة إلزامية في الكتابة.
- الدليل الحرفي: سجلات أخطاء مستقلة لصور الاتجاه والملكية
  والمكان والمرور والمصاحبة والنكرة.
- التصنيف: خصوصية لغة.
- الحل الدائم: سجل خطأ لكل صورة اندماج ومثال أصلي بها.
- حكم أمل:

## GL-ERR-003 — تداخل اللغتين المجاورتين
- اللغة: gl. الوصف: صيغ الكينونة والامتلاك والاستطاعة والقول
  والعمل وكلمات اليوم والمدينة والغد تختلف عن اللغتين المجاورتين،
  والقياس عليهما ينتج أخطاء مؤكدة.
- الدليل الحرفي: سجلات أخطاء الصيغ والرسم في القسم الأول،
  وكلها مصححة بالصيغة القياسية وحدها.
- التصنيف: خصوصية لغة/تداخل.
- الحل الدائم: لا قياس على لغة قريبة، ومراجعة مستقلة لكل سجل.
- حكم أمل:

## GL-ERR-004 — وداع حدودي الفلتر استبعد من التصميم
- اللغة: gl. الوصف: صيغة الوداع الشائعة تحمل جذراً حدودياً
  للفلتر، فلم تدخل المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منها، واستعملت صيغ
  اللقاء القريب والغد بدلاً منها.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء جذور الفئات في حظر
  QA مع اختبار سلبي حرفي. الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## GL-ERR-005 — مراجعة مستقلة ثانية كاملة
- اللغة: gl. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها فوجد أخطاء مؤكدة: نبرة مكتوبة زائدة في صيغة المخاطب من
  فعل الامتلاك في سجلين، وخطأ جنس في معنى عربي، وحذف حرف قبل
  ضمير المتكلمين المتصل، وملاحظة اندماج غير دقيقة، وفعل تأخر
  بلا ضمير انعكاسي، ومعنى عربي ناقص، وتعميم أسماء الأعلام
  واللغة في العربية بدل نقلها بأسمائها في أحد عشر موضعاً.
  صححت كلها في الباني لا في المخرجات، مع خمسة تحسينات أسلوبية،
  ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: سجلات فعل الامتلاك والقهوة واللقاء والصيدلية
  والمطر وحرف الملكية ومواضع أسماء المدن واللغة، وبقية السجلات
  نظيفة عنده والفلاتر نظيفة في المئة والخمسين كلها.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، وأسماء
  الأعلام تنقل في العربية بأسمائها لا بأوصاف عامة.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة gl — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe وis وeu (أخطاء 50، عبارات 60، حروف جر 40) بانتظار
  اعتماد أمل، بالجاليكية القياسية وحدها لا البرتغالية ولا
  الإسبانية. دلتا موثقة: لا حكم حالة لحروف الجر، بل نوع تركيب
  مصرّح في حقل الحالة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الوداع الحدودي استبعد
  من التصميم وموثق في ERRORS.md. الاختبار السلبي والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال جاليكي أصلي وترجمته العربية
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
    return {"id": rid, "section": section, "lang": "gl", "script": "Latn",
            "register": register, "ar_meaning": ar, "en_meaning": en,
            "example_gl": example, "example_ar": example_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(MISTAKES, 1):
        r = base(f"GL-MIS-{i:03d}", "mistakes", "neutral", ar, en, ex, ex_ar, note)
        r.update(wrong_gl=wrong, correct_gl=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in enumerate(PHRASES, 1):
        r = base(f"GL-PHR-{i:03d}", "phrases", reg, ar, en, ex, ex_ar, note)
        r.update(phrase_gl=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in enumerate(PREPOSITIONS, 1):
        r = base(f"GL-PREP-{i:03d}", "prepositions", "neutral", ar, en, ex, ex_ar, note)
        r.update(preposition_gl=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and len(PREPOSITIONS) == 40
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_gl.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "gl"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "gl", "language_name": "Galego",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_gl.py").write_bytes(builder_src)
        (folder / "qa_gl.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-gl.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_gl.py", "qa_gl.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-gl.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/gl: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
