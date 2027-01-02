#!/usr/bin/env python3
"""Builder for en_GB (British English) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id counts
(50/60/40), awaiting Amal's approval; not claimed to be her schema.

English-variant rule: a shared core plus a documented delta per variant.
en_GB is the first English variant produced here, so this delivery fixes
the shared core (25 core grammar mistakes, general phrases and
prepositions) and documents the British delta on top of it: spelling
-our/-ise/-re, doubled l in travelled, grey, mum, holiday, flat, lift,
pavement, football, maths, have got (not gotten), at the weekend,
present perfect with just/already/yet, shall for offers, collective
nouns with plural verbs when the members are meant, in hospital and
at school without the article for patients/pupils, cheque, licence
(noun) against practise (verb), trousers, bill in a restaurant.
Later variants (en_US, en_CA, en_AU, en_NZ, en_IE, en_ZA) reuse the
shared core and replace this delta with their own documented one;
they are not produced yet, so their exact overlap is UNKNOWN.

Variant-preference records (yet/just present perfect, collective
plural) teach the British standard form; the American form in the
wrong field is understood in Britain but is not the form taught here.
That framing is stated in each note and in ERRORS.md, not hidden.

American spellings may appear only in the wrong field of mistakes,
where they are the error being taught; QA bans them from every
correct/example/phrase/preposition/gloss field. Expressions with a
transparent banned root are excluded by design and documented in
ERRORS.md. Run from anywhere: python3 build_en_gb.py regenerates all
three en_GB deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
# Records 1-25: British delta. Records 26-50: shared English core.
MISTAKES = [
 ("My favorite color is blue.", "My favourite colour is blue.",
  "gb_spelling_our",
  "لوني المفضل هو الأزرق", "My favourite colour is blue.",
  "Her favourite colour is green, like the hills.",
  "لونها المفضل هو الأخضر مثل التلال.",
  "تُكتب كلمتا اللون والمفضل في بريطانيا بحرف إضافي بعد الحرف الثاني."),
 ("We need to organize the meeting.", "We need to organise the meeting.",
  "gb_spelling_ise",
  "نحتاج إلى تنظيم الاجتماع", "We need to organise the meeting.",
  "Please organise your books on the shelf.",
  "نظّم كتبك على الرف من فضلك.",
  "نهاية هذا الفعل في الإملاء البريطاني المدرسي تختلف عن الأمريكية، وصورة الحرف الآخر مقبولة في بعض الإملاء البريطاني لكن المدرّسة هنا هي صورة السين."),
 ("The town center is busy.", "The town centre is busy.",
  "gb_spelling_re",
  "وسط المدينة مزدحم", "The town centre is busy.",
  "There is a market in the centre of town.",
  "يوجد سوق في وسط المدينة.",
  "كلمات المكان من هذا النوع تنتهي في بريطانيا بحرفين معكوسين عن الصورة الأمريكية."),
 ("She traveled to York yesterday.", "She travelled to York yesterday.",
  "gb_spelling_double_l",
  "سافرت إلى يورك أمس", "She travelled to York yesterday.",
  "We travelled by train last week.",
  "سافرنا بالقطار الأسبوع الماضي.",
  "حرف اللام يضاعف في الماضي البريطاني لهذا الفعل وأمثاله."),
 ("The sky is gray today.", "The sky is grey today.",
  "gb_spelling_grey",
  "السماء رمادية اليوم", "The sky is grey today.",
  "He wears a grey coat in winter.",
  "يلبس معطفاً رمادياً في الشتاء.",
  "لون الرمادي يكتب في بريطانيا بحرف مختلف عن صورته الأمريكية."),
 ("My mom cooks very well.", "My mum cooks very well.",
  "gb_vocabulary_mum",
  "أمي تطبخ جيداً جداً", "My mum cooks very well.",
  "Mum is waiting at home for us.",
  "أمي تنتظرنا في البيت.",
  "كلمة الأم اليومية في بريطانيا تختلف عن الكلمة الأمريكية."),
 ("We are on vacation.", "We are on holiday.",
  "gb_vocabulary_holiday",
  "نحن في إجازة", "We are on holiday.",
  "They are on holiday by the sea.",
  "هم في إجازة قرب البحر.",
  "الإجازة من العمل تسمى في بريطانيا باسم مختلف، والكلمة الأمريكية تستعمل أحياناً لإجازة الجامعة."),
 ("She lives in a small apartment.", "She lives in a small flat.",
  "gb_vocabulary_flat",
  "تسكن في شقة صغيرة", "She lives in a small flat.",
  "Our flat is near the station.",
  "شقتنا قرب المحطة.",
  "الشقة السكنية تسمى في بريطانيا باسم قصير، والاسم الأمريكي يستعمل أحياناً للشقق الحديثة."),
 ("Take the elevator to the third floor.", "Take the lift to the third floor.",
  "gb_vocabulary_lift",
  "خذ المصعد إلى الطابق الثالث", "Take the lift to the third floor.",
  "The lift is out of order today.",
  "المصعد معطّل اليوم.",
  "المصعد يسمى في بريطانيا باسم مختلف، وعبارة معطّل شائعة على اللافتات."),
 ("Walk on the sidewalk.", "Walk on the pavement.",
  "gb_vocabulary_pavement",
  "امش على الرصيف", "Walk on the pavement.",
  "Children walk on the pavement to school.",
  "يمشي الأطفال على الرصيف إلى المدرسة.",
  "رصيف المشاة يسمى في بريطانيا باسم مختلف عن الأمريكي."),
 ("He plays soccer on Saturdays.", "He plays football on Saturdays.",
  "gb_vocabulary_football",
  "يلعب كرة القدم أيام السبت", "He plays football on Saturdays.",
  "Football is popular in many towns.",
  "كرة القدم شعبية في مدن كثيرة.",
  "كرة القدم تسمى في بريطانيا باسمها العام غالباً، والاسم الآخر مستعمل أيضاً لكنه أقل شيوعاً."),
 ("Math is hard for me.", "Maths is hard for me.",
  "gb_vocabulary_maths",
  "الرياضيات صعبة عليّ", "Maths is hard for me.",
  "We have maths after lunch today.",
  "عندنا رياضيات بعد الغداء اليوم.",
  "اسم مادة الرياضيات المختصر ينتهي في بريطانيا بحرف الجمع."),
 ("I have gotten a new job.", "I have got a new job.",
  "gb_have_got",
  "حصلت على عمل جديد", "I have got a new job.",
  "She has got a new bicycle.",
  "حصلت على دراجة جديدة.",
  "صيغة الحصول والملكية مع الفعل المساعد لا تستعمل الصورة الأمريكية غالباً في بريطانيا."),
 ("We visit them on the weekend.", "We visit them at the weekend.",
  "gb_at_the_weekend",
  "نزورهم في عطلة نهاية الأسبوع", "We visit them at the weekend.",
  "I rest at home at the weekend.",
  "أرتاح في البيت في عطلة نهاية الأسبوع.",
  "حرف الجر التقليدي قبل عطلة نهاية الأسبوع في بريطانيا يختلف عن الأمريكي، والصورة الأخرى شائعة اليوم أيضاً."),
 ("Did you finish your homework yet?",
  "Have you finished your homework yet?",
  "gb_present_perfect_yet",
  "هل أنهيت واجبك حتى الآن؟", "Have you finished your homework yet?",
  "Have you read this book yet?",
  "هل قرأت هذا الكتاب حتى الآن؟",
  "مع كلمة حتى الآن في السؤال يفضّل البريطانيون زمن الإتمام الحاضر، والصورة الأمريكية مفهومة لكنها ليست المدرّسة هنا."),
 ("I just ate lunch.", "I have just eaten lunch.",
  "gb_present_perfect_just",
  "تناولت الغداء للتو", "I have just eaten lunch.",
  "We have just arrived at the station.",
  "وصلنا إلى المحطة للتو.",
  "مع كلمة للتو يفضّل البريطانيون زمن الإتمام الحاضر، والصورة الأمريكية مفهومة لكنها ليست المدرّسة هنا."),
 ("Will I open the window?", "Shall I open the window?",
  "gb_shall_offer",
  "هل أفتح النافذة؟", "Shall I open the window?",
  "Shall we walk to the park together?",
  "هل نمشي إلى الحديقة معاً؟",
  "عرض المساعدة والاقتراح المشترك يبدآن في بريطانيا بفعل خاص."),
 ("The team is playing well today.", "The team are playing well today.",
  "gb_collective_plural",
  "الفريق يلعب جيداً اليوم", "The team are playing well today.",
  "The family are sitting in the garden.",
  "العائلة جالسة في الحديقة.",
  "اسم الجماعة يعامل غالباً معاملة الجمع في بريطانيا عند الحديث عن أفراده، وصورة المفرد مفهومة أيضاً."),
 ("He is in the hospital with a broken leg.",
  "He is in hospital with a broken leg.",
  "gb_in_hospital",
  "هو في المستشفى بساق مكسورة", "He is in hospital with a broken leg.",
  "She stayed in hospital for two nights.",
  "بقيت في المستشفى ليلتين.",
  "المريض المقيم للعلاج لا تسبق المستشفى عنده أداة تعريف، أما الزائر أو مبنى مستشفى معين فيستعملانها."),
 ("My daughter is in school now.", "My daughter is at school now.",
  "gb_at_school",
  "ابنتي في المدرسة الآن", "My daughter is at school now.",
  "The children are at school until four.",
  "الأطفال في المدرسة حتى الرابعة.",
  "التلميذ الحاضر للدراسة يوصف بحرف يختلف عن حرف الوجود داخل المبنى، وصورة أخرى تعني الالتحاق بالتعليم عموماً."),
 ("I paid by check.", "I paid by cheque.",
  "gb_spelling_cheque",
  "دفعت بشيك", "I paid by cheque.",
  "Please write a cheque for the rent.",
  "اكتب شيكاً للإيجار من فضلك.",
  "الشيك المصرفي يكتب في بريطانيا بصورة مختلفة عن الأمريكية."),
 ("He has a driving license.", "He has a driving licence.",
  "gb_licence_noun",
  "لديه رخصة قيادة", "He has a driving licence.",
  "You need a licence to drive a car.",
  "تحتاج إلى رخصة لقيادة سيارة.",
  "اسم الرخصة ينتهي في بريطانيا بحرف مختلف عن نهاية الفعل."),
 ("I practice English every day.", "I practise English every day.",
  "gb_practise_verb",
  "أتدرّب على الإنجليزية كل يوم", "I practise English every day.",
  "She practises English with her friend.",
  "تتدرّب على الإنجليزية مع صديقتها.",
  "فعل التدرّب ينتهي في بريطانيا بحرف مختلف عن نهاية الاسم."),
 ("He is wearing blue pants.", "He is wearing blue trousers.",
  "gb_vocabulary_trousers",
  "يلبس بنطالاً أزرق", "He is wearing blue trousers.",
  "These trousers are too long for me.",
  "هذا البنطال طويل عليّ جداً.",
  "كلمة البنطال الأمريكية تعني الملابس الداخلية في بريطانيا، فانتبه للفرق."),
 ("Can we have the check, please?", "Can we have the bill, please?",
  "gb_vocabulary_bill",
  "هل يمكننا الحصول على الفاتورة من فضلك؟",
  "Can we have the bill, please?",
  "The bill came to twenty pounds.",
  "بلغت الفاتورة عشرين جنيهاً.",
  "فاتورة المطعم تسمى في بريطانيا باسم مختلف عن الأمريكي."),
 ("I am agree with you.", "I agree with you.",
  "core_agree_verb",
  "أنا أوافقك", "I agree with you.",
  "I agree with you about the plan.",
  "أوافقك بشأن الخطة.",
  "فعل الموافقة لا يحتاج إلى فعل الكينونة قبله."),
 ("He don't like tea.", "He doesn't like tea.",
  "core_third_person_negative",
  "هو لا يحب الشاي", "He doesn't like tea.",
  "He doesn't like coffee in the morning.",
  "لا يحب القهوة في الصباح.",
  "نفي المضارع مع الغائب المفرد له صورة خاصة."),
 ("I have went to the market.", "I have gone to the market.",
  "core_past_participle_gone",
  "ذهبت إلى السوق", "I have gone to the market.",
  "She has gone to the market with her sister.",
  "ذهبت إلى السوق مع أختها.",
  "بعد الفعل المساعد تأتي صيغة اسم المفعول لا صيغة الماضي."),
 ("This book is more better.", "This book is better.",
  "core_comparative_double",
  "هذا الكتاب أفضل", "This book is better.",
  "This road is better than that one.",
  "هذا الطريق أفضل من ذاك.",
  "صيغة التفضيل الشاذة لا تسبقها كلمة زيادة."),
 ("I didn't went out.", "I didn't go out.",
  "core_did_base_form",
  "لم أخرج", "I didn't go out.",
  "We didn't go out yesterday evening.",
  "لم نخرج مساء أمس.",
  "بعد أداة نفي الماضي يعود الفعل إلى صورته الأصلية."),
 ("I am boring in this lesson.", "I am bored in this lesson.",
  "core_bored_boring",
  "أشعر بالملل في هذا الدرس", "I am bored in this lesson.",
  "I was bored during the long journey.",
  "شعرت بالملل أثناء الرحلة الطويلة.",
  "صفة الشعور للإنسان وصفة التسبيب للشيء الممل."),
 ("I have lived here since three years.",
  "I have lived here for three years.",
  "core_for_duration",
  "أسكن هنا منذ ثلاث سنوات", "I have lived here for three years.",
  "She has worked here for three years.",
  "تعمل هنا منذ ثلاث سنوات.",
  "المدة الكاملة تسبقها أداة، ونقطة البداية تسبقها أداة أخرى."),
 ("I look forward to see you.", "I look forward to seeing you.",
  "core_look_forward_to_ing",
  "أتطلع إلى رؤيتك", "I look forward to seeing you.",
  "I look forward to seeing you soon.",
  "أتطلع إلى رؤيتك قريباً.",
  "حرف الجر في هذا التركيب يتبعه فعل بصيغة الاستمرار."),
 ("Let's discuss about the plan.", "Let's discuss the plan.",
  "core_discuss_transitive",
  "لنناقش الخطة", "Let's discuss the plan.",
  "We discussed the plan after lunch.",
  "ناقشنا الخطة بعد الغداء.",
  "فعل المناقشة يتعدى بنفسه ولا يحتاج إلى حرف بعده."),
 ("She is married with a teacher.", "She is married to a teacher.",
  "core_married_to",
  "هي متزوجة من معلم", "She is married to a teacher.",
  "He is married to a doctor.",
  "هو متزوج من طبيب.",
  "حرف الجر بعد صفة الزواج ثابت لا يتبدل."),
 ("It depends of the weather.", "It depends on the weather.",
  "core_depend_on",
  "الأمر يعتمد على الطقس", "It depends on the weather.",
  "Our trip depends on the weather.",
  "رحلتنا تعتمد على الطقس.",
  "فعل الاعتماد يلازمه حرف جر واحد ثابت."),
 ("He is good in maths.", "He is good at maths.",
  "core_good_at",
  "هو جيد في الرياضيات", "He is good at maths.",
  "He is good at maths and science.",
  "هو جيد في الرياضيات والعلوم.",
  "المهارة في مادة ما يعبّر عنها بحرف ثابت بعد صفة الجودة."),
 ("We arrive to London at noon.", "We arrive in London at noon.",
  "core_arrive_in_city",
  "نصل إلى لندن ظهراً", "We arrive in London at noon.",
  "We arrived in London at noon.",
  "وصلنا إلى لندن ظهراً.",
  "الوصول إلى مدينة كبيرة يعبّر عنه بحرف الاحتواء لا حرف الاتجاه."),
 ("This informations is useful.", "This information is useful.",
  "core_uncountable_information",
  "هذه المعلومات مفيدة", "This information is useful.",
  "This information is very useful for travellers.",
  "هذه المعلومات مفيدة جداً للمسافرين.",
  "اسم المعلومات لا يجمع ولا يعدّ في الإنجليزية."),
 ("Thank you for your advices.", "Thank you for your advice.",
  "core_uncountable_advice",
  "شكراً على نصيحتك", "Thank you for your advice.",
  "Her advice helped me a lot.",
  "ساعدتني نصيحتها كثيراً.",
  "اسم النصيحة لا يجمع في الإنجليزية."),
 ("The childs are in the garden.", "The children are in the garden.",
  "core_irregular_plural_children",
  "الأطفال في الحديقة", "The children are in the garden.",
  "The children are playing in the garden.",
  "الأطفال يلعبون في الحديقة.",
  "جمع الطفل شاذ لا يتبع قاعدة إضافة حرف الجمع."),
 ("She can to swim well.", "She can swim well.",
  "core_modal_base_form",
  "تستطيع السباحة جيداً", "She can swim well.",
  "She can swim very well in the sea.",
  "تستطيع السباحة جيداً جداً في البحر.",
  "الفعل الناقص يتبعه الفعل الأصلي مباشرة بلا أداة مصدر."),
 ("You must to go home now.", "You must go home now.",
  "core_must_base_form",
  "يجب أن تذهب إلى البيت الآن", "You must go home now.",
  "We must go home before dark.",
  "يجب أن نذهب إلى البيت قبل الظلام.",
  "فعل الوجوب يتبعه الفعل الأصلي مباشرة بلا أداة مصدر."),
 ("He suggested me to go early.", "He suggested going early.",
  "core_suggest_ing",
  "اقترح الذهاب مبكراً", "He suggested going early.",
  "She suggested taking the bus.",
  "اقترحت ركوب الحافلة.",
  "فعل الاقتراح لا يتبعه مفعول مع مصدر، بل فعل استمرار أو جملة كاملة."),
 ("I have seen him yesterday.", "I saw him yesterday.",
  "core_past_simple_yesterday",
  "رأيته أمس", "I saw him yesterday.",
  "We saw a fox near the river yesterday.",
  "رأينا ثعلباً قرب النهر أمس.",
  "الوقت الماضي المحدد يطلب زمن الماضي البسيط لا زمن الإتمام."),
 ("If I will see her, I will tell her.",
  "If I see her, I will tell her.",
  "core_first_conditional",
  "إذا رأيتها سأخبرها", "If I see her, I will tell her.",
  "If it rains, we will stay at home.",
  "إذا أمطرت سنبقى في البيت.",
  "جملة الشرط في هذا النوع تبقى في المضارع والمستقبل في الجواب."),
 ("Despite of the rain, we walked.", "Despite the rain, we walked.",
  "core_despite_no_of",
  "رغم المطر مشينا", "Despite the rain, we walked.",
  "Despite the cold, we walked to school.",
  "رغم البرد مشينا إلى المدرسة.",
  "أداة الرغم لا يتبعها حرف الملكية."),
 ("This is between you and I.", "This is between you and me.",
  "core_between_you_and_me",
  "هذا بيني وبينك", "This is between you and me.",
  "This secret is between you and me.",
  "هذا السر بيني وبينك.",
  "بعد حرف الجر يأتي ضمير المفعول لا ضمير الفاعل."),
 ("There are less people here.", "There are fewer people here.",
  "core_fewer_countable",
  "يوجد ناس أقل هنا", "There are fewer people here.",
  "There are fewer cars on this road.",
  "توجد سيارات أقل على هذا الطريق.",
  "المعدود القابل للعدّ يستعمل كلمة الأقل الخاصة بالمعدودات."),
 ("Can you borrow me your pen?", "Can you lend me your pen?",
  "core_lend_borrow",
  "هل يمكنك إعارتي قلمك؟", "Can you lend me your pen?",
  "Please lend me your dictionary for a moment.",
  "أعرني قاموسك لحظة من فضلك.",
  "الإعطاء المؤقت فعل، والأخذ المؤقت فعل آخر معاكس."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Hello, how are you?", "greeting", "neutral",
  "مرحباً، كيف حالك؟", "Hello, how are you?",
  "Hello, how are you today, Sara?",
  "مرحباً، كيف حالك اليوم يا سارة؟",
  "تحية يومية محايدة تناسب أغلب المواقف."),
 ("How do you do?", "greeting", "formal",
  "تشرفت بلقائك", "A formal greeting on first meeting.",
  "How do you do? I am Omar, the new teacher.",
  "تشرفت بلقائك، أنا عمر، المعلم الجديد.",
  "تحية رسمية عند أول لقاء، وجوابها التقليدي هو العبارة نفسها."),
 ("Pleased to meet you.", "greeting", "neutral",
  "سعيد بلقائك", "Pleased to meet you.",
  "Pleased to meet you, Mrs Brown.",
  "سعيد بلقائك يا سيدة براون.",
  "عبارة مهذبة عند التعارف الأول."),
 ("Lovely to see you again.", "greeting", "neutral",
  "جميل أن أراك مجدداً", "Lovely to see you again.",
  "Lovely to see you again after so long.",
  "جميل أن أراك مجدداً بعد وقت طويل.",
  "كلمة جميل هنا بمعنى سارّ، وهي شائعة جداً في بريطانيا."),
 ("Ta very much.", "thanks", "informal",
  "شكراً جزيلاً", "Thanks very much, informally.",
  "Ta very much for your help.",
  "شكراً جزيلاً على مساعدتك.",
  "شكر غير رسمي بين الأصدقاء والعائلة."),
 ("Thank you very much.", "thanks", "neutral",
  "شكراً جزيلاً", "Thank you very much.",
  "Thank you very much for the lovely tea.",
  "شكراً جزيلاً على الشاي اللذيذ.",
  "صيغة الشكر الكاملة والمهذبة."),
 ("Not at all.", "thanks", "neutral",
  "العفو، لا شكر على واجب", "You are welcome.",
  "Not at all, it was my pleasure.",
  "العفو، كان ذلك من دواعي سروري.",
  "جواب مهذب عن الشكر."),
 ("Sorry to bother you.", "polite", "neutral",
  "آسف لإزعاجك", "Sorry to bother you.",
  "Sorry to bother you, but is this seat free?",
  "آسف لإزعاجك، لكن هل هذا المقعد خالٍ؟",
  "اعتذار خفيف قبل طلب أو سؤال."),
 ("Excuse me, please.", "polite", "neutral",
  "عفواً من فضلك", "Excuse me, please.",
  "Excuse me, please, where is the station?",
  "عفواً من فضلك، أين المحطة؟",
  "لفت انتباه مهذب قبل السؤال أو المرور."),
 ("After you.", "polite", "neutral",
  "تفضل قبلي", "After you.",
  "After you, please go through the door first.",
  "تفضل قبلي، ادخل من الباب أولاً من فضلك.",
  "تقديم الآخر عند الباب أو في الطابور بأدب."),
 ("Would you mind opening the door?", "request", "neutral",
  "هل تمانع في فتح الباب؟", "Would you mind opening the door?",
  "Would you mind opening the window a little?",
  "هل تمانع في فتح النافذة قليلاً؟",
  "طلب مهذب يتبعه فعل بصيغة الاستمرار."),
 ("Could you speak more slowly, please?", "request", "neutral",
  "هل يمكنك التحدث ببطء أكثر من فضلك؟",
  "Could you speak more slowly, please?",
  "Could you speak more slowly, please? I am learning English.",
  "هل يمكنك التحدث ببطء أكثر من فضلك؟ أنا أتعلم الإنجليزية.",
  "طلب مهذب شائع عند تعلم اللغة."),
 ("I beg your pardon?", "polite", "formal",
  "عفواً، هل تعيد ما قلت؟", "Please repeat that, formally.",
  "I beg your pardon? I did not hear the name.",
  "عفواً، هل تعيد؟ لم أسمع الاسم.",
  "طلب إعادة رسمي مهذب، لا يعني الاعتذار هنا."),
 ("Sorry, I don't follow.", "understanding", "neutral",
  "آسف، لا أتابع قصدك", "Sorry, I do not understand.",
  "Sorry, I don't follow. Could you explain again?",
  "آسف، لا أتابع قصدك. هل يمكنك الشرح مجدداً؟",
  "إعلان عدم الفهم بأدب دون إحراج."),
 ("That makes sense.", "understanding", "neutral",
  "هذا منطقي ومفهوم", "That makes sense.",
  "That makes sense now, thank you.",
  "هذا منطقي الآن، شكراً لك.",
  "تأكيد أن الشرح صار واضحاً."),
 ("Could I borrow your pen?", "request", "neutral",
  "هل يمكنني استعارة قلمك؟", "Could I borrow your pen?",
  "Could I borrow your pen for a moment?",
  "هل يمكنني استعارة قلمك لحظة؟",
  "طلب استعارة مهذب، والفعل هنا للأخذ المؤقت."),
 ("Would you like a hand?", "help", "neutral",
  "هل تريد مساعدة؟", "Would you like some help?",
  "Would you like a hand with those bags?",
  "هل تريد مساعدة في حمل تلك الحقائب؟",
  "عرض مساعدة يومي، وكلمة اليد هنا مجاز عن العون."),
 ("Let me carry that for you.", "help", "neutral",
  "دعني أحمل ذلك عنك", "Let me carry that for you.",
  "Let me carry that heavy box for you.",
  "دعني أحمل ذلك الصندوق الثقيل عنك.",
  "عرض مساعدة مباشر ومهذب."),
 ("Help yourself.", "hospitality", "neutral",
  "تفضل وخذ بنفسك", "Help yourself.",
  "Help yourself to tea and biscuits.",
  "تفضل وخذ الشاي والبسكويت بنفسك.",
  "دعوة الضيف للأخذ دون انتظار أن يقدّم له."),
 ("Make yourself at home.", "hospitality", "neutral",
  "اعتبر البيت بيتك", "Make yourself at home.",
  "Please sit down and make yourself at home.",
  "اجلس من فضلك واعتبر البيت بيتك.",
  "ترحيب بالضيف ليتصرف براحة."),
 ("Put the kettle on, please.", "hospitality", "informal",
  "شغّل الغلاية من فضلك", "Put the kettle on, please.",
  "Put the kettle on, please, and we'll have tea.",
  "شغّل الغلاية من فضلك وسنشرب الشاي.",
  "عبارة بيتية بريطانية مشهورة قبل الشاي."),
 ("A return ticket to York, please.", "travel", "neutral",
  "تذكرة ذهاب وعودة إلى يورك من فضلك",
  "A return ticket to York, please.",
  "A return ticket to York, please, for today.",
  "تذكرة ذهاب وعودة إلى يورك لليوم من فضلك.",
  "تذكرة العودة في بريطانيا تشمل الذهاب والعودة معاً."),
 ("Single or return?", "travel", "neutral",
  "ذهاب فقط أم ذهاب وعودة؟", "One way or return?",
  "Single or return, please?",
  "ذهاب فقط أم ذهاب وعودة من فضلك؟",
  "سؤال موظف التذاكر عن نوع التذكرة."),
 ("Which platform for the Leeds train?", "travel", "neutral",
  "أي رصيف لقطار ليدز؟", "Which platform for the Leeds train?",
  "Which platform for the Leeds train, please?",
  "أي رصيف لقطار ليدز من فضلك؟",
  "سؤال عن رصيف القطار في المحطة."),
 ("Is this seat taken?", "travel", "neutral",
  "هل هذا المقعد مشغول؟", "Is this seat taken?",
  "Excuse me, is this seat taken?",
  "عفواً، هل هذا المقعد مشغول؟",
  "سؤال مهذب قبل الجلوس في مكان عام."),
 ("The train is delayed by ten minutes.", "travel", "neutral",
  "القطار متأخر عشر دقائق", "The train is delayed by ten minutes.",
  "The train is delayed by ten minutes this morning.",
  "القطار متأخر عشر دقائق هذا الصباح.",
  "إعلان تأخير شائع في المحطات."),
 ("I'm running late.", "time", "neutral",
  "أنا متأخر عن موعدي", "I am running late.",
  "Sorry, I'm running late for the lesson.",
  "آسف، أنا متأخر عن الدرس.",
  "عبارة يومية للاعتذار عن التأخر."),
 ("Keep left, please.", "signs", "neutral",
  "ابق على اليسار من فضلك", "Keep left, please.",
  "Keep left, please, on the stairs.",
  "ابق على اليسار على الدرج من فضلك.",
  "لافتة اتجاه في الأماكن العامة والطرق."),
 ("Way out.", "signs", "neutral",
  "المخرج", "Exit.",
  "The way out is through that door.",
  "المخرج من ذلك الباب.",
  "لافتة المخرج في المحطات البريطانية."),
 ("Mind your head.", "warning", "neutral",
  "انتبه لرأسك", "Mind your head.",
  "Mind your head on the low door.",
  "انتبه لرأسك عند الباب المنخفض.",
  "تحذير من سقف أو باب منخفض."),
 ("Watch your step.", "warning", "neutral",
  "انتبه لخطوتك", "Watch your step.",
  "Watch your step on the wet floor.",
  "انتبه لخطوتك على الأرضية المبتلة.",
  "تحذير من الانزلاق أو التعثر."),
 ("Is this the queue for tickets?", "travel", "neutral",
  "هل هذا طابور التذاكر؟", "Is this the queue for tickets?",
  "Excuse me, is this the queue for tickets?",
  "عفواً، هل هذا طابور التذاكر؟",
  "سؤال عن الطابور الصحيح قبل الوقوف فيه."),
 ("How much is this, please?", "shopping", "neutral",
  "كم ثمن هذا من فضلك؟", "How much is this, please?",
  "How much is this coat, please?",
  "كم ثمن هذا المعطف من فضلك؟",
  "سؤال مهذب عن السعر."),
 ("Can I pay by card?", "shopping", "neutral",
  "هل يمكنني الدفع بالبطاقة؟", "Can I pay by card?",
  "Can I pay by card here?",
  "هل يمكنني الدفع بالبطاقة هنا؟",
  "سؤال عن وسيلة الدفع في المتجر."),
 ("I'm just looking, thanks.", "shopping", "neutral",
  "أنا أتفرج فقط، شكراً", "I am just looking, thanks.",
  "I'm just looking, thanks. I will ask if I need help.",
  "أنا أتفرج فقط، شكراً. سأسأل إن احتجت إلى مساعدة.",
  "جواب مهذب لموظف المتجر."),
 ("Have you got this in a smaller size?", "shopping", "neutral",
  "هل لديكم هذا بمقاس أصغر؟",
  "Have you got this in a smaller size?",
  "Have you got this shirt in a smaller size?",
  "هل لديكم هذا القميص بمقاس أصغر؟",
  "طلب مقاس آخر بصيغة الملكية البريطانية."),
 ("The changing rooms are over there.", "shopping", "neutral",
  "غرف القياس هناك", "The changing rooms are over there.",
  "The changing rooms are over there, near the stairs.",
  "غرف القياس هناك قرب الدرج.",
  "إرشاد داخل متجر ملابس."),
 ("I'd like a cup of tea, please.", "food", "neutral",
  "أود فنجان شاي من فضلك", "I would like a cup of tea, please.",
  "I'd like a cup of tea, please, with a little milk.",
  "أود فنجان شاي مع قليل من الحليب من فضلك.",
  "طلب مهذب بصيغة التمني المختصرة."),
 ("A glass of water, please.", "food", "neutral",
  "كوب ماء من فضلك", "A glass of water, please.",
  "A glass of water, please. I am very thirsty.",
  "كوب ماء من فضلك، أنا عطشان جداً.",
  "طلب بسيط ومهذب في مطعم أو بيت."),
 ("Could we have the bill, please?", "food", "neutral",
  "هل يمكننا الحصول على الفاتورة من فضلك؟",
  "Could we have the bill, please?",
  "Could we have the bill, please? We are ready to leave.",
  "هل يمكننا الحصول على الفاتورة من فضلك؟ نحن مستعدون للمغادرة.",
  "طلب الفاتورة في مطعم بريطاني."),
 ("I'd like to book a table for two.", "food", "neutral",
  "أود حجز طاولة لشخصين", "I would like to book a table for two.",
  "I'd like to book a table for two at seven.",
  "أود حجز طاولة لشخصين في السابعة.",
  "حجز طاولة بصيغة مهذبة."),
 ("Go straight on.", "directions", "neutral",
  "امض مباشرة إلى الأمام", "Go straight on.",
  "Go straight on past the library.",
  "امض مباشرة إلى الأمام متجاوزاً المكتبة.",
  "إرشاد اتجاه أساسي."),
 ("Turn left at the traffic lights.", "directions", "neutral",
  "انعطف يساراً عند إشارة المرور",
  "Turn left at the traffic lights.",
  "Turn left at the traffic lights, then go straight on.",
  "انعطف يساراً عند إشارة المرور ثم امض مباشرة.",
  "إرشاد اتجاه عند تقاطع."),
 ("It's just round the corner.", "directions", "neutral",
  "إنه قريب حول الزاوية", "It is just round the corner.",
  "The post office is just round the corner.",
  "مكتب البريد قريب حول الزاوية.",
  "قرب المكان بعد منعطف قصير."),
 ("You can't miss it.", "directions", "neutral",
  "لن تخطئه، ستراه حتماً", "You cannot miss it.",
  "The library is big and white. You can't miss it.",
  "المكتبة كبيرة وبيضاء، لن تخطئها.",
  "طمأنة أن المكان واضح وسهل الرؤية."),
 ("The chemist's is opposite the post office.", "directions", "neutral",
  "الصيدلية مقابل مكتب البريد",
  "The chemist's is opposite the post office.",
  "The chemist's is opposite the post office on the high street.",
  "الصيدلية مقابل مكتب البريد في الشارع الرئيسي.",
  "الصيدلية والشارع الرئيسي اسمان بريطانيان شائعان."),
 ("It's pouring with rain.", "weather", "neutral",
  "المطر ينهمر بشدة", "It is pouring with rain.",
  "It's pouring with rain, so take an umbrella.",
  "المطر ينهمر بشدة، فخذ مظلة.",
  "وصف مطر غزير بصيغة بريطانية شائعة."),
 ("It's a bit chilly today.", "weather", "neutral",
  "الجو بارد قليلاً اليوم", "It is a bit chilly today.",
  "It's a bit chilly today, so wear a coat.",
  "الجو بارد قليلاً اليوم، فالبس معطفاً.",
  "تخفيف وصف البرد بكلمة قليلاً عادة بريطانية."),
 ("Wrap up warm.", "weather", "informal",
  "تدفأ جيداً بملابسك", "Wrap up warm.",
  "Wrap up warm, it is cold outside.",
  "تدفأ جيداً، فالجو بارد في الخارج.",
  "نصيحة بيتية عند البرد."),
 ("See you in a fortnight.", "time", "neutral",
  "أراك بعد أسبوعين", "See you in two weeks.",
  "See you in a fortnight, at the same time.",
  "أراك بعد أسبوعين في الوقت نفسه.",
  "كلمة الأسبوعين مفردة واحدة شائعة في بريطانيا."),
 ("It's gone six.", "time", "neutral",
  "تجاوزت الساعة السادسة بقليل", "It is just after six o'clock.",
  "It's gone six, so the shop is closed.",
  "تجاوزت الساعة السادسة بقليل، فالمتجر مغلق.",
  "عبارة بريطانية لما بعد الساعة بقليل."),
 ("We meet at half past six.", "time", "neutral",
  "نلتقي في السادسة والنصف", "We meet at half past six.",
  "We meet at half past six outside the station.",
  "نلتقي في السادسة والنصف خارج المحطة.",
  "قراءة الوقت بالنصف بعد الساعة."),
 ("Shall we go now?", "plans", "neutral",
  "هل نذهب الآن؟", "Shall we go now?",
  "Shall we go now or wait a bit?",
  "هل نذهب الآن أم ننتظر قليلاً؟",
  "اقتراح مشترك بفعل الاقتراح البريطاني."),
 ("Fancy a walk?", "plans", "informal",
  "هل ترغب في نزهة مشي؟", "Would you like a walk?",
  "Fancy a walk in the park after lunch?",
  "هل ترغب في نزهة مشي في الحديقة بعد الغداء؟",
  "دعوة غير رسمية بفعل الرغبة البريطاني."),
 ("I don't mind.", "opinions", "neutral",
  "لا أمانع", "I do not mind.",
  "I don't mind. Either plan is fine.",
  "لا أمانع، أي خطة مناسبة.",
  "قبول هادئ لأي خيار."),
 ("It's up to you.", "opinions", "neutral",
  "الأمر يعود إليك", "It is up to you.",
  "It's up to you. You choose the place.",
  "الأمر يعود إليك، اختر المكان أنت.",
  "ترك القرار للطرف الآخر."),
 ("Fair enough.", "opinions", "informal",
  "حسناً، هذا معقول", "Fair enough.",
  "Fair enough, we'll meet tomorrow instead.",
  "حسناً، هذا معقول، سنلتقي غداً بدلاً من ذلك.",
  "قبول غير رسمي لسبب أو اقتراح."),
 ("I'd rather stay in.", "opinions", "neutral",
  "أفضّل البقاء في البيت", "I would rather stay in.",
  "I'd rather stay in tonight and read.",
  "أفضّل البقاء في البيت الليلة والقراءة.",
  "تفضيل بصيغة مختصرة يتبعها فعل أصلي."),
 ("Brilliant, well done!", "praise", "informal",
  "رائع، أحسنت!", "Brilliant, well done!",
  "Brilliant, well done! Your English is much better.",
  "رائع، أحسنت! إنجليزيتك صارت أفضل بكثير.",
  "مدح حماسي غير رسمي شائع في بريطانيا."),
 ("All the best.", "closing", "neutral",
  "أطيب التمنيات", "All the best.",
  "All the best in your new job.",
  "أطيب التمنيات في عملك الجديد.",
  "ختام مهذب للرسائل والوداع."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
# English governs no nominal case, so governed_case carries the
# construction type, declared rather than inventing case government.
PREPOSITIONS = [
 ("at", "preposition_simple",
  "عند / في وقت محدد", "at, for a point in time or place",
  "The library is closed at the weekend.",
  "المكتبة مغلقة في عطلة نهاية الأسبوع.",
  "حرف النقطة الزمنية والمكانية، ومنه عطلة نهاية الأسبوع البريطانية."),
 ("in", "preposition_simple",
  "في داخل / في مدينة أو شهر أو مستشفى", "in, inside or in a period",
  "She is in hospital this week.",
  "هي في المستشفى هذا الأسبوع.",
  "حرف الاحتواء للمدن والشهور والمريض المقيم بلا أداة تعريف."),
 ("on", "preposition_simple",
  "على / في يوم محدد", "on, on a surface or a day",
  "We travel on Monday by train.",
  "نسافر يوم الاثنين بالقطار.",
  "حرف السطح والأيام المحددة."),
 ("by", "preposition_simple",
  "بواسطة / قرب", "by, by means of or beside",
  "They came by train from York.",
  "جاؤوا بالقطار من يورك.",
  "وسيلة النقل بلا أداة تعريف بعد هذا الحرف."),
 ("for", "preposition_simple",
  "لأجل / لمدة", "for, for a purpose or duration",
  "We stayed there for two weeks.",
  "بقينا هناك أسبوعين.",
  "حرف الغرض والمدة الكاملة."),
 ("since", "preposition_simple",
  "منذ نقطة بداية", "since, from a starting point",
  "I have known her since Monday.",
  "أعرفها منذ يوم الاثنين.",
  "حرف نقطة البداية مع زمن الإتمام."),
 ("until", "preposition_simple",
  "حتى وقت معين", "until, up to a time",
  "The shop is open until Friday evening.",
  "المتجر مفتوح حتى مساء الجمعة.",
  "حرف النهاية الزمنية."),
 ("during", "preposition_simple",
  "أثناء", "during, during a period",
  "Please be quiet during the lesson.",
  "كن هادئاً أثناء الدرس من فضلك.",
  "حرف يسبق اسم فترة لا جملة كاملة."),
 ("before", "preposition_simple",
  "قبل", "before, earlier than",
  "Wash your hands before lunch.",
  "اغسل يديك قبل الغداء.",
  "حرف التقدم في الزمان أو المكان."),
 ("after", "preposition_simple",
  "بعد", "after, later than",
  "The children play after school.",
  "يلعب الأطفال بعد المدرسة.",
  "حرف التأخر في الزمان أو المكان."),
 ("from", "preposition_simple",
  "من", "from, from a place or time",
  "The train goes from York to Leeds.",
  "يذهب القطار من يورك إلى ليدز.",
  "حرف نقطة الانطلاق."),
 ("to", "preposition_simple",
  "إلى", "to, towards a place",
  "We walk to the station every morning.",
  "نمشي إلى المحطة كل صباح.",
  "حرف الاتجاه والهدف، ولا يأتي بعد فعل الوصول إلى مدينة."),
 ("about", "preposition_simple",
  "عن / حول موضوع", "about, about a subject",
  "This is a book about birds.",
  "هذا كتاب عن الطيور.",
  "حرف موضوع الحديث أو الكتاب."),
 ("of", "preposition_simple",
  "من / لِـ للملكية والكمية", "of, of belonging or quantity",
  "Would you like a cup of tea?",
  "هل تريد فنجان شاي؟",
  "حرف الملكية والكمية والمادة."),
 ("with", "preposition_simple",
  "مع / بواسطة أداة", "with, with a person or tool",
  "I went to the market with my sister.",
  "ذهبت إلى السوق مع أختي.",
  "حرف المصاحبة والأداة."),
 ("without", "preposition_simple",
  "بدون", "without, without something",
  "Do not travel without a map.",
  "لا تسافر بدون خريطة.",
  "حرف غياب الشيء أو الشخص."),
 ("against", "preposition_simple",
  "ضد / مستنداً إلى", "against, against or leaning on",
  "The ladder is against the wall.",
  "السلم مستند إلى الجدار.",
  "حرف المعارضة والاستناد معاً بحسب السياق."),
 ("within", "preposition_simple",
  "في غضون / داخل حدود", "within, inside a limit",
  "Please reply within an hour.",
  "أجب في غضون ساعة من فضلك.",
  "حرف الحد الزمني أو المكاني الأقصى."),
 ("beyond", "preposition_simple",
  "وراء / أبعد من", "beyond, further than",
  "The village is beyond the river.",
  "القرية وراء النهر.",
  "حرف تجاوز حد مكاني."),
 ("across", "preposition_simple",
  "عبر / إلى الجانب الآخر", "across, from one side to the other",
  "Walk across the road carefully.",
  "اعبر الطريق بحذر.",
  "حرف العبور من جانب إلى آخر."),
 ("through", "preposition_simple",
  "عبر داخل / من خلال", "through, through the inside",
  "We walked through the park to school.",
  "مشينا عبر الحديقة إلى المدرسة.",
  "حرف المرور داخل مكان ممتد."),
 ("along", "preposition_simple",
  "على طول", "along, along a line",
  "There are trees along the river.",
  "توجد أشجار على طول النهر.",
  "حرف الامتداد بمحاذاة خط طويل."),
 ("past", "preposition_simple",
  "متجاوزاً / ماراً بـ", "past, past a place",
  "The bus goes past the school.",
  "تمر الحافلة بالمدرسة متجاوزة إياها.",
  "حرف المرور والتجاوز."),
 ("towards", "preposition_simple",
  "نحو / باتجاه", "towards, in the direction of",
  "She walked towards the station.",
  "مشيت نحو المحطة.",
  "حرف الاتجاه، وصورته البريطانية تنتهي بحرف إضافي غالباً."),
 ("into", "preposition_simple",
  "إلى داخل", "into, into the inside",
  "The cat ran into the garden.",
  "ركضت القطة إلى داخل الحديقة.",
  "حرف الحركة من الخارج إلى الداخل."),
 ("onto", "preposition_simple",
  "إلى على سطح", "onto, onto a surface",
  "The cat jumped onto the table.",
  "قفزت القطة على الطاولة.",
  "حرف الحركة إلى سطح."),
 ("off", "preposition_simple",
  "عن / نازلاً من", "off, off a surface or vehicle",
  "We got off the bus at the market.",
  "نزلنا من الحافلة عند السوق.",
  "حرف الانفصال والنزول من وسيلة نقل."),
 ("over", "preposition_simple",
  "فوق / عبر أعلى", "over, over or above",
  "There is a bridge over the river.",
  "يوجد جسر فوق النهر.",
  "حرف العلو والعبور من فوق."),
 ("under", "preposition_simple",
  "تحت", "under, under something",
  "The dog is sleeping under the tree.",
  "الكلب نائم تحت الشجرة.",
  "حرف الأسفل المباشر."),
 ("above", "preposition_simple",
  "فوق بمستوى أعلى", "above, higher than",
  "The clock is above the door.",
  "الساعة فوق الباب.",
  "حرف المستوى الأعلى دون ملامسة."),
 ("below", "preposition_simple",
  "أسفل بمستوى أدنى", "below, lower than",
  "The temperature is below freezing today.",
  "درجة الحرارة دون درجة التجمد اليوم.",
  "حرف المستوى الأدنى في المكان والقياس."),
 ("beside", "preposition_simple",
  "بجانب", "beside, next to",
  "Sit beside me, please.",
  "اجلس بجانبي من فضلك.",
  "حرف الجوار المباشر."),
 ("in front of", "preposition_compound",
  "أمام", "in front of, at the front of",
  "There is a garden in front of the house.",
  "توجد حديقة أمام البيت.",
  "تركيب مكاني من ثلاث كلمات."),
 ("next to", "preposition_compound",
  "بجوار مباشرة", "next to, immediately beside",
  "The bank is next to the post office.",
  "البنك بجوار مكتب البريد مباشرة.",
  "تركيب جوار من كلمتين."),
 ("far from", "preposition_compound",
  "بعيداً عن", "far from, far away from",
  "Our village is far from the sea.",
  "قريتنا بعيدة عن البحر.",
  "تركيب البعد، ويقابله القرب بصيغة أخرى."),
 ("out of", "preposition_compound",
  "خارجاً من", "out of, out of the inside",
  "She took the book out of her bag.",
  "أخرجت الكتاب من حقيبتها.",
  "تركيب الخروج من الداخل."),
 ("because of", "preposition_compound",
  "بسبب", "because of, because of a reason",
  "The match stopped because of the rain.",
  "توقفت المباراة بسبب المطر.",
  "تركيب السبب ويسبق اسماً لا جملة كاملة."),
 ("instead of", "preposition_compound",
  "بدلاً من", "instead of, in place of",
  "We walked instead of taking the bus.",
  "مشينا بدلاً من ركوب الحافلة.",
  "تركيب الاستبدال ويتبعه اسم أو فعل استمرار."),
 ("in spite of", "preposition_compound",
  "رغم", "in spite of, despite",
  "In spite of the cold, we went out.",
  "رغم البرد خرجنا.",
  "تركيب الرغم الكامل، ولا يحذف حرف منه."),
 ("on top of", "preposition_compound",
  "فوق تماماً / على سطح", "on top of, on the top of",
  "The key is on top of the cupboard.",
  "المفتاح فوق الخزانة.",
  "تركيب السطح الأعلى تماماً."),
]

SCHEMA = """# Schema v1 — en_GB mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id counts
(mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for en_GB: British English, Latin script (Latn), first English
variant produced here. English-variant rule: a shared core plus a
documented delta per variant, never an invented difference. Shared
core in this delivery: mistakes 26-50 (core grammar: agree, third
person negative, past participle, comparatives, did plus base form,
bored/boring, for/since, look forward to, discuss, married to,
depend on, good at, arrive in, uncountables, irregular plurals,
modals, suggest, past simple with yesterday, first conditional,
despite, between you and me, fewer, lend/borrow), general phrases,
and the preposition set. British delta on top: mistakes 1-25
(spelling -our favourite/colour, -ise organise, -re centre, doubled
l travelled, grey; vocabulary mum, holiday, flat, lift, pavement,
football, maths, trousers, bill; have got not gotten; at the
weekend; present perfect with yet and just; shall for offers;
collective nouns with plural verbs for members; in hospital and
at school without the article; cheque; licence noun against
practise verb), British phrases (how do you do, ta, after you,
return ticket, single or return, queue, chemist's, high street,
pouring with rain, a bit chilly, wrap up warm, fortnight, gone
six, half past, fancy, fair enough, brilliant), and preposition
notes (at the weekend, in hospital, towards with final s).
Later variants (en_US, en_CA, en_AU, en_NZ, en_IE, en_ZA) reuse the
shared core and replace this delta with their own documented one;
they are not produced yet, so their exact overlap is UNKNOWN.
Variant-preference records (yet/just, collective plural) teach the
British standard form and say in the note that the American form is
understood; they are not claimed to be ungrammatical English.
American spellings appear only in the wrong field of mistakes, where
they are the error taught; QA bans a documented American-spelling
list from correct/example/phrase/preposition/gloss fields.
Preposition delta: English governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _en_gb suffix.
Expressions with a transparent banned root are excluded by design
and documented in ERRORS.md.

Common fields (every record): `id` sequential unique
(ENGB-MIS/ENGB-PHR/ENGB-PREP), `section`, `lang` = "en_GB",
`script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_en_gb` (original), `example_ar`,
`note_ar`, `native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_en_gb`, `correct_en_gb`, `error_type`
  (gb_* for the British delta, core_* for the shared core).
- phrases adds: `phrase_en_gb`, `category`.
- prepositions adds: `preposition_en_gb`, `governed_case`
  (construction).

Arabic fields contain Arabic script only. English fields contain
standard British English letters only (a-z, no Arabic, no IPA).
Frequency is editorial judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية en_GB — الإنجليزية البريطانية (muse-agent3)

- التعريف: إنجليزية بريطانية قياسية مكتوبة، خط لاتيني، أول متغير
  إنجليزي ينتج هنا. القاعدة: نواة مشتركة ودلتا موثقة لكل متغير،
  والمشترك مصرّح لا مخترع.
- النواة المشتركة في هذا التسليم: أخطاء القواعد العامة الخمسة
  والعشرون الأخيرة، والعبارات العامة، وحروف الجر الأساسية. هذه
  النواة يعاد استعمالها في المتغيرات اللاحقة مع استبدال الدلتا.
- الدلتا البريطانية: إملاء ينتهي بصور بريطانية في اللون والمفضل
  والتنظيم والوسط، ومضاعفة حرف في ماضي السفر، ولون رمادي بصورة
  خاصة، ومفردات الأم والإجازة والشقة والمصعد والرصيف وكرة القدم
  والرياضيات والبنطال وفاتورة المطعم، وصيغة الملكية بالفعل
  المساعد، وحرف جر عطلة نهاية الأسبوع، وزمن الإتمام الحاضر مع
  حتى الآن وللتو، وفعل العرض والاقتراح، واسم الجماعة بفعل جمع
  عند قصد الأفراد، والمريض والتلميذ بلا أداة تعريف، والشيك
  المصرفي بصورة خاصة، واسم الرخصة مقابل فعل التدرب، وعبارات
  الطابور والصيدلية والشارع الرئيسي والمطر المنهمر والأسبوعين
  وتجاوز الساعة بقليل.
- ما سيتغير في المتغيرات اللاحقة: الإملاء والمفردات المحلية وحرف
  عطلة نهاية الأسبوع وقوة تفضيل زمن الإتمام وصيغة الملكية ومعاملة
  اسم الجماعة وأداة المستشفى والمدرسة، كل متغير بدلتا موثقة فوق
  النواة نفسها. المتغيرات اللاحقة غير منتجة بعد، فتقاطعها الدقيق
  مع هذه النواة UNKNOWN حتى إنتاجها وفحص أمل.
- سجلات التفضيل البريطاني تصرّح في ملاحظتها أن الصورة الأمريكية
  مفهومة، ولا تدّعي أنها خطأ في الإنجليزية كلها.
- الإملاء الأمريكي يظهر فقط في حقل الصورة الخاطئة حيث هو الخطأ
  المدرّس، وQA يمنع قائمة إملاء أمريكي موثقة من كل الحقول
  الصحيحة والأمثلة والعبارات وحروف الجر والمعاني.
- register: العبارات محايدة غالباً، ورسمية عند أول لقاء وطلب
  الإعادة والختام، وغير رسمية في الشكر البيتي والدعوة والمدح.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة داخل
  بريطانيا غير مغطاة (قياسية مكتوبة فقط)، الشيوع حكم تحريري بلا
  إحصاء، اعتماد المخطط والدلتا معلق عند أمل.
"""

ERRORS = """# ملف أخطاء en_GB المتراكم (muse-agent3)

## ENGB-ERR-001 — التفضيل البريطاني ليس خطأً في الإنجليزية كلها
- اللغة: en_GB. الوصف: سجلات زمن الإتمام مع حتى الآن وللتو واسم
  الجماعة بفعل جمع تدرّس الصورة البريطانية القياسية، والصورة
  الأمريكية في حقل الخطأ مفهومة في بريطانيا وليست خطأ نحوياً
  عاماً. صرّحت الملاحظات بذلك بدل ادعاء خطأ مطلق.
- الدليل الحرفي: ملاحظات سجلات حتى الآن وللتو واسم الجماعة تقول
  إن الصورة الأخرى مفهومة وليست المدرّسة هنا أو مفهومة أيضاً.
- التصنيف: دلتا متغيرات.
- الحل الدائم: كل سجل تفضيل يصرّح بحدوده في ملاحظته، والدلتا
  موثقة في المخطط والبطاقة فوق نواة مشتركة مصرّحة.
- حكم أمل:

## ENGB-ERR-002 — الإملاء الأمريكي في حقل الخطأ فقط
- اللغة: en_GB. الوصف: الإملاء والمفردات الأمريكية تظهر عمداً في
  حقل الصورة الخاطئة لأنها الخطأ المدرّس، وتسربها إلى أي حقل
  صحيح أو مثال أو عبارة أو حرف جر أو معنى خطأ QA بقائمة موثقة.
- الدليل الحرفي: قائمة الإملاء الأمريكي في QA واختبارها السلبي
  وصفر إصابات على الصور البريطانية البريئة.
- التصنيف: QA.
- الحل الدائم: فحص آلي للإملاء الأمريكي في كل الحقول عدا حقل
  الخطأ، مع اختبار سلبي وبراءة موثقة.
- حكم أمل:

## ENGB-ERR-003 — مستبعدات بالفلتر من التصميم
- اللغة: en_GB. الوصف: عبارات التمني بالحظ والتحيات والوداعات
  ذات الجذر المحظور الشفاف وعبارات الشكر ذات دلالة الشراب
  استبعدت من التصميم قبل التأليف، واستعملت بدائل نظيفة مثل
  أطيب التمنيات وأراك قريباً وشكراً غير الرسمي البيتي.
- الدليل الحرفي: لا سجل في المئة والخمسين يحمل جذراً محظوراً،
  وQA يثبت ذلك مع اختبار سلبي حرفي.
- التصنيف: فلتر.
- الحل الدائم: استبعاد تصميمي موثق وQA مع اختبار سلبي حرفي.
  الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## ENGB-ERR-004 — مراجعة مستقلة ثانية كاملة
- اللغة: en_GB. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها فوجد أربعة أخطاء مؤكدة: ظرف قريباً خبراً في غير موضعه،
  واسم منقوص بلا تنوين كسر، ووسم رسمي لختام ودي محايد، ومثال
  حرف العبور لا عبور فيه. وطبقت تحسينات من عنده: تصريح تفضيل
  في سبعة سجلات دلتا، ومثال الحصول بنفس معنى سجله، ودقة ملاحظة
  الإملاء، وتشغيل الغلاية بدل وضعها على النار، وصورة تجاوز
  الساعة الطبيعية، ومستقبل مختصر في مثالين غير رسميين، وترجمة
  لا تضيف جنساً، ومواءمة معنى حرفي الاحتواء والسطح مع مثاليهما،
  ووصف حرف الاتجاه بلا حرف جمع مضلل، وصياغات أدق لأربعة حروف.
  صحح الكل في الباني لا في المخرجات، ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: سجلات عبارة الزاوية والمقعد الخالي والختام وحرف
  العبور، وبقية السجلات نظيفة عنده والفلاتر نظيفة في المئة
  والخمسين كلها.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، وسجل التفضيل
  البريطاني يصرّح بحدوده ولا يقدم كقاعدة قاطعة.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة en_GB — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe وis وeu وgl وsw وaf وid (أخطاء 50، عبارات 60، حروف
  جر 40) بانتظار اعتماد أمل، بالإنجليزية البريطانية القياسية
  وحدها. قاعدة المتغيرات: نواة مشتركة ودلتا موثقة. النواة:
  أخطاء القواعد العامة والعبارات العامة وحروف الجر الأساسية.
  الدلتا البريطانية: الإملاء والمفردات المحلية وحرف عطلة نهاية
  الأسبوع وزمن الإتمام مع حتى الآن وللتو وفعل العرض واسم
  الجماعة والمريض والتلميذ بلا أداة والشيك والرخصة مقابل التدرب.
  المتغيرات اللاحقة غير منتجة بعد فتقاطعها الدقيق UNKNOWN.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. المستبعدات التصميمية
  موثقة في ERRORS.md. الاختبار السلبي والبراءة في QA، ومنه فحص
  الإملاء الأمريكي الدخيل في الحقول الصحيحة.
- كل سجل: معنى عربي وإنجليزي ومثال بريطاني أصلي وترجمته العربية
  وملاحظة، native_reviewed=false وproprietary_safe=true.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة غير مغطاة
  (قياسية مكتوبة فقط)، الشيوع حكم تحريري بلا إحصاء، اعتماد
  المخطط والدلتا معلق عند أمل. QA الآلي يثبت الشكل والفلتر
  والأعداد والمعرفات والإملاء لا الصحة الدلالية الكاملة.

## بصمات SHA-256 (كل ملفات التسليم عدا هذا التقرير نفسه)
| الملف | الحجم بالبايت | SHA-256 |
|---|---:|---|
{rows}

بصمة REPORT.md نفسه تحسب خارجياً بعد التوليد وتذكر في تقرير التسليم،
لأن الملف لا يستطيع تضمين بصمته الذاتية.
"""


def base(rid, section, register, ar, en, example, example_ar, note):
    return {"id": rid, "section": section, "lang": "en_GB",
            "script": "Latn", "register": register, "ar_meaning": ar,
            "en_meaning": en, "example_en_gb": example,
            "example_ar": example_ar, "note_ar": note,
            "native_reviewed": False, "proprietary_safe": True,
            "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in \
            enumerate(MISTAKES, 1):
        r = base(f"ENGB-MIS-{i:03d}", "mistakes", "neutral",
                 ar, en, ex, ex_ar, note)
        r.update(wrong_en_gb=wrong, correct_en_gb=correct,
                 error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in \
            enumerate(PHRASES, 1):
        r = base(f"ENGB-PHR-{i:03d}", "phrases", reg,
                 ar, en, ex, ex_ar, note)
        r.update(phrase_en_gb=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in \
            enumerate(PREPOSITIONS, 1):
        r = base(f"ENGB-PREP-{i:03d}", "prepositions", "neutral",
                 ar, en, ex, ex_ar, note)
        r.update(preposition_en_gb=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and \
        len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_en_gb.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "en_GB"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "en_GB",
                   "language_name": "British English",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_en_gb.py").write_bytes(builder_src)
        (folder / "qa_en_gb.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-en_GB.md").write_text(
            CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_en_gb.py", "qa_en_gb.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-en_GB.md",
                     "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/en_GB: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
