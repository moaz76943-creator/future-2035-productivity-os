#!/usr/bin/env python3
"""Builder for fr_CA (Canadian/Quebec standard French) mistakes/
phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and the previous languages' counts
(50/60/40), awaiting Amal's approval; not claimed to be her schema.
Quebec standard written French only, Latin script (Latn).
Delta fr_CA: fin de semaine (not week-end), courriel, magasinage,
stationnement, cellulaire (portable alone is a laptop), meals shifted
(dejeuner = breakfast, diner = lunch, souper = dinner), char is
colloquial spoken only, not standard written (auto/voiture), official
feminine forms une auteure / une professeure, chandail, tuque,
espadrilles, bas = socks, vidanges, traversier, premier etage = ground
level, hour written 9 h 30, price written 20 $ after the amount.
European forms (week-end, e-mail, shopping, parking, telephone
portable, petit-dejeuner, pull, bonnet, baskets, chaussettes,
poubelle, ferry) appear only inside wrong_fr_CA where they are the
taught error, and QA checks that mechanically with an intruder list.
Preference records declare in their notes that the other form is
European-style or colloquial and understood in Quebec, not an error in
French as a whole. Farewell/greeting forms with a religious root and
the luck wish are excluded by design under the filter; a demain /
a bientot are used instead. French governs no nominal case after
prepositions, so governed_case carries the construction type
(preposition_simple / preposition_compound), declared rather than
inventing case government. Run from anywhere:
python3 build_fr_ca.py regenerates all three fr_CA deliveries.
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
 ("Je me repose le week-end.", "Je me repose la fin de semaine.",
  "quebec_fin_de_semaine",
  "أرتاح في نهاية الأسبوع", "I rest on the weekend.",
  "La fin de semaine, nous allons au parc.",
  "نذهب إلى الحديقة في نهاية الأسبوع.",
  "نهاية الأسبوع في كيبيك بصيغة فرنسية كاملة، والصورة الأخرى أوروبية الأسلوب ومفهومة في كيبيك."),
 ("Je t'envoie un e-mail ce soir.", "Je t'envoie un courriel ce soir.",
  "quebec_courriel",
  "أرسل لك بريداً إلكترونياً هذا المساء",
  "I am sending you an email tonight.",
  "Elle répond à mon courriel.",
  "هي ترد على بريدي الإلكتروني.",
  "البريد الإلكتروني في كيبيك بمفردة رسمية محلية، والصورة الأخرى أوروبية الأسلوب ومفهومة."),
 ("Je fais du shopping le samedi.", "Je fais du magasinage le samedi.",
  "quebec_magasinage",
  "أتسوق يوم السبت", "I go to the stores on Saturday.",
  "Le magasinage prend deux heures.",
  "يستغرق التسوق ساعتين.",
  "التسوق في كيبيك بمفردة محلية، والصورة الأخرى أوروبية الأسلوب ومفهومة."),
 ("Le parking est plein.", "Le stationnement est plein.",
  "quebec_stationnement",
  "موقف السيارات ممتلئ", "The lot is full.",
  "Le stationnement est derrière le magasin.",
  "موقف السيارات خلف المتجر.",
  "موقف السيارات في كيبيك بمفردة محلية، والصورة الأخرى أوروبية الأسلوب ومفهومة."),
 ("Mon téléphone portable est sur la table.",
  "Mon cellulaire est sur la table.", "quebec_cellulaire",
  "هاتفي المحمول على الطاولة", "My cell phone is on the table.",
  "Son cellulaire est dans son sac.",
  "هاتفها المحمول في حقيبتها.",
  "الهاتف المحمول في كيبيك بمفردة محلية، وكلمة المحمول وحدها تعني الحاسوب المحمول غالباً."),
 ("Le petit-déjeuner est à sept heures.", "Le déjeuner est à sept heures.",
  "quebec_dejeuner",
  "الفطور في الساعة السابعة", "Breakfast is at seven o'clock.",
  "Le déjeuner est prêt.",
  "الفطور جاهز.",
  "وجبات اليوم في كيبيك مزاحة: الفطور صباحاً بهذا الاسم، ثم الغداء ظهراً، ثم العشاء مساءً."),
 ("Je prends le déjeuner à midi au bureau.",
  "Je prends le dîner à midi au bureau.", "quebec_diner_midi",
  "أتناول الغداء ظهراً في المكتب", "I have lunch at noon at the office.",
  "Le dîner est à midi aujourd'hui.",
  "الغداء ظهراً اليوم.",
  "وجبة الظهر في كيبيك بهذا الاسم، وهو في أوروبا اسم وجبة المساء غالباً."),
 ("Le dîner est à dix-huit heures à la maison.",
  "Le souper est à dix-huit heures à la maison.", "quebec_souper",
  "العشاء في الساعة السادسة مساءً في البيت",
  "Dinner is at six in the evening at home.",
  "Nous prenons le souper ensemble.",
  "نتناول العشاء معاً.",
  "وجبة المساء في كيبيك بهذا الاسم، والصورة الأخرى أوروبية الأسلوب ومفهومة."),
 ("Mon char est dans le stationnement.", "Mon auto est dans le stationnement.",
  "quebec_char_colloquial",
  "سيارتي في موقف السيارات", "My car is in the lot.",
  "Son auto est neuve.",
  "سيارته جديدة.",
  "كلمة السيارة العامية في الكلام المنطوق فقط، والقياسية المكتوبة هي الصورة المصححة."),
 ("Elle est auteur de deux livres.", "Elle est auteure de deux livres.",
  "quebec_auteure",
  "هي مؤلفة كتابين", "She is the author of two books.",
  "La professeure arrive à neuf heures.",
  "تصل المعلمة في الساعة التاسعة.",
  "أسماء المهن المؤنثة رسمية في كيبيك بصيغ مؤنثة كاملة."),
 ("Ma professeur est patiente.", "Ma professeure est patiente.",
  "quebec_professeure",
  "معلمتي صبورة", "My teacher is patient.",
  "Une ingénieure travaille ici.",
  "تعمل مهندسة هنا.",
  "الصيغة المؤنثة الرسمية في كيبيك لاسم المهنة."),
 ("Je porte un pull chaud.", "Je porte un chandail chaud.",
  "quebec_chandail",
  "ألبس كنزة دافئة", "I am wearing a warm sweater.",
  "Son chandail est bleu.",
  "كنزته زرقاء.",
  "الكنزة في كيبيك بمفردة محلية مفضلة، والصورة الأخرى مستعملة ومفهومة أيضاً."),
 ("Je mets un bonnet en hiver.", "Je mets une tuque en hiver.",
  "quebec_tuque",
  "ألبس قبعة شتوية في الشتاء", "I wear a winter hat in winter.",
  "Sa tuque est rouge.",
  "قبعته الشتوية حمراء.",
  "القبعة الشتوية في كيبيك بمفردة محلية، والصورة الأخرى أوروبية الأسلوب."),
 ("Mes baskets sont neuves.", "Mes espadrilles sont neuves.",
  "quebec_espadrilles",
  "حذائي الرياضي جديد", "My running shoes are new.",
  "Ses espadrilles sont confortables.",
  "حذاؤه الرياضي مريح.",
  "الحذاء الرياضي في كيبيك بمفردة محلية، والصورة الأخرى أوروبية الأسلوب."),
 ("Mes chaussettes sont dans le tiroir.", "Mes bas sont dans le tiroir.",
  "quebec_bas",
  "جواربي في الدرج", "My socks are in the drawer.",
  "Ses bas sont en laine.",
  "جواربه من الصوف.",
  "الجوارب في كيبيك بهذه المفردة القصيرة مفضلة، والصورة الأخرى مستعملة ومفهومة أيضاً."),
 ("La poubelle est pleine.", "Le bac de vidanges est plein.",
  "quebec_vidanges",
  "حاوية النفايات ممتلئة", "The garbage bin is full.",
  "On sort les vidanges le lundi.",
  "نخرج النفايات يوم الاثنين.",
  "النفايات في كيبيك بمفردة محلية مفضلة، والصورة الأخرى مستعملة ومفهومة أيضاً."),
 ("Le ferry traverse le fleuve.", "Le traversier traverse le fleuve.",
  "quebec_traversier",
  "تعبر العبّارة النهر", "The boat crosses the river.",
  "Le traversier part à midi.",
  "تنطلق العبّارة ظهراً.",
  "العبّارة في كيبيك بمفردة محلية، والصورة الأخرى أوروبية الأسلوب."),
 ("Le magasin est au premier étage, un étage au-dessus de la rue.",
  "Le magasin est au premier étage, au niveau de la rue.",
  "quebec_premier_etage",
  "المتجر في الطابق الأول بمستوى الشارع",
  "The store is on the first floor, at street level.",
  "La pharmacie est au premier étage.",
  "الصيدلية في الطابق الأول بمستوى الشارع.",
  "ترقيم الطوابق في كيبيك يبدأ من مستوى الشارع، خلاف الترقيم الأوروبي."),
 ("Le cours commence à 9h30.", "Le cours commence à 9 h 30.",
  "quebec_hour_format",
  "يبدأ الدرس في الساعة التاسعة والنصف",
  "The class starts at 9:30.",
  "Le train part à 14 h 05.",
  "ينطلق القطار في الساعة الثانية وخمس دقائق بعد الظهر.",
  "كتابة الساعة رسمياً في كيبيك بمسافات حول حرف الساعة."),
 ("Le livre coûte $20.", "Le livre coûte 20 $.",
  "quebec_dollar_format",
  "ثمن الكتاب عشرون دولاراً", "The book costs twenty dollars.",
  "Le billet coûte 15 $.",
  "ثمن التذكرة خمسة عشر دولاراً.",
  "علامة الدولار في كيبيك تأتي بعد المبلغ لا قبله."),
 ("Je suis vingt ans.", "J'ai vingt ans.", "avoir_age",
  "عمري عشرون سنة", "I am twenty years old.",
  "Elle a trente ans.",
  "عمرها ثلاثون سنة.",
  "العمر بفعل الملكية لا بفعل الكون."),
 ("J'ai allé au marché hier.", "Je suis allé au marché hier.",
  "passe_compose_etre",
  "ذهبت إلى السوق أمس", "I went to the market yesterday.",
  "Nous sommes partis tôt.",
  "غادرنا مبكراً.",
  "أفعال الحركة والبقاء تأخذ فعل الكون في الماضي المركب."),
 ("Elle est allé à l'école.", "Elle est allée à l'école.",
  "passe_compose_agreement",
  "ذهبت إلى المدرسة", "She went to school.",
  "Elles sont arrivées hier.",
  "وصلن أمس.",
  "اسم المفعول مع فعل الكون يطابق الفاعل جنساً وعدداً."),
 ("Je parle ne pas français.", "Je ne parle pas français.",
  "negation_ne_pas",
  "لا أتكلم الفرنسية", "I do not speak French.",
  "Il ne vient pas aujourd'hui.",
  "هو لا يأتي اليوم.",
  "أداة النفي تحيط بالفعل المصرف من الطرفين."),
 ("Il mange des pain.", "Il mange du pain.", "partitive_du",
  "يأكل خبزاً", "He eats bread.",
  "Je bois de l'eau.",
  "أشرب ماءً.",
  "الكمية غير المحددة بأداة التبعيض المناسبة لجنس الاسم."),
 ("Je vais à le parc.", "Je vais au parc.", "contraction_au",
  "أذهب إلى الحديقة", "I am going to the park.",
  "Elle va au bureau.",
  "هي تذهب إلى المكتب.",
  "حرف الاتجاه مع أداة التعريف المذكرة يندمجان في صورة واحدة."),
 ("C'est le livre de les élèves.", "C'est le livre des élèves.",
  "contraction_des",
  "هذا كتاب التلاميذ", "This is the students' book.",
  "La porte des classes est ouverte.",
  "باب الصفوف مفتوح.",
  "حرف الإضافة مع أداة تعريف الجمع يندمجان في صورة واحدة."),
 ("Donne-moi-le.", "Donne-le-moi.", "imperative_pronoun_order",
  "أعطني إياه", "Give it to me.",
  "Montre-le-nous, s'il te plaît.",
  "أرنا إياه من فضلك.",
  "في الأمر المثبت يأتي ضمير المفعول قبل ضمير المستفيد."),
 ("Il faut que tu viens demain.", "Il faut que tu viennes demain.",
  "subjunctive_il_faut",
  "يجب أن تأتي غداً", "You must come tomorrow.",
  "Il faut que nous partions tôt.",
  "يجب أن نغادر مبكراً.",
  "بعد صيغة الوجوب يأتي الفعل في صيغة الالتزام."),
 ("Je veux un café, s'il vous plaît.",
  "Je voudrais un café, s'il vous plaît.", "conditional_politeness",
  "أود قهوة من فضلك", "I would like a coffee, please.",
  "Je voudrais un verre d'eau.",
  "أود كوب ماء.",
  "الصيغة الشرطية ألطف في الطلب من صيغة الإرادة المباشرة."),
 ("Quand j'étais enfant, je suis allé à l'école à pied chaque jour.",
  "Quand j'étais enfant, j'allais à l'école à pied chaque jour.",
  "imparfait_habit",
  "حين كنت طفلاً كنت أذهب إلى المدرسة مشياً كل يوم",
  "When I was a child, I walked to school every day.",
  "Elle lisait chaque soir.",
  "كانت تقرأ كل مساء.",
  "العادة المتكررة في الماضي بالماضي المستمر لا بالماضي المركب."),
 ("J'ai habité ici depuis deux ans.", "J'habite ici depuis deux ans.",
  "depuis_present",
  "أسكن هنا منذ سنتين", "I have lived here for two years.",
  "Elle travaille ici depuis lundi.",
  "هي تعمل هنا منذ يوم الاثنين.",
  "الفعل المستمر حتى الآن مع منذ يبقى في الحاضر."),
 ("Je viens manger à l'instant.", "Je viens de manger à l'instant.",
  "venir_de_recent",
  "أكلت للتو", "I have just eaten.",
  "Elle vient de partir.",
  "غادرت للتو.",
  "الحدث القريب جداً بصيغة المجيء مع حرف ثم مصدر."),
 ("Je suis en train lire.", "Je suis en train de lire.",
  "en_train_de",
  "أنا أقرأ الآن", "I am reading right now.",
  "Nous sommes en train de travailler.",
  "نحن نعمل الآن.",
  "صيغة الحدث الجاري تحتاج الحرف قبل المصدر."),
 ("Il a deux livres sur la table.", "Il y a deux livres sur la table.",
  "il_y_a",
  "يوجد كتابان على الطاولة", "There are two books on the table.",
  "Il y a un parc près d'ici.",
  "توجد حديقة قرب هنا.",
  "الوجود بصيغة خاصة لا بفعل الملكية وحده."),
 ("C'est professeur.", "Il est professeur.", "il_est_profession",
  "هو معلم", "He is a teacher.",
  "C'est mon professeur.",
  "هذا معلمي.",
  "المهنة وحدها بعد ضمير الغائب، وصيغة هذا مع اسم معرف."),
 ("Quelle est ton nom ?", "Quel est ton nom ?", "quel_agreement",
  "ما اسمك؟", "What is your name?",
  "Quelle est ton adresse ?",
  "ما عنوانك؟",
  "أداة السؤال تطابق الاسم الذي بعدها جنساً."),
 ("Tout les élèves sont là.", "Tous les élèves sont là.",
  "tous_agreement",
  "كل التلاميذ هنا", "All the students are here.",
  "Toutes les portes sont fermées.",
  "كل الأبواب مغلقة.",
  "كلمة الكل تطابق الاسم جنساً وعدداً."),
 ("Je n'ai pas aucun livre.", "Je n'ai aucun livre.",
  "aucun_negation",
  "ليس عندي أي كتاب", "I have no book.",
  "Aucun élève n'est absent.",
  "لا تلميذ غائباً.",
  "كلمة النفي المطلقة تستغني عن أداة النفي الثانية."),
 ("Je ne vois pas personne.", "Je ne vois personne.",
  "personne_negation",
  "لا أرى أحداً", "I do not see anyone.",
  "Personne ne répond.",
  "لا أحد يرد.",
  "كلمة أحد في النفي تستغني عن أداة النفي الثانية."),
 ("Il est plus meilleur que moi.", "Il est meilleur que moi.",
  "comparative_meilleur",
  "هو أفضل مني", "He is better than me.",
  "Ce livre est meilleur que l'autre.",
  "هذا الكتاب أفضل من الآخر.",
  "صيغة الأفضلية لا تجمع مع أداة الزيادة."),
 ("Si je serai libre, je viendrai.", "Si je suis libre, je viendrai.",
  "si_clause_present",
  "إذا كنت حراً سآتي", "If I am free, I will come.",
  "Si tu viens, nous mangerons ensemble.",
  "إذا جئت سنأكل معاً.",
  "بعد أداة الشرط الحاضر لا المستقبل."),
 ("Le livre que je parle est nouveau.", "Le livre dont je parle est nouveau.",
  "relative_dont",
  "الكتاب الذي أتكلم عنه جديد", "The book I am talking about is new.",
  "La ville dont je viens est petite.",
  "المدينة التي آتي منها صغيرة.",
  "ضمير الوصل الخاص بما يأتي بعد حرف الإضافة."),
 ("Je sais ce que se passe.", "Je sais ce qui se passe.",
  "ce_qui",
  "أعرف ما يحدث", "I know what is happening.",
  "Dis-moi ce que tu veux.",
  "قل لي ماذا تريد.",
  "صيغة الفاعل لما يحدث، وصيغة المفعول لما تريده."),
 ("Je vais en Canada.", "Je vais au Canada.", "pays_au",
  "أذهب إلى كندا", "I am going to Canada.",
  "Elle habite au Québec.",
  "هي تسكن في كيبيك.",
  "البلد المذكر مع حرف الاتجاه المندمج، والمؤنث مع حرف آخر."),
 ("Je suis chez la maison.", "Je suis à la maison.", "chez_maison",
  "أنا في البيت", "I am at home.",
  "Nous mangeons chez Marie.",
  "نأكل عند ماري.",
  "بيت الشخص باسمه مع حرف العند، والبيت وحده بحرف المكان."),
 ("Je joue du soccer.", "Je joue au soccer.", "jouer_a_sport",
  "ألعب كرة القدم", "I play soccer.",
  "Nous jouons au hockey.",
  "نلعب الهوكي.",
  "الرياضة بحرف الاتجاه قبل اسم اللعبة، والكرة في كيبيك بهذا الاسم."),
 ("Je téléphone mon ami.", "Je téléphone à mon ami.",
  "telephoner_a",
  "أتصل بصديقي هاتفياً", "I call my friend.",
  "Elle répond à sa sœur.",
  "هي ترد على أختها.",
  "فعل الاتصال يطلب حرف الاتجاه قبل الشخص."),
 ("Je manque toi.", "Tu me manques.", "manquer_construction",
  "أفتقدك", "I miss you.",
  "Vous nous manquez beaucoup.",
  "نفتقدكم كثيراً.",
  "المفتقد فاعل في الفرنسية والمفتقِد ضمير مفعول."),
 ("Je sais Marie depuis longtemps.", "Je connais Marie depuis longtemps.",
  "connaitre_personne",
  "أعرف ماري منذ زمن طويل", "I have known Marie for a long time.",
  "Je sais la réponse.",
  "أعرف الجواب.",
  "معرفة الأشخاص والمألوف بفعل، ومعرفة الحقائق والمهارات بفعل آخر."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Bonjour !", "greeting", "neutral", "مرحباً", "Hello!",
  "Bonjour, comment allez-vous ?", "مرحباً، كيف حالك؟",
  "تحية النهار العامة."),
 ("Salut !", "greeting", "informal", "أهلاً", "Hi!",
  "Salut, ça va ?", "أهلاً، كيف الحال؟",
  "تحية ودية بين الأصدقاء."),
 ("Bonsoir !", "greeting", "neutral", "مساء الخير", "Good evening!",
  "Bonsoir, bienvenue chez nous.", "مساء الخير، أهلاً بك عندنا.",
  "تحية المساء."),
 ("Bonne journée !", "greeting", "neutral", "نهارك سعيد", "Have a good day!",
  "Bonne journée et à demain !", "نهارك سعيد وإلى الغد!",
  "وداع نهاري لطيف."),
 ("À demain !", "farewell", "neutral", "إلى الغد", "See you tomorrow!",
  "À demain matin !", "إلى صباح الغد!",
  "وداع اللقاء القريب."),
 ("À bientôt !", "farewell", "neutral", "إلى اللقاء قريباً",
  "See you soon!",
  "À bientôt, prends soin de toi.", "إلى اللقاء قريباً، اعتن بنفسك.",
  "وداع عام بلا موعد محدد."),
 ("Comment allez-vous ?", "politeness", "formal", "كيف حالك؟",
  "How are you?",
  "Bonjour, comment allez-vous aujourd'hui ?",
  "مرحباً، كيف حالك اليوم؟",
  "صيغة الاحترام للسؤال عن الحال."),
 ("Comment vas-tu ?", "politeness", "informal", "كيف حالك؟",
  "How are you?",
  "Salut, comment vas-tu ce matin ?", "أهلاً، كيف حالك هذا الصباح؟",
  "صيغة الود للسؤال عن الحال."),
 ("Je vais très bien, merci.", "politeness", "neutral",
  "أنا بخير جداً، شكراً", "I am very well, thank you.",
  "Je vais très bien, merci, et toi ?", "أنا بخير جداً، شكراً، وأنت؟",
  "جواب عام عن الحال."),
 ("Et vous ?", "politeness", "formal", "وأنت؟", "And you?",
  "Je vais bien, merci. Et vous ?", "أنا بخير، شكراً. وأنت؟",
  "رد السؤال بصيغة الاحترام."),
 ("S'il vous plaît.", "politeness", "formal", "من فضلك", "Please.",
  "Un café, s'il vous plaît.", "قهوة من فضلك.",
  "صيغة الاحترام للطلب."),
 ("S'il te plaît.", "politeness", "informal", "من فضلك", "Please.",
  "Passe-moi le livre, s'il te plaît.", "ناولني الكتاب من فضلك.",
  "صيغة الود للطلب."),
 ("Merci beaucoup.", "politeness", "neutral", "شكراً جزيلاً",
  "Thank you very much.",
  "Merci beaucoup pour ton aide.", "شكراً جزيلاً على مساعدتك.",
  "شكر قوي عام."),
 ("De rien.", "politeness", "neutral", "عفواً", "You are welcome.",
  "De rien, avec plaisir.", "عفواً، بكل سرور.",
  "جواب الشكر العام."),
 ("Excusez-moi.", "politeness", "formal", "عذراً", "Excuse me.",
  "Excusez-moi, où est la gare ?", "عذراً، أين المحطة؟",
  "صيغة الاحترام للفت الانتباه."),
 ("Pardon.", "politeness", "neutral", "آسف", "Sorry.",
  "Pardon, je suis en retard.", "آسف، أنا متأخر.",
  "اعتذار قصير عام."),
 ("Je m'appelle Marie.", "introduction", "neutral", "اسمي ماري",
  "My name is Marie.",
  "Bonjour, je m'appelle Marie.", "مرحباً، اسمي ماري.",
  "تقديم الاسم."),
 ("Je viens du Québec.", "introduction", "neutral", "أنا من كيبيك",
  "I come from Quebec.",
  "Je viens du Québec et j'habite à Montréal.",
  "أنا من كيبيك وأسكن في مونتريال.",
  "تقديم مكان الأصل."),
 ("J'habite à Montréal.", "introduction", "neutral", "أسكن في مونتريال",
  "I live in Montreal.",
  "J'habite à Montréal depuis deux ans.", "أسكن في مونتريال منذ سنتين.",
  "تقديم مكان السكن."),
 ("Je parle français et anglais.", "introduction", "neutral",
  "أتكلم الفرنسية والإنجليزية", "I speak French and English.",
  "Je parle français et anglais au travail.",
  "أتكلم الفرنسية والإنجليزية في العمل.",
  "ذكر اللغات المتكلمة."),
 ("Enchanté de faire votre connaissance.", "introduction", "formal",
  "سعيد بمعرفتك", "Pleased to meet you.",
  "Enchanté de faire votre connaissance, madame.",
  "سعيد بمعرفتك يا سيدتي.",
  "صيغة الاحترام عند التعارف."),
 ("Quel âge as-tu ?", "introduction", "informal", "كم عمرك؟",
  "How old are you?",
  "Quel âge as-tu, toi ?", "كم عمرك أنت؟",
  "سؤال العمر بصيغة الود."),
 ("Où sont les toilettes ?", "directions", "neutral",
  "أين الحمام؟", "Where is the washroom?",
  "Excusez-moi, où sont les toilettes ?", "عذراً، أين الحمام؟",
  "سؤال المكان الأساسي."),
 ("C'est loin d'ici ?", "directions", "neutral", "هل هو بعيد من هنا؟",
  "Is it far from here?",
  "La gare, c'est loin d'ici ?", "المحطة، هل هي بعيدة من هنا؟",
  "سؤال المسافة."),
 ("Tournez à gauche.", "directions", "formal", "انعطف يساراً",
  "Turn left.",
  "Tournez à gauche au coin.", "انعطف يساراً عند الزاوية.",
  "إرشاد اتجاه بصيغة الاحترام."),
 ("Allez tout droit.", "directions", "formal", "اذهب مستقيماً",
  "Go straight ahead.",
  "Allez tout droit jusqu'au parc.", "اذهب مستقيماً حتى الحديقة.",
  "إرشاد اتجاه عام."),
 ("C'est à côté de la pharmacie.", "directions", "neutral",
  "إنه بجانب الصيدلية", "It is next to the pharmacy.",
  "La banque est à côté de la pharmacie.", "المصرف بجانب الصيدلية.",
  "وصف المكان بالمجاورة."),
 ("Je cherche la gare.", "directions", "neutral", "أبحث عن المحطة",
  "I am looking for the station.",
  "Je cherche la gare, s'il vous plaît.", "أبحث عن المحطة من فضلك.",
  "طلب إرشاد لمكان."),
 ("Combien ça coûte ?", "store", "neutral", "كم ثمن هذا؟",
  "How much does this cost?",
  "Ce livre, combien ça coûte ?", "هذا الكتاب، كم ثمنه؟",
  "سؤال الثمن العام."),
 ("C'est trop cher.", "store", "neutral", "هذا غالٍ جداً",
  "That is too expensive.",
  "Ce manteau est trop cher.", "هذا المعطف غالٍ جداً.",
  "تعليق على الثمن المرتفع."),
 ("Je voudrais payer par carte.", "store", "neutral",
  "أود الدفع بالبطاقة", "I would like to pay by card.",
  "Je voudrais payer par carte, s'il vous plaît.",
  "أود الدفع بالبطاقة من فضلك.",
  "طلب الدفع بالبطاقة."),
 ("Avez-vous une taille plus grande ?", "store", "formal",
  "هل عندك مقاس أكبر؟", "Do you have a larger size?",
  "Avez-vous une taille plus grande en bleu ?",
  "هل عندك مقاس أكبر باللون الأزرق؟",
  "سؤال المقاس بصيغة الاحترام."),
 ("Le magasin ouvre à neuf heures.", "store", "neutral",
  "يفتح المتجر في الساعة التاسعة", "The store opens at nine o'clock.",
  "Le magasin ouvre à neuf heures le samedi.",
  "يفتح المتجر في الساعة التاسعة يوم السبت.",
  "ذكر ساعة الفتح."),
 ("Je regarde seulement, merci.", "store", "neutral",
  "أنظر فقط، شكراً", "I am just looking, thank you.",
  "Je regarde seulement, merci beaucoup.", "أنظر فقط، شكراً جزيلاً.",
  "رد لطيف في المتجر."),
 ("Je voudrais un café, s'il vous plaît.", "food", "formal",
  "أود قهوة من فضلك", "I would like a coffee, please.",
  "Bonjour, je voudrais un café, s'il vous plaît.",
  "مرحباً، أود قهوة من فضلك.",
  "طلب مهذب في المقهى."),
 ("L'addition, s'il vous plaît.", "food", "formal",
  "الفاتورة من فضلك", "The bill, please.",
  "L'addition, s'il vous plaît, merci.", "الفاتورة من فضلك، شكراً.",
  "طلب فاتورة المطعم."),
 ("C'est délicieux.", "food", "neutral", "هذا لذيذ", "This is delicious.",
  "Ce souper est délicieux.", "هذا العشاء لذيذ.",
  "مدح الطعام."),
 ("Je prends le souper à la maison.", "food", "neutral",
  "أتناول العشاء في البيت", "I have dinner at home.",
  "Ce soir, je prends le souper à la maison.",
  "هذا المساء أتناول العشاء في البيت.",
  "وجبة المساء باسمها الكيبيكي."),
 ("Le déjeuner est prêt.", "food", "neutral", "الفطور جاهز",
  "Breakfast is ready.",
  "Venez, le déjeuner est prêt.", "تعالوا، الفطور جاهز.",
  "وجبة الصباح باسمها الكيبيكي."),
 ("Sans sucre, s'il vous plaît.", "food", "formal",
  "بلا سكر من فضلك", "Without sugar, please.",
  "Un thé sans sucre, s'il vous plaît.", "شاي بلا سكر من فضلك.",
  "طلب بلا سكر."),
 ("Quelle heure est-il ?", "time", "neutral", "كم الساعة؟",
  "What time is it?",
  "Pardon, quelle heure est-il ?", "آسف، كم الساعة؟",
  "سؤال الوقت العام."),
 ("Il est midi.", "time", "neutral", "إنها الساعة الثانية عشرة ظهراً",
  "It is noon.",
  "Il est midi, allons dîner.", "إنها الثانية عشرة ظهراً، لنذهب للغداء.",
  "ذكر وقت الظهر ووجبته الكيبيكية."),
 ("Le cours commence à neuf heures.", "time", "neutral",
  "يبدأ الدرس في الساعة التاسعة", "The class starts at nine o'clock.",
  "Le cours commence à neuf heures précises.",
  "يبدأ الدرس في الساعة التاسعة تماماً.",
  "ذكر ساعة البدء."),
 ("C'est lundi aujourd'hui.", "time", "neutral", "اليوم الاثنين",
  "Today is Monday.",
  "C'est lundi aujourd'hui, le magasin est ouvert.",
  "اليوم الاثنين، المتجر مفتوح.",
  "ذكر يوم الأسبوع."),
 ("À quelle heure pars-tu ?", "time", "informal",
  "في أي ساعة تغادر؟", "At what time are you leaving?",
  "À quelle heure pars-tu demain ?", "في أي ساعة تغادر غداً؟",
  "سؤال ساعة المغادرة بصيغة الود."),
 ("Il fait froid aujourd'hui.", "weather", "neutral",
  "الجو بارد اليوم", "It is cold today.",
  "Il fait froid aujourd'hui, mets ta tuque.",
  "الجو بارد اليوم، البس قبعتك الشتوية.",
  "وصف البرد مع مفردة كيبيكية."),
 ("Il neige beaucoup en hiver.", "weather", "neutral",
  "يثلج كثيراً في الشتاء", "It snows a lot in winter.",
  "Il neige beaucoup en hiver au Québec.",
  "يثلج كثيراً في الشتاء في كيبيك.",
  "وصف ثلج الشتاء."),
 ("Il fait soleil.", "weather", "neutral", "الجو مشمس", "It is sunny.",
  "Il fait soleil ce matin.", "الجو مشمس هذا الصباح.",
  "وصف الشمس."),
 ("Le vent est fort.", "weather", "neutral", "الريح قوية",
  "The wind is strong.",
  "Le vent est fort sur le fleuve.", "الريح قوية على النهر.",
  "وصف الريح."),
 ("Il pleut ce matin.", "weather", "neutral", "تمطر هذا الصباح",
  "It is raining this morning.",
  "Il pleut ce matin, prends ton parapluie.",
  "تمطر هذا الصباح، خذ مظلتك.",
  "وصف المطر."),
 ("Je suis en télétravail aujourd'hui.", "work", "neutral",
  "أعمل عن بعد اليوم", "I am working from home today.",
  "Je suis en télétravail aujourd'hui et demain.",
  "أعمل عن بعد اليوم وغداً.",
  "ذكر العمل عن بعد."),
 ("La réunion commence bientôt.", "work", "neutral",
  "يبدأ الاجتماع قريباً", "The meeting starts soon.",
  "La réunion commence bientôt, entrez.", "يبدأ الاجتماع قريباً، ادخلوا.",
  "ذكر قرب الاجتماع."),
 ("Je suis étudiante.", "school", "neutral", "أنا طالبة",
  "I am a student.",
  "Je suis étudiante en français.", "أنا طالبة في الفرنسية.",
  "تقديم صفة الطالبة."),
 ("J'ai un examen demain.", "school", "neutral", "عندي امتحان غداً",
  "I have an exam tomorrow.",
  "J'ai un examen demain matin.", "عندي امتحان غداً صباحاً.",
  "ذكر الامتحان القريب."),
 ("Pouvez-vous répéter, s'il vous plaît ?", "school", "formal",
  "هل يمكنك الإعادة من فضلك؟", "Can you repeat, please?",
  "Pouvez-vous répéter plus lentement, s'il vous plaît ?",
  "هل يمكنك الإعادة ببطء أكثر من فضلك؟",
  "طلب الإعادة بصيغة الاحترام."),
 ("Je ne comprends pas.", "school", "neutral", "لا أفهم",
  "I do not understand.",
  "Pardon, je ne comprends pas ce mot.", "آسف، لا أفهم هذه الكلمة.",
  "تصريح عدم الفهم."),
 ("Je suis fatigué.", "health", "neutral", "أنا متعب", "I am tired.",
  "Je suis fatigué ce soir.", "أنا متعب هذا المساء.",
  "ذكر التعب."),
 ("J'ai mal à la tête.", "health", "neutral", "رأسي يؤلمني",
  "I have a headache.",
  "J'ai mal à la tête depuis midi.", "رأسي يؤلمني منذ الظهر.",
  "ذكر ألم الرأس."),
 ("Je prends l'autobus.", "travel", "neutral", "أركب الحافلة",
  "I take the bus.",
  "Je prends l'autobus chaque matin.", "أركب الحافلة كل صباح.",
  "ذكر وسيلة النقل."),
 ("Bienvenue chez nous !", "home", "neutral", "أهلاً بك عندنا",
  "Welcome to our home!",
  "Bienvenue chez nous, entrez !", "أهلاً بك عندنا، ادخل!",
  "ترحيب في البيت."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("à", "preposition_simple", "إلى", "to",
  "Je vais à l'école.", "أذهب إلى المدرسة.",
  "حرف الاتجاه والمكان والوقت."),
 ("de", "preposition_simple", "من", "from / of",
  "Je viens de Montréal.", "آتي من مونتريال.",
  "حرف الأصل والإضافة."),
 ("en", "preposition_simple", "في", "in",
  "Elle habite en ville.", "هي تسكن في المدينة.",
  "حرف المكان والبلد المؤنث والوسيلة."),
 ("dans", "preposition_simple", "في داخل", "in / inside",
  "Les clés sont dans le sac.", "المفاتيح في الحقيبة.",
  "حرف الداخل المحدد."),
 ("sur", "preposition_simple", "على", "on",
  "Le livre est sur la table.", "الكتاب على الطاولة.",
  "حرف السطح والموضوع."),
 ("sous", "preposition_simple", "تحت", "under",
  "Le chat est sous la table.", "القط تحت الطاولة.",
  "حرف الأسفل."),
 ("chez", "preposition_simple", "عند", "at someone's place",
  "Elle habite chez sa sœur.", "هي تسكن عند أختها.",
  "حرف بيت الشخص ومحله."),
 ("pour", "preposition_simple", "لأجل", "for",
  "Ce livre est pour toi.", "هذا الكتاب لك.",
  "حرف الغاية والمستفيد والمدة المقبلة."),
 ("avec", "preposition_simple", "مع", "with",
  "Je viens avec mon ami.", "آتي مع صديقي.",
  "حرف المصاحبة والوسيلة."),
 ("sans", "preposition_simple", "بلا", "without",
  "Je bois le café sans sucre.", "أشرب القهوة بلا سكر.",
  "حرف الغياب."),
 ("avant", "preposition_simple", "قبل", "before",
  "Avant le souper, je lis.", "قبل العشاء أقرأ.",
  "حرف التقدم في الوقت."),
 ("après", "preposition_simple", "بعد", "after",
  "Après le cours, je rentre.", "بعد الدرس أعود.",
  "حرف التأخر في الوقت."),
 ("pendant", "preposition_simple", "أثناء", "during",
  "Pendant le cours, nous écoutons.", "أثناء الدرس نستمع.",
  "حرف مدة الحدث."),
 ("depuis", "preposition_simple", "منذ", "since / for",
  "Je travaille depuis neuf heures.", "أعمل منذ الساعة التاسعة.",
  "حرف بداية المستمر حتى الآن."),
 ("entre", "preposition_simple", "بين", "between",
  "La chaise est entre la table et le mur.",
  "الكرسي بين الطاولة والحائط.",
  "حرف الوسط بين شيئين."),
 ("parmi", "preposition_simple", "بين", "among",
  "Parmi les élèves, elle est la plus jeune.",
  "بين التلاميذ هي الأصغر.",
  "حرف الوسط داخل جماعة."),
 ("contre", "preposition_simple", "ضد", "against",
  "La chaise est contre le mur.", "الكرسي ملاصق للحائط.",
  "حرف الملاصقة والمعارضة."),
 ("vers", "preposition_simple", "نحو", "toward",
  "Nous marchons vers le parc.", "نمشي نحو الحديقة.",
  "حرف الاتجاه العام."),
 ("derrière", "preposition_simple", "خلف", "behind",
  "Le jardin est derrière la maison.", "الحديقة خلف البيت.",
  "حرف الخلف."),
 ("devant", "preposition_simple", "أمام", "in front of",
  "L'auto est devant la maison.", "السيارة أمام البيت.",
  "حرف الأمام."),
 ("par", "preposition_simple", "عبر", "through / by",
  "Je passe par le parc.", "أمر عبر الحديقة.",
  "حرف المرور والوسيلة والفاعل في المجهول."),
 ("selon", "preposition_simple", "حسب", "according to",
  "Selon la carte, le parc est près d'ici.",
  "حسب الخريطة الحديقة قرب هنا.",
  "حرف المصدر والرأي."),
 ("malgré", "preposition_simple", "رغم", "despite",
  "Malgré la pluie, nous sortons.", "رغم المطر نخرج.",
  "حرف التناقض مع الواقع."),
 ("sauf", "preposition_simple", "عدا", "except",
  "Tous sont là sauf Marie.", "الكل هنا عدا ماري.",
  "حرف الاستثناء."),
 ("dès", "preposition_simple", "ابتداءً من", "as early as / from",
  "Dès demain, je commence.", "ابتداءً من الغد أبدأ.",
  "حرف البداية المبكرة."),
 ("à côté de", "preposition_compound", "بجانب", "next to",
  "La pharmacie est à côté de la gare.", "الصيدلية بجانب المحطة.",
  "تركيب المجاورة."),
 ("près de", "preposition_compound", "قرب", "near",
  "L'école est près de chez moi.", "المدرسة قرب بيتي.",
  "تركيب القرب."),
 ("loin de", "preposition_compound", "بعيداً عن", "far from",
  "Le parc est loin de la maison.", "الحديقة بعيدة عن البيت.",
  "تركيب البعد."),
 ("en face de", "preposition_compound", "مقابل", "across from",
  "La banque est en face de la gare.", "المصرف مقابل المحطة.",
  "تركيب المقابلة."),
 ("au-dessus de", "preposition_compound", "فوق", "above",
  "La lampe est au-dessus de la table.", "المصباح فوق الطاولة.",
  "تركيب الأعلى بلا ملاصقة."),
 ("au-dessous de", "preposition_compound", "أسفل", "below",
  "Le niveau de l'eau est au-dessous de la marque.", "مستوى الماء أسفل العلامة.",
  "تركيب الأسفل بلا ملاصقة."),
 ("au milieu de", "preposition_compound", "في وسط", "in the middle of",
  "L'arbre est au milieu de la cour.", "الشجرة في وسط الساحة.",
  "تركيب الوسط."),
 ("à gauche de", "preposition_compound", "يسار", "to the left of",
  "La porte est à gauche de la fenêtre.", "الباب يسار النافذة.",
  "تركيب جهة اليسار."),
 ("à droite de", "preposition_compound", "يمين", "to the right of",
  "Le bureau est à droite de la porte.", "المكتب يمين الباب.",
  "تركيب جهة اليمين."),
 ("jusqu'à", "preposition_compound", "حتى", "until",
  "Je travaille jusqu'à cinq heures.", "أعمل حتى الساعة الخامسة.",
  "تركيب نهاية الوقت والمكان."),
 ("à cause de", "preposition_compound", "بسبب", "because of",
  "Le cours est annulé à cause de la neige.",
  "ألغي الدرس بسبب الثلج.",
  "تركيب السبب السلبي غالباً."),
 ("grâce à", "preposition_compound", "بفضل", "thanks to",
  "Grâce à ton aide, je comprends.", "بفضل مساعدتك أفهم.",
  "تركيب السبب الإيجابي."),
 ("au lieu de", "preposition_compound", "بدلاً من", "instead of",
  "Je prends de l'eau au lieu de café.", "آخذ ماءً بدلاً من القهوة.",
  "تركيب الاستبدال."),
 ("en plus de", "preposition_compound", "إضافة إلى", "in addition to",
  "En plus de l'anglais, elle parle français.",
  "إضافة إلى الإنجليزية تتكلم الفرنسية.",
  "تركيب الزيادة."),
 ("par rapport à", "preposition_compound", "مقارنة بـ",
  "compared to",
  "Par rapport à hier, il fait plus froid.",
  "مقارنة بالأمس الجو أبرد.",
  "تركيب المقارنة."),
]

SCHEMA = """# Schema v1 المقترح — fr_CA (muse-agent3)

- الحالة: مقترح بانتظار اعتماد أمل. لا مخطط أصلي مرئي في
  claude-dev، ولا أدّعي أن هذا مخططها.
- الأعداد: أخطاء 50، عبارات 60، حروف جر 40 = 150 سجلاً،
  كاللغات السابقة.
- كل سجل: id متسلسل، section، lang=fr_CA، script=Latn، register،
  ar_meaning، en_meaning، example_fr_CA، example_ar، note_ar،
  native_reviewed=false، proprietary_safe=true،
  source=original_authored_v1.
- أخطاء: wrong_fr_CA وcorrect_fr_CA وerror_type. الأشكال الأوروبية
  الدخيلة لا تظهر إلا في wrong_fr_CA ويفحصها QA آلياً خارجها.
  سجلات التفضيل الكيبيكي تصرّح في ملاحظاتها أن الصورة الأخرى
  أوروبية الأسلوب أو عامية ومفهومة في كيبيك، لا خطأ في الفرنسية كلها.
- عبارات: phrase_fr_CA وcategory.
- حروف جر: preposition_fr_CA وgoverned_case يحمل نوع التركيب
  (preposition_simple / preposition_compound) لأن الفرنسية لا تحكم
  حالة اسمية بعد حرف الجر؛ مصرّح لا مخترع.
- دلتا fr_CA: فرنسية كيبيك القياسية المكتوبة وحدها. نهاية الأسبوع
  والبريد الإلكتروني والتسوق وموقف السيارات والهاتف المحمول بمفردات
  محلية، وجبات اليوم مزاحة (فطور صباحاً وغداء ظهراً وعشاء مساءً)،
  كلمة السيارة العامية موثقة كمنطوقة لا قياسية، أسماء مهن مؤنثة
  رسمية، كنزة وقبعة شتوية وحذاء رياضي وجوارب ونفايات وعبّارة
  بمفردات محلية، ترقيم الطوابق من مستوى الشارع، كتابة الساعة
  بمسافات، وعلامة الدولار بعد المبلغ.
- صفر دلالة دينية ومخالفات وIPA ورومنة و«حضرتك»، وتنوين الفتح
  على الألف دائماً، ومحتوى أصلي.
"""

CARD = """# بطاقة دلتا fr_CA — الفرنسية الكندية/الكيبيكية القياسية

- اللغة والخط: fr_CA، Latn، فرنسية كيبيك القياسية المكتوبة وحدها.
  لا فرنسية أوروبية في الصور الصحيحة؛ الأشكال الأوروبية الدخيلة في
  حقل الخطأ فقط بفحص آلي.
- مفردات محلية: نهاية الأسبوع بصيغة فرنسية كاملة، البريد
  الإلكتروني، التسوق، موقف السيارات، الهاتف المحمول (والمحمول وحده
  حاسوب محمول غالباً)، كنزة، قبعة شتوية، حذاء رياضي، جوارب،
  نفايات، عبّارة، كرة القدم باسمها الإنجليزي الأصل الشائع.
- وجبات مزاحة: الفطور صباحاً، الغداء ظهراً، العشاء مساءً،
  بأسمائها الكيبيكية في الأخطاء والعبارات.
- العامي موثق لا قياسي: كلمة السيارة العامية في الكلام المنطوق
  فقط، والقياسية المكتوبة هي المصححة في سجلها.
- مخاطبة: صيغة الود للأصدقاء والعائلة، وصيغة الاحترام للغرباء
  والخدمات، وكلاهما في العبارات بوسم register مصرّح.
- تأنيث رسمي: أسماء المهن المؤنثة بصيغ كاملة رسمية في كيبيك.
- ترقيم وتنسيق: الطابق الأول بمستوى الشارع، الساعة بمسافات حول
  حرفها، علامة الدولار بعد المبلغ.
- حدود: اللهجات المنطوقة داخل كيبيك غير مغطاة، والشيوع حكم
  تحريري، ولا مراجعة ناطق أصلي.
"""

ERRORS = """# ملف أخطاء fr_CA المتراكم (muse-agent3)

## FRCA-ERR-001 — دلتا كيبيك لا أوروبية
- اللغة: fr_CA. الوصف: نهاية الأسبوع والبريد والتسوق والموقف
  والهاتف والكنزة والقبعة والحذاء والجوارب والنفايات والعبّارة
  بمفردات كيبيكية، والصور الأوروبية في حقل الخطأ فقط.
- الدليل الحرفي: FRCA-MIS-001..006 وFRCA-MIS-012..017.
- التصنيف: دلتا لهجة.
- الحل الدائم: قائمة أشكال دخيلة موثقة في QA لا تعتمد على العين.
- حكم أمل:

## FRCA-ERR-002 — وجبات مزاحة وعامي موثق
- اللغة: fr_CA. الوصف: الفطور صباحاً والغداء ظهراً والعشاء
  مساءً بأسمائها الكيبيكية، وكلمة السيارة العامية منطوقة لا
  قياسية مكتوبة، وملاحظات السجلات تصرّح بحدود الحكم.
- الدليل الحرفي: FRCA-MIS-006..009 وFRCA-PHR-038..040.
- التصنيف: دلتا لهجة وregister.
- الحل الدائم: كل سجل تفضيل أو عامي يصرّح في ملاحظته بحدوده.
- حكم أمل:

## FRCA-ERR-003 — مستبعدات بالفلتر من التصميم
- اللغة: fr_CA. الوصف: الوداع ذو الجذر الديني وتمني الحظ
  استبعدا من التصميم واستعمل وداعا اللقاء القريب والغد.
- الدليل الحرفي: صفر مستبعدات بعد الإنتاج، والاختبار السلبي
  في QA يمسك الجذور حرفياً.
- التصنيف: فلتر.
- الحل الدائم: جذور كاملة بحدود كلمة وكلمات بريئة مختبرة.
- حكم أمل:

## FRCA-ERR-004 — كلمات بريئة ملتبسة
- اللغة: fr_CA. الوصف: كلمات بريئة يقع جذر محظور قربها صدفة
  مبرأة بفحص دقيق لا بحذف الجذر، وهي ضمن كلمات البراءة في QA.
- الدليل الحرفي: صفر إصابات على كلمات البراءة في QA.
- التصنيف: فلتر.
- الحل الدائم: حدود كلمة في الفلتر وكلمات بريئة مختبرة آلياً.
- حكم أمل:

## FRCA-ERR-005 — Dual-Pass
- اللغة: fr_CA. الوصف: مراجع مستقل راجع الـ150 كلها فوجد
  146 نظيفاً و4 أخطاء مؤكدة صُححت كلها في الباني: مثال آلة
  موسيقية محظور في سجل الرياضة استُبدل بمثال هوكي، ووسما
  register لصيغتي احترام، وترجمة حرف الابتداء. وطُبقت ملاحظات
  دقة: تليين ملاحظات ثلاث مفردات مستعملة في كيبيك أيضاً، قيد
  مستوى الشارع في مثال الطابق، وأمثلة أدق لثلاثة حروف جر.
- الدليل الحرفي: QA صفر بعد إعادة البناء من الأقسام الثلاثة.
- التصنيف: جودة.
- الحل الدائم: إصلاح المصدر وإعادة بناء وQA حتى صفر.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة fr_CA — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد اللغات
  السابقة (أخطاء 50، عبارات 60، حروف جر 40) بانتظار اعتماد أمل،
  بفرنسية كيبيك القياسية المكتوبة وحدها. دلتا موثقة: مفردات
  محلية لنهاية الأسبوع والبريد والتسوق والموقف والهاتف والملابس
  والنفايات والعبّارة، وجبات مزاحة، عامي السيارة موثق كمنطوق،
  تأنيث مهن رسمي، ترقيم طوابق من الشارع، تنسيق ساعة ودولار،
  وأشكال أوروبية في حقل الخطأ فقط بفحص دخيل آلي، ولا حكم حالة
  بل نوع تركيب مصرّح في حقل الحالة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة. توزيع register في العبارات:
  {reg_counts}. الأخطاء وحروف الجر neutral.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الوداع والتمني الحدوديان
  استبعدا من التصميم وموثقان في ERRORS.md. الاختبار السلبي
  والبراءة وفحص الأشكال الدخيلة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال فرنسي أصلي وترجمته العربية
  وملاحظة، native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة داخل
  كيبيك غير مغطاة، الشيوع حكم تحريري بلا إحصاء، اعتماد
  المخطط معلق عند أمل. QA الآلي يثبت الشكل والفلتر والأعداد
  والمعرفات لا الصحة الدلالية الكاملة.

## بصمات SHA-256 (كل ملفات التسليم عدا هذا التقرير نفسه)
| الملف | الحجم بالبايت | SHA-256 |
|---|---:|---|
{rows}

بصمة REPORT.md نفسه تحسب خارجياً بعد التوليد وتذكر في تقرير التسليم،
لأن الملف لا يستطيع تضمين بصمته الذاتية.
"""


def base(rid, section, register, ar, en, example, example_ar, note):
    return {"id": rid, "section": section, "lang": "fr_CA",
            "script": "Latn", "register": register, "ar_meaning": ar,
            "en_meaning": en, "example_fr_CA": example,
            "example_ar": example_ar, "note_ar": note,
            "native_reviewed": False, "proprietary_safe": True,
            "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in \
            enumerate(MISTAKES, 1):
        r = base(f"FRCA-MIS-{i:03d}", "mistakes", "neutral", ar, en,
                 ex, ex_ar, note)
        r.update(wrong_fr_CA=wrong, correct_fr_CA=correct,
                 error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in \
            enumerate(PHRASES, 1):
        r = base(f"FRCA-PHR-{i:03d}", "phrases", reg, ar, en, ex,
                 ex_ar, note)
        r.update(phrase_fr_CA=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in \
            enumerate(PREPOSITIONS, 1):
        r = base(f"FRCA-PREP-{i:03d}", "prepositions", "neutral",
                 ar, en, ex, ex_ar, note)
        r.update(preposition_fr_CA=form, governed_case=constr)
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
    qa_src = (HERE / "qa_fr_ca.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "fr_CA"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "fr_CA",
                   "language_name": "Canadian French",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_fr_ca.py").write_bytes(builder_src)
        (folder / "qa_fr_ca.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-fr_CA.md").write_text(
            CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_fr_ca.py",
                     "qa_fr_ca.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-fr_CA.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               reg_counts=reg_counts,
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/fr_CA: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
