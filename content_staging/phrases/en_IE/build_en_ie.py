#!/usr/bin/env python3
"""Builder for en_IE (Irish English) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and prior counts (50/60/40), awaiting Amal
approval; not claimed to be her schema. Zero paid models/services used.

English-variant rule: a shared core plus a documented delta per variant.
en_GB fixed the shared core; en_US, en_CA, en_AU and en_NZ reused it
with their own deltas; en_IE reuses the same core (mistakes 26-50,
general phrases, preposition set, examples respelled Irish with Irish
places) and replaces the delta with a documented Irish one: spelling
colour/favourite/centre/organise/travelled/grey; programme for an event
schedule but program for computing; vocabulary mam (mum also heard),
holiday, press for the household cupboard, hot press for the airing
cupboard, grand meaning fine, messages meaning shopping, bold meaning
naughty of a child, jumper, trousers (pants usually means underwear),
lift, footpath; the after + gerund construction for recent completion
(standard present perfect also correct in Ireland); ye as the informal
plural you; have got, at the weekend, present perfect with yet, in
hospital without the article, licence noun and practise verb; phrases
how are you keeping, thanks a million, no bother, mind yourself, it
will be grand, fair play to you and grand thanks with register limits.
Later variant en_ZA reuses the shared core with its own documented
delta; not produced yet, so its exact overlap is UNKNOWN.

Variant-preference records teach the Irish standard or preferred form;
the other form in the wrong field is understood in Ireland but is not
the form taught here. That framing is stated in each note and in
ERRORS.md, not hidden.

Non-Irish spellings/vocabulary may appear only in the wrong field of
mistakes, where they are the error being taught; QA bans a documented
intruder list from every correct/example/phrase/preposition/gloss field.
Expressions with a transparent banned root are excluded by design and
documented in ERRORS.md. Run from anywhere:
python3 build_en_ie.py regenerates all three en_IE deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
# Records 1-25: Irish delta. Records 26-50: shared English core.
# phrases: (phrase, category, register, ar, en, example, example_ar, note)
# prepositions: (form, construction, ar, en, example, example_ar, note)

MISTAKES=[('My favorite color is blue.', 'My favourite colour is blue.', 'ie_spelling_our', 'لوني المفضل هو الأزرق', 'My favourite colour is blue.', 'Her favourite colour is green, like the hills.', 'لونها المفضل هو الأخضر مثل التلال.', 'تكتب كلمتا اللون والمفضل في أيرلندا بحرف إضافي كما في بريطانيا، والصورة الأمريكية مفهومة لكنها ليست المدرّسة هنا.'), ('We need to organize the meeting.', 'We need to organise the meeting.', 'ie_spelling_ise', 'نحتاج إلى تنظيم الاجتماع', 'We need to organise the meeting.', 'Please organise your books on the shelf.', 'نظّم كتبك على الرف من فضلك.', 'نهاية هذا الفعل بصورة السين هي المفضلة في الإملاء الأيرلندي العام، والصورة الأخرى تظهر أيضاً ومفهومة لكنها ليست المدرّسة هنا.'), ('The town center is busy.', 'The town centre is busy.', 'ie_spelling_re', 'وسط المدينة مزدحم', 'The town centre is busy.', 'There is a market in the centre of town.', 'يوجد سوق في وسط المدينة.', 'كلمات المكان من هذا النوع تنتهي في أيرلندا بترتيب الحرفين البريطاني، عكس الصورة الأمريكية، والصورة الأمريكية مفهومة لكنها ليست المدرّسة هنا.'), ('She traveled to Dublin yesterday.', 'She travelled to Dublin yesterday.', 'ie_spelling_double_l', 'سافرت إلى دبلن أمس', 'She travelled to Dublin yesterday.', 'We travelled by train last week.', 'سافرنا بالقطار الأسبوع الماضي.', 'حرف اللام يضاعف في الماضي الأيرلندي لهذا الفعل وأمثاله كما في بريطانيا، والصورة الأمريكية مفهومة لكنها ليست المدرّسة هنا.'), ('The sky is gray today.', 'The sky is grey today.', 'ie_spelling_grey', 'السماء رمادية اليوم', 'The sky is grey today.', 'He wears a grey coat in winter.', 'يلبس معطفاً رمادياً في الشتاء.', 'لون الرمادي يكتب في أيرلندا بالحرف البريطاني، والصورة الأمريكية مفهومة.'), ('The event program starts at seven.', 'The event programme starts at seven.', 'ie_spelling_programme', 'يبدأ جدول الفعالية في السابعة', 'The event programme starts at seven.', 'This computer program is new.', 'برنامج الحاسوب هذا جديد.', 'في أيرلندا الصورة الأطول لجدول الفعاليات والصورة القصيرة لبرنامج الحاسوب.'), ('My mom cooks very well.', 'My mam cooks very well.', 'ie_vocabulary_mam', 'أمي تطبخ جيداً جداً', 'My mam cooks very well.', 'Mam is waiting at home for us.', 'أمي تنتظرنا في البيت.', 'كلمة الأم اليومية الشائعة في أيرلندا بهذه الصورة، وتسمع الصورة البريطانية أيضاً، والصورة الأمريكية مفهومة لكنها ليست المدرّسة هنا.'), ('We are on vacation.', 'We are on holiday.', 'ie_vocabulary_holiday', 'نحن في إجازة', 'We are on holiday.', 'They are on holiday by the sea.', 'هم في إجازة قرب البحر.', 'الإجازة من العمل تسمى في أيرلندا بهذا الاسم غالباً، والكلمة الأمريكية مفهومة.'), ('Put the towels in the closet.', 'Put the towels in the press.', 'ie_vocabulary_press', 'ضع المناشف في الخزانة', 'Put the towels in the press.', 'The clean sheets are in the press.', 'الملاءات النظيفة في الخزانة.', 'خزانة البيت، مدمجة كانت أو قائمة، تسمى في أيرلندا بهذا الاسم، وهو غير معنى الصحافة أو الكي، والوصف العام مفهوم لكنه ليس الاسم المحلي المدرّس هنا.'), ('The warm cupboard is full of sheets.', 'The hot press is full of sheets.', 'ie_vocabulary_hot_press', 'خزانة التجفيف الدافئة مليئة بالملاءات', 'The hot press is full of sheets.', 'Put the towels in the hot press to dry.', 'ضع المناشف في خزانة التجفيف الدافئة لتجف.', 'خزانة الملاءات الدافئة قرب سخان الماء تسمى في أيرلندا بهذا الاسم، والوصف العام مفهوم لكنه ليس الاسم المحلي المدرّس هنا.'), ("I'm okay, thanks.", "I'm grand, thanks.", 'ie_vocabulary_grand', 'أنا تمام، شكراً', 'I am fine, thanks.', 'How are you? I am grand, thanks.', 'كيف حالك؟ أنا تمام، شكراً.', 'هذه الصفة في أيرلندا تعني تماماً أو بخير في الكلام اليومي، لا عظيماً في هذا السياق، والصورة الأخرى مفهومة أيضاً.'), ('I have just finished my homework.', 'I am after finishing my homework.', 'ie_after_gerund', 'لقد أنهيت واجبي للتو', 'I have just finished my homework.', 'She is after arriving home.', 'لقد وصلت إلى البيت للتو.', 'تركيب أيرلندي شائع للإتمام القريب: فعل الكينونة ثم حرف البعد ثم فعل الاستمرار، وزمن الإتمام القياسي صحيح ومفهوم في أيرلندا أيضاً.'), ('Are you all coming with us?', 'Are ye coming with us?', 'ie_ye_plural', 'هل ستأتون معنا؟', 'Are you all coming with us?', 'Are ye ready to go?', 'هل أنتم مستعدون للذهاب؟', 'ضمير المخاطبين الجمع بهذه الصورة عامي أيرلندي ودي، والصورة القياسية للمفرد والجمع معاً هي المستعملة في الكتابة الرسمية.'), ('I did the shopping this morning.', 'I did the messages this morning.', 'ie_vocabulary_messages', 'قمت بالتسوق هذا الصباح', 'I did the shopping this morning.', 'Mam did the messages in town.', 'قامت أمي بالتسوق في المدينة.', 'التسوق اليومي ومشاويره القصيرة تسمى في أيرلندا بهذا الاسم في الكلام، وهو غير معنى الرسائل، والوصف العام مفهوم أيضاً.'), ('The child is naughty today.', 'The child is bold today.', 'ie_vocabulary_bold', 'الطفل مشاغب اليوم', 'The child is naughty today.', 'Do not be bold in class.', 'لا تكن مشاغباً في الصف.', 'هذه الصفة في أيرلندا تعني مشاغباً عند وصف طفل، لا شجاعاً في هذا السياق كما في أماكن أخرى، والكلمة الأخرى مفهومة أيضاً.'), ('Wear a sweater, it is cold.', 'Wear a jumper, it is cold.', 'ie_vocabulary_jumper', 'البس كنزة، الجو بارد', 'Wear a jumper, it is cold.', 'Her jumper is warm and blue.', 'كنزتها دافئة وزرقاء.', 'الكنزة تسمى في أيرلندا بهذا الاسم غالباً، والاسم الأمريكي مفهوم.'), ('He wears blue pants.', 'He wears blue trousers.', 'ie_vocabulary_trousers', 'يلبس بنطلوناً أزرق', 'He wears blue trousers.', 'These trousers are too long.', 'هذا البنطلون طويل جداً.', 'البنطلون يسمى في أيرلندا بهذا الاسم، والكلمة الأمريكية تعني الملابس الداخلية هنا غالباً فتجنبها لهذا المعنى.'), ('Take the elevator to the third floor.', 'Take the lift to the third floor.', 'ie_vocabulary_lift', 'خذ المصعد إلى الطابق الثالث', 'Take the lift to the third floor.', 'The lift is slow today.', 'المصعد بطيء اليوم.', 'المصعد يسمى في أيرلندا بالاسم البريطاني غالباً، والاسم الأمريكي مفهوم.'), ('Walk on the sidewalk.', 'Walk on the footpath.', 'ie_vocabulary_footpath', 'امش على رصيف المشاة', 'Walk on the footpath.', 'The footpath is wet after the rain.', 'رصيف المشاة مبتل بعد المطر.', 'رصيف المشاة يسمى في أيرلندا بهذا الاسم، والاسم الأمريكي مفهوم لكنه ليس المدرّس هنا.'), ('I have gotten a new job.', 'I have got a new job.', 'ie_have_got', 'لديّ عمل جديد', 'I have got a new job.', 'She has got two brothers.', 'لديها أخوان.', 'صيغة الملكية الحاضرة في أيرلندا بهذا الشكل غالباً، والصورة الأمريكية بصيغة أطول للحصول المنجز مفهومة لكنها ليست المدرّسة هنا.'), ('We visit them on the weekend.', 'We visit them at the weekend.', 'ie_at_the_weekend', 'نزورهم في عطلة نهاية الأسبوع', 'We visit them at the weekend.', 'The market is open at the weekend.', 'السوق مفتوح في عطلة نهاية الأسبوع.', 'عطلة نهاية الأسبوع في أيرلندا بحرف النقطة الزمنية غالباً، والصورة الأمريكية مفهومة أيضاً.'), ('Did you finish your homework yet?', 'Have you finished your homework yet?', 'ie_present_perfect_yet', 'هل أنهيت واجبك حتى الآن؟', 'Have you finished your homework yet?', 'She has not arrived yet.', 'لم تصل حتى الآن.', 'مع حتى الآن يفضل في أيرلندا زمن الإتمام، والصورة الأمريكية بالماضي البسيط مفهومة أيضاً، وتركيب الإتمام القريب الأيرلندي موثق في سجل آخر.'), ('He is in the hospital with a broken leg.', 'He is in hospital with a broken leg.', 'ie_in_hospital', 'هو في المستشفى بساق مكسورة', 'He is in hospital with a broken leg.', 'My grandfather was in hospital last week.', 'كان جدي في المستشفى الأسبوع الماضي.', 'المريض المقيم في المستشفى يقال في أيرلندا بلا أداة تعريف غالباً، وبأداة التعريف يفهم زائراً للمبنى أو صورة أمريكية مفهومة.'), ('He has a driving license.', 'He has a driving licence.', 'ie_licence_noun', 'لديه رخصة قيادة', 'He has a driving licence.', 'Please show your licence at the desk.', 'أظهر رخصتك عند المكتب من فضلك.', 'الرخصة اسماً تنتهي في أيرلندا بصورة الحرف الآخر كما في اسم التدرب، والصورة الأمريكية بصورة السين مفهومة لكنها ليست المدرّسة هنا.'), ('I practice English every day.', 'I practise English every day.', 'ie_practise_verb', 'أتدرب على الإنجليزية كل يوم', 'I practise English every day.', 'They practise speaking English after school.', 'يتدربون على التحدث بالإنجليزية بعد المدرسة.', 'فعل التدرب ينتهي في أيرلندا بصورة السين والاسم بصورة الحرف الآخر، عكس الصورة الأمريكية الموحدة، وهي مفهومة.'), ('I am agree with you.', 'I agree with you.', 'core_agree_verb', 'أنا أوافقك', 'I agree with you.', 'I agree with you about the plan.', 'أوافقك بشأن الخطة.', 'فعل الموافقة لا يحتاج إلى فعل الكينونة قبله.'), ("He don't like tea.", "He doesn't like tea.", 'core_third_person_negative', 'هو لا يحب الشاي', "He doesn't like tea.", "He doesn't like coffee in the morning.", 'لا يحب القهوة في الصباح.', 'نفي المضارع مع الغائب المفرد له صورة خاصة.'), ('I have went to the market.', 'I have gone to the market.', 'core_past_participle_gone', 'ذهبت إلى السوق', 'I have gone to the market.', 'She has gone to the market with her sister.', 'ذهبت إلى السوق مع أختها.', 'بعد الفعل المساعد تأتي صيغة اسم المفعول لا صيغة الماضي، وتوحي الصيغة بأن الشخص ذهب وما يزال هناك.'), ('This book is more better.', 'This book is better.', 'core_comparative_double', 'هذا الكتاب أفضل', 'This book is better.', 'This road is better than that one.', 'هذا الطريق أفضل من ذاك.', 'صيغة التفضيل الشاذة لا تسبقها كلمة زيادة.'), ("I didn't went out.", "I didn't go out.", 'core_did_base_form', 'لم أخرج', "I didn't go out.", "We didn't go out yesterday evening.", 'لم نخرج مساء أمس.', 'بعد أداة نفي الماضي يعود الفعل إلى صورته الأصلية.'), ('I am boring in this lesson.', 'I am bored in this lesson.', 'core_bored_boring', 'أشعر بالملل في هذا الدرس', 'I am bored in this lesson.', 'I was bored during the long journey.', 'شعرت بالملل أثناء الرحلة الطويلة.', 'صفة الشعور للإنسان وصفة التسبيب للشيء الممل.'), ('I have lived here since three years.', 'I have lived here for three years.', 'core_for_duration', 'أسكن هنا منذ ثلاث سنوات', 'I have lived here for three years.', 'She has worked here for three years.', 'تعمل هنا منذ ثلاث سنوات.', 'المدة الكاملة تسبقها أداة، ونقطة البداية تسبقها أداة أخرى.'), ('I look forward to see you.', 'I look forward to seeing you.', 'core_look_forward_to_ing', 'أتطلع إلى رؤيتك', 'I look forward to seeing you.', 'I look forward to seeing you soon.', 'أتطلع إلى رؤيتك قريباً.', 'حرف الجر في هذا التركيب يتبعه فعل بصيغة الاستمرار.'), ("Let's discuss about the plan.", "Let's discuss the plan.", 'core_discuss_transitive', 'لنناقش الخطة', "Let's discuss the plan.", 'We discussed the plan after lunch.', 'ناقشنا الخطة بعد الغداء.', 'فعل المناقشة يتعدى بنفسه ولا يحتاج إلى حرف بعده.'), ('She is married with a teacher.', 'She is married to a teacher.', 'core_married_to', 'هي متزوجة من معلم', 'She is married to a teacher.', 'He is married to a doctor.', 'هو متزوج من طبيب.', 'حرف الجر بعد صفة الزواج ثابت لا يتبدل.'), ('It depends of the weather.', 'It depends on the weather.', 'core_depend_on', 'الأمر يعتمد على الطقس', 'It depends on the weather.', 'Our trip depends on the weather.', 'رحلتنا تعتمد على الطقس.', 'فعل الاعتماد يلازمه حرف جر واحد ثابت.'), ('He is good in maths.', 'He is good at maths.', 'core_good_at', 'هو جيد في الرياضيات', 'He is good at maths.', 'He is good at maths and science.', 'هو جيد في الرياضيات والعلوم.', 'المهارة في مادة ما يعبّر عنها بحرف ثابت بعد صفة الجودة.'), ('We arrive to Dublin at noon.', 'We arrive in Dublin at noon.', 'core_arrive_in_city', 'نصل إلى دبلن ظهراً', 'We arrive in Dublin at noon.', 'We arrived in Dublin at noon.', 'وصلنا إلى دبلن ظهراً.', 'الوصول إلى مدينة كبيرة يعبّر عنه بحرف الاحتواء لا حرف الاتجاه.'), ('This informations is useful.', 'This information is useful.', 'core_uncountable_information', 'هذه المعلومات مفيدة', 'This information is useful.', 'This information is very useful for travellers.', 'هذه المعلومات مفيدة جداً للمسافرين.', 'اسم المعلومات لا يجمع ولا يعدّ في الإنجليزية.'), ('Thank you for your advices.', 'Thank you for your advice.', 'core_uncountable_advice', 'شكراً على نصيحتك', 'Thank you for your advice.', 'Her advice helped me a lot.', 'ساعدتني نصيحتها كثيراً.', 'اسم النصيحة لا يجمع في الإنجليزية.'), ('The childs are in the garden.', 'The children are in the garden.', 'core_irregular_plural_children', 'الأطفال في الحديقة', 'The children are in the garden.', 'The children are playing in the garden.', 'الأطفال يلعبون في الحديقة.', 'جمع الطفل شاذ لا يتبع قاعدة إضافة حرف الجمع.'), ('She can to swim well.', 'She can swim well.', 'core_modal_base_form', 'تستطيع السباحة جيداً', 'She can swim well.', 'She can swim very well in the sea.', 'تستطيع السباحة جيداً جداً في البحر.', 'الفعل الناقص يتبعه الفعل الأصلي مباشرة بلا أداة مصدر.'), ('You must to go home now.', 'You must go home now.', 'core_must_base_form', 'يجب أن تذهب إلى البيت الآن', 'You must go home now.', 'We must go home before dark.', 'يجب أن نذهب إلى البيت قبل الظلام.', 'فعل الوجوب يتبعه الفعل الأصلي مباشرة بلا أداة مصدر.'), ('He suggested me to go early.', 'He suggested going early.', 'core_suggest_ing', 'اقترح الذهاب مبكراً', 'He suggested going early.', 'She suggested taking the bus.', 'اقترحت ركوب الحافلة.', 'فعل الاقتراح لا يتبعه مفعول مع مصدر، بل فعل استمرار أو جملة كاملة.'), ('I have seen him yesterday.', 'I saw him yesterday.', 'core_past_simple_yesterday', 'رأيته أمس', 'I saw him yesterday.', 'We saw a fox near the river yesterday.', 'رأينا ثعلباً قرب النهر أمس.', 'الوقت الماضي المحدد يطلب زمن الماضي البسيط لا زمن الإتمام.'), ('If I will see her, I will tell her.', 'If I see her, I will tell her.', 'core_first_conditional', 'إذا رأيتها سأخبرها', 'If I see her, I will tell her.', 'If it rains, we will stay at home.', 'إذا أمطرت سنبقى في البيت.', 'جملة الشرط في هذا النوع تبقى في المضارع والمستقبل في الجواب.'), ('Despite of the rain, we walked.', 'Despite the rain, we walked.', 'core_despite_no_of', 'رغم المطر مشينا', 'Despite the rain, we walked.', 'Despite the cold, we walked to school.', 'رغم البرد مشينا إلى المدرسة.', 'أداة الرغم لا يتبعها حرف الملكية.'), ('This is between you and I.', 'This is between you and me.', 'core_between_you_and_me', 'هذا بيني وبينك', 'This is between you and me.', 'This secret is between you and me.', 'هذا السر بيني وبينك.', 'بعد حرف الجر يأتي ضمير المفعول لا ضمير الفاعل.'), ('There are less people here.', 'There are fewer people here.', 'core_fewer_countable', 'يوجد ناس أقل هنا', 'There are fewer people here.', 'There are fewer cars on this road.', 'توجد سيارات أقل على هذا الطريق.', 'المعدود القابل للعدّ يستعمل كلمة الأقل الخاصة بالمعدودات في القياسية المكتوبة، والصورة الأخرى شائعة في الكلام اليومي.'), ('Can you borrow me your pen?', 'Can you lend me your pen?', 'core_lend_borrow', 'هل يمكنك إعارتي قلمك؟', 'Can you lend me your pen?', 'Please lend me your dictionary for a moment.', 'أعرني قاموسك لحظة من فضلك.', 'الإعطاء المؤقت فعل، والأخذ المؤقت فعل آخر معاكس.')]
PHRASES=[('How are you keeping?', 'greeting', 'informal', 'كيف حالك؟', 'How are you?', 'How are you keeping, Sara?', 'كيف حالك يا سارة؟', 'تحية يومية أيرلندية شائعة، ومعناها كيف حالك لا كيف تحفظ شيئاً.'), ('Good morning, how can I help you?', 'greeting', 'formal', 'صباح الخير، كيف يمكنني مساعدتك؟', 'Good morning, how can I help you?', 'Good morning, how can I help you today?', 'صباح الخير، كيف يمكنني مساعدتك اليوم؟', 'تحية رسمية مهذبة في مكتب أو متجر.'), ('Pleased to meet you.', 'greeting', 'neutral', 'سعيد بلقائك', 'Pleased to meet you.', 'Pleased to meet you, Mrs Brown.', 'سعيد بلقائك يا سيدة براون.', 'عبارة مهذبة عند التعارف الأول.'), ('Great to see you again.', 'greeting', 'neutral', 'جميل أن أراك مجدداً', 'Great to see you again.', 'Great to see you again after so long.', 'جميل أن أراك مجدداً بعد وقت طويل.', 'تحية ودية عند لقاء شخص بعد غياب.'), ('Thanks a million.', 'thanks', 'informal', 'شكراً جزيلاً', 'Thanks very much.', 'Thanks a million for your help.', 'شكراً جزيلاً على مساعدتك.', 'شكر ودي أيرلندي شائع، ولا يقصد به عدد حقيقي.'), ('Thank you very much.', 'thanks', 'neutral', 'شكراً جزيلاً', 'Thank you very much.', 'Thank you very much for the lovely tea.', 'شكراً جزيلاً على الشاي اللذيذ.', 'صيغة الشكر الكاملة والمهذبة.'), ('No bother.', 'thanks', 'informal', 'لا مشكلة، على الرحب', 'No problem.', 'No bother, I can carry that box.', 'لا مشكلة، أستطيع حمل ذلك الصندوق.', 'رد ودي أيرلندي على الشكر أو الاعتذار الخفيف.'), ('Sorry to bother you.', 'polite', 'neutral', 'آسف لإزعاجك', 'Sorry to bother you.', 'Sorry to bother you, but is this seat free?', 'آسف لإزعاجك، لكن هل هذا المقعد خالٍ؟', 'اعتذار خفيف قبل طلب أو سؤال.'), ('Excuse me, please.', 'polite', 'neutral', 'عفواً من فضلك', 'Excuse me, please.', 'Excuse me, please, where is the station?', 'عفواً من فضلك، أين المحطة؟', 'لفت انتباه مهذب قبل السؤال أو المرور.'), ('After you.', 'polite', 'neutral', 'تفضل قبلي', 'After you.', 'After you, please go through the door first.', 'تفضل قبلي، ادخل من الباب أولاً من فضلك.', 'تقديم الآخر عند الباب أو في الطابور بأدب.'), ('Would you mind opening the door?', 'request', 'neutral', 'هل تمانع في فتح الباب؟', 'Would you mind opening the door?', 'Would you mind opening the window a little?', 'هل تمانع في فتح النافذة قليلاً؟', 'طلب مهذب يتبعه فعل بصيغة الاستمرار.'), ('Could you speak more slowly, please?', 'request', 'neutral', 'هل يمكنك التحدث ببطء أكثر من فضلك؟', 'Could you speak more slowly, please?', 'Could you speak more slowly, please? I am learning English.', 'هل يمكنك التحدث ببطء أكثر من فضلك؟ أنا أتعلم الإنجليزية.', 'طلب مهذب شائع عند تعلم اللغة.'), ('I beg your pardon?', 'polite', 'formal', 'عفواً، هل تعيد ما قلت؟', 'Pardon? Please say that again.', 'I beg your pardon? I did not hear the name.', 'عفواً، هل تعيد؟ لم أسمع الاسم.', 'طلب إعادة رسمي مهذب، لا يعني الاعتذار هنا.'), ("Sorry, I don't follow.", 'understanding', 'neutral', 'آسف، لا أتابع قصدك', 'Sorry, I do not understand.', "Sorry, I don't follow. Could you explain again?", 'آسف، لا أتابع قصدك. هل يمكنك الشرح مجدداً؟', 'إعلان عدم الفهم بأدب دون إحراج.'), ('That makes sense.', 'understanding', 'neutral', 'هذا منطقي ومفهوم', 'That makes sense.', 'That makes sense now, thank you.', 'هذا منطقي الآن، شكراً لك.', 'تأكيد أن الشرح صار واضحاً.'), ('Could I borrow your pen?', 'request', 'neutral', 'هل يمكنني استعارة قلمك؟', 'Could I borrow your pen?', 'Could I borrow your pen for a moment?', 'هل يمكنني استعارة قلمك لحظة؟', 'طلب استعارة مهذب، والفعل هنا للأخذ المؤقت.'), ('Would you like a hand?', 'help', 'neutral', 'هل تريد مساعدة؟', 'Would you like some help?', 'Would you like a hand with those bags?', 'هل تريد مساعدة في حمل تلك الحقائب؟', 'عرض مساعدة يومي، وكلمة اليد هنا مجاز عن العون.'), ('Let me carry that for you.', 'help', 'neutral', 'دعني أحمل ذلك عنك', 'Let me carry that for you.', 'Let me carry that heavy box for you.', 'دعني أحمل ذلك الصندوق الثقيل عنك.', 'عرض مساعدة مباشر ومهذب.'), ('Help yourself.', 'hospitality', 'neutral', 'تفضل وخذ بنفسك', 'Help yourself.', 'Help yourself to tea and biscuits.', 'تفضل وخذ الشاي والبسكويت بنفسك.', 'دعوة الضيف للأخذ دون انتظار أن يقدّم له.'), ('Make yourself at home.', 'hospitality', 'neutral', 'اعتبر البيت بيتك', 'Make yourself at home.', 'Please sit down and make yourself at home.', 'اجلس من فضلك واعتبر البيت بيتك.', 'ترحيب بالضيف ليتصرف براحة.'), ('Put the kettle on, please.', 'hospitality', 'neutral', 'شغّل الغلاية من فضلك', 'Put the kettle on, please.', "Put the kettle on, please, and we'll have tea.", 'شغّل الغلاية من فضلك وسنشرب الشاي.', 'عبارة بيتية شائعة قبل الشاي.'), ('A return ticket to Dublin, please.', 'travel', 'neutral', 'تذكرة ذهاب وعودة إلى دبلن من فضلك', 'A return ticket to Dublin, please.', 'A return ticket to Dublin, please, for today.', 'تذكرة ذهاب وعودة إلى دبلن لليوم من فضلك.', 'تذكرة العودة تشمل الذهاب والعودة معاً.'), ('One way or return?', 'travel', 'neutral', 'ذهاب فقط أم ذهاب وعودة؟', 'One way or return?', 'One way or return, please?', 'ذهاب فقط أم ذهاب وعودة من فضلك؟', 'سؤال موظف التذاكر عن نوع التذكرة.'), ('Which platform for the city train?', 'travel', 'neutral', 'أي رصيف لقطار المدينة؟', 'Which platform for the city train?', 'Which platform for the city train, please?', 'أي رصيف لقطار المدينة من فضلك؟', 'سؤال عن رصيف القطار في المحطة.'), ('Is this seat taken?', 'travel', 'neutral', 'هل هذا المقعد مشغول؟', 'Is this seat taken?', 'Excuse me, is this seat taken?', 'عفواً، هل هذا المقعد مشغول؟', 'سؤال مهذب قبل الجلوس في مكان عام.'), ('The train is delayed by ten minutes.', 'travel', 'neutral', 'القطار متأخر عشر دقائق', 'The train is delayed by ten minutes.', 'The train is delayed by ten minutes this morning.', 'القطار متأخر عشر دقائق هذا الصباح.', 'إعلان تأخير شائع في المحطات.'), ("I'm running late.", 'time', 'neutral', 'أنا متأخر عن موعدي', 'I am running late.', "Sorry, I'm running late for the lesson.", 'آسف، أنا متأخر عن الدرس.', 'عبارة يومية للاعتذار عن التأخر.'), ('Keep left, please.', 'signs', 'neutral', 'ابق على اليسار من فضلك', 'Keep left, please.', 'Keep left, please, on the stairs.', 'ابق على اليسار على الدرج من فضلك.', 'لافتة اتجاه في الأماكن العامة والطرق.'), ('Exit.', 'signs', 'neutral', 'المخرج', 'Exit.', 'The exit is through that door.', 'المخرج من ذلك الباب.', 'لافتة المخرج في المحطات والمباني الأيرلندية.'), ('Mind your head.', 'warning', 'neutral', 'انتبه لرأسك', 'Mind your head.', 'Mind your head on the low door.', 'انتبه لرأسك عند الباب المنخفض.', 'تحذير من سقف أو باب منخفض.'), ('Watch your step.', 'warning', 'neutral', 'انتبه لخطوتك', 'Watch your step.', 'Watch your step on the wet floor.', 'انتبه لخطوتك على الأرضية المبتلة.', 'تحذير من الانزلاق أو التعثر.'), ('Is this the queue for tickets?', 'travel', 'neutral', 'هل هذا طابور التذاكر؟', 'Is this the queue for tickets?', 'Excuse me, is this the queue for tickets?', 'عفواً، هل هذا طابور التذاكر؟', 'سؤال عن الطابور الصحيح قبل الوقوف فيه.'), ('How much is this, please?', 'shopping', 'neutral', 'كم ثمن هذا من فضلك؟', 'How much is this, please?', 'How much is this coat, please?', 'كم ثمن هذا المعطف من فضلك؟', 'سؤال مهذب عن السعر.'), ('Can I pay by card?', 'shopping', 'neutral', 'هل يمكنني الدفع بالبطاقة؟', 'Can I pay by card?', 'Can I pay by card here?', 'هل يمكنني الدفع بالبطاقة هنا؟', 'سؤال عن وسيلة الدفع في المتجر.'), ("I'm just looking, thanks.", 'shopping', 'neutral', 'أنا أتفرج فقط، شكراً', 'I am just looking, thanks.', "I'm just looking, thanks. I will ask if I need help.", 'أنا أتفرج فقط، شكراً. سأسأل إن احتجت إلى مساعدة.', 'جواب مهذب لموظف المتجر.'), ('Have you got this in a smaller size?', 'shopping', 'neutral', 'هل لديكم هذا بمقاس أصغر؟', 'Have you got this in a smaller size?', 'Have you got this shirt in a smaller size?', 'هل لديكم هذا القميص بمقاس أصغر؟', 'طلب مقاس آخر بصيغة الملكية الشائعة في أيرلندا.'), ('The changing rooms are over there.', 'shopping', 'neutral', 'غرف القياس هناك', 'The changing rooms are over there.', 'The changing rooms are over there, near the stairs.', 'غرف القياس هناك قرب الدرج.', 'غرف قياس الملابس تسمى في أيرلندا بهذا الاسم، وتستعمل تسمية أخرى أيضاً في المتاجر.'), ("I'd like a cup of tea, please.", 'food', 'neutral', 'أود فنجان شاي من فضلك', 'I would like a cup of tea, please.', "I'd like a cup of tea, please, with a little milk.", 'أود فنجان شاي مع قليل من الحليب من فضلك.', 'طلب مهذب بصيغة التمني المختصرة.'), ('A glass of water, please.', 'food', 'neutral', 'كوب ماء من فضلك', 'A glass of water, please.', 'A glass of water, please. I am very thirsty.', 'كوب ماء من فضلك، أنا عطشان جداً.', 'طلب بسيط ومهذب في مطعم أو بيت.'), ('Could we have the bill, please?', 'food', 'neutral', 'هل يمكننا الحصول على الفاتورة من فضلك؟', 'Could we have the bill, please?', 'Could we have the bill, please? We are ready to leave.', 'هل يمكننا الحصول على الفاتورة من فضلك؟ نحن مستعدون للمغادرة.', 'طلب الفاتورة في مطعم.'), ("I'd like to book a table for two.", 'food', 'neutral', 'أود حجز طاولة لشخصين', 'I would like to book a table for two.', "I'd like to book a table for two at seven.", 'أود حجز طاولة لشخصين في السابعة.', 'حجز طاولة بصيغة مهذبة.'), ('Go straight ahead.', 'directions', 'neutral', 'امض مباشرة إلى الأمام', 'Go straight ahead.', 'Go straight ahead past the library.', 'امض مباشرة إلى الأمام متجاوزاً المكتبة.', 'إرشاد اتجاه أساسي.'), ('Turn left at the traffic lights.', 'directions', 'neutral', 'انعطف يساراً عند إشارة المرور', 'Turn left at the traffic lights.', 'Turn left at the traffic lights, then go straight on.', 'انعطف يساراً عند إشارة المرور ثم امض مباشرة.', 'إرشاد اتجاه عند تقاطع.'), ("It's just around the corner.", 'directions', 'neutral', 'إنه بعد المنعطف مباشرة', "It's just around the corner.", 'The post office is just around the corner.', 'مكتب البريد بعد المنعطف مباشرة.', 'وصف مكان قريب بعد منعطف الشارع.'), ("You can't miss it.", 'directions', 'neutral', 'لن يفوتك، ستراه حتماً', 'You cannot miss it.', "The library is big and white. You can't miss it.", 'المكتبة كبيرة وبيضاء، لن تخطئها.', 'طمأنة أن المكان واضح وسهل الرؤية.'), ('The chemist is opposite the post office.', 'directions', 'neutral', 'الصيدلية مقابل مكتب البريد', 'The chemist is opposite the post office.', 'The chemist is opposite the post office on the main street.', 'الصيدلية مقابل مكتب البريد في الشارع الرئيسي.', 'الصيدلية تسمى في أيرلندا بهذا الاسم في الكلام كثيراً، واسم الصيدلية الآخر غالب على اللافتات اليوم.'), ("It's pouring with rain.", 'weather', 'neutral', 'المطر ينهمر بشدة', 'It is pouring with rain.', "It's pouring with rain, so take an umbrella.", 'المطر ينهمر بشدة، فخذ مظلة.', 'وصف مطر غزير.'), ("It's a bit chilly today.", 'weather', 'neutral', 'الجو بارد قليلاً اليوم', 'It is a bit chilly today.', "It's a bit chilly today, so wear a coat.", 'الجو بارد قليلاً اليوم، فالبس معطفاً.', 'تخفيف وصف البرد بكلمة قليلاً.'), ("Wrap up warm, it's cold outside.", 'weather', 'informal', 'البس ملابس دافئة، الجو بارد في الخارج', "Wrap up warm, it's cold outside.", 'Wrap up warm before you go out tonight.', 'البس ملابس دافئة قبل أن تخرج الليلة.', 'تعبير ودي لارتداء ملابس دافئة.'), ('See you in a fortnight.', 'time', 'neutral', 'أراك بعد أسبوعين', 'See you in two weeks.', 'See you in a fortnight, at the same time.', 'أراك بعد أسبوعين في الوقت نفسه.', 'كلمة الأسبوعين مفردة واحدة شائعة في أيرلندا أيضاً.'), ("It's just after six.", 'time', 'neutral', 'تجاوزت الساعة السادسة بقليل', "It's just after six.", 'It is just after six, so the shop is closed.', 'تجاوزت الساعة السادسة بقليل، فالمتجر مغلق.', 'عبارة لما بعد الساعة بقليل.'), ('We meet at half past six.', 'time', 'neutral', 'نلتقي في السادسة والنصف', 'We meet at half past six.', 'We meet at half past six outside the station.', 'نلتقي في السادسة والنصف خارج المحطة.', 'قراءة الوقت بالنصف بعد الساعة.'), ('Should we go now?', 'plans', 'neutral', 'هل نذهب الآن؟', 'Should we go now?', 'Should we go now or wait a bit?', 'هل نذهب الآن أم ننتظر قليلاً؟', 'اقتراح مشترك بسيط.'), ('Mind yourself.', 'closing', 'informal', 'اعتن بنفسك', 'Take care.', 'Mind yourself on the wet road.', 'اعتن بنفسك على الطريق المبتل.', 'وداع ودي أيرلندي معناه اعتن بنفسك، لا راقب نفسك حرفياً.'), ("It'll be grand.", 'opinions', 'informal', 'سيكون كل شيء على ما يرام', 'It will be fine.', "Do not worry about the rain. It'll be grand.", 'لا تقلق بشأن المطر، سيكون كل شيء على ما يرام.', 'تعبير ودي أيرلندي للطمأنة، وكلمة الصفة فيه بمعنى تمام هنا لا بمعنى عظيم.'), ("It's up to you.", 'opinions', 'neutral', 'الأمر يعود إليك', 'It is up to you.', "It's up to you. You choose the place.", 'الأمر يعود إليك، اختر المكان أنت.', 'ترك القرار للطرف الآخر.'), ('Fair play to you.', 'praise', 'informal', 'أحسنت', 'Well done, good for you.', 'Fair play to you for helping your neighbour.', 'أحسنت لمساعدتك جارك.', 'مدح ودي أيرلندي لفعل حسن أو عادل، لا يستعمل في الكتابة الرسمية.'), ("I'd rather stay in.", 'opinions', 'neutral', 'أفضّل البقاء في البيت', 'I would rather stay in.', "I'd rather stay in tonight and read.", 'أفضّل البقاء في البيت الليلة والقراءة.', 'تفضيل بصيغة مختصرة يتبعها فعل أصلي.'), ('Grand, thanks.', 'greeting', 'informal', 'تمام، شكراً', 'Fine, thanks.', 'Grand, thanks. And yourself?', 'تمام، شكراً. وأنت كيف حالك؟', 'جواب ودي أيرلندي عن الحال، وكلمة الصفة فيه بمعنى تمام.'), ('All the best.', 'closing', 'neutral', 'أطيب التمنيات', 'All the best.', 'All the best in your new job.', 'أطيب التمنيات في عملك الجديد.', 'ختام مهذب للرسائل والوداع.')]
PREPOSITIONS=[('at', 'preposition_simple', 'عند / في وقت محدد', 'at, for a point in time or place', 'The library is closed at the weekend.', 'المكتبة مغلقة في عطلة نهاية الأسبوع.', 'حرف النقطة الزمنية والمكانية، ومنه عطلة نهاية الأسبوع الأيرلندية.'), ('in', 'preposition_simple', 'في داخل / في مدينة أو شهر أو مستشفى', 'in, inside or in a period', 'She is in hospital this week.', 'هي في المستشفى هذا الأسبوع.', 'حرف الاحتواء، ومنه المريض المقيم في المستشفى بلا أداة تعريف غالباً.'), ('on', 'preposition_simple', 'على / في يوم محدد', 'on, on a surface or a day', 'We travel on Monday by train.', 'نسافر يوم الاثنين بالقطار.', 'حرف السطح والأيام المحددة.'), ('by', 'preposition_simple', 'بوسيلة نقل أو بجانب', 'by, for transport or beside', 'They came by train from Galway.', 'جاؤوا بالقطار من غالواي.', 'وسيلة النقل بلا أداة تعريف بعد هذا الحرف.'), ('for', 'preposition_simple', 'لأجل / لمدة', 'for, for a purpose or duration', 'We stayed there for two weeks.', 'بقينا هناك أسبوعين.', 'حرف الغرض والمدة الكاملة.'), ('since', 'preposition_simple', 'منذ نقطة بداية', 'since, from a starting point', 'I have known her since Monday.', 'أعرفها منذ يوم الاثنين.', 'حرف نقطة البداية مع زمن الإتمام.'), ('until', 'preposition_simple', 'حتى وقت معين', 'until, up to a time', 'The shop is open until Friday evening.', 'المتجر مفتوح حتى مساء الجمعة.', 'حرف النهاية الزمنية.'), ('during', 'preposition_simple', 'أثناء', 'during, during a period', 'Please be quiet during the lesson.', 'كن هادئاً أثناء الدرس من فضلك.', 'حرف يسبق اسم فترة لا جملة كاملة.'), ('before', 'preposition_simple', 'قبل', 'before, earlier than', 'Wash your hands before lunch.', 'اغسل يديك قبل الغداء.', 'حرف التقدم في الزمان أو المكان.'), ('after', 'preposition_simple', 'بعد', 'after, later than', 'The children play after school.', 'يلعب الأطفال بعد المدرسة.', 'حرف التأخر في الزمان أو المكان.'), ('from', 'preposition_simple', 'من', 'from, for a starting point', 'The train goes from Dublin to Limerick.', 'يذهب القطار من دبلن إلى ليمريك.', 'حرف نقطة الانطلاق.'), ('to', 'preposition_simple', 'إلى', 'to, towards a place', 'We walk to the station every morning.', 'نمشي إلى المحطة كل صباح.', 'حرف الاتجاه والهدف، ولا يأتي بعد فعل الوصول إلى مدينة.'), ('about', 'preposition_simple', 'عن / حول موضوع', 'about, about a subject', 'This is a book about birds.', 'هذا كتاب عن الطيور.', 'حرف موضوع الحديث أو الكتاب.'), ('of', 'preposition_simple', 'من / لِـ للملكية والكمية', 'of, of belonging or quantity', 'Would you like a cup of tea?', 'هل تريد فنجان شاي؟', 'حرف الملكية والكمية والمادة.'), ('with', 'preposition_simple', 'مع / بواسطة أداة', 'with, with a person or tool', 'I went to the market with my sister.', 'ذهبت إلى السوق مع أختي.', 'حرف المصاحبة والأداة.'), ('without', 'preposition_simple', 'بدون', 'without, without something', 'Do not travel without a map.', 'لا تسافر بدون خريطة.', 'حرف غياب الشيء أو الشخص.'), ('against', 'preposition_simple', 'ضد / مستنداً إلى', 'against, against or leaning on', 'The ladder is against the wall.', 'السلم مستند إلى الجدار.', 'حرف المعارضة والاستناد معاً بحسب السياق.'), ('within', 'preposition_simple', 'في غضون / داخل حدود', 'within, inside a limit', 'Please reply within an hour.', 'أجب في غضون ساعة من فضلك.', 'حرف الحد الزمني أو المكاني الأقصى.'), ('beyond', 'preposition_simple', 'وراء / أبعد من', 'beyond, further than', 'The village is beyond the river.', 'القرية وراء النهر.', 'حرف تجاوز حد مكاني.'), ('across', 'preposition_simple', 'عبر / إلى الجانب الآخر', 'across, from one side to the other', 'Walk across the road carefully.', 'اعبر الطريق بحذر.', 'حرف العبور من جانب إلى آخر.'), ('through', 'preposition_simple', 'عبر داخل / من خلال', 'through, through the inside', 'We walked through the park to school.', 'مشينا عبر الحديقة إلى المدرسة.', 'حرف المرور داخل مكان ممتد.'), ('along', 'preposition_simple', 'على طول', 'along, along a line', 'There are trees along the river.', 'توجد أشجار على طول النهر.', 'حرف الامتداد بمحاذاة خط طويل.'), ('past', 'preposition_simple', 'متجاوزاً / ماراً بـ', 'past, past a place', 'The bus goes past the school.', 'تمر الحافلة بالمدرسة متجاوزةً إياها.', 'حرف المرور والتجاوز.'), ('towards', 'preposition_simple', 'نحو / باتجاه', 'towards, in the direction of', 'She walked towards the station.', 'مشت نحو المحطة.', 'حرف الاتجاه، وصورته المنتهية بحرف إضافي شائعة في أيرلندا.'), ('into', 'preposition_simple', 'إلى داخل', 'into, into the inside', 'The cat ran into the garden.', 'ركضت القطة إلى داخل الحديقة.', 'حرف الحركة من الخارج إلى الداخل.'), ('onto', 'preposition_simple', 'إلى سطحٍ', 'onto, onto a surface', 'The cat jumped onto the table.', 'قفزت القطة على الطاولة.', 'حرف الحركة إلى سطح.'), ('off', 'preposition_simple', 'عن / نازلاً من', 'off, off a surface or vehicle', 'We got off the bus at the market.', 'نزلنا من الحافلة عند السوق.', 'حرف الانفصال والنزول من وسيلة نقل.'), ('over', 'preposition_simple', 'فوق / عبر أعلى', 'over, over or above', 'There is a bridge over the river.', 'يوجد جسر فوق النهر.', 'حرف العلو والعبور من فوق.'), ('under', 'preposition_simple', 'تحت', 'under, under something', 'The dog is sleeping under the tree.', 'الكلب نائم تحت الشجرة.', 'حرف الأسفل المباشر.'), ('above', 'preposition_simple', 'فوق بمستوى أعلى', 'above, higher than', 'The clock is above the door.', 'الساعة فوق الباب.', 'حرف المستوى الأعلى دون ملامسة.'), ('below', 'preposition_simple', 'تحت أو دون', 'below, lower than', 'The temperature is below zero in Cork this morning.', 'الحرارة دون الصفر في كورك هذا الصباح.', 'حرف المستوى الأدنى.'), ('beside', 'preposition_simple', 'بجانب', 'beside, next to', 'Sit beside me, please.', 'اجلس بجانبي من فضلك.', 'حرف الجوار المباشر.'), ('in front of', 'preposition_compound', 'أمام', 'in front of, at the front of', 'There is a garden in front of the house.', 'توجد حديقة أمام البيت.', 'تركيب مكاني من ثلاث كلمات.'), ('next to', 'preposition_compound', 'بجوار مباشرة', 'next to, immediately beside', 'The bank is next to the post office.', 'البنك بجوار مكتب البريد مباشرة.', 'تركيب جوار من كلمتين.'), ('far from', 'preposition_compound', 'بعيداً عن', 'far from, far away from', 'Our village is far from the sea.', 'قريتنا بعيدة عن البحر.', 'تركيب البعد، ويقابله القرب بصيغة أخرى.'), ('out of', 'preposition_compound', 'خارجاً من', 'out of, out of the inside', 'She took the book out of her bag.', 'أخرجت الكتاب من حقيبتها.', 'تركيب الخروج من الداخل.'), ('because of', 'preposition_compound', 'بسبب', 'because of, because of a reason', 'The match stopped because of the rain.', 'توقفت المباراة بسبب المطر.', 'تركيب السبب ويسبق اسماً لا جملة كاملة.'), ('instead of', 'preposition_compound', 'بدلاً من', 'instead of, in place of', 'We walked instead of taking the bus.', 'مشينا بدلاً من ركوب الحافلة.', 'تركيب الاستبدال ويتبعه اسم أو فعل استمرار.'), ('in spite of', 'preposition_compound', 'رغم', 'in spite of, despite', 'In spite of the cold, we went out.', 'رغم البرد خرجنا.', 'تركيب الرغم الكامل، ولا يحذف حرف منه.'), ('on top of', 'preposition_compound', 'فوق تماماً / على سطح', 'on top of, on the upper surface of', 'The key is on top of the cupboard.', 'المفتاح فوق الخزانة.', 'تركيب السطح الأعلى تماماً.')]

SCHEMA = """# Schema v1 \u2014 en_IE mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and prior counts (mistakes 50, phrases 60,
prepositions 40), awaiting Amal's approval; not claimed to be her
schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for en_IE: Irish English, Latin script (Latn), sixth English
variant produced here. English-variant rule: a shared core plus a
documented delta per variant, never an invented difference. Shared
core reused from en_GB/en_US/en_CA/en_AU/en_NZ: mistakes 26-50 (core
grammar), general phrases, and the preposition set, with Irish
spelling and places in examples. Irish delta on top: mistakes 1-25
(spelling colour/favourite/centre/organise/travelled/grey; programme
for an event schedule but program for computing; vocabulary mam,
holiday, press for the household cupboard, hot press, grand meaning
fine, messages meaning shopping, bold meaning naughty of a child,
jumper, trousers, lift, footpath; after + gerund for recent
completion with the standard present perfect also correct; ye as
informal plural you; have got, at the weekend, present perfect with
yet, in hospital without the article, licence noun and practise
verb), Irish phrases (how are you keeping, thanks a million, no
bother, return ticket, keep left, queue, changing rooms, chemist,
wrap up warm, fortnight, mind yourself, and the informal it will be
grand, fair play to you and grand thanks with register limits), and
preposition notes (at the weekend, in hospital, towards). Later
variant en_ZA reuses the shared core and replaces this delta with its
own documented one; it is not produced yet, so its exact overlap is
UNKNOWN.

Fields: id (ENIE-MIS/PHR/PREP-NNN), section, lang=en_IE, script=Latn,
register (neutral/formal/informal), ar_meaning, en_meaning,
example_en_ie, example_ar, note_ar, native_reviewed=false,
proprietary_safe=true, source=original_authored_v1. Mistakes add
wrong_en_ie, correct_en_ie, error_type (ie_* delta, core_* shared).
Phrases add phrase_en_ie, category. Prepositions add
preposition_en_ie and governed_case carrying construction type
(preposition_simple / preposition_compound) because English governs no
nominal case; the delta is declared, not an invented case.

Non-Irish spellings/vocabulary appear only in wrong_en_ie, where they
are the error taught; QA bans a documented intruder list from every
other English field, with a negative test and Irish innocent forms.
"""
CARD = """# بطاقة دلتا en_IE \u2014 الإنجليزية الأيرلندية (muse-agent3)

- التعريف: إنجليزية أيرلندية قياسية مكتوبة، خط لاتيني، سادس متغير
  إنجليزي ينتج هنا. القاعدة: نواة مشتركة ودلتا موثقة لكل متغير،
  والمشترك مصرّح لا مخترع. صفر مدفوع في الإنتاج والفحص.
- النواة المشتركة المعاد استعمالها من المتغيرات السابقة: أخطاء
  القواعد العامة الخمسة والعشرون الأخيرة، والعبارات العامة، وحروف
  الجر الأساسية، مع إملاء وأماكن أيرلندية في أمثلتها.
- الدلتا الأيرلندية: إملاء اللون والمفضل والوسط والتنظيم وماضي
  السفر والرمادي بالصورة البريطانية، وجدول الفعاليات بالصورة
  الأطول وبرنامج الحاسوب بالقصيرة، ومفردات الأم بصورتها الشائعة
  والإجازة والخزانة المدمجة وخزانة التجفيف الدافئة وصفة التمام
  والتسوق اليومي وصفة المشاغبة للطفل والكنزة والبنطلون والمصعد
  ورصيف المشاة، وتركيب الإتمام القريب بحرف البعد وفعل الاستمرار
  مع صحة زمن الإتمام القياسي أيضاً، وضمير المخاطبين الجمع العامي
  بحدوده الودية، وصيغة الملكية بالفعل المساعد، وعطلة نهاية
  الأسبوع بحرف الوقت، وزمن الإتمام مع حتى الآن، والمريض بلا أداة
  تعريف غالباً، والرخصة اسماً وفعل التدرب بنهايتين مختلفتين،
  وعبارات كيف حالك والشكر الجزيل الودي ولا مشكلة واعتن بنفسك
  والطمأنة والمدح العادل وجواب التمام بحدود سجلها الودي.
- ليست نسخة بريطانية ولا نيوزيلندية: الخزانة وخزانة التجفيف وصفة
  التمام والتسوق وصفة المشاغبة وتركيب الإتمام القريب وضمير الجمع
  العامي دلتا أيرلندية موثقة، وعاميات المتغيرات السابقة لا تدرّس
  هنا.
- ما سيتغير في المتغير اللاحق: الإملاء والمفردات المحلية وأداة
  المستشفى وعاميات البلد، بدلتا موثقة فوق النواة نفسها. المتغير
  اللاحق غير منتج بعد، فتقاطعه الدقيق مع هذه النواة UNKNOWN حتى
  إنتاجه وفحص أمل.
- سجلات التفضيل الأيرلندي تصرّح في ملاحظتها أن الصورة الأخرى
  مفهومة في أيرلندا، ولا تدّعي أنها خطأ في الإنجليزية كلها.
- الإملاء الدخيل يظهر فقط في حقل الصورة الخاطئة حيث هو الخطأ
  المدرّس، وQA يمنع قائمة دخيلة موثقة من كل الحقول الصحيحة
  والأمثلة والعبارات وحروف الجر والمعاني.
- register: العبارات محايدة غالباً، ورسمية عند التحية في مكتب،
  وغير رسمية في الشكر الجزيل الودي ولا مشكلة واعتن بنفسك
  والطمأنة والمدح وجواب التمام وارتداء الدافئ.
- حدود UNKNOWN: لا مراجعة ناطق أصلي، اللهجات المنطوقة داخل
  أيرلندا غير مغطاة (قياسية مكتوبة فقط)، الشيوع حكم تحريري بلا
  إحصاء، اعتماد المخطط والدلتا معلق عند أمل.
"""
ERRORS = """# ملف أخطاء en_IE المتراكم (muse-agent3)

## ENIE-ERR-001 \u2014 التفضيل الأيرلندي ليس خطأً في الإنجليزية كلها
- اللغة: en_IE. الوصف: سجلات التنظيم وتركيب الإتمام القريب وصفة
  التمام والتسوق وصفة المشاغبة وعطلة نهاية الأسبوع وزمن الإتمام
  وصيغة الملكية تدرّس الصورة الأيرلندية القياسية أو المفضلة،
  والصورة الأخرى في حقل الخطأ مفهومة في أيرلندا وليست خطأ نحوياً
  عاماً، وزمن الإتمام القياسي صحيح في أيرلندا أيضاً. صرّحت
  الملاحظات بذلك بدل ادعاء خطأ مطلق.
- الدليل الحرفي: ملاحظات تلك السجلات تقول إن الصورة الأخرى
  مفهومة أو صحيحة أيضاً وليست المدرّسة هنا.
- التصنيف: دلتا متغيرات.
- الحل الدائم: كل سجل تفضيل يصرّح بحدوده في ملاحظته، والدلتا
  موثقة في المخطط والبطاقة فوق نواة مشتركة مصرّحة.
- حكم أمل:

## ENIE-ERR-002 \u2014 معان محلية ملتبسة وحدود العاميات
- اللغة: en_IE. الوصف: الخزانة المدمجة وخزانة التجفيف وصفة التمام
  والتسوق اليومي وصفة مشاغبة الطفل معان أيرلندية محلية تختلف عن
  المعاني الأشيع في أماكن أخرى، فوثق الفرق في ملاحظاتها حتى لا
  يفهم المتعلم الصحافة أو العظمة أو الرسائل أو الشجاعة. وضمير
  المخاطبين الجمع العامي وعبارات الطمأنة والمدح وجواب التمام ودية
  منطوقة لا رسمية مكتوبة، فوسمت غير رسمية ووثق حدها.
- الدليل الحرفي: سجلات الخزانة وخزانة التجفيف والتمام والتسوق
  والمشاغبة وضمير الجمع وعبارات الطمأنة والمدح وملاحظاتها.
- التصنيف: دلتا متغيرات.
- الحل الدائم: توثيق حد السجل والبلد والمعنى في الملاحظة
  والبطاقة، ولا تعليم عامية بلا حدودها.
- حكم أمل:

## ENIE-ERR-003 \u2014 الإملاء الدخيل في حقل الخطأ فقط
- اللغة: en_IE. الوصف: الإملاء والمفردات الأمريكية والنيوزيلندية
  والأسترالية الدخيلة تظهر عمداً في حقل الصورة الخاطئة لأنها الخطأ
  المدرّس، وتسربها إلى أي حقل صحيح أو مثال أو عبارة أو حرف جر أو
  معنى خطأ QA بقائمة موثقة.
- الدليل الحرفي: قائمة الدخيل في QA واختبارها السلبي وصفر إصابات
  على الصور الأيرلندية البريئة.
- التصنيف: QA.
- الحل الدائم: فحص آلي للإملاء الدخيل في كل الحقول عدا حقل
  الخطأ، مع اختبار سلبي وبراءة موثقة.
- حكم أمل:

## ENIE-ERR-004 \u2014 مستبعدات بالفلتر من التصميم
- اللغة: en_IE. الوصف: عبارات التمني بالحظ والتحيات والوداعات
  ذات الجذر المحظور الشفاف استبعدت من التصميم قبل التأليف،
  واستعملت بدائل نظيفة مثل أطيب التمنيات واعتن بنفسك.
- الدليل الحرفي: لا سجل في المئة والخمسين يحمل جذراً محظوراً،
  وQA يثبت ذلك مع اختبار سلبي حرفي.
- التصنيف: فلتر.
- الحل الدائم: استبعاد تصميمي موثق وQA مع اختبار سلبي حرفي.
  الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## ENIE-ERR-005 \u2014 مراجعة مستقلة ثانية كاملة
- اللغة: en_IE. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها: 147 بلا خطأ مؤكد و3 أخطاء مؤكدة: ملاحظة رخصة القيادة
  معكوسة الحرفين، وترجمة مثال حرف الاتجاه لا تطابق فاعله المؤنث،
  ووسم سجل صفة التمام محايداً خلافاً لعبارتيه الوديتين. صحح الكل
  في الباني لا في المخرجات، وطبقت ملاحظات دقة منه: وسم عاميات
  الأم وتركيب الإتمام والتسوق والمشاغبة وتحية الحال غير رسمية
  اتساقاً، وتقييد نفي المعنى الآخر بالسياق، وتوسيع معنى الخزانة
  والتسوق، وبيان معنى صيغة الملكية، وتنقية معنيين عربيين. بقي
  وسما الخزانة وخزانة التجفيف محايدين لأنهما مصطلحا بيت قياسيان،
  وغلبة لافتات الصيدلية وشيوع غرف القياس مشكوك فيهما عنده لا
  مؤكدين فبقيت ملاحظتاهما متحفظتين. ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: سجلات رخصة القيادة وصفة التمام وحرف الاتجاه،
  وبقية السجلات نظيفة عنده والفلاتر نظيفة بعد الإصلاح.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، وفحص أمثلة
  النواة المعاد استعمالها مدينة مدينة حتى لا تتسرب بقايا متغير
  سابق، واتساق وسم السجل بين قسمي الأخطاء والعبارات.
- حكم أمل:
"""
REPORT_TMPL = """# تقرير لغة en_IE \u2014 {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد اللغات
  السابقة (أخطاء 50، عبارات 60، حروف جر 40) بانتظار اعتماد أمل،
  بالإنجليزية الأيرلندية القياسية وحدها. قاعدة المتغيرات: نواة
  مشتركة ودلتا موثقة. النواة المعاد استعمالها من المتغيرات
  السابقة: أخطاء القواعد العامة والعبارات العامة وحروف الجر
  الأساسية. الدلتا الأيرلندية: الإملاء والمفردات المحلية وتركيب
  الإتمام القريب والعاميات بحدود سجلها والمريض بلا أداة. المتغير
  اللاحق غير منتج بعد فتقاطعه الدقيق UNKNOWN. صفر مدفوع.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. المستبعدات التصميمية
  موثقة في ERRORS.md. الاختبار السلبي والبراءة في QA، ومنه فحص
  الإملاء الدخيل في الحقول الصحيحة.
- كل سجل: معنى عربي وإنجليزي ومثال أيرلندي أصلي وترجمته
  العربية وملاحظة، native_reviewed=false وproprietary_safe=true.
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


def base(rid, section, register, ar, en, ex, ex_ar, note):
    return {"id": rid, "section": section, "lang": "en_IE",
            "script": "Latn", "register": register, "ar_meaning": ar,
            "en_meaning": en, "example_en_ie": ex, "example_ar": ex_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in \
            enumerate(MISTAKES, 1):
        reg = "informal" if etype in ("ie_ye_plural", "ie_vocabulary_grand",
                            "ie_vocabulary_mam", "ie_after_gerund",
                            "ie_vocabulary_messages",
                            "ie_vocabulary_bold") else "neutral"
        recs.append({**base(f"ENIE-MIS-{i:03d}", "mistakes", reg,
                            ar, en, ex, ex_ar, note),
                     "wrong_en_ie": wrong, "correct_en_ie": correct,
                     "error_type": etype})
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in \
            enumerate(PHRASES, 1):
        recs.append({**base(f"ENIE-PHR-{i:03d}", "phrases", reg,
                            ar, en, ex, ex_ar, note),
                     "phrase_en_ie": phrase, "category": cat})
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in \
            enumerate(PREPOSITIONS, 1):
        recs.append({**base(f"ENIE-PREP-{i:03d}", "prepositions",
                            "neutral", ar, en, ex, ex_ar, note),
                     "preposition_en_ie": form, "governed_case": constr})
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and \
        len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_en_ie.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "en_IE"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "en_IE",
                   "language_name": "Irish English",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_en_ie.py").write_bytes(builder_src)
        (folder / "qa_en_ie.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-en_IE.md").write_text(
            CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_en_ie.py", "qa_en_ie.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-en_IE.md",
                     "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/en_IE: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
