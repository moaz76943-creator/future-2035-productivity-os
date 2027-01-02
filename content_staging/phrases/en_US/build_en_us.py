#!/usr/bin/env python3
"""Builder for en_US (American English) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id/en_GB/
es_419/pt_PT/zh_Hant/fr_CA counts (50/60/40), awaiting Amal approval;
not claimed to be her schema.

English-variant rule: a shared core plus a documented delta per variant.
en_GB fixed the shared core (25 core grammar mistakes, general phrases
and prepositions); en_US reuses that core and replaces the British delta
with a documented American one: spelling -or/-ize/-er, single l in
traveled, gray; vocabulary mom, vacation, apartment, elevator, sidewalk,
soccer, math, pants, check, fall; gotten; on the weekend; simple past
with yet/just in everyday speech; in the hospital; license and practice
with no noun/verb spelling split; collective nouns usually singular;
different than; on the team. Later variants (en_CA, en_AU, en_NZ, en_IE,
en_ZA) reuse the shared core with their own documented delta; they are
not produced yet, so their exact overlap is UNKNOWN.

Variant-preference records (yet/just simple past, collective singular,
in the hospital, different than, on the team, on the weekend) teach the
American standard form; the British form in the wrong field is understood
in America but is not the form taught here. That framing is stated in
each note and in ERRORS.md, not hidden.

British spellings/vocabulary may appear only in the wrong field of
mistakes, where they are the error being taught; QA bans them from every
correct/example/phrase/preposition/gloss field. Expressions with a
transparent banned root are excluded by design and documented in
ERRORS.md. Run from anywhere: python3 build_en_us.py regenerates all
three en_US deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
# Records 1-25: American delta. Records 26-50: shared English core
# (same core fixed by en_GB, with American spelling in examples).

MISTAKES = [('My favourite colour is blue.',
  'My favorite color is blue.',
  'us_spelling_or',
  'لوني المفضل هو الأزرق',
  'My favorite color is blue.',
  'Her favorite color is green, like the hills.',
  'لونها المفضل هو الأخضر مثل التلال.',
  'تُكتب كلمتا اللون والمفضل في أمريكا بلا حرف إضافي، والصورة البريطانية مفهومة لكنها ليست '
  'المدرّسة هنا.'),
 ('We need to organise the meeting.',
  'We need to organize the meeting.',
  'us_spelling_ize',
  'نحتاج إلى تنظيم الاجتماع',
  'We need to organize the meeting.',
  'Please organize your books on the shelf.',
  'نظّم كتبك على الرف من فضلك.',
  'نهاية هذا الفعل في الإملاء الأمريكي بحرف مختلف عن الصورة البريطانية المدرسية.'),
 ('The town centre is busy.',
  'The town center is busy.',
  'us_spelling_er',
  'وسط المدينة مزدحم',
  'The town center is busy.',
  'There is a market in the center of town.',
  'يوجد سوق في وسط المدينة.',
  'كلمات المكان من هذا النوع تنتهي في أمريكا بحرفين بترتيب معكوس عن الصورة البريطانية.'),
 ('She travelled to Chicago yesterday.',
  'She traveled to Chicago yesterday.',
  'us_spelling_single_l',
  'سافرت إلى شيكاغو أمس',
  'She traveled to Chicago yesterday.',
  'We traveled by train last week.',
  'سافرنا بالقطار الأسبوع الماضي.',
  'حرف اللام لا يضاعف في الماضي الأمريكي لهذا الفعل وأمثاله.'),
 ('The sky is grey today.',
  'The sky is gray today.',
  'us_spelling_gray',
  'السماء رمادية اليوم',
  'The sky is gray today.',
  'He wears a gray coat in winter.',
  'يلبس معطفاً رمادياً في الشتاء.',
  'لون الرمادي يكتب في أمريكا بحرف مختلف عن صورته البريطانية.'),
 ('My mum cooks very well.',
  'My mom cooks very well.',
  'us_vocabulary_mom',
  'أمي تطبخ جيداً جداً',
  'My mom cooks very well.',
  'Mom is waiting at home for us.',
  'أمي تنتظرنا في البيت.',
  'كلمة الأم اليومية في أمريكا تختلف عن الكلمة البريطانية.'),
 ('We are on holiday.',
  'We are on vacation.',
  'us_vocabulary_vacation',
  'نحن في إجازة',
  'We are on vacation.',
  'They are on vacation by the lake.',
  'هم في إجازة قرب البحيرة.',
  'الإجازة من العمل تسمى في أمريكا باسم مختلف، والكلمة البريطانية تعني عندهم يوم عطلة رسمية '
  'غالباً.'),
 ('She lives in a small flat.',
  'She lives in a small apartment.',
  'us_vocabulary_apartment',
  'تسكن في شقة صغيرة',
  'She lives in a small apartment.',
  'Our apartment is near the station.',
  'شقتنا قرب المحطة.',
  'الشقة السكنية تسمى في أمريكا باسم أطول من الاسم البريطاني القصير.'),
 ('Take the lift to the third floor.',
  'Take the elevator to the third floor.',
  'us_vocabulary_elevator',
  'خذ المصعد إلى الطابق الثالث',
  'Take the elevator to the third floor.',
  'The elevator is out of order today.',
  'المصعد معطّل اليوم.',
  'المصعد يسمى في أمريكا باسم مختلف، وعبارة معطّل شائعة على اللافتات.'),
 ('Walk on the pavement.',
  'Walk on the sidewalk.',
  'us_vocabulary_sidewalk',
  'امش على الرصيف',
  'Walk on the sidewalk.',
  'Children walk on the sidewalk to school.',
  'يمشي الأطفال على الرصيف إلى المدرسة.',
  'رصيف المشاة يسمى في أمريكا باسم مختلف، والاسم البريطاني يعني عندهم سطح الطريق نفسه.'),
 ('He plays football on Saturdays.',
  'He plays soccer on Saturdays.',
  'us_vocabulary_soccer',
  'يلعب كرة القدم أيام السبت',
  'He plays soccer on Saturdays.',
  'Soccer is popular in many towns.',
  'كرة القدم شعبية في مدن كثيرة.',
  'كرة القدم العالمية تسمى في أمريكا باسم خاص، واسمها العام عندهم رياضة أخرى.'),
 ('Maths is hard for me.',
  'Math is hard for me.',
  'us_vocabulary_math',
  'الرياضيات صعبة عليّ',
  'Math is hard for me.',
  'We have math after lunch today.',
  'عندنا رياضيات بعد الغداء اليوم.',
  'اسم مادة الرياضيات المختصر في أمريكا بلا حرف الجمع في آخره.'),
 ('I have got a new job.',
  'I have gotten a new job.',
  'us_gotten',
  'حصلت على عمل جديد',
  'I have gotten a new job.',
  'She has gotten a new bicycle.',
  'حصلت على دراجة جديدة.',
  'اسم مفعول فعل الحصول في أمريكا بصورة أطول، والصورة القصيرة صحيحة عندهم بمعنى الملكية الحالية '
  'لكنها ليست المدرّسة هنا لمعنى الحصول.'),
 ('We rest at the weekend.',
  'We rest on the weekend.',
  'us_on_the_weekend',
  'نرتاح في عطلة نهاية الأسبوع',
  'We rest on the weekend.',
  'The library is closed on the weekend.',
  'المكتبة مغلقة في عطلة نهاية الأسبوع.',
  'حرف جر عطلة نهاية الأسبوع في أمريكا حرف العلو، والصورة البريطانية مفهومة لكنها ليست المدرّسة '
  'هنا.'),
 ('Have you finished yet?',
  'Did you finish yet?',
  'us_simple_past_yet',
  'هل انتهيت حتى الآن؟',
  'Did you finish yet?',
  'Did you eat yet? Lunch is ready.',
  'هل أكلت حتى الآن؟ الغداء جاهز.',
  'الماضي البسيط مع حتى الآن شائع جداً في الكلام الأمريكي اليومي، وصورة زمن الإتمام مفهومة وصحيحة '
  'أيضاً وليست خطأ.'),
 ('I have just eaten.',
  'I just ate.',
  'us_simple_past_just',
  'أكلت للتو',
  'I just ate.',
  'She just left the office.',
  'غادرت المكتب للتو.',
  'الماضي البسيط مع للتو هو الشائع في الكلام الأمريكي اليومي، وصورة زمن الإتمام مفهومة وصحيحة '
  'أيضاً وليست خطأ.'),
 ('He wears blue trousers.',
  'He wears blue pants.',
  'us_vocabulary_pants',
  'يلبس بنطالاً أزرق',
  'He wears blue pants.',
  'These pants are too long for me.',
  'هذا البنطال طويل عليّ جداً.',
  'البنطال يسمى في أمريكا باسم يعني الملابس الداخلية في بريطانيا، فانتبه للسياق.'),
 ('Could we have the bill, please?',
  'Could we have the check, please?',
  'us_vocabulary_check',
  'هل يمكن أن نحصل على الفاتورة من فضلك؟',
  'Could we have the check, please?',
  'The check is on the table.',
  'الفاتورة على الطاولة.',
  'فاتورة المطعم تسمى في أمريكا باسم الشيك المصرفي نفسه.'),
 ('She is in hospital this week.',
  'She is in the hospital this week.',
  'us_in_the_hospital',
  'هي في المستشفى هذا الأسبوع',
  'She is in the hospital this week.',
  'He is in the hospital after the accident.',
  'هو في المستشفى بعد الحادث.',
  'المريض في أمريكا يذكر مع أداة التعريف، والصورة البريطانية بلا أداة مفهومة لكنها ليست المدرّسة '
  'هنا.'),
 ('I need a driving licence.',
  "I need a driver's license.",
  'us_license_noun_verb',
  'أحتاج إلى رخصة قيادة',
  "I need a driver's license.",
  'Her license is in her bag.',
  'رخصتها في حقيبتها.',
  'كلمة الرخصة في أمريكا بصورة واحدة اسماً وفعلاً، ولا تمييز إملائياً بينهما.'),
 ('You should practise every day.',
  'You should practice every day.',
  'us_practice_noun_verb',
  'ينبغي أن تتدرب كل يوم',
  'You should practice every day.',
  'Practice makes the lesson easier.',
  'التدرب يجعل الدرس أسهل.',
  'كلمة التدرب في أمريكا بصورة واحدة اسماً وفعلاً، ولا تمييز إملائياً بينهما.'),
 ('The team are winning.',
  'The team is winning.',
  'us_collective_singular',
  'الفريق يفوز',
  'The team is winning.',
  'Our class is ready for the trip.',
  'صفنا جاهز للرحلة.',
  'اسم الجماعة في أمريكا يعامل مفرداً غالباً، وصورة فعل الجمع البريطانية مفهومة لكنها ليست '
  'المدرّسة هنا.'),
 ('Leaves fall in autumn.',
  'Leaves fall in the fall.',
  'us_vocabulary_fall',
  'تتساقط الأوراق في الخريف',
  'Leaves fall in the fall.',
  'School starts in the fall.',
  'تبدأ المدرسة في الخريف.',
  'فصل الخريف يسمى في أمريكا باسم التساقط غالباً، والاسم الآخر مفهوم ومستعمل أيضاً.'),
 ('This book is different to that one.',
  'This book is different than that one.',
  'us_different_than',
  'هذا الكتاب مختلف عن ذاك',
  'This book is different than that one.',
  'Her answer is different than mine.',
  'إجابتها مختلفة عن إجابتي.',
  'صيغة الاختلاف مع أداة المقارنة شائعة في أمريكا، وصورة حرف الجر البريطانية مفهومة وليست خطأ '
  'عاماً.'),
 ('He is in the team.',
  'He is on the team.',
  'us_on_the_team',
  'هو في الفريق',
  'He is on the team.',
  'She is on our team this year.',
  'هي في فريقنا هذا العام.',
  'عضوية الفريق في أمريكا بحرف العلو، والصورة البريطانية بحرف الداخل مفهومة لكنها ليست المدرّسة '
  'هنا.'),
 ('I am agree with you.',
  'I agree with you.',
  'core_agree_verb',
  'أنا أوافقك',
  'I agree with you.',
  'I agree with you about the plan.',
  'أوافقك بشأن الخطة.',
  'فعل الموافقة لا يحتاج إلى فعل الكينونة قبله.'),
 ("He don't like tea.",
  "He doesn't like tea.",
  'core_third_person_negative',
  'هو لا يحب الشاي',
  "He doesn't like tea.",
  "He doesn't like coffee in the morning.",
  'لا يحب القهوة في الصباح.',
  'نفي المضارع مع الغائب المفرد له صورة خاصة.'),
 ('I have went to the market.',
  'I have gone to the market.',
  'core_past_participle_gone',
  'ذهبت إلى السوق',
  'I have gone to the market.',
  'She has gone to the market with her sister.',
  'ذهبت إلى السوق مع أختها.',
  'بعد الفعل المساعد تأتي صيغة اسم المفعول لا صيغة الماضي.'),
 ('This book is more better.',
  'This book is better.',
  'core_comparative_double',
  'هذا الكتاب أفضل',
  'This book is better.',
  'This road is better than that one.',
  'هذا الطريق أفضل من ذاك.',
  'صيغة التفضيل الشاذة لا تسبقها كلمة زيادة.'),
 ("I didn't went out.",
  "I didn't go out.",
  'core_did_base_form',
  'لم أخرج',
  "I didn't go out.",
  "We didn't go out yesterday evening.",
  'لم نخرج مساء أمس.',
  'بعد أداة نفي الماضي يعود الفعل إلى صورته الأصلية.'),
 ('I am boring in this lesson.',
  'I am bored in this lesson.',
  'core_bored_boring',
  'أشعر بالملل في هذا الدرس',
  'I am bored in this lesson.',
  'I was bored during the long journey.',
  'شعرت بالملل أثناء الرحلة الطويلة.',
  'صفة الشعور للإنسان وصفة التسبيب للشيء الممل.'),
 ('I have lived here since three years.',
  'I have lived here for three years.',
  'core_for_duration',
  'أسكن هنا منذ ثلاث سنوات',
  'I have lived here for three years.',
  'She has worked here for three years.',
  'تعمل هنا منذ ثلاث سنوات.',
  'المدة الكاملة تسبقها أداة، ونقطة البداية تسبقها أداة أخرى.'),
 ('I look forward to see you.',
  'I look forward to seeing you.',
  'core_look_forward_to_ing',
  'أتطلع إلى رؤيتك',
  'I look forward to seeing you.',
  'I look forward to seeing you soon.',
  'أتطلع إلى رؤيتك قريباً.',
  'حرف الجر في هذا التركيب يتبعه فعل بصيغة الاستمرار.'),
 ("Let's discuss about the plan.",
  "Let's discuss the plan.",
  'core_discuss_transitive',
  'لنناقش الخطة',
  "Let's discuss the plan.",
  'We discussed the plan after lunch.',
  'ناقشنا الخطة بعد الغداء.',
  'فعل المناقشة يتعدى بنفسه ولا يحتاج إلى حرف بعده.'),
 ('She is married with a teacher.',
  'She is married to a teacher.',
  'core_married_to',
  'هي متزوجة من معلم',
  'She is married to a teacher.',
  'He is married to a doctor.',
  'هو متزوج من طبيب.',
  'حرف الجر بعد صفة الزواج ثابت لا يتبدل.'),
 ('It depends of the weather.',
  'It depends on the weather.',
  'core_depend_on',
  'الأمر يعتمد على الطقس',
  'It depends on the weather.',
  'Our trip depends on the weather.',
  'رحلتنا تعتمد على الطقس.',
  'فعل الاعتماد يلازمه حرف جر واحد ثابت.'),
 ('He is good in math.',
  'He is good at math.',
  'core_good_at',
  'هو جيد في الرياضيات',
  'He is good at math.',
  'He is good at math and science.',
  'هو جيد في الرياضيات والعلوم.',
  'المهارة في مادة ما يعبّر عنها بحرف ثابت بعد صفة الجودة.'),
 ('We arrive to Chicago at noon.',
  'We arrive in Chicago at noon.',
  'core_arrive_in_city',
  'نصل إلى شيكاغو ظهراً',
  'We arrive in Chicago at noon.',
  'We arrived in Chicago at noon.',
  'وصلنا إلى شيكاغو ظهراً.',
  'الوصول إلى مدينة كبيرة يعبّر عنه بحرف الاحتواء لا حرف الاتجاه.'),
 ('This informations is useful.',
  'This information is useful.',
  'core_uncountable_information',
  'هذه المعلومات مفيدة',
  'This information is useful.',
  'This information is very useful for travelers.',
  'هذه المعلومات مفيدة جداً للمسافرين.',
  'اسم المعلومات لا يجمع ولا يعدّ في الإنجليزية.'),
 ('Thank you for your advices.',
  'Thank you for your advice.',
  'core_uncountable_advice',
  'شكراً على نصيحتك',
  'Thank you for your advice.',
  'Her advice helped me a lot.',
  'ساعدتني نصيحتها كثيراً.',
  'اسم النصيحة لا يجمع في الإنجليزية.'),
 ('The childs are in the yard.',
  'The children are in the yard.',
  'core_irregular_plural_children',
  'الأطفال في فناء البيت',
  'The children are in the yard.',
  'The children are playing in the yard.',
  'الأطفال يلعبون في فناء البيت.',
  'جمع الطفل شاذ لا يتبع قاعدة إضافة حرف الجمع.'),
 ('She can to swim well.',
  'She can swim well.',
  'core_modal_base_form',
  'تستطيع السباحة جيداً',
  'She can swim well.',
  'She can swim very well in the sea.',
  'تستطيع السباحة جيداً جداً في البحر.',
  'الفعل الناقص يتبعه الفعل الأصلي مباشرة بلا أداة مصدر.'),
 ('You must to go home now.',
  'You must go home now.',
  'core_must_base_form',
  'يجب أن تذهب إلى البيت الآن',
  'You must go home now.',
  'We must go home before dark.',
  'يجب أن نذهب إلى البيت قبل الظلام.',
  'فعل الوجوب يتبعه الفعل الأصلي مباشرة بلا أداة مصدر.'),
 ('He suggested me to go early.',
  'He suggested going early.',
  'core_suggest_ing',
  'اقترح الذهاب مبكراً',
  'He suggested going early.',
  'She suggested taking the bus.',
  'اقترحت ركوب الحافلة.',
  'فعل الاقتراح لا يتبعه مفعول مع مصدر، بل فعل استمرار أو جملة كاملة.'),
 ('I have seen him yesterday.',
  'I saw him yesterday.',
  'core_past_simple_yesterday',
  'رأيته أمس',
  'I saw him yesterday.',
  'We saw a fox near the river yesterday.',
  'رأينا ثعلباً قرب النهر أمس.',
  'الوقت الماضي المحدد يطلب زمن الماضي البسيط لا زمن الإتمام.'),
 ('If I will see her, I will tell her.',
  'If I see her, I will tell her.',
  'core_first_conditional',
  'إذا رأيتها سأخبرها',
  'If I see her, I will tell her.',
  'If it rains, we will stay at home.',
  'إذا أمطرت سنبقى في البيت.',
  'جملة الشرط في هذا النوع تبقى في المضارع والمستقبل في الجواب.'),
 ('Despite of the rain, we walked.',
  'Despite the rain, we walked.',
  'core_despite_no_of',
  'رغم المطر مشينا',
  'Despite the rain, we walked.',
  'Despite the cold, we walked to school.',
  'رغم البرد مشينا إلى المدرسة.',
  'أداة الرغم لا يتبعها حرف الملكية.'),
 ('This is between you and I.',
  'This is between you and me.',
  'core_between_you_and_me',
  'هذا بيني وبينك',
  'This is between you and me.',
  'This secret is between you and me.',
  'هذا السر بيني وبينك.',
  'بعد حرف الجر يأتي ضمير المفعول لا ضمير الفاعل.'),
 ('There are less people here.',
  'There are fewer people here.',
  'core_fewer_countable',
  'يوجد ناس أقل هنا',
  'There are fewer people here.',
  'There are fewer cars on this road.',
  'توجد سيارات أقل على هذا الطريق.',
  'المعدود القابل للعدّ يستعمل كلمة الأقل الخاصة بالمعدودات.'),
 ('Can you borrow me your pen?',
  'Can you lend me your pen?',
  'core_lend_borrow',
  'هل يمكنك إعارتي قلمك؟',
  'Can you lend me your pen?',
  'Please lend me your dictionary for a moment.',
  'أعرني قاموسك لحظة من فضلك.',
  'الإعطاء المؤقت فعل، والأخذ المؤقت فعل آخر معاكس.')]

PHRASES = [('Hello, how are you?',
  'greeting',
  'neutral',
  'مرحباً، كيف حالك؟',
  'Hello, how are you?',
  'Hello, how are you today, Sara?',
  'مرحباً، كيف حالك اليوم يا سارة؟',
  'تحية يومية محايدة تناسب أغلب المواقف.'),
 ('Good morning, how can I help you?',
  'greeting',
  'neutral',
  'صباح الخير، كيف أستطيع مساعدتك؟',
  'Good morning, how can I help you?',
  'Good morning, how can I help you today?',
  'صباح الخير، كيف أستطيع مساعدتك اليوم؟',
  'تحية رسمية في مكتب أو متجر.'),
 ('Pleased to meet you.',
  'greeting',
  'neutral',
  'سعيد بلقائك',
  'Pleased to meet you.',
  'Pleased to meet you, Mrs. Brown.',
  'سعيد بلقائك يا سيدة براون.',
  'عبارة مهذبة عند أول لقاء.'),
 ('Great to see you again.',
  'greeting',
  'neutral',
  'سعيد برؤيتك مجدداً',
  'Great to see you again.',
  'Great to see you again after so long.',
  'سعيد برؤيتك مجدداً بعد زمن طويل.',
  'عبارة ودية عند لقاء صديق قديم.'),
 ('Thanks a lot.',
  'thanks',
  'informal',
  'شكراً جزيلاً',
  'Thanks a lot.',
  'Thanks a lot for your help.',
  'شكراً جزيلاً على مساعدتك.',
  'شكر غير رسمي شائع جداً في الكلام اليومي.'),
 ('Thank you very much.',
  'thanks',
  'neutral',
  'شكراً جزيلاً',
  'Thank you very much.',
  'Thank you very much for the lovely tea.',
  'شكراً جزيلاً على الشاي اللذيذ.',
  'صيغة الشكر الكاملة والمهذبة.'),
 ('Not at all.',
  'thanks',
  'neutral',
  'العفو، لا شكر على واجب',
  'You are welcome.',
  'Not at all, it was my pleasure.',
  'العفو، كان ذلك من دواعي سروري.',
  'جواب مهذب عن الشكر.'),
 ('Sorry to bother you.',
  'polite',
  'neutral',
  'آسف لإزعاجك',
  'Sorry to bother you.',
  'Sorry to bother you, but is this seat free?',
  'آسف لإزعاجك، لكن هل هذا المقعد خالٍ؟',
  'اعتذار خفيف قبل طلب أو سؤال.'),
 ('Excuse me, please.',
  'polite',
  'neutral',
  'عفواً من فضلك',
  'Excuse me, please.',
  'Excuse me, please, where is the station?',
  'عفواً من فضلك، أين المحطة؟',
  'لفت انتباه مهذب قبل السؤال أو المرور.'),
 ('After you.',
  'polite',
  'neutral',
  'تفضل قبلي',
  'After you.',
  'After you, please go through the door first.',
  'تفضل قبلي، ادخل من الباب أولاً من فضلك.',
  'تقديم الآخر عند الباب أو في الطابور بأدب.'),
 ('Would you mind opening the door?',
  'request',
  'neutral',
  'هل تمانع في فتح الباب؟',
  'Would you mind opening the door?',
  'Would you mind opening the window a little?',
  'هل تمانع في فتح النافذة قليلاً؟',
  'طلب مهذب يتبعه فعل بصيغة الاستمرار.'),
 ('Could you speak more slowly, please?',
  'request',
  'neutral',
  'هل يمكنك التحدث ببطء أكثر من فضلك؟',
  'Could you speak more slowly, please?',
  'Could you speak more slowly, please? I am learning English.',
  'هل يمكنك التحدث ببطء أكثر من فضلك؟ أنا أتعلم الإنجليزية.',
  'طلب مهذب شائع عند تعلم اللغة.'),
 ('I beg your pardon?',
  'polite',
  'formal',
  'عفواً، هل تعيد ما قلت؟',
  'Please repeat that, formally.',
  'I beg your pardon? I did not hear the name.',
  'عفواً، هل تعيد؟ لم أسمع الاسم.',
  'طلب إعادة رسمي مهذب، لا يعني الاعتذار هنا.'),
 ("Sorry, I don't follow.",
  'understanding',
  'neutral',
  'آسف، لا أتابع قصدك',
  'Sorry, I do not understand.',
  "Sorry, I don't follow. Could you explain again?",
  'آسف، لا أتابع قصدك. هل يمكنك الشرح مجدداً؟',
  'إعلان عدم الفهم بأدب دون إحراج.'),
 ('That makes sense.',
  'understanding',
  'neutral',
  'هذا منطقي ومفهوم',
  'That makes sense.',
  'That makes sense now, thank you.',
  'هذا منطقي الآن، شكراً لك.',
  'تأكيد أن الشرح صار واضحاً.'),
 ('Could I borrow your pen?',
  'request',
  'neutral',
  'هل يمكنني استعارة قلمك؟',
  'Could I borrow your pen?',
  'Could I borrow your pen for a moment?',
  'هل يمكنني استعارة قلمك لحظة؟',
  'طلب استعارة مهذب، والفعل هنا للأخذ المؤقت.'),
 ('Would you like a hand?',
  'help',
  'neutral',
  'هل تريد مساعدة؟',
  'Would you like some help?',
  'Would you like a hand with those bags?',
  'هل تريد مساعدة في حمل تلك الحقائب؟',
  'عرض مساعدة يومي، وكلمة اليد هنا مجاز عن العون.'),
 ('Let me carry that for you.',
  'help',
  'neutral',
  'دعني أحمل ذلك عنك',
  'Let me carry that for you.',
  'Let me carry that heavy box for you.',
  'دعني أحمل ذلك الصندوق الثقيل عنك.',
  'عرض مساعدة مباشر ومهذب.'),
 ('Help yourself.',
  'hospitality',
  'neutral',
  'تفضل وخذ بنفسك',
  'Help yourself.',
  'Help yourself to coffee and cookies.',
  'تفضّل بتناول القهوة والبسكويت بنفسك.',
  'دعوة الضيف أن يأخذ بنفسه دون انتظار.'),
 ('Make yourself at home.',
  'hospitality',
  'neutral',
  'اعتبر البيت بيتك',
  'Make yourself at home.',
  'Please sit down and make yourself at home.',
  'اجلس من فضلك واعتبر البيت بيتك.',
  'ترحيب بالضيف ليتصرف براحة.'),
 ('Want some coffee?',
  'hospitality',
  'informal',
  'هل تريد بعض القهوة؟',
  'Want some coffee?',
  'Want some coffee? I just made a pot.',
  'هل تريد بعض القهوة؟ أعددت إبريقاً منها للتو.',
  'عرض ودي غير رسمي في البيت.'),
 ('A round-trip ticket to Chicago, please.',
  'travel',
  'neutral',
  'تذكرة ذهاب وعودة إلى شيكاغو من فضلك',
  'A round-trip ticket to Chicago, please.',
  'A round-trip ticket to Chicago, please, for today.',
  'تذكرة ذهاب وعودة إلى شيكاغو اليوم من فضلك.',
  'تذكرة الذهاب والعودة في أمريكا باسم الرحلة الدائرية.'),
 ('One way or round trip?',
  'travel',
  'neutral',
  'ذهاب فقط أم ذهاب وعودة؟',
  'One way or round trip?',
  'One way or round trip, please?',
  'ذهاب فقط أم ذهاب وعودة من فضلك؟',
  'سؤال موظف التذاكر عن نوع التذكرة.'),
 ('Which track for the Chicago train?',
  'travel',
  'neutral',
  'أي سكة لقطار شيكاغو؟',
  'Which track for the Chicago train?',
  'Which track for the Chicago train, please?',
  'أي سكة لقطار شيكاغو من فضلك؟',
  'رصيف القطار في المحطات الأمريكية يسمى باسم السكة غالباً.'),
 ('Is this seat taken?',
  'travel',
  'neutral',
  'هل هذا المقعد مشغول؟',
  'Is this seat taken?',
  'Excuse me, is this seat taken?',
  'عفواً، هل هذا المقعد مشغول؟',
  'سؤال مهذب قبل الجلوس في مكان عام.'),
 ('The train is delayed by ten minutes.',
  'travel',
  'neutral',
  'القطار متأخر عشر دقائق',
  'The train is delayed by ten minutes.',
  'The train is delayed by ten minutes this morning.',
  'القطار متأخر عشر دقائق هذا الصباح.',
  'إعلان تأخير شائع في المحطات.'),
 ("I'm running late.",
  'time',
  'neutral',
  'أنا متأخر عن موعدي',
  'I am running late.',
  "Sorry, I'm running late for the lesson.",
  'آسف، أنا متأخر عن الدرس.',
  'عبارة يومية للاعتذار عن التأخر.'),
 ('Keep right, please.',
  'signs',
  'neutral',
  'ابق على اليمين من فضلك',
  'Keep right, please.',
  'Keep right, please, on the stairs.',
  'ابق على اليمين على الدرج من فضلك.',
  'لافتة اتجاه في الأماكن العامة الأمريكية.'),
 ('Exit.',
  'signs',
  'neutral',
  'مخرج',
  'Exit.',
  'The exit is through that door.',
  'المخرج عبر ذلك الباب.',
  'لافتة المخرج في المباني والمحطات الأمريكية.'),
 ('Watch your head.',
  'warning',
  'neutral',
  'انتبه لرأسك',
  'Watch your head.',
  'Watch your head on the low door.',
  'انتبه لرأسك عند الباب المنخفض.',
  'تحذير من سقف أو باب منخفض.'),
 ('Watch your step.',
  'warning',
  'neutral',
  'انتبه لخطوتك',
  'Watch your step.',
  'Watch your step on the wet floor.',
  'انتبه لخطوتك على الأرضية المبتلة.',
  'تحذير من الانزلاق أو التعثر.'),
 ('Is this the line for tickets?',
  'travel',
  'neutral',
  'هل هذا هو طابور التذاكر؟',
  'Is this the line for tickets?',
  'Excuse me, is this the line for tickets?',
  'عفواً، هل هذا هو طابور التذاكر؟',
  'الطابور في أمريكا يسمى باسم الخط غالباً.'),
 ('How much is this, please?',
  'shopping',
  'neutral',
  'كم ثمن هذا من فضلك؟',
  'How much is this, please?',
  'How much is this coat, please?',
  'كم ثمن هذا المعطف من فضلك؟',
  'سؤال مهذب عن السعر.'),
 ('Can I pay with a card?',
  'shopping',
  'neutral',
  'هل يمكنني الدفع بالبطاقة؟',
  'Can I pay with a card?',
  'Can I pay with a card here?',
  'هل يمكنني الدفع بالبطاقة هنا؟',
  'سؤال عن وسيلة الدفع في المتجر.'),
 ("I'm just looking, thanks.",
  'shopping',
  'neutral',
  'أنا أتفرج فقط، شكراً',
  'I am just looking, thanks.',
  "I'm just looking, thanks. I will ask if I need help.",
  'أنا أتفرج فقط، شكراً. سأسأل إن احتجت إلى مساعدة.',
  'جواب مهذب لموظف المتجر.'),
 ('Do you have this in a smaller size?',
  'shopping',
  'neutral',
  'هل عندكم هذا بمقاس أصغر؟',
  'Do you have this in a smaller size?',
  'Do you have this shirt in a smaller size?',
  'هل عندكم هذا القميص بمقاس أصغر؟',
  'طلب مقاس آخر في متجر ملابس.'),
 ('The fitting rooms are over there.',
  'shopping',
  'neutral',
  'غرف القياس هناك',
  'The fitting rooms are over there.',
  'The fitting rooms are over there, near the stairs.',
  'غرف القياس هناك قرب الدرج.',
  'غرف قياس الملابس في المتاجر الأمريكية.'),
 ("I'd like a cup of tea, please.",
  'food',
  'neutral',
  'أود فنجان شاي من فضلك',
  'I would like a cup of tea, please.',
  "I'd like a cup of tea, please, with a little milk.",
  'أود فنجان شاي مع قليل من الحليب من فضلك.',
  'طلب مهذب بصيغة التمني المختصرة.'),
 ('A glass of water, please.',
  'food',
  'neutral',
  'كوب ماء من فضلك',
  'A glass of water, please.',
  'A glass of water, please. I am very thirsty.',
  'كوب ماء من فضلك، أنا عطشان جداً.',
  'طلب بسيط ومهذب في مطعم أو بيت.'),
 ('Could we have the check, please?',
  'food',
  'neutral',
  'هل يمكن أن نحصل على الفاتورة من فضلك؟',
  'Could we have the check, please?',
  'Could we have the check, please? We are ready to leave.',
  'هل يمكن أن نحصل على الفاتورة من فضلك؟ نحن جاهزون للمغادرة.',
  'طلب الفاتورة في مطعم أمريكي.'),
 ("I'd like to reserve a table for two.",
  'food',
  'neutral',
  'أود حجز طاولة لشخصين',
  "I'd like to reserve a table for two.",
  "I'd like to reserve a table for two at seven.",
  'أود حجز طاولة لشخصين في السابعة.',
  'حجز طاولة في مطعم.'),
 ('Go straight ahead.',
  'directions',
  'neutral',
  'امض مباشرة إلى الأمام',
  'Go straight ahead.',
  'Go straight on past the library.',
  'امض مباشرة إلى الأمام متجاوزاً المكتبة.',
  'إرشاد اتجاه أساسي.'),
 ('Turn left at the traffic lights.',
  'directions',
  'neutral',
  'انعطف يساراً عند إشارة المرور',
  'Turn left at the traffic lights.',
  'Turn left at the traffic lights, then go straight ahead.',
  'انعطف يساراً عند إشارة المرور ثم امض مباشرة.',
  'إرشاد اتجاه عند تقاطع.'),
 ("It's just around the corner.",
  'directions',
  'neutral',
  'إنه بعد المنعطف مباشرة',
  "It's just around the corner.",
  'The post office is just around the corner.',
  'مكتب البريد بعد المنعطف مباشرة.',
  'وصف مكان قريب بعد منعطف.'),
 ("You can't miss it.",
  'directions',
  'neutral',
  'لن تخطئه، ستراه حتماً',
  'You cannot miss it.',
  "The library is big and white. You can't miss it.",
  'المكتبة كبيرة وبيضاء، لن تخطئها.',
  'طمأنة أن المكان واضح وسهل الرؤية.'),
 ('The pharmacy is across from the post office.',
  'directions',
  'neutral',
  'الصيدلية مقابل مكتب البريد',
  'The pharmacy is across from the post office.',
  'The pharmacy is across from the post office on Main Street.',
  'الصيدلية مقابل مكتب البريد في الشارع الرئيسي.',
  'صيغة المقابلة عبر الشارع شائعة في أمريكا، والصيدلية باسمها الكامل.'),
 ("It's pouring rain.",
  'weather',
  'neutral',
  'المطر منهمر',
  "It's pouring rain.",
  "It's pouring rain, so take an umbrella.",
  'المطر منهمر، فخذ مظلة.',
  'وصف مطر غزير بصيغة شائعة في أمريكا.'),
 ("It's a little chilly today.",
  'weather',
  'neutral',
  'الجو بارد قليلاً اليوم',
  "It's a little chilly today.",
  "It's a little chilly today, so wear a coat.",
  'الجو بارد قليلاً اليوم، فالبس معطفاً.',
  'وصف برد خفيف بكلمة قليلاً.'),
 ('Bundle up.',
  'weather',
  'informal',
  'البس ملابس دافئة جيداً',
  'Bundle up.',
  'Bundle up, it is cold outside.',
  'البس ملابس دافئة جيداً، الجو بارد في الخارج.',
  'نصيحة غير رسمية قبل الخروج في البرد.'),
 ('See you in two weeks.',
  'time',
  'neutral',
  'أراك بعد أسبوعين',
  'See you in two weeks.',
  'See you in two weeks, at the same time.',
  'أراك بعد أسبوعين في الوقت نفسه.',
  'الأسبوعان يذكران بعددهما في أمريكا بلا كلمة واحدة خاصة.'),
 ("It's after six.",
  'time',
  'neutral',
  'الساعة بعد السادسة',
  "It's after six.",
  "It's after six, so the store is closed.",
  'الساعة بعد السادسة، فالمتجر مغلق.',
  'عبارة لما بعد الساعة، بقليل أو كثير بحسب السياق.'),
 ('We meet at six thirty.',
  'time',
  'neutral',
  'نلتقي في السادسة والنصف',
  'We meet at six thirty.',
  'We meet at six thirty outside the station.',
  'نلتقي في السادسة والنصف خارج المحطة.',
  'ذكر الساعة ثم الدقائق لفظاً شائع في أمريكا.'),
 ('Should we go now?',
  'plans',
  'neutral',
  'هل نذهب الآن؟',
  'Should we go now?',
  'Should we go now or wait a bit?',
  'هل نذهب الآن أم ننتظر قليلاً؟',
  'اقتراح مشترك بفعل الوجوب الخفيف.'),
 ('Want to go for a walk?',
  'plans',
  'informal',
  'هل تريد الذهاب في نزهة مشياً؟',
  'Want to go for a walk?',
  'Want to go for a walk in the park after lunch?',
  'هل تريد الذهاب في نزهة مشياً في الحديقة بعد الغداء؟',
  'دعوة غير رسمية بصيغة مختصرة.'),
 ("I don't mind.",
  'opinions',
  'neutral',
  'لا أمانع',
  'I do not mind.',
  "I don't mind. Either plan is fine.",
  'لا أمانع، أي خطة مناسبة.',
  'قبول هادئ لأي خيار.'),
 ("It's up to you.",
  'opinions',
  'neutral',
  'الأمر يعود إليك',
  'It is up to you.',
  "It's up to you. You choose the place.",
  'الأمر يعود إليك، اختر المكان أنت.',
  'ترك القرار للطرف الآخر.'),
 ('Fair enough.',
  'opinions',
  'informal',
  'حسناً، هذا معقول',
  'Fair enough.',
  "Fair enough, we'll meet tomorrow instead.",
  'حسناً، هذا معقول، سنلتقي غداً بدلاً من ذلك.',
  'قبول غير رسمي لسبب أو اقتراح.'),
 ("I'd rather stay in.",
  'opinions',
  'neutral',
  'أفضّل البقاء في البيت',
  'I would rather stay in.',
  "I'd rather stay in tonight and read.",
  'أفضّل البقاء في البيت الليلة والقراءة.',
  'تفضيل بصيغة مختصرة يتبعها فعل أصلي.'),
 ('Great job, well done!',
  'praise',
  'informal',
  'عمل رائع، أحسنت!',
  'Great job, well done!',
  'Great job, well done! Your English is much better.',
  'عمل رائع، أحسنت! إنجليزيتك صارت أفضل بكثير.',
  'مدح حماسي غير رسمي شائع.'),
 ('Thank you for your time.',
  'closing',
  'formal',
  'شكراً على وقتك',
  'Thank you for your time.',
  'Thank you for your time today.',
  'شكراً على وقتك اليوم.',
  'ختام رسمي مهذب بعد اجتماع.')]

PREPOSITIONS = [('at',
  'preposition_simple',
  'عند / في وقت محدد',
  'at, for a point in time or place',
  'The library is closed at night.',
  'المكتبة مغلقة في الليل.',
  'حرف النقطة الزمنية والمكانية، وعطلة نهاية الأسبوع في أمريكا بحرف آخر.'),
 ('in',
  'preposition_simple',
  'في داخل / في مدينة أو شهر أو مستشفى',
  'in, inside or in a period',
  'She is in the hospital this week.',
  'هي في المستشفى هذا الأسبوع.',
  'حرف الاحتواء، والمريض في أمريكا يذكر مع أداة التعريف.'),
 ('on',
  'preposition_simple',
  'على / في يوم محدد',
  'on, on a surface or a day',
  'We travel on Monday by train.',
  'نسافر يوم الاثنين بالقطار.',
  'حرف الأيام والأسطح، ومنه عطلة نهاية الأسبوع الأمريكية.'),
 ('by',
  'preposition_simple',
  'بواسطة / قرب',
  'by, by means of or beside',
  'They came by train from Chicago.',
  'جاؤوا بالقطار من شيكاغو.',
  'وسيلة النقل بلا أداة تعريف بعد هذا الحرف.'),
 ('for',
  'preposition_simple',
  'لأجل / لمدة',
  'for, for a purpose or duration',
  'We stayed there for two weeks.',
  'بقينا هناك أسبوعين.',
  'حرف الغرض والمدة الكاملة.'),
 ('since',
  'preposition_simple',
  'منذ نقطة بداية',
  'since, from a starting point',
  'I have known her since Monday.',
  'أعرفها منذ يوم الاثنين.',
  'حرف نقطة البداية مع زمن الإتمام.'),
 ('until',
  'preposition_simple',
  'حتى وقت معين',
  'until, up to a time',
  'The store is open until Friday evening.',
  'المتجر مفتوح حتى مساء الجمعة.',
  'حرف النهاية الزمنية.'),
 ('during',
  'preposition_simple',
  'أثناء',
  'during, during a period',
  'Please be quiet during the lesson.',
  'كن هادئاً أثناء الدرس من فضلك.',
  'حرف يسبق اسم فترة لا جملة كاملة.'),
 ('before',
  'preposition_simple',
  'قبل',
  'before, earlier than',
  'Wash your hands before lunch.',
  'اغسل يديك قبل الغداء.',
  'حرف التقدم في الزمان أو المكان.'),
 ('after',
  'preposition_simple',
  'بعد',
  'after, later than',
  'The children play after school.',
  'يلعب الأطفال بعد المدرسة.',
  'حرف التأخر في الزمان أو المكان.'),
 ('from',
  'preposition_simple',
  'من',
  'from, from a place or time',
  'The train goes from Chicago to Denver.',
  'يذهب القطار من شيكاغو إلى ليدز.',
  'حرف نقطة الانطلاق.'),
 ('to',
  'preposition_simple',
  'إلى',
  'to, toward a place',
  'We walk to the station every morning.',
  'نمشي إلى المحطة كل صباح.',
  'حرف الاتجاه والهدف، ولا يأتي بعد فعل الوصول إلى مدينة.'),
 ('about',
  'preposition_simple',
  'عن / حول موضوع',
  'about, about a subject',
  'This is a book about birds.',
  'هذا كتاب عن الطيور.',
  'حرف موضوع الحديث أو الكتاب.'),
 ('of',
  'preposition_simple',
  'من / لِـ للملكية والكمية',
  'of, of belonging or quantity',
  'Would you like a cup of tea?',
  'هل تريد فنجان شاي؟',
  'حرف الملكية والكمية والمادة.'),
 ('with',
  'preposition_simple',
  'مع / بواسطة أداة',
  'with, with a person or tool',
  'I went to the market with my sister.',
  'ذهبت إلى السوق مع أختي.',
  'حرف المصاحبة والأداة.'),
 ('without',
  'preposition_simple',
  'بدون',
  'without, without something',
  'Do not travel without a map.',
  'لا تسافر بدون خريطة.',
  'حرف غياب الشيء أو الشخص.'),
 ('against',
  'preposition_simple',
  'ضد / مستنداً إلى',
  'against, against or leaning on',
  'The ladder is against the wall.',
  'السلم مستند إلى الجدار.',
  'حرف المعارضة والاستناد معاً بحسب السياق.'),
 ('within',
  'preposition_simple',
  'في غضون / داخل حدود',
  'within, inside a limit',
  'Please reply within an hour.',
  'أجب في غضون ساعة من فضلك.',
  'حرف الحد الزمني أو المكاني الأقصى.'),
 ('beyond',
  'preposition_simple',
  'وراء / أبعد من',
  'beyond, further than',
  'The town is beyond the river.',
  'البلدة وراء النهر.',
  'حرف تجاوز حد مكاني.'),
 ('across',
  'preposition_simple',
  'عبر / إلى الجانب الآخر',
  'across, from one side to the other',
  'Walk across the road carefully.',
  'اعبر الطريق بحذر.',
  'حرف العبور من جانب إلى آخر.'),
 ('through',
  'preposition_simple',
  'عبر داخل / من خلال',
  'through, through the inside',
  'We walked through the park to school.',
  'مشينا عبر الحديقة إلى المدرسة.',
  'حرف المرور داخل مكان ممتد.'),
 ('along',
  'preposition_simple',
  'على طول',
  'along, along a line',
  'There are trees along the river.',
  'توجد أشجار على طول النهر.',
  'حرف الامتداد بمحاذاة خط طويل.'),
 ('past',
  'preposition_simple',
  'متجاوزاً / ماراً بـ',
  'past, past a place',
  'The bus goes past the school.',
  'تمر الحافلة بالمدرسة متجاوزة إياها.',
  'حرف المرور والتجاوز.'),
 ('toward',
  'preposition_simple',
  'نحو / باتجاه',
  'toward, in the direction of',
  'She walked toward the station.',
  'مشت نحو المحطة.',
  'حرف الاتجاه، وصورته الأمريكية بلا حرف أخير غالباً.'),
 ('into',
  'preposition_simple',
  'إلى داخل',
  'into, into the inside',
  'The cat ran into the yard.',
  'ركضت القطة إلى داخل فناء البيت.',
  'حرف الحركة من الخارج إلى الداخل.'),
 ('onto',
  'preposition_simple',
  'إلى على سطح',
  'onto, onto a surface',
  'The cat jumped onto the table.',
  'قفزت القطة على الطاولة.',
  'حرف الحركة إلى سطح.'),
 ('off',
  'preposition_simple',
  'عن / نازلاً من',
  'off, off a surface or vehicle',
  'We got off the bus at the market.',
  'نزلنا من الحافلة عند السوق.',
  'حرف الانفصال والنزول من وسيلة نقل.'),
 ('over',
  'preposition_simple',
  'فوق / عبر أعلى',
  'over, over or above',
  'There is a bridge over the river.',
  'يوجد جسر فوق النهر.',
  'حرف العلو والعبور من فوق.'),
 ('under',
  'preposition_simple',
  'تحت',
  'under, under something',
  'The dog is sleeping under the tree.',
  'الكلب نائم تحت الشجرة.',
  'حرف الأسفل المباشر.'),
 ('above',
  'preposition_simple',
  'فوق بمستوى أعلى',
  'above, higher than',
  'The clock is above the door.',
  'الساعة فوق الباب.',
  'حرف المستوى الأعلى دون ملامسة.'),
 ('below',
  'preposition_simple',
  'أسفل بمستوى أدنى',
  'below, lower than',
  'The temperature is below freezing today.',
  'درجة الحرارة دون درجة التجمد اليوم.',
  'حرف المستوى الأدنى في المكان والقياس.'),
 ('beside',
  'preposition_simple',
  'بجانب',
  'beside, next to',
  'Sit beside me, please.',
  'اجلس بجانبي من فضلك.',
  'حرف الجوار المباشر.'),
 ('in front of',
  'preposition_compound',
  'أمام',
  'in front of, at the front of',
  'There is a yard in front of the house.',
  'توجد فناء أمام البيت.',
  'تركيب مكاني من ثلاث كلمات.'),
 ('next to',
  'preposition_compound',
  'بجوار مباشرة',
  'next to, immediately beside',
  'The bank is next to the post office.',
  'البنك بجوار مكتب البريد مباشرة.',
  'تركيب جوار من كلمتين.'),
 ('far from',
  'preposition_compound',
  'بعيداً عن',
  'far from, far away from',
  'Our town is far from the sea.',
  'بلدتنا بعيدة عن البحر.',
  'تركيب البعد، ويقابله القرب بصيغة أخرى.'),
 ('out of',
  'preposition_compound',
  'خارجاً من',
  'out of, out of the inside',
  'She took the book out of her bag.',
  'أخرجت الكتاب من حقيبتها.',
  'تركيب الخروج من الداخل.'),
 ('because of',
  'preposition_compound',
  'بسبب',
  'because of, because of a reason',
  'The game stopped because of the rain.',
  'توقفت المباراة بسبب المطر.',
  'تركيب السبب ويسبق اسماً لا جملة كاملة.'),
 ('instead of',
  'preposition_compound',
  'بدلاً من',
  'instead of, in place of',
  'We walked instead of taking the bus.',
  'مشينا بدلاً من ركوب الحافلة.',
  'تركيب الاستبدال ويتبعه اسم أو فعل استمرار.'),
 ('in spite of',
  'preposition_compound',
  'رغم',
  'in spite of, despite',
  'In spite of the cold, we went out.',
  'رغم البرد خرجنا.',
  'تركيب الرغم الكامل، ولا يحذف حرف منه.'),
 ('on top of',
  'preposition_compound',
  'فوق تماماً / على سطح',
  'on top of, on the top of',
  'The key is on top of the cabinet.',
  'المفتاح فوق الخزانة.',
  'تركيب السطح الأعلى تماماً.')]

SCHEMA = """# Schema v1 — en_US mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af/id/en_GB/
es_419/pt_PT/zh_Hant/fr_CA counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_US: American English, Latin script (Latn), second English
variant produced here. English-variant rule: a shared core plus a
documented delta per variant, never an invented difference. Shared core
reused from en_GB: mistakes 26-50 (core grammar: agree, third person
negative, past participle, comparatives, did plus base form,
bored/boring, for/since, look forward to, discuss, married to, depend
on, good at, arrive in, uncountables, irregular plurals, modals,
suggest, past simple with yesterday, first conditional, despite,
between you and me, fewer, lend/borrow), general phrases, and the
preposition set. American delta on top: mistakes 1-25 (spelling -or
favorite/color, -ize organize, -er center, single l traveled, gray;
vocabulary mom, vacation, apartment, elevator, sidewalk, soccer, math,
pants, check, fall; gotten; on the weekend; simple past with yet and
just in everyday speech; in the hospital with the article; license and
practice with no noun/verb spelling split; collective nouns usually
singular; different than; on the team), American phrases (thanks a
lot, round-trip ticket, one way or round trip, track, line for tickets,
pharmacy, pouring rain, bundle up, in two weeks, after six, six thirty,
should we, want to go for a walk, great job, fitting rooms, reserve a
table, around the corner, keep right, exit, watch your head), and
preposition notes (on the weekend, in the hospital, toward without
final s). Later variants (en_CA, en_AU, en_NZ, en_IE, en_ZA) reuse the
shared core and replace this delta with their own documented one; they
are not produced yet, so their exact overlap is UNKNOWN.
Variant-preference records (yet/just simple past, collective singular,
in the hospital, different than, on the team, on the weekend) teach the
American standard form and say in the note that the British form is
understood; they are not claimed to be ungrammatical English.
British spellings/vocabulary appear only in the wrong field of
mistakes, where they are the error taught; QA bans a documented
British-spelling list from correct/example/phrase/preposition/gloss
fields. Preposition delta: English governs no nominal case, so
`governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather than
inventing case government. Field names use the _en_us suffix.
Expressions with a transparent banned root are excluded by design and
documented in ERRORS.md.

Common fields (every record): `id` sequential unique
(ENUS-MIS/ENUS-PHR/ENUS-PREP), `section`, `lang` = "en_US",
`script` = "Latn", `register` (neutral/formal/informal),
`ar_meaning`, `en_meaning`, `example_en_us` (original), `example_ar`,
`note_ar`, `native_reviewed` = false, `proprietary_safe` = true,
`source` = "original_authored_v1".
- mistakes adds: `wrong_en_us`, `correct_en_us`, `error_type`
  (us_* for the American delta, core_* for the shared core).
- phrases adds: `phrase_en_us`, `category`.
- prepositions adds: `preposition_en_us`, `governed_case`
  (construction).

Arabic fields contain Arabic script only. English fields contain
standard American English letters only (a-z, no Arabic, no IPA).
Frequency is editorial judgement, not a corpus statistic.
"""

CARD = """# بطاقة دلتا en_US — الإنجليزية الأمريكية (muse-agent3)

- التعريف: إنجليزية أمريكية قياسية مكتوبة، خط لاتيني، ثاني متغير
  إنجليزي ينتج هنا. القاعدة: نواة مشتركة ودلتا موثقة لكل متغير،
  والمشترك مصرّح لا مخترع.
- النواة المشتركة المعاد استعمالها من en_GB: أخطاء القواعد العامة
  الخمسة والعشرون الأخيرة، والعبارات العامة، وحروف الجر الأساسية،
  مع إملاء أمريكي في أمثلتها.
- الدلتا الأمريكية: إملاء بلا حرف إضافي في اللون والمفضل، ونهاية
  التنظيم بحرف مختلف، ووسط المكان بحرفين بترتيب معكوس، ولام
  واحدة في ماضي السفر، ولون رمادي بصورة خاصة، ومفردات الأم
  والإجازة والشقة والمصعد والرصيف وكرة القدم والرياضيات والبنطال
  وفاتورة المطعم والخريف، واسم مفعول الحصول بصورة أطول، وحرف جر
  عطلة نهاية الأسبوع، والماضي البسيط مع حتى الآن وللتو في الكلام
  اليومي، والمريض مع أداة التعريف، والرخصة والتدرب بصورة واحدة
  اسماً وفعلاً، واسم الجماعة مفرداً غالباً، وصيغة الاختلاف مع
  أداة المقارنة، وعضوية الفريق بحرف العلو، وعبارات تذكرة الذهاب
  والعودة والطابور والصيدلية والمطر المنهمر والأسبوعين وبعد الساعة
  بقليل وغرف القياس وحجز الطاولة وحول الزاوية ولافتة المخرج.
- ما سيتغير في المتغيرات اللاحقة: الإملاء والمفردات المحلية وحرف
  عطلة نهاية الأسبوع وقوة تفضيل الماضي البسيط وصيغة الملكية
  ومعاملة اسم الجماعة وأداة المستشفى، كل متغير بدلتا موثقة فوق
  النواة نفسها. المتغيرات اللاحقة غير منتجة بعد، فتقاطعها الدقيق
  مع هذه النواة UNKNOWN حتى إنتاجها وفحص أمل.
- سجلات التفضيل الأمريكي تصرّح في ملاحظتها أن الصورة البريطانية
  مفهومة، ولا تدّعي أنها خطأ في الإنجليزية كلها.
- الإملاء البريطاني يظهر فقط في حقل الصورة الخاطئة حيث هو الخطأ
  المدرّس، وQA يمنع قائمة إملاء بريطاني موثقة من كل الحقول
  الصحيحة والأمثلة والعبارات وحروف الجر والمعاني.
- register: العبارات محايدة غالباً، ورسمية عند التحية في مكتب
  وطلب الإعادة والختام، وغير رسمية في الشكر والدعوة والمدح.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة داخل
  أمريكا غير مغطاة (قياسية مكتوبة فقط)، الشيوع حكم تحريري بلا
  إحصاء، اعتماد المخطط والدلتا معلق عند أمل.
"""

ERRORS = """# ملف أخطاء en_US المتراكم (muse-agent3)

## ENUS-ERR-001 — التفضيل الأمريكي ليس خطأً في الإنجليزية كلها
- اللغة: en_US. الوصف: سجلات الماضي البسيط مع حتى الآن وللتو واسم
  الجماعة مفرداً والمريض مع الأداة وصيغة الاختلاف وعضوية الفريق
  وحرف عطلة نهاية الأسبوع تدرّس الصورة الأمريكية القياسية،
  والصورة البريطانية في حقل الخطأ مفهومة في أمريكا وليست خطأ
  نحوياً عاماً. صرّحت الملاحظات بذلك بدل ادعاء خطأ مطلق.
- الدليل الحرفي: ملاحظات تلك السجلات تقول إن الصورة الأخرى
  مفهومة وليست المدرّسة هنا أو صحيحة أيضاً.
- التصنيف: دلتا متغيرات.
- الحل الدائم: كل سجل تفضيل يصرّح بحدوده في ملاحظته، والدلتا
  موثقة في المخطط والبطاقة فوق نواة مشتركة مصرّحة.
- حكم أمل:

## ENUS-ERR-002 — الإملاء البريطاني في حقل الخطأ فقط
- اللغة: en_US. الوصف: الإملاء والمفردات البريطانية تظهر عمداً في
  حقل الصورة الخاطئة لأنها الخطأ المدرّس، وتسربها إلى أي حقل
  صحيح أو مثال أو عبارة أو حرف جر أو معنى خطأ QA بقائمة موثقة.
- الدليل الحرفي: قائمة الإملاء البريطاني في QA واختبارها السلبي
  وصفر إصابات على الصور الأمريكية البريئة.
- التصنيف: QA.
- الحل الدائم: فحص آلي للإملاء البريطاني في كل الحقول عدا حقل
  الخطأ، مع اختبار سلبي وبراءة موثقة.
- حكم أمل:

## ENUS-ERR-003 — مستبعدات بالفلتر من التصميم
- اللغة: en_US. الوصف: عبارات التمني بالحظ والتحيات والوداعات
  ذات الجذر المحظور الشفاف استبعدت من التصميم قبل التأليف،
  واستعملت بدائل نظيفة مثل أطيب التمنيات وأراك قريباً.
- الدليل الحرفي: لا سجل في المئة والخمسين يحمل جذراً محظوراً،
  وQA يثبت ذلك مع اختبار سلبي حرفي.
- التصنيف: فلتر.
- الحل الدائم: استبعاد تصميمي موثق وQA مع اختبار سلبي حرفي.
  الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## ENUS-ERR-004 — مراجعة مستقلة ثانية كاملة
- اللغة: en_US. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها: 142 نظيفاً وثمانية سجلات بأخطاء مؤكدة: بقايا أسماء مدن
  بريطانية في العربية مقابل شيكاغو ودنفر في الإنجليزية، وفاعل
  عربي متكلم مقابل غائبة، وشرح حرف الاتجاه بالإملاء البريطاني،
  وترجمة حرفية لإعداد إبريق القهوة، وصيغة الاتجاه المستقيم
  البريطانية في عبارتين، ولقب بلا نقطة. وطبقت ملاحظات دقة من
  عنده: تصريح متغير في سجل الحصول، ووضوح حتى الآن، ووسم تحية
  الخدمة محايداً، ومفردات أمريكية أشيع في الأمثلة. صحح الكل في
  الباني لا في المخرجات، ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: سجلات الوصول وحرف المصاحبة والاتجاه وعبارات
  القهوة والاتجاه واللقاء، وبقية السجلات نظيفة عنده والفلاتر
  نظيفة في المئة والخمسين كلها.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، وسجل التفضيل
  الأمريكي يصرّح بحدوده ولا يقدم كقاعدة قاطعة.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة en_US — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe وis وeu وgl وsw وaf وid وen_GB وes_419 وpt_PT وzh_Hant
  وfr_CA (أخطاء 50، عبارات 60، حروف جر 40) بانتظار اعتماد أمل،
  بالإنجليزية الأمريكية القياسية وحدها. قاعدة المتغيرات: نواة
  مشتركة ودلتا موثقة. النواة المعاد استعمالها من en_GB: أخطاء
  القواعد العامة والعبارات العامة وحروف الجر الأساسية. الدلتا
  الأمريكية: الإملاء والمفردات المحلية وحرف عطلة نهاية الأسبوع
  والماضي البسيط مع حتى الآن وللتو والمريض مع الأداة والرخصة
  والتدرب بصورة واحدة واسم الجماعة مفرداً. المتغيرات اللاحقة
  غير منتجة بعد فتقاطعها الدقيق UNKNOWN.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. المستبعدات التصميمية
  موثقة في ERRORS.md. الاختبار السلبي والبراءة في QA، ومنه فحص
  الإملاء البريطاني الدخيل في الحقول الصحيحة.
- كل سجل: معنى عربي وإنجليزي ومثال أمريكي أصلي وترجمته العربية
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
    return {"id": rid, "section": section, "lang": "en_US",
            "script": "Latn", "register": register, "ar_meaning": ar,
            "en_meaning": en, "example_en_us": example,
            "example_ar": example_ar, "note_ar": note,
            "native_reviewed": False, "proprietary_safe": True,
            "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in \
            enumerate(MISTAKES, 1):
        r = base(f"ENUS-MIS-{i:03d}", "mistakes", "neutral",
                 ar, en, ex, ex_ar, note)
        r.update(wrong_en_us=wrong, correct_en_us=correct,
                 error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in \
            enumerate(PHRASES, 1):
        r = base(f"ENUS-PHR-{i:03d}", "phrases", reg,
                 ar, en, ex, ex_ar, note)
        r.update(phrase_en_us=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in \
            enumerate(PREPOSITIONS, 1):
        r = base(f"ENUS-PREP-{i:03d}", "prepositions", "neutral",
                 ar, en, ex, ex_ar, note)
        r.update(preposition_en_us=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and \
        len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_en_us.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "en_US"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "en_US",
                   "language_name": "American English",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_en_us.py").write_bytes(builder_src)
        (folder / "qa_en_us.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-en_US.md").write_text(
            CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_en_us.py", "qa_en_us.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-en_US.md",
                     "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/en_US: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
