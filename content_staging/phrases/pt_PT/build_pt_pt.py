#!/usr/bin/env python3
"""Builder for pt_PT (European Portuguese) mistakes/phrases/
prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id/en_GB/
es_419 counts (50/60/40), awaiting Amal's approval; not claimed to be
her schema. European Portuguese only (pt_PT), Latin script (Latn);
pt alone is Brazilian per the assignment delta.
Delta pt_PT: estar a + infinitive for an ongoing event (not the
Brazilian gerund); clitic placement European style (enclisis in plain
affirmatives, proclisis after negation and other attractors,
mesoclisis documented in formal written future/conditional without
overuse); tu informal, o senhor/a senhora formal, voce avoided in
correct forms because its value varies; European vocabulary
autocarro, comboio, telemovel, ecra, pequeno-almoco, casa de banho,
sumo, ananas, frigorifico, equipa, guarda-chuva, connosco, chegamos
with the European preterite accent in first-person plural -ar verbs.
Brazilian forms (onibus, celular, tela, banheiro, trem, suco,
abacaxi, geladeira, equipe, trabalhando, falando, fazendo) appear
only inside wrong_pt_PT where they are the taught error, and QA checks
that mechanically with an intruder-form list. Preference records
(clitic proclisis, existential ter, ir para for a short trip, missing
article before a possessive) declare in their notes that the other
form is Brazilian-style or colloquial, not an error in Portuguese as
a whole. Farewell/greeting forms with a religious root and the luck
wish are excluded by design under the filter; ate logo is used
instead. Portuguese governs no nominal case after prepositions, so
governed_case carries the construction type (preposition_simple /
preposition_compound), declared here rather than inventing case
government. Run from anywhere: python3 build_pt_pt.py regenerates all
three pt_PT deliveries.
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
 ("Estou trabalhando agora.", "Estou a trabalhar agora.",
  "estar_a_infinitive",
  "أعمل الآن", "I am working now.",
  "Ela está a ler um livro agora.",
  "هي تقرأ كتاباً الآن.",
  "في البرتغالية الأوروبية يأتي فعل الحال مع حرف ثم مصدر للحدث الجاري، لا صورة الاستمرار البرازيلية."),
 ("Não vejo-o hoje.", "Não o vejo hoje.", "clitic_after_negation",
  "لا أراه اليوم", "I do not see him today.",
  "Não a conheço bem.",
  "لا أعرفها جيداً.",
  "النفي يجذب الضمير المتصل قبل الفعل في الأوروبية."),
 ("Eu o vejo hoje.", "Eu vejo-o hoje.", "clitic_enclisis",
  "أراه اليوم", "I see him today.",
  "Ela conhece-me bem.",
  "هي تعرفني جيداً.",
  "في الجملة المثبتة العادية يلتصق الضمير بعد الفعل غالباً أوروبياً، وتقديمه أسلوب برازيلي."),
 ("Eu te darei o livro amanhã.", "Dar-te-ei o livro amanhã.",
  "mesoclisis_future",
  "سأعطيك الكتاب غداً", "I will give you the book tomorrow.",
  "Dir-lhe-ei a verdade amanhã.",
  "سأقول له الحقيقة غداً.",
  "في الكتابة الرسمية يدخل الضمير وسط صورة المستقبل، وفي الكلام اليومي صورة الذهاب مع المصدر أخف."),
 ("Eu estou professor.", "Eu sou professor.", "ser_profession",
  "أنا معلم", "I am a teacher.",
  "A minha irmã é médica nesta cidade.",
  "أختي طبيبة في هذه المدينة.",
  "المهنة والهوية بفعل الكون، لا بفعل الحال والمكان."),
 ("O livro é na mesa.", "O livro está na mesa.", "estar_place",
  "الكتاب على الطاولة", "The book is on the table.",
  "As chaves estão na cozinha.",
  "المفاتيح في المطبخ.",
  "مكان الشيء بفعل الحال والمكان، لا بفعل الكون."),
 ("Eu sou cansado hoje.", "Eu estou cansado hoje.", "estar_state",
  "أنا متعب اليوم", "I am tired today.",
  "Ela está contente hoje.",
  "هي مسرورة اليوم.",
  "الحالة المؤقتة بفعل الحال، والصفة الثابتة بفعل الكون."),
 ("Tem muita gente na rua.", "Há muita gente na rua.",
  "haver_existential",
  "يوجد أناس كثيرون في الشارع", "There are many people in the street.",
  "Há dois livros na mesa.",
  "يوجد كتابان على الطاولة.",
  "الوجود في الصورة القياسية بفعل خاص، واستعمال فعل الملكية للوجود عامي غالب برازيلياً."),
 ("A gente vamos ao mercado.", "A gente vai ao mercado.",
  "a_gente_agreement",
  "نذهب إلى السوق", "We go to the market.",
  "Nós vamos ao mercado hoje.",
  "نذهب إلى السوق اليوم.",
  "تعبير الناس يأخذ فعل المفرد، وضمير نحن يأخذ فعل الجمع."),
 ("Tu vai ao mercado?", "Tu vais ao mercado?", "tu_verb_form",
  "هل تذهب إلى السوق؟", "Are you going to the market?",
  "Tu falas português muito bem.",
  "أنت تتكلم البرتغالية جيداً جداً.",
  "للمخاطب الودي صورة فعل خاصة به."),
 ("O senhor queres um café?", "O senhor quer um café?",
  "formal_address_verb",
  "هل تريد قهوة؟", "Would you like a coffee?",
  "A senhora quer um café?",
  "هل تريد السيدة قهوة؟",
  "المخاطب الرسمي يأخذ فعل الغائب المفرد، لا فعل المخاطب الودي."),
 ("Vou para Lisboa amanhã e volto à noite.",
  "Vou a Lisboa amanhã e volto à noite.", "ir_a_short_trip",
  "أذهب إلى لشبونة غداً وأعود ليلاً",
  "I am going to Lisbon tomorrow and coming back at night.",
  "Vou ao Porto amanhã e volto à noite.",
  "أذهب إلى بورتو غداً وأعود ليلاً.",
  "الذهاب القصير مع حرف الاتجاه، والإقامة الطويلة مع حرف آخر، وهذا تفضيل أوروبي موثق."),
 ("Cheguei em Lisboa ontem.", "Cheguei a Lisboa ontem.",
  "chegar_a",
  "وصلت إلى لشبونة أمس", "I arrived in Lisbon yesterday.",
  "Chegámos ao Porto ontem.",
  "وصلنا إلى بورتو أمس.",
  "فعل الوصول يطلب حرف الاتجاه بعده، لا حرف المكان."),
 ("Gosto o livro.", "Gosto do livro.", "gostar_de",
  "يعجبني الكتاب", "I like the book.",
  "Gosto desta cidade.",
  "تعجبني هذه المدينة.",
  "فعل الإعجاب يطلب حرفاً بعده وينكمش مع أداة التعريف."),
 ("Preciso ajuda.", "Preciso de ajuda.", "precisar_de",
  "أحتاج إلى مساعدة", "I need help.",
  "Precisamos de tempo.",
  "نحتاج إلى وقت.",
  "فعل الحاجة يطلب حرفاً قبل الاسم بعده."),
 ("Não lembro o nome dele.", "Não me lembro do nome dele.",
  "lembrar_se_de",
  "لا أتذكر اسمه", "I do not remember his name.",
  "Lembro-me da tua casa.",
  "أتذكر بيتك.",
  "فعل التذكر انعكاسي ويطلب حرفاً بعده."),
 ("Sonhei de ti.", "Sonhei contigo.", "sonhar_com",
  "حلمت بك", "I dreamed about you.",
  "Sonhei com a minha família.",
  "حلمت بعائلتي.",
  "فعل الحلم يطلب حرف المصاحبة، وينكمش مع ضمير المخاطب."),
 ("O trabalho é por amanhã.", "O trabalho é para amanhã.",
  "para_deadline",
  "موعد العمل غداً", "The work is for tomorrow.",
  "Este livro é para o meu irmão.",
  "هذا الكتاب لأخي.",
  "الموعد النهائي والمتلقي بحرف الغرض، لا بحرف السبب والمقابل."),
 ("Paguei dez euros para o bilhete.", "Paguei dez euros pelo bilhete.",
  "por_exchange_price",
  "دفعت عشرة يوروهات ثمناً للتذكرة",
  "I paid ten euros for the ticket.",
  "Troquei o livro velho por um novo.",
  "استبدلت الكتاب القديم بواحد جديد.",
  "الثمن والمقابل بحرف ينكمش مع أداة التعريف."),
 ("Cheguei à duas horas.", "Cheguei há duas horas.", "ha_time_ago",
  "وصلت قبل ساعتين", "I arrived two hours ago.",
  "Ele saiu há dez minutos.",
  "خرج قبل عشر دقائق.",
  "الزمن المنقضي بفعل الوجود، لا بحرف الاتجاه."),
 ("Daqui há dois dias viajamos.", "Daqui a dois dias viajamos.",
  "a_future_time",
  "نسافر بعد يومين", "We travel in two days.",
  "Daqui a uma semana viajamos.",
  "نسافر بعد أسبوع.",
  "الزمن المستقبلي من الآن بحرف الاتجاه، لا بفعل الوجود."),
 ("É importante nós estudar todos os dias.",
  "É importante nós estudarmos todos os dias.",
  "personal_infinitive",
  "من المهم أن ندرس كل يوم", "It is important for us to study every day.",
  "Antes de saírem, fechem a porta.",
  "قبل أن تخرجوا، أغلقوا الباب.",
  "المصدر الشخصي يتصرف مع فاعله بوضوح في الأوروبية."),
 ("Quando eu chego a casa amanhã, ligo-te.",
  "Quando eu chegar a casa amanhã, ligo-te.",
  "future_subjunctive_quando",
  "عندما أصل إلى البيت غداً أتصل بك",
  "When I get home tomorrow, I will call you.",
  "Quando terminares a aula, saímos juntos.",
  "عندما تنهي الدرس نخرج معاً.",
  "الحدث المستقبلي بعد أداة الزمان بصورة مستقبل خاصة، والحاضر المعتاد بالحاضر."),
 ("Se eu vou amanhã, levo o livro.", "Se eu for amanhã, levo o livro.",
  "future_subjunctive_se",
  "إذا ذهبت غداً آخذ الكتاب", "If I go tomorrow, I will take the book.",
  "Se tiveres tempo, visita-me.",
  "إذا كان لديك وقت، زرني.",
  "الشرط المستقبلي بصورة خاصة، لا بصورة الحاضر."),
 ("Quero que tu vens amanhã.", "Quero que tu venhas amanhã.",
  "subjunctive_querer_que",
  "أريد أن تأتي غداً", "I want you to come tomorrow.",
  "Quero que vocês cheguem cedo.",
  "أريد أن تصلوا باكراً.",
  "الإرادة الموجهة إلى شخص آخر تطلب صورة الاحتمال بعده."),
 ("Talvez ele vem amanhã.", "Talvez ele venha amanhã.",
  "subjunctive_talvez",
  "ربما يأتي غداً", "Maybe he will come tomorrow.",
  "Talvez ela chegue amanhã.",
  "ربما تصل غداً.",
  "كلمة الاحتمال قبل الفعل تطلب صورة الاحتمال."),
 ("Não fala alto!", "Não fales alto!", "negative_imperative_tu",
  "لا تتكلم بصوت عالٍ!", "Do not speak loudly!",
  "Não chegues tarde, por favor.",
  "لا تتأخر، من فضلك.",
  "نهي المخاطب الودي بصورة الاحتمال، لا بصورة الأمر المثبت."),
 ("Fala mais devagar, por favor.", "Fale mais devagar, por favor.",
  "formal_imperative",
  "تكلم ببطء أكثر، من فضلك", "Speak more slowly, please.",
  "Entre, por favor, e sente-se.",
  "تفضل بالدخول واجلس، من فضلك.",
  "أمر المخاطب الرسمي بصورة الغائب، لا بصورة المخاطب الودي."),
 ("Gosto de este livro.", "Gosto deste livro.",
  "contraction_de_este",
  "يعجبني هذا الكتاب", "I like this book.",
  "Gosto desta rua.",
  "يعجبني هذا الشارع.",
  "حرف المنشأ ينكمش مع اسم الإشارة القريب في صورة واحدة."),
 ("Moro em esse bairro.", "Moro nesse bairro.",
  "contraction_em_esse",
  "أسكن في ذلك الحي", "I live in that neighbourhood.",
  "Moro nesse bairro há dois anos.",
  "أسكن في ذلك الحي منذ سنتين.",
  "حرف المكان ينكمش مع اسم الإشارة المتوسط في صورة واحدة."),
 ("Vou a o mercado.", "Vou ao mercado.", "contraction_a_o",
  "أذهب إلى السوق", "I go to the market.",
  "Vamos ao cinema hoje à noite.",
  "نذهب إلى السينما الليلة.",
  "حرف الاتجاه ينكمش مع أداة التعريف المذكرة."),
 ("Passo por o parque.", "Passo pelo parque.", "contraction_por_o",
  "أمر بالحديقة", "I pass through the park.",
  "Passámos pela ponte ontem.",
  "مررنا بالجسر أمس.",
  "حرف العبور ينكمش مع أداة التعريف في صورة خاصة."),
 ("Vens com eu?", "Vens comigo?", "comigo",
  "هل تأتي معي؟", "Are you coming with me?",
  "Ela vem connosco amanhã.",
  "هي تأتي معنا غداً.",
  "حرف المصاحبة ينكمش مع الضمائر في صور خاصة."),
 ("Mim vou ao mercado.", "Eu vou ao mercado.", "eu_subject",
  "أنا أذهب إلى السوق", "I go to the market.",
  "Ele e eu vamos juntos.",
  "هو وأنا نذهب معاً.",
  "ضمير الفاعل غير ضمير ما بعد الحرف."),
 ("Meu livro está na mesa.", "O meu livro está na mesa.",
  "article_possessive",
  "كتابي على الطاولة", "My book is on the table.",
  "A minha casa fica perto daqui.",
  "بيتي قريب من هنا.",
  "أداة التعريف قبل الملكية هي الغالبة أوروبياً، وغيابها أسلوب برازيلي."),
 ("A problema é difícil.", "O problema é difícil.", "o_problema",
  "المشكلة صعبة", "The problem is difficult.",
  "O tema da aula é interessante.",
  "موضوع الدرس مثير للاهتمام.",
  "بعض الأسماء مذكرة رغم انتهائها بحرف يوحي بالتأنيث."),
 ("A mapa está na parede.", "O mapa está na parede.", "o_mapa",
  "الخريطة على الحائط", "The map is on the wall.",
  "O mapa da cidade está aqui.",
  "خريطة المدينة هنا.",
  "اسم الخريطة مذكر رغم انتهائه بحرف يوحي بالتأنيث."),
 ("Os pãos estão na mesa.", "Os pães estão na mesa.",
  "plural_pao",
  "أرغفة الخبز على الطاولة", "The bread rolls are on the table.",
  "Os cães estão no jardim.",
  "الكلاب في الحديقة.",
  "جمع بعض الأسماء المنتهية بصوت أنفي بصورة خاصة."),
 ("Os cidadões chegam amanhã.", "Os cidadãos chegam amanhã.",
  "plural_cidadao",
  "المواطنون يصلون غداً", "The citizens arrive tomorrow.",
  "Os irmãos chegam amanhã.",
  "الإخوة يصلون غداً.",
  "جمع اسم المواطن بصورة مختلفة عن جمع اسم الخبز."),
 ("Ele está mau hoje.", "Ele está mal hoje.", "mal_state",
  "هو ليس بخير اليوم", "He is unwell today.",
  "Ele é um mau aluno.",
  "هو طالب سيئ.",
  "الصفة للجودة الثابتة، وكلمة الحال للشعور المؤقت."),
 ("Ele fala bom português.", "Ele fala bem português.", "bem_adverb",
  "هو يتكلم البرتغالية جيداً", "He speaks Portuguese well.",
  "Ela cozinha bem.",
  "هي تطبخ جيداً.",
  "كلمة الحال تصف الفعل، والصفة تصف الاسم."),
 ("Há muitas gente na rua.", "Há muita gente na rua.",
  "muita_gente",
  "يوجد أناس كثيرون في الشارع", "There are many people in the street.",
  "Há muita água no copo.",
  "يوجد ماء كثير في الكوب.",
  "كلمة الكثرة تتفق مع الاسم المفرد الصورة."),
 ("Estudo todo os dias.", "Estudo todos os dias.", "todos_os_dias",
  "أدرس كل يوم", "I study every day.",
  "Estudo todas as noites.",
  "أدرس كل ليلة.",
  "كلمة الكل تتفق جمعاً وتذكيراً مع الاسم بعدها."),
 ("Cada alunos tem um livro.", "Cada aluno tem um livro.",
  "cada_singular",
  "لكل طالب كتاب", "Each student has a book.",
  "Cada casa tem uma porta.",
  "لكل بيت باب.",
  "كلمة كل التوزيعية يتبعها اسم مفرد."),
 ("Não tenho nenhuma problema.", "Não tenho nenhum problema.",
  "nenhum_agreement",
  "ليس لدي أي مشكلة", "I have no problem.",
  "Não tenho nenhuma dúvida.",
  "ليس لدي أي شك.",
  "كلمة النفي تتفق تذكيراً وتأنيثاً مع الاسم بعدها."),
 ("Não vi algum aluno.", "Não vi nenhum aluno.", "nenhum_negative",
  "لم أر أي طالب", "I did not see any student.",
  "Não conheço ninguém aqui.",
  "لا أعرف أحداً هنا.",
  "في النفي قبل الاسم تأتي كلمة النفي الخاصة."),
 ("Ainda não terminei já.", "Ainda não terminei.", "ainda_ja",
  "لم أنته بعد", "I have not finished yet.",
  "Já terminei o trabalho.",
  "لقد أنهيت العمل.",
  "كلمة الإتمام وكلمة الاستمرار لا تجتمعان في هذا الموضع."),
 ("Não sei o porque.", "Não sei o porquê.", "o_porque_noun",
  "لا أعرف السبب", "I do not know the reason.",
  "O porquê é simples.",
  "السبب بسيط.",
  "الاسم بمعنى السبب بعلامة فوق حرفه الأخير."),
 ("Aonde fica a estação?", "Onde fica a estação?", "onde_place",
  "أين المحطة؟", "Where is the station?",
  "Para onde vais agora?",
  "إلى أين تذهب الآن؟",
  "السؤال عن المكان الثابت غير السؤال عن الوجهة."),
 ("Vou de ônibus para o trabalho.", "Vou de autocarro para o trabalho.",
  "vocab_autocarro",
  "أذهب بالحافلة إلى العمل", "I go to work by bus.",
  "O comboio chega às nove.",
  "القطار يصل في التاسعة.",
  "مفردات النقل أوروبية هنا، والصورة الخاطئة برازيلية."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Olá!", "greeting", "neutral", "مرحباً", "Hello!",
  "Olá! Bom dia a todos.", "مرحباً، صباح الخير للجميع.",
  "تحية عامة في كل وقت."),
 ("Bom dia.", "greeting", "neutral", "صباح الخير", "Good morning.",
  "Bom dia, senhor Silva.", "صباح الخير، سيد سيلفا.",
  "تحية الصباح حتى الظهر."),
 ("Boa tarde.", "greeting", "neutral", "مساء الخير بعد الظهر",
  "Good afternoon.",
  "Boa tarde, como está?", "مساء الخير، كيف حالك؟",
  "تحية من الظهر حتى المساء."),
 ("Boa noite.", "greeting", "neutral", "مساء الخير", "Good evening.",
  "Boa noite, até amanhã.", "ليلة سعيدة، إلى الغد.",
  "تحية المساء وعند النوم أيضاً."),
 ("Como estás?", "greeting", "informal", "كيف حالك؟", "How are you?",
  "Olá, Ana! Como estás?", "مرحباً، كيف حالك؟",
  "صورة المخاطب الودي."),
 ("Como está?", "greeting", "formal", "كيف حالك رسمياً؟",
  "How are you?",
  "Bom dia, como está o senhor?", "صباح الخير، كيف حالك؟",
  "صورة المخاطب الرسمي بفعل الغائب."),
 ("Estou bem, obrigado.", "greeting", "neutral",
  "أنا بخير، شكراً", "I am well, thank you.",
  "Estou bem, obrigado. E tu?", "أنا بخير، شكراً. وأنت؟",
  "يقولها الرجل، وللمرأة صورة مؤنثة في آخرها."),
 ("Muito obrigado.", "courtesy", "neutral", "شكراً جزيلاً",
  "Thank you very much.",
  "Muito obrigado pela ajuda.", "شكراً جزيلاً على المساعدة.",
  "شكر أقوى من الشكر العادي، يقوله الرجل وللمرأة صورة مؤنثة في آخره."),
 ("De nada.", "courtesy", "neutral", "على الرحب والسعة",
  "You are welcome.",
  "— Obrigado. — De nada.", "— شكراً. — على الرحب والسعة.",
  "الرد المعتاد على الشكر."),
 ("Por favor.", "courtesy", "neutral", "من فضلك", "Please.",
  "Um café, por favor.", "قهوة، من فضلك.",
  "كلمة الطلب المهذب."),
 ("Com licença.", "courtesy", "neutral", "عذراً، اسمح لي",
  "Excuse me.",
  "Com licença, posso passar?", "عذراً، هل يمكنني المرور؟",
  "عند المرور أو مقاطعة الكلام بأدب."),
 ("Desculpe.", "courtesy", "formal", "عذراً", "Excuse me.",
  "Desculpe, onde fica a estação?", "عذراً، أين المحطة؟",
  "صورة المخاطب الرسمي عند الاعتذار أو السؤال."),
 ("Desculpa.", "courtesy", "informal", "عذراً ودياً", "Sorry.",
  "Desculpa, cheguei tarde.", "عذراً، وصلت متأخراً.",
  "صورة المخاطب الودي عند الاعتذار."),
 ("Até logo.", "farewell", "neutral", "إلى اللقاء قريباً",
  "See you soon.",
  "Até logo, vemo-nos às seis.", "إلى اللقاء، نلتقي في السادسة.",
  "وداع لقاء قريب في اليوم نفسه غالباً."),
 ("Até amanhã.", "farewell", "neutral", "إلى الغد",
  "See you tomorrow.",
  "Até amanhã, bom descanso.", "إلى الغد، راحة طيبة.",
  "وداع حتى اليوم التالي."),
 ("Bom fim de semana.", "farewell", "neutral",
  "نهاية أسبوع سعيدة", "Have a good weekend.",
  "Bom fim de semana para ti.", "نهاية أسبوع سعيدة لك.",
  "تمني طيب قبل عطلة نهاية الأسبوع."),
 ("Parabéns!", "courtesy", "neutral", "مبروك", "Congratulations!",
  "Parabéns pelo teu trabalho!", "مبروك على عملك!",
  "للتهنئة بالإنجاز والمناسبات السعيدة."),
 ("Bem-vindo!", "greeting", "neutral", "أهلاً وسهلاً", "Welcome!",
  "Bem-vindo à nossa cidade.", "أهلاً بك في مدينتنا.",
  "للمذكر، وللمؤنث والجمع صور أخرى."),
 ("Sim.", "answer", "neutral", "نعم", "Yes.",
  "— Vens hoje? — Sim, venho.", "— هل تأتي اليوم؟ — نعم، آتي.",
  "جواب الإثبات."),
 ("Não.", "answer", "neutral", "لا", "No.",
  "— Tens tempo? — Não, desculpa.", "— هل لديك وقت؟ — لا، عذراً.",
  "جواب النفي."),
 ("Talvez.", "answer", "neutral", "ربما", "Maybe.",
  "Talvez chegue amanhã.", "ربما يصل غداً.",
  "جواب الاحتمال، ويطلب صورة خاصة في الفعل بعده."),
 ("Claro!", "answer", "neutral", "طبعاً", "Of course!",
  "Claro! Entra, por favor.", "طبعاً! تفضل بالدخول.",
  "جواب موافقة واثق."),
 ("Não sei.", "answer", "neutral", "لا أعرف", "I do not know.",
  "Não sei onde ele mora.", "لا أعرف أين يسكن.",
  "نفي المعرفة بالحقيقة."),
 ("Não percebo.", "answer", "neutral", "لا أفهم",
  "I do not understand.",
  "Não percebo esta palavra.", "لا أفهم هذه الكلمة.",
  "فعل الفهم الغالب في الأوروبية."),
 ("Pode repetir, por favor?", "request", "formal",
  "هل يمكنك الإعادة من فضلك؟", "Can you repeat that, please?",
  "Desculpe, pode repetir, por favor?",
  "عذراً، هل يمكنك الإعادة من فضلك؟",
  "طلب رسمي لإعادة الكلام."),
 ("Mais devagar, por favor.", "request", "neutral",
  "ببطء أكثر، من فضلك", "More slowly, please.",
  "Fale mais devagar, por favor.", "تكلم ببطء أكثر، من فضلك.",
  "طلب تخفيف سرعة الكلام."),
 ("Onde fica a estação?", "question", "neutral", "أين المحطة؟",
  "Where is the station?",
  "Onde fica a estação de comboios?", "أين محطة القطارات؟",
  "محطة القطارات بمفردة أوروبية."),
 ("Quanto custa?", "question", "neutral", "كم الثمن؟",
  "How much is it?",
  "Quanto custa este livro?", "كم ثمن هذا الكتاب؟",
  "سؤال السعر."),
 ("A conta, por favor.", "request", "neutral",
  "الحساب، من فضلك", "The bill, please.",
  "A conta, por favor. Pago com cartão.",
  "الحساب، من فضلك. أدفع بالبطاقة.",
  "طلب الحساب في المطعم أو المقهى."),
 ("Queria um café, por favor.", "request", "neutral",
  "أريد قهوة، من فضلك", "I would like a coffee, please.",
  "Queria um café e um copo de água, por favor.",
  "أريد قهوة وكوب ماء، من فضلك.",
  "صورة الماضي للطلب المهذب غالبة في الأوروبية."),
 ("Há uma farmácia perto daqui?", "question", "neutral",
  "هل توجد صيدلية قريبة من هنا؟", "Is there a pharmacy near here?",
  "Há um mercado nesta rua?", "هل يوجد سوق في هذا الشارع؟",
  "سؤال الوجود بفعل خاص."),
 ("Preciso de ajuda.", "request", "neutral", "أحتاج إلى مساعدة",
  "I need help.",
  "Preciso de ajuda com estas malas.", "أحتاج إلى مساعدة في هذه الحقائب.",
  "فعل الحاجة مع حرف بعده."),
 ("Estou perdido.", "statement", "neutral", "أنا تائه",
  "I am lost.",
  "Estou perdido; onde fica o centro?", "أنا تائه؛ أين المركز؟",
  "يقولها الرجل، وللمرأة صورة مؤنثة."),
 ("Que horas são?", "question", "neutral", "كم الساعة؟",
  "What time is it?",
  "Que horas são agora?", "كم الساعة الآن؟",
  "سؤال الوقت."),
 ("São três horas.", "statement", "neutral", "الساعة الثالثة",
  "It is three o'clock.",
  "São três horas da tarde.", "الساعة الثالثة بعد الظهر.",
  "إخبار الوقت بفعل الكون جمعاً."),
 ("Hoje de manhã", "time", "neutral", "صباح اليوم", "This morning",
  "Hoje de manhã fui ao mercado.", "ذهبت إلى السوق صباح اليوم.",
  "تعبير زمني لصباح اليوم الحالي."),
 ("Amanhã de manhã", "time", "neutral", "صباح الغد",
  "Tomorrow morning",
  "Amanhã de manhã viajamos cedo.", "نسافر باكراً صباح الغد.",
  "تعبير زمني لصباح اليوم التالي."),
 ("Ontem à noite", "time", "neutral", "الليلة الماضية",
  "Last night",
  "Ontem à noite ficámos em casa.", "بقينا في البيت الليلة الماضية.",
  "تعبير زمني لليلة السابقة."),
 ("Agora mesmo", "time", "neutral", "الآن فوراً", "Right now",
  "Saio agora mesmo de casa.", "أخرج من البيت الآن فوراً.",
  "تعبير الفورية."),
 ("Daqui a pouco", "time", "neutral", "بعد قليل", "In a little while",
  "Volto daqui a pouco.", "أعود بعد قليل.",
  "تعبير القرب الزمني بحرف الاتجاه."),
 ("Estou com fome.", "statement", "neutral", "أنا جائع",
  "I am hungry.",
  "Estou com fome; vamos almoçar?", "أنا جائع؛ هل نتغدى؟",
  "الجوع بفعل المصاحبة مع اسم الجوع."),
 ("Estou com sede.", "statement", "neutral", "أنا عطشان",
  "I am thirsty.",
  "Estou com sede; tens água?", "أنا عطشان؛ هل لديك ماء؟",
  "العطش بفعل المصاحبة مع اسم العطش."),
 ("Estou cansado.", "statement", "neutral", "أنا متعب",
  "I am tired.",
  "Estou cansado hoje; vou descansar.", "أنا متعب اليوم؛ سأرتاح.",
  "الحالة المؤقتة بفعل الحال."),
 ("Tenho pressa.", "statement", "neutral", "أنا مستعجل",
  "I am in a hurry.",
  "Tenho pressa; o comboio sai às nove.",
  "أنا مستعجل؛ القطار يغادر في التاسعة.",
  "الاستعجال بفعل الملكية مع اسم السرعة."),
 ("Vamos embora.", "statement", "neutral", "لنذهب", "Let us go.",
  "Vamos embora, já é tarde.", "لنذهب، لقد تأخر الوقت.",
  "دعوة جماعية للمغادرة."),
 ("Espera um momento.", "request", "informal", "انتظر لحظة",
  "Wait a moment.",
  "Espera um momento, por favor.", "انتظر لحظة، من فضلك.",
  "طلب للمخاطب الودي."),
 ("Espere um momento.", "request", "formal", "انتظر لحظة رسمياً",
  "Wait a moment.",
  "Espere um momento, por favor.", "انتظر لحظة، من فضلك.",
  "طلب للمخاطب الرسمي بصورة الغائب."),
 ("Liga-me logo.", "request", "informal", "اتصل بي لاحقاً اليوم",
  "Call me later today.",
  "Liga-me logo à noite.", "اتصل بي لاحقاً الليلة.",
  "فعل الاتصال غالب أوروبياً، والضمير بعد الفعل."),
 ("Manda-me uma mensagem.", "request", "informal",
  "أرسل لي رسالة", "Send me a message.",
  "Manda-me uma mensagem quando chegares.",
  "أرسل لي رسالة عندما تصل.",
  "الضمير بعد الفعل في الأمر المثبت."),
 ("O meu telemóvel está sem bateria.", "statement", "neutral",
  "هاتفي بلا بطارية", "My mobile phone has no battery.",
  "O ecrã do meu telemóvel está partido; empresta-me o teu carregador?",
  "شاشة هاتفي مكسورة؛ هل تعيرني شاحنك؟",
  "مفردة الهاتف المحمول أوروبية."),
 ("Vou de comboio.", "statement", "neutral", "أذهب بالقطار",
  "I go by train.",
  "Vou de comboio para o Porto.", "أذهب بالقطار إلى بورتو.",
  "وسيلة النقل بحرف المنشأ ومفردة أوروبية."),
 ("O autocarro está atrasado.", "statement", "neutral",
  "الحافلة متأخرة", "The bus is late.",
  "O autocarro está atrasado dez minutos.",
  "الحافلة متأخرة عشر دقائق.",
  "مفردة الحافلة أوروبية."),
 ("Onde é a casa de banho?", "question", "neutral", "أين الحمام؟",
  "Where is the bathroom?",
  "Onde é a casa de banho, por favor?", "أين الحمام، من فضلك؟",
  "مفردة الحمام أوروبية مركبة."),
 ("O pequeno-almoço é às oito.", "statement", "neutral",
  "الفطور في الثامنة", "Breakfast is at eight.",
  "O pequeno-almoço é às oito todos os dias.",
  "الفطور في الثامنة كل يوم.",
  "مفردة الفطور أوروبية مركبة."),
 ("Bom apetite!", "courtesy", "neutral", "بالهناء والشفاء",
  "Enjoy your meal!",
  "Bom apetite a todos!", "بالهناء والشفاء للجميع!",
  "تمني طيب قبل الأكل."),
 ("Está delicioso.", "statement", "neutral", "إنه لذيذ",
  "It is delicious.",
  "Este peixe está delicioso.", "هذا السمك لذيذ.",
  "وصف الطعام بحال مؤقتة."),
 ("Posso pagar com cartão?", "question", "neutral",
  "هل يمكنني الدفع بالبطاقة؟", "Can I pay by card?",
  "Posso pagar com cartão ou só em dinheiro?",
  "هل يمكنني الدفع بالبطاقة أم نقداً فقط؟",
  "سؤال وسيلة الدفع."),
 ("Fica perto daqui?", "question", "neutral",
  "هل هو قريب من هنا؟", "Is it near here?",
  "O mercado fica perto daqui?", "هل السوق قريب من هنا؟",
  "سؤال قرب المكان."),
 ("Vire à esquerda.", "direction", "formal", "انعطف يساراً",
  "Turn left.",
  "Vire à esquerda na próxima rua.", "انعطف يساراً في الشارع التالي.",
  "اتجاه للمخاطب الرسمي."),
 ("Dorme bem.", "farewell", "informal", "نم جيداً", "Sleep well.",
  "Boa noite, dorme bem.", "ليلة سعيدة، نم جيداً.",
  "وداع ليلي للمخاطب الودي."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("a", "preposition_simple", "إلى", "to",
  "Vou a Lisboa amanhã.", "أذهب إلى لشبونة غداً.",
  "حرف الاتجاه والوجهة والوقت المحدد."),
 ("de", "preposition_simple", "من", "from / of",
  "Venho de Lisboa hoje.", "آتي من لشبونة اليوم.",
  "حرف المنشأ والملكية والمادة، وينكمش مع الأدوات."),
 ("em", "preposition_simple", "في", "in / on",
  "Moro em Lisboa.", "أسكن في لشبونة.",
  "حرف المكان والزمان، وينكمش مع الأدوات."),
 ("para", "preposition_simple", "لـ / إلى", "for / to",
  "Este presente é para ti.", "هذه الهدية لك.",
  "حرف الغرض والمتلقي والإقامة الطويلة."),
 ("por", "preposition_simple", "عبر / بسبب", "through / by",
  "Passo por esta rua todos os dias.", "أمر بهذا الشارع كل يوم.",
  "حرف العبور والسبب والمقابل، وينكمش مع الأدوات."),
 ("com", "preposition_simple", "مع", "with",
  "Vou com o meu irmão.", "أذهب مع أخي.",
  "حرف المصاحبة والأداة."),
 ("sem", "preposition_simple", "بدون", "without",
  "Saí sem guarda-chuva.", "خرجت بدون مظلة.",
  "حرف الخلو والغياب."),
 ("sobre", "preposition_simple", "على / حول", "on / about",
  "O livro está sobre a mesa.", "الكتاب على الطاولة.",
  "حرف الاستعلاء والموضوع."),
 ("sob", "preposition_simple", "تحت", "under",
  "O gato está sob a mesa.", "القط تحت الطاولة.",
  "حرف التحتية في الصورة القياسية."),
 ("entre", "preposition_simple", "بين", "between",
  "A casa fica entre a escola e o parque.",
  "البيت بين المدرسة والحديقة.",
  "حرف الوسط بين شيئين."),
 ("até", "preposition_simple", "حتى", "until / as far as",
  "Trabalho até às seis.", "أعمل حتى السادسة.",
  "حرف الغاية زماناً ومكاناً."),
 ("desde", "preposition_simple", "منذ", "since / from",
  "Moro aqui desde janeiro.", "أسكن هنا منذ الشهر الأول.",
  "حرف بداية الزمان والمكان."),
 ("contra", "preposition_simple", "ضد", "against",
  "A bicicleta está contra a parede.", "الدراجة مسندة إلى الحائط.",
  "حرف المقابلة والاستناد."),
 ("durante", "preposition_simple", "أثناء", "during",
  "Durante a aula, ouço o professor.", "أثناء الدرس أستمع إلى المعلم.",
  "حرف مدة الحدث."),
 ("após", "preposition_simple", "بعد", "after",
  "Após o almoço, descansamos.", "بعد الغداء نرتاح.",
  "حرف التعقيب في الصورة القياسية."),
 ("antes de", "preposition_compound", "قبل", "before",
  "Antes de sair, fecha a porta.", "قبل أن تخرج، أغلق الباب.",
  "تركيب القبلية مع مصدر أو اسم."),
 ("depois de", "preposition_compound", "بعد", "after",
  "Depois de almoçar, vou trabalhar.", "بعد أن أتغدى، أذهب إلى العمل.",
  "تركيب البعدية مع مصدر أو اسم."),
 ("perto de", "preposition_compound", "قرب", "near",
  "Moro perto de Lisboa.", "أسكن قرب لشبونة.",
  "تركيب القرب المكاني."),
 ("longe de", "preposition_compound", "بعيداً عن", "far from",
  "A praia fica longe de casa.", "الشاطئ بعيد عن البيت.",
  "تركيب البعد المكاني."),
 ("ao lado de", "preposition_compound", "بجانب", "beside",
  "A farmácia fica ao lado de um mercado.",
  "الصيدلية بجانب سوق.",
  "تركيب الجانب."),
 ("à frente de", "preposition_compound", "أمام", "in front of",
  "O carro está à frente de casa.", "السيارة أمام البيت.",
  "تركيب الأمامية."),
 ("atrás de", "preposition_compound", "خلف", "behind",
  "O jardim fica atrás de casa.", "الحديقة خلف البيت.",
  "تركيب الخلفية."),
 ("dentro de", "preposition_compound", "داخل", "inside",
  "As chaves estão dentro de uma caixa.", "المفاتيح داخل علبة.",
  "تركيب الداخلية."),
 ("fora de", "preposition_compound", "خارج", "outside",
  "O cão está fora de casa.", "الكلب خارج البيت.",
  "تركيب الخارجية."),
 ("em cima de", "preposition_compound", "فوق", "on top of",
  "O livro está em cima de uma caixa.", "الكتاب فوق علبة.",
  "تركيب الفوقية."),
 ("debaixo de", "preposition_compound", "تحت", "underneath",
  "Os sapatos estão debaixo de uma cadeira.", "الحذاء تحت كرسي.",
  "تركيب التحتية المركبة."),
 ("através de", "preposition_compound", "عبر", "through",
  "Vemos o jardim através de uma janela.",
  "نرى الحديقة عبر نافذة.",
  "تركيب العبور والواسطة."),
 ("por causa de", "preposition_compound", "بسبب", "because of",
  "Ficámos em casa por causa de chuva forte.",
  "بقينا في البيت بسبب مطر شديد.",
  "تركيب السببية الصريحة."),
 ("em vez de", "preposition_compound", "بدلاً من", "instead of",
  "Hoje vou a pé em vez de ir de autocarro.",
  "اليوم أذهب مشياً بدلاً من الحافلة.",
  "تركيب الاستبدال."),
 ("além de", "preposition_compound", "إضافة إلى", "besides",
  "Além de português, falo árabe.",
  "إضافة إلى البرتغالية، أتكلم العربية.",
  "تركيب الإضافة والتجاوز."),
 ("acerca de", "preposition_compound", "حول", "about",
  "Falámos acerca de planos novos.", "تكلمنا حول خطط جديدة.",
  "تركيب الموضوع."),
 ("junto a", "preposition_compound", "بجوار", "next to",
  "A mesa fica junto a uma janela.", "الطاولة بجوار نافذة.",
  "تركيب المجاورة مع حرف الاتجاه."),
 ("devido a", "preposition_compound", "بسبب", "due to",
  "O comboio atrasou-se devido a um problema.",
  "تأخر القطار بسبب مشكلة.",
  "تركيب السببية مع حرف الاتجاه."),
 ("segundo", "preposition_simple", "وفقاً لـ", "according to",
  "Segundo o professor, o exame é amanhã.",
  "وفقاً للمعلم، الامتحان غداً.",
  "حرف النقل عن مصدر."),
 ("conforme", "preposition_simple", "وفقاً لـ", "in accordance with",
  "Conforme o plano, saímos às oito.", "وفقاً للخطة، نخرج في الثامنة.",
  "حرف المطابقة للخطة أو القاعدة."),
 ("perante", "preposition_simple", "بحضور / أمام",
  "before / in the presence of",
  "Ele falou perante a turma toda.", "تكلم بحضور الصف كله.",
  "حرف الحضور الرسمي."),
 ("mediante", "preposition_simple", "بواسطة / عند", "by means of",
  "Entra mediante a apresentação do bilhete.",
  "يدخل عند إظهار التذكرة.",
  "حرف الواسطة والشرط الإجرائي."),
 ("ao longo de", "preposition_compound", "على طول", "along",
  "Caminhámos ao longo de um rio.", "مشينا على طول نهر.",
  "تركيب الامتداد بجانب شيء طويل."),
 ("em direção a", "preposition_compound", "باتجاه", "towards",
  "O autocarro vai em direção a Lisboa.",
  "الحافلة تتجه نحو لشبونة.",
  "تركيب الاتجاه."),
 ("a partir de", "preposition_compound", "ابتداءً من", "from",
  "A partir de amanhã, estudo cedo.", "ابتداءً من الغد، أدرس باكراً.",
  "تركيب بداية الزمان أو المكان."),
]

SCHEMA = """# Schema v1 المقترح — pt_PT (muse-agent3)

- الحالة: مقترح بانتظار اعتماد أمل. لا مخطط أصلي مرئي في
  claude-dev، ولا أدّعي أن هذا مخططها.
- الأعداد: أخطاء 50، عبارات 60، حروف جر 40 = 150 سجلاً،
  كاللغات السابقة.
- كل سجل: id متسلسل، section، lang=pt_PT، script=Latn، register،
  ar_meaning، en_meaning، example_pt_PT، example_ar، note_ar،
  native_reviewed=false، proprietary_safe=true،
  source=original_authored_v1.
- أخطاء: wrong_pt_PT وcorrect_pt_PT وerror_type. الأشكال البرازيلية
  الدخيلة لا تظهر إلا في wrong_pt_PT ويفحصها QA آلياً خارجها.
  سجلات التفضيل الأوروبي تصرّح في ملاحظاتها أن الصورة الأخرى
  برازيلية الأسلوب أو عامية، لا خطأ في البرتغالية كلها.
- عبارات: phrase_pt_PT وcategory.
- حروف جر: preposition_pt_PT وgoverned_case يحمل نوع التركيب
  (preposition_simple / preposition_compound) لأن البرتغالية لا تحكم
  حالة اسمية بعد حرف الجر؛ مصرّح لا مخترع.
- دلتا pt_PT: البرتغالية الأوروبية وحدها، وpt وحدها برازيلية وفق
  التكليف. الحدث الجاري بفعل الحال وحرف ومصدر، مواضع الضمائر
  المتصلة أوروبية مع توثيق الصورة الوسطى رسمياً دون إفراط،
  المخاطب الودي والرسمي بمواضعهما، ومفردات أوروبية للنقل
  والهاتف والشاشة والفطور والحمام والعصير والأناناس والثلاجة
  والفريق.
- صفر دلالة دينية ومخالفات وIPA ورومنة و«حضرتك»، وتنوين الفتح
  على الألف دائماً، ومحتوى أصلي.
"""

CARD = """# بطاقة خصوصية ودلتا pt_PT — البرتغالية الأوروبية

- اللغة والخط: برتغالية أوروبية قياسية، خط لاتيني. pt وحدها
  برازيلية في هذا المشروع، فلا تسرّب برازيلي في الصور الصحيحة
  والأمثلة والعبارات، ويفحص QA أشكالاً برازيلية دخيلة آلياً.
- الحدث الجاري: فعل الحال مع حرف ثم مصدر، لا صورة الاستمرار
  البرازيلية.
- الضمائر المتصلة: بعد الفعل في المثبت العادي، وقبله بعد النفي
  وجاذبات أخرى، ووسط صورة المستقبل في الكتابة الرسمية موثقة
  بمثال واحد دون إفراط، والكلام اليومي يفضل صورة الذهاب.
- المخاطبة: الودي بصورته الخاصة، والرسمي بفعل الغائب مع لقب
  السيد أو السيدة، وصورة المخاطب الوسطى متجنبة في الصور الصحيحة
  لاختلاف قيمتها.
- مفردات أوروبية: الحافلة والقطار والهاتف المحمول والشاشة
  والفطور والحمام والعصير والأناناس والثلاجة والفريق والمظلة،
  وصورة نحن المتصلة الخاصة، وعلامة الماضي الأوروبية في جمع
  المتكلمين من أفعال المجموعة الأولى.
- قواعد مغطاة: الكون والحال، الوجود، اتفاق تعبير الناس، الوصول
  والذهاب القصير، حروف محكومة بعد أفعال الإعجاب والحاجة والتذكر
  والحلم، الزمن المنقضي والمستقبلي، المصدر الشخصي، صورتا
  المستقبل الاحتمالي بعد أداة الزمان والشرط، صورة الاحتمال بعد
  الإرادة وكلمة الاحتمال، النهي والأمر الرسمي، الانكماشات،
  أداة التعريف قبل الملكية، تذكير أسماء مضللة، جمع الصوت الأنفي،
  الحال والصفة، اتفاق الكثرة والكل وكل التوزيعية والنفي، اسم
  السبب، والسؤال عن المكان مقابل الوجهة.
- حروف الجر: لا حكم حالة اسمية، فحقل الحالة يحمل نوع التركيب
  مصرّحاً. بسيطة 19 ومركبة 21.
- الفلتر: الوداع والتمني ذوا الجذر الحدودي مستبعدان من التصميم
  ويستعمل وداع اللقاء القريب. كلمة القلب البريئة مبرأة بفحص
  دقيق لا بحذف جذر، وفق استثناء التكليف الموثق.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة داخل
  البرتغال غير مغطاة، الشيوع حكم تحريري بلا إحصاء، اعتماد
  المخطط والدلتا معلق عند أمل.
"""

ERRORS = """# ملف أخطاء pt_PT المتراكم (muse-agent3)

## PTPT-ERR-001 — مستبعدات حدودية من التصميم
- اللغة: pt_PT. الوصف: الوداع الشائع ذو الجذر الديني الشفاف
  وتمني الحظ والتمني ذو الجذر الديني استبعدت قبل التأليف،
  واستعمل وداع اللقاء القريب ووداع الغد.
- الدليل الحرفي: مستبعدات بالفلتر بعد الإنتاج 0 سجل.
- التصنيف: فلتر تصميم وقائي.
- الحل الدائم: لا تحية أو وداع أو تمني بجذر حدودي في أي قسم،
  وQA يمسك الجذور حرفياً باختبار سلبي.
- حكم أمل:

## PTPT-ERR-002 — دلتا أوروبية مقابل برازيلية
- اللغة: pt_PT. الوصف: pt وحدها برازيلية وpt_PT أوروبية،
  فالأشكال البرازيلية في النقل والهاتف والشاشة والحمام والقطار
  والعصير والأناناس والثلاجة والفريق وصور الاستمرار لا تظهر إلا
  في حقل الخطأ حيث هي الخطأ المدرّس.
- الدليل الحرفي: فحص أشكال دخيلة آلي في QA خارج حقل الخطأ،
  باختبار سلبي لكل شكل وصفر إصابات على الصور الأوروبية البريئة.
- التصنيف: خصوصية لهجة.
- الحل الدائم: قائمة دخيلة موثقة في QA لا تعتمد على العين.
- حكم أمل:

## PTPT-ERR-003 — سجلات تفضيل لا أخطاء مطلقة
- اللغة: pt_PT. الوصف: تقديم الضمير المتصل، والوجود بفعل
  الملكية، وحرف الإقامة في ذهاب قصير، وغياب أداة التعريف قبل
  الملكية صور برازيلية الأسلوب أو عامية، لا أخطاء في البرتغالية
  كلها، وملاحظات سجلاتها تصرّح بذلك.
- الدليل الحرفي: PTPT-MIS-003 وPTPT-MIS-008 وPTPT-MIS-012
  وPTPT-MIS-035.
- التصنيف: دقة دلالية.
- الحل الدائم: كل سجل تفضيل يصرّح في ملاحظته بحدود الحكم.
- حكم أمل:

## PTPT-ERR-004 — كلمة بريئة ملتبسة
- اللغة: pt_PT. الوصف: كلمة القلب البريئة التي يقع جذر محظور
  داخلها صدفة في لغات قريبة مبرأة بفحص دقيق لا بحذف الجذر،
  وفق مثال التكليف الموثق، وهي ضمن كلمات البراءة في QA.
- الدليل الحرفي: صفر إصابات على كلمات البراءة في QA.
- التصنيف: فلتر.
- الحل الدائم: جذور كاملة بحدود كلمة وكلمات بريئة مختبرة.
- حكم أمل:

## PTPT-ERR-005 — Dual-Pass
- اللغة: pt_PT. الوصف: مراجع مستقل راجع الـ150 كلها فوجد
  141 نظيفاً وصفر أخطاء مؤكدة و9 ملاحظات دقة، طبقت 8 منها في
  الباني (نسبة الوجود العامي، رسمية ترجمة مثال، مسافة إشارة،
  جمع الخبز، اسم في ترجمة، تنبيه تأنيث الشكر، دقة لاحقاً اليوم،
  إكمال حذف في مثال الاستبدال) وأضيفت مفردة الشاشة الأوروبية
  إلى مثال الهاتف، وبقي وسم سجل الصورة الوسطى محايداً لأن قسم
  الأخطاء كله محايد وملاحظته تصرّح برسمية الكتابة.
- الدليل الحرفي: QA صفر بعد إعادة البناء من الأقسام الثلاثة.
- التصنيف: جودة.
- الحل الدائم: إصلاح المصدر وإعادة بناء وQA حتى صفر.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة pt_PT — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد اللغات
  السابقة (أخطاء 50، عبارات 60، حروف جر 40) بانتظار اعتماد أمل،
  بالبرتغالية الأوروبية وحدها. دلتا موثقة: حدث جارٍ بحرف ومصدر،
  ضمائر متصلة بمواضعها الأوروبية وصورة وسطى رسمية موثقة دون
  إفراط، مخاطب ودي ورسمي بمواضعهما، مفردات أوروبية، وأشكال
  برازيلية في حقل الخطأ فقط بفحص دخيل آلي، ولا حكم حالة بل نوع
  تركيب مصرّح في حقل الحالة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة. توزيع register في العبارات:
  {reg_counts}. الأخطاء وحروف الجر neutral.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. الوداع والتمني الحدوديان
  استبعدا من التصميم وموثقان في ERRORS.md. الاختبار السلبي
  والبراءة وفحص الأشكال الدخيلة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال برتغالي أصلي وترجمته العربية
  وملاحظة، native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة داخل
  البرتغال غير مغطاة، الشيوع حكم تحريري بلا إحصاء، اعتماد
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
    return {"id": rid, "section": section, "lang": "pt_PT",
            "script": "Latn", "register": register, "ar_meaning": ar,
            "en_meaning": en, "example_pt_PT": example,
            "example_ar": example_ar, "note_ar": note,
            "native_reviewed": False, "proprietary_safe": True,
            "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in \
            enumerate(MISTAKES, 1):
        r = base(f"PTPT-MIS-{i:03d}", "mistakes", "neutral", ar, en,
                 ex, ex_ar, note)
        r.update(wrong_pt_PT=wrong, correct_pt_PT=correct,
                 error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in \
            enumerate(PHRASES, 1):
        r = base(f"PTPT-PHR-{i:03d}", "phrases", reg, ar, en, ex,
                 ex_ar, note)
        r.update(phrase_pt_PT=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in \
            enumerate(PREPOSITIONS, 1):
        r = base(f"PTPT-PREP-{i:03d}", "prepositions", "neutral",
                 ar, en, ex, ex_ar, note)
        r.update(preposition_pt_PT=form, governed_case=constr)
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
    qa_src = (HERE / "qa_pt_pt.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "pt_PT"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "pt_PT",
                   "language_name": "European Portuguese",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_pt_pt.py").write_bytes(builder_src)
        (folder / "qa_pt_pt.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-pt_PT.md").write_text(
            CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_pt_pt.py",
                     "qa_pt_pt.py", "SCHEMA-v1.md",
                     "LANGUAGE-CARD-pt_PT.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               reg_counts=reg_counts,
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/pt_PT: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
