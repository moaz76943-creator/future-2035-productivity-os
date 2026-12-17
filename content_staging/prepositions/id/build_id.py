#!/usr/bin/env python3
"""Builder for id (Indonesian) mistakes/phrases/prepositions, schema v1.

Original authored content (proprietary_safe=true), native_reviewed=false.
Keeps muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af counts
(50/60/40), awaiting Amal's approval; not claimed to be her schema.
Standard Indonesian (Bahasa Indonesia) only, Latin script (Latn).
Indonesian is not Malay: kereta is a train (car is mobil), percuma
means futile (free of charge is gratis), pejabat is an official
(office is kantor), kursi is a chair, sendok is a spoon, jadwal is a
schedule, bisa is can (ability) while boleh is may (permission).
Negation: tidak before verbs/adjectives, bukan before nouns, belum
for not yet, jangan for prohibition. Aspect: sudah already, sedang
in progress, akan future, pernah ever, masih still. The meN- prefix
assimilates (memukul, menulis, membaca, mengambil, mengirim,
menyapu, memasak, mengunjungi); ber- forms intransitives and
activities (belajar, bekerja, bermain); ter- marks accidental or
superlative (terjatuh, terbesar); di- marks the passive (dibaca),
while a pronoun agent takes no di- (buku ini saya baca). Suffixes
-kan (causative/benefactive, membersihkan, membelikan) and -i
(locative/repetitive, mengunjungi) are not interchangeable.
Classifiers: seorang for people, seekor for animals, sebuah for
things; reduplication marks plurality but drops after numerals
(tiga buku). Adjectives follow nouns (rumah besar), possessors
follow the possessed (buku saya), demonstratives follow nouns
(buku ini). kami excludes the listener, kita includes them; dia is
gender-neutral; Anda is the formal you, saya the neutral I.
Prepositions govern no nominal case, so governed_case carries the
construction type (preposition_simple / preposition_compound),
declared here rather than inventing case government. The common
greeting built on the selamat root is excluded by design under the
filter; Halo and Apa kabar are used instead. Run from anywhere:
python3 build_id.py regenerates all three id deliveries.
"""
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGING = HERE.parents[1]
SECTIONS = ("mistakes", "phrases", "prepositions")

# mistakes: (wrong, correct, error_type, ar, en, example, example_ar, note)
MISTAKES = [
 ("Saya tidak guru.", "Saya bukan guru.", "bukan_before_noun",
  "أنا لست معلماً", "I am not a teacher.",
  "Saya bukan guru, saya seorang pelajar.",
  "أنا لست معلماً، أنا طالب.",
  "نفي الاسم بأداة خاصة، ونفي الفعل والصفة بأداة أخرى."),
 ("Saya bukan lelah.", "Saya tidak lelah.", "tidak_before_adjective",
  "أنا لست متعباً", "I am not tired.",
  "Saya tidak lelah, saya masih bisa bekerja.",
  "أنا لست متعباً، ما زلت أستطيع العمل.",
  "الصفة تنفى بأداة نفي الفعل لا بأداة نفي الاسم."),
 ("Saya tidak selesai.", "Saya belum selesai.", "belum_not_yet",
  "لم أنته بعد", "I have not finished yet.",
  "Saya belum selesai, tunggu sebentar lagi.",
  "لم أنته بعد، انتظر قليلاً.",
  "أداة لم بعد تفيد أن الفعل متوقع ولم يقع، لا النفي المطلق."),
 ("Saya makan sudah.", "Saya sudah makan.", "sudah_before_verb",
  "لقد أكلت", "I have already eaten.",
  "Saya sudah makan pagi ini di rumah.",
  "لقد أكلت هذا الصباح في البيت.",
  "أداة الإتمام تأتي قبل الفعل لا بعده."),
 ("Saya pergi akan besok.", "Saya akan pergi besok.", "akan_before_verb",
  "سأذهب غداً", "I will go tomorrow.",
  "Saya akan pergi ke pasar besok pagi.",
  "سأذهب إلى السوق غداً صباحاً.",
  "أداة المستقبل تأتي قبل الفعل مباشرة."),
 ("Saya membaca sedang.", "Saya sedang membaca.", "sedang_before_verb",
  "أنا أقرأ الآن", "I am reading now.",
  "Saya sedang membaca buku di kamar.",
  "أنا أقرأ كتاباً في الغرفة الآن.",
  "أداة الاستمرار تأتي قبل الفعل لا بعده."),
 ("Saya pernah tidak ke Jakarta.", "Saya belum pernah ke Jakarta.",
  "belum_pernah_never",
  "لم أذهب إلى جاكرتا قط", "I have never been to Jakarta.",
  "Saya belum pernah ke Jakarta, tetapi saya ingin ke sana.",
  "لم أذهب إلى جاكرتا قط، لكني أريد الذهاب إلى هناك.",
  "نفي التجربة السابقة بتركيب لم بعد مع أداة التجربة."),
 ("Saya mempukul bola.", "Saya memukul bola.", "men_prefix_p_drops",
  "أضرب الكرة", "I hit the ball.",
  "Dia memukul bola dengan kuat.",
  "هو يضرب الكرة بقوة.",
  "حرف أول الفعل يسقط مع بادئة الفاعل في أفعال كثيرة."),
 ("Saya menlis surat.", "Saya menulis surat.", "men_prefix_t_drops",
  "أكتب رسالة", "I write a letter.",
  "Saya menulis surat untuk teman saya.",
  "أكتب رسالة لصديقي.",
  "حرف أول فعل الكتابة يسقط وتظهر صورة أنفية خاصة."),
 ("Saya memaca buku.", "Saya membaca buku.", "men_prefix_b_kept",
  "أقرأ كتاباً", "I read a book.",
  "Dia membaca buku setiap malam.",
  "هو يقرأ كتاباً كل ليلة.",
  "بعض الحروف الأولى تبقى مع بادئة الفاعل ولا تسقط."),
 ("Saya menambil tas.", "Saya mengambil tas.", "men_prefix_vowel",
  "آخذ الحقيبة", "I take the bag.",
  "Saya mengambil tas dari meja.",
  "آخذ الحقيبة من الطاولة.",
  "قبل حرف العلة تأخذ بادئة الفاعل صورة أخرى."),
 ("Saya mengkirim surat.", "Saya mengirim surat.", "men_prefix_k_drops",
  "أرسل رسالة", "I send a letter.",
  "Kami mengirim surat itu kemarin.",
  "أرسلنا تلك الرسالة أمس.",
  "حرف أول فعل الإرسال يسقط مع بادئة الفاعل."),
 ("Saya mensapu lantai.", "Saya menyapu lantai.", "men_prefix_s",
  "أكنس الأرضية", "I sweep the floor.",
  "Dia menyapu lantai dapur setiap pagi.",
  "هو يكنس أرضية المطبخ كل صباح.",
  "حرف أول فعل الكنس يتحول إلى صوت أنفي خاص."),
 ("Saya memmasak nasi.", "Saya memasak nasi.", "men_prefix_m",
  "أطبخ الأرز", "I cook rice.",
  "Ibu memasak nasi dan sayur.",
  "الأم تطبخ الأرز والخضار.",
  "لا يتضاعف الحرف الأنفي مع بادئة الفاعل."),
 ("Saya ajar bahasa Indonesia.", "Saya belajar bahasa Indonesia.",
  "ber_belajar",
  "أتعلم اللغة الإندونيسية", "I study Indonesian.",
  "Saya belajar bahasa Indonesia setiap hari.",
  "أتعلم اللغة الإندونيسية كل يوم.",
  "فعل التعليم ببادئة الفاعل، وفعل التعلم ببادئة النشاط."),
 ("Dia kerja di kantor.", "Dia bekerja di kantor.", "ber_bekerja_formal",
  "هو يعمل في المكتب", "He works at the office.",
  "Ayah bekerja di kantor dekat rumah.",
  "الأب يعمل في مكتب قرب البيت.",
  "الصيغة القياسية الكاملة بالبادئة، وحذفها عامي."),
 ("Anak itu main bola.", "Anak itu bermain bola.", "ber_bermain_formal",
  "ذلك الطفل يلعب بالكرة", "That child plays ball.",
  "Anak-anak bermain bola di lapangan.",
  "الأطفال يلعبون بالكرة في الملعب.",
  "فعل اللعب القياسي بالبادئة، والجذر وحده عامي."),
 ("Gunung itu paling terbesar.", "Gunung itu terbesar.",
  "ter_superlative_no_double",
  "ذلك الجبل هو الأكبر", "That mountain is the biggest.",
  "Gunung itu terbesar di daerah ini.",
  "ذلك الجبل هو الأكبر في هذه المنطقة.",
  "صيغة التفضيل القصوى لا تجمع بين أداتين."),
 ("Saya dijatuh dari sepeda.", "Saya terjatuh dari sepeda.",
  "ter_accidental",
  "سقطت من الدراجة", "I fell off the bicycle.",
  "Dia terjatuh dari sepeda kemarin.",
  "سقط من الدراجة أمس.",
  "بادئة الحدوث غير المقصود للسقوط، لا بادئة المبني للمجهول."),
 ("Buku itu baca oleh guru.", "Buku itu dibaca oleh guru.",
  "di_passive",
  "ذلك الكتاب قرأه المعلم", "That book was read by the teacher.",
  "Buku itu dibaca oleh banyak pelajar.",
  "ذلك الكتاب يقرؤه طلاب كثيرون.",
  "المبني للمجهول ببادئة خاصة قبل الفعل."),
 ("Buku ini dibaca saya kemarin.", "Buku ini saya baca kemarin.",
  "pronoun_agent_passive",
  "قرأت هذا الكتاب أمس", "I read this book yesterday.",
  "Surat ini saya tulis tadi pagi.",
  "كتبت هذه الرسالة هذا الصباح.",
  "إذا كان الفاعل ضميراً قدم على الفعل بلا بادئة مجهول."),
 ("Saya membersih kamar.", "Saya membersihkan kamar.", "kan_causative",
  "أنظف الغرفة", "I clean the room.",
  "Kami membersihkan kamar setiap minggu.",
  "ننظف الغرفة كل أسبوع.",
  "لاحقة التعدية لازمة مع فعل التنظيف."),
 ("Saya mengunjung teman.", "Saya mengunjungi teman.", "i_locative",
  "أزور صديقاً", "I visit a friend.",
  "Dia mengunjungi teman di rumah sakit.",
  "هو يزور صديقاً في المستشفى.",
  "لاحقة المكان لازمة مع فعل الزيارة."),
 ("Dia membeli saya buku.", "Dia membelikan saya buku.",
  "kan_benefactive",
  "هو يشتري لي كتاباً", "He buys me a book.",
  "Ayah membelikan saya buku baru.",
  "الأب يشتري لي كتاباً جديداً.",
  "لاحقة المنفعة تبين أن الشراء لشخص آخر."),
 ("Dia memperbaik sepeda.", "Dia memperbaiki sepeda.", "memper_kan",
  "هو يصلح الدراجة", "He repairs the bicycle.",
  "Dia memperbaiki sepeda yang rusak.",
  "هو يصلح الدراجة المعطلة.",
  "فعل الإصلاح ببادئة مركبة ولاحقة معاً."),
 ("Saya menghabiskan uang.", "Saya kehabisan uang.", "ke_an_involuntary",
  "نفد مالي", "I ran out of money.",
  "Saya kehabisan uang di pasar.",
  "نفد مالي في السوق.",
  "صيغة النفاد غير المقصود تختلف عن صيغة الإنفاق المقصود."),
 ("Ini pembelajaran bahasa Indonesia.",
  "Ini pelajaran bahasa Indonesia.", "pelajaran_vs_pembelajaran",
  "هذا درس في اللغة الإندونيسية", "This is an Indonesian lesson.",
  "Pelajaran hari ini mudah sekali.",
  "درس اليوم سهل جداً.",
  "اسم الدرس غير اسم عملية التعلم."),
 ("Perjalan itu jauh.", "Perjalanan itu jauh.", "per_an_noun",
  "تلك الرحلة بعيدة", "That trip is far.",
  "Perjalanan ke kota itu lama.",
  "الرحلة إلى تلك المدينة طويلة.",
  "اسم الرحلة ببادئة ولاحقة معاً."),
 ("Saya punya tiga buku-buku.", "Saya punya tiga buku.",
  "no_reduplication_after_numeral",
  "عندي ثلاثة كتب", "I have three books.",
  "Dia membeli dua buku di toko.",
  "هو يشتري كتابين في المتجر.",
  "التكرار للجمع يسقط بعد العدد."),
 ("Saya melihat satu kucing ekor.", "Saya melihat seekor kucing.",
  "classifier_ekor",
  "أرى قطة", "I see a cat.",
  "Seekor kucing tidur di bawah meja.",
  "قطة تنام تحت الطاولة.",
  "مصنف الحيوان يسبق الاسم ويلتصق به العدد."),
 ("Dia sebuah guru.", "Dia seorang guru.", "classifier_orang",
  "هو معلم", "He is a teacher.",
  "Seorang guru mengajar di kelas itu.",
  "معلم يدرس في ذلك الفصل.",
  "مصنف الأشخاص غير مصنف الأشياء."),
 ("Saya tinggal di besar rumah.", "Saya tinggal di rumah besar.",
  "adjective_after_noun",
  "أسكن في بيت كبير", "I live in a big house.",
  "Rumah besar itu dekat sungai.",
  "ذلك البيت الكبير قرب النهر.",
  "الصفة تأتي بعد الاسم لا قبله."),
 ("Saya buku ada di meja.", "Buku saya ada di meja.",
  "possessor_after_possessed",
  "كتابي على الطاولة", "My book is on the table.",
  "Tas saya ada di kursi.",
  "حقيبتي على الكرسي.",
  "المالك يأتي بعد المملوك."),
 ("Ini buku besar sekali.", "Buku ini besar sekali.",
  "demonstrative_after_noun",
  "هذا الكتاب كبير جداً", "This book is very big.",
  "Kota ini bersih dan tenang.",
  "هذه المدينة نظيفة وهادئة.",
  "اسم الإشارة بعد الاسم، وتقديمه يغير المعنى."),
 ("Orang tinggal yang di sini guru.",
  "Orang yang tinggal di sini guru.", "yang_relative",
  "الشخص الذي يسكن هنا معلم", "The person who lives here is a teacher.",
  "Buku yang saya baca menarik.",
  "الكتاب الذي أقرؤه مثير للاهتمام.",
  "أداة الصلة تأتي بعد الاسم الموصوف مباشرة."),
 ("Di meja adalah buku.", "Di meja ada buku.", "ada_existential",
  "على الطاولة كتاب", "There is a book on the table.",
  "Di kamar ada dua kursi.",
  "في الغرفة كرسيان.",
  "أداة الوجود للخبر عن وجود شيء في مكان."),
 ("Dia adalah lelah.", "Dia lelah.", "no_copula_adjective",
  "هو متعب", "He is tired.",
  "Dia lelah setelah bekerja.",
  "هو متعب بعد العمل.",
  "لا فعل كون قبل الصفة في الإندونيسية."),
 ("Rumah ini lebih sangat besar.", "Rumah ini sangat besar.",
  "sangat_no_lebih",
  "هذا البيت كبير جداً", "This house is very big.",
  "Kota itu sangat jauh dari sini.",
  "تلك المدينة بعيدة جداً من هنا.",
  "أداة الشدة لا تجمع مع أداة المقارنة."),
 ("Dia paling lebih tinggi.", "Dia paling tinggi.",
  "paling_no_lebih",
  "هو الأطول", "He is the tallest.",
  "Dia paling tinggi di kelas.",
  "هو الأطول في الفصل.",
  "صيغة القمة بأداة واحدة لا أداتين."),
 ("Kamu pergi apa?", "Kamu pergi ke mana?", "ke_mana_question",
  "إلى أين تذهب؟", "Where are you going?",
  "Kamu pergi ke mana pagi ini?",
  "إلى أين تذهب هذا الصباح؟",
  "سؤال الاتجاه بأداة خاصة لا بأداة الاستفهام العامة."),
 ("Kapan kamu tinggal?", "Di mana kamu tinggal?", "di_mana_question",
  "أين تسكن؟", "Where do you live?",
  "Di mana kamu tinggal sekarang?",
  "أين تسكن الآن؟",
  "أداة الزمان غير أداة المكان."),
 ("Berapa banyak harga buku ini?", "Berapa harga buku ini?",
  "berapa_price",
  "كم سعر هذا الكتاب؟", "How much is this book?",
  "Berapa harga tas itu?",
  "كم سعر تلك الحقيبة؟",
  "سؤال السعر بأداة العدد وحدها."),
 ("Saya pergi di sekolah.", "Saya pergi ke sekolah.", "ke_direction",
  "أذهب إلى المدرسة", "I go to school.",
  "Anak itu pergi ke sekolah pagi-pagi.",
  "ذلك الطفل يذهب إلى المدرسة باكراً.",
  "حرف الاتجاه للذهاب، وحرف المكان للثبات."),
 ("Saya memberi buku di dia.", "Saya memberikan buku kepada dia.",
  "kepada_person",
  "أعطي الكتاب له", "I give the book to him.",
  "Dia memberikan surat kepada guru.",
  "هو يعطي الرسالة للمعلم.",
  "العطاء لشخص بحرف خاص لا بحرف المكان."),
 ("Saya pergi dan teman.", "Saya pergi dengan teman.", "dengan_accompaniment",
  "أذهب مع صديق", "I go with a friend.",
  "Dia makan dengan keluarga.",
  "هو يأكل مع الأسرة.",
  "المصاحبة بحرف المعية لا بحرف العطف."),
 ("Kami pergi bersama, kamu juga ikut.",
  "Kita pergi bersama, kamu juga ikut.", "kita_inclusive",
  "نذهب معاً وأنت معنا", "We go together, you included.",
  "Kita belajar bersama hari ini.",
  "نتعلم معاً اليوم.",
  "ضمير نحن الشامل للمخاطب غير الضمير المستثني له."),
 ("Saya hidup di Jakarta.", "Saya tinggal di Jakarta.", "tinggal_not_hidup",
  "أسكن في جاكرتا", "I live in Jakarta.",
  "Dia tinggal di kota kecil.",
  "هو يسكن في مدينة صغيرة.",
  "فعل السكن غير فعل الحياة."),
 ("Saya tahu dia dengan baik.", "Saya kenal dia dengan baik.",
  "kenal_person",
  "أعرفه جيداً", "I know him well.",
  "Saya kenal guru itu.",
  "أعرف ذلك المعلم.",
  "معرفة الأشخاص بفعل، ومعرفة الحقائق بفعل آخر."),
 ("Saya naik kereta ke kantor.", "Saya naik mobil ke kantor.",
  "kereta_train_not_car",
  "أركب السيارة إلى المكتب", "I take a car to the office.",
  "Dia naik mobil ke pasar.",
  "هو يركب السيارة إلى السوق.",
  "الكلمة المشابهة للملايوية تعني القطار هنا، والسيارة كلمة أخرى."),
 ("Tiket ini percuma.", "Tiket ini gratis.", "gratis_not_percuma",
  "هذه التذكرة مجانية", "This ticket is free.",
  "Air minum di sini gratis.",
  "ماء الشرب هنا مجاني.",
  "الكلمة المشابهة للملايوية تعني العبث هنا، والمجاني كلمة أخرى."),
]

# phrases: (phrase, category, register, ar, en, example, example_ar, note)
PHRASES = [
 ("Halo!", "greeting", "neutral", "مرحباً", "Hello!",
  "Halo, apa kabar hari ini?", "مرحباً، كيف حالك اليوم؟",
  "تحية عامة آمنة في كل وقت."),
 ("Apa kabar?", "greeting", "neutral", "كيف حالك؟", "How are you?",
  "Apa kabar, teman lama?", "كيف حالك يا صديقي القديم؟",
  "سؤال الحال الشائع بعد التحية."),
 ("Kabar baik.", "greeting", "neutral", "أنا بخير", "I am fine.",
  "Kabar baik, terima kasih.", "أنا بخير، شكراً.",
  "جواب قصير عن سؤال الحال."),
 ("Sampai jumpa.", "farewell", "neutral", "إلى اللقاء", "See you later.",
  "Sampai jumpa besok pagi.", "إلى اللقاء غداً صباحاً.",
  "وداع عام بلا تحديد زمني."),
 ("Perkenalkan, nama saya Saleem.", "introduction", "formal",
  "اسمح لي أن أقدم نفسي، اسمي سليم",
  "Let me introduce myself, my name is Saleem.",
  "Perkenalkan, nama saya Saleem, saya dari Amman.",
  "اسمح لي أن أقدم نفسي، اسمي سليم وأنا من عمان.",
  "صيغة التعريف الرسمية بالنفس."),
 ("Senang bertemu dengan Anda.", "introduction", "formal",
  "سعيد بلقائك", "Nice to meet you.",
  "Senang bertemu dengan Anda hari ini.",
  "سعيد بلقائك اليوم.",
  "ضمير المخاطب الرسمي في اللقاء الأول."),
 ("Dari mana asal Anda?", "introduction", "formal",
  "من أين أنت؟", "Where are you from?",
  "Dari mana asal Anda, dan di mana Anda tinggal?",
  "من أين أنت، وأين تسكن؟",
  "سؤال الأصل بصيغة رسمية."),
 ("Saya berasal dari Amman.", "introduction", "neutral",
  "أنا من عمان", "I come from Amman.",
  "Saya berasal dari Amman dan tinggal di sana.",
  "أنا من عمان وأسكن هناك.",
  "فعل الأصل ببادئة خاصة."),
 ("Apa pekerjaan Anda?", "introduction", "formal",
  "ما عملك؟", "What is your job?",
  "Apa pekerjaan Anda sekarang?", "ما عملك الآن؟",
  "سؤال المهنة بصيغة رسمية."),
 ("Terima kasih banyak.", "thanks", "neutral", "شكراً جزيلاً",
  "Thank you very much.",
  "Terima kasih banyak atas bantuan Anda.",
  "شكراً جزيلاً على مساعدتك.",
  "شكر مضاعف بأداة الكثرة."),
 ("Sama-sama.", "thanks", "neutral", "عفواً", "You are welcome.",
  "Sama-sama, senang bisa membantu.",
  "عفواً، سعيد أني استطعت المساعدة.",
  "رد الشكر بالتكرار."),
 ("Maaf.", "apology", "neutral", "آسف", "Sorry.",
  "Maaf, saya datang terlambat.", "آسف، جئت متأخراً.",
  "اعتذار قصير عام."),
 ("Permisi.", "politeness", "neutral", "عفواً، اسمح لي", "Excuse me.",
  "Permisi, boleh saya lewat?", "عفواً، هل أستطيع المرور؟",
  "طلب الإذن بالمرور أو الكلام."),
 ("Tolong.", "politeness", "neutral", "من فضلك", "Please.",
  "Tolong buka pintu itu.", "من فضلك افتح ذلك الباب.",
  "أداة الطلب المهذب قبل الفعل."),
 ("Silakan masuk.", "politeness", "neutral", "تفضل بالدخول",
  "Please come in.",
  "Silakan masuk dan duduk di sini.",
  "تفضل بالدخول والجلوس هنا.",
  "دعوة مهذبة بالدخول."),
 ("Silakan duduk.", "politeness", "neutral", "تفضل بالجلوس",
  "Please sit down.",
  "Silakan duduk, saya ambilkan air.",
  "تفضل بالجلوس، سأحضر لك ماء.",
  "دعوة مهذبة بالجلوس."),
 ("Apa ini?", "question", "neutral", "ما هذا؟", "What is this?",
  "Apa ini di atas meja?", "ما هذا على الطاولة؟",
  "سؤال عن شيء قريب."),
 ("Di mana toilet?", "question", "neutral", "أين الحمام؟",
  "Where is the toilet?",
  "Di mana toilet di gedung ini?", "أين الحمام في هذا المبنى؟",
  "سؤال المكان بأداته."),
 ("Berapa harganya?", "shopping", "neutral", "كم سعره؟",
  "How much is it?",
  "Berapa harga tas ini?", "كم سعر هذه الحقيبة؟",
  "لاحقة الملكية تعود على الشيء."),
 ("Terlalu mahal.", "shopping", "neutral", "غالي جداً", "Too expensive.",
  "Harga itu terlalu mahal untuk saya.",
  "ذلك السعر غالي جداً علي.",
  "أداة الإفراط قبل الصفة."),
 ("Boleh kurang?", "shopping", "neutral", "هل يمكن تخفيض السعر؟",
  "Can you lower the price?",
  "Boleh kurang sedikit saja?", "هل يمكن تخفيضه قليلاً فقط؟",
  "طلب التخفيض بأداة الإذن."),
 ("Saya mau ini.", "shopping", "neutral", "أريد هذا", "I want this.",
  "Saya mau ini, tolong bungkus.", "أريد هذا، من فضلك لفه.",
  "إرادة شراء شيء قريب."),
 ("Saya tidak mengerti.", "language", "neutral", "لا أفهم",
  "I do not understand.",
  "Maaf, saya tidak mengerti pertanyaan itu.",
  "آسف، لا أفهم ذلك السؤال.",
  "فعل الفهم ببادئة الفاعل."),
 ("Tolong ulangi.", "language", "neutral", "من فضلك كرر",
  "Please repeat.",
  "Tolong ulangi sekali lagi.", "من فضلك كرر مرة أخرى.",
  "طلب التكرار مهذباً."),
 ("Tolong bicara lebih pelan.", "language", "neutral",
  "من فضلك تكلم ببطء أكثر", "Please speak more slowly.",
  "Tolong bicara lebih pelan, saya masih belajar.",
  "من فضلك تكلم ببطء أكثر، ما زلت أتعلم.",
  "المقارنة بأداة الزيادة."),
 ("Apa artinya?", "language", "neutral", "ما معناه؟",
  "What does it mean?",
  "Kata ini apa artinya?", "ما معنى هذه الكلمة؟",
  "سؤال المعنى بلاحقة الملكية."),
 ("Saya belajar bahasa Indonesia.", "language", "neutral",
  "أتعلم اللغة الإندونيسية", "I study Indonesian.",
  "Saya belajar bahasa Indonesia setiap minggu.",
  "أتعلم اللغة الإندونيسية كل أسبوع.",
  "فعل التعلم ببادئته."),
 ("Saya bisa sedikit.", "language", "neutral", "أستطيع قليلاً",
  "I can speak a little.",
  "Saya bisa sedikit bahasa Indonesia.",
  "أستطيع قليلاً من اللغة الإندونيسية.",
  "القدرة بأداتها والقليل بعدها."),
 ("Apakah Anda bisa berbahasa Inggris?", "language", "formal",
  "هل تستطيع التكلم بالإنجليزية؟", "Can you speak English?",
  "Apakah Anda bisa berbahasa Inggris sedikit?",
  "هل تستطيع التكلم بالإنجليزية قليلاً؟",
  "سؤال نعم ولا بأداته الرسمية."),
 ("Hati-hati.", "warning", "neutral", "انتبه", "Be careful.",
  "Hati-hati, jalan itu licin.", "انتبه، ذلك الطريق زلق.",
  "تحذير بالتكرار."),
 ("Tunggu sebentar.", "request", "neutral", "انتظر قليلاً",
  "Wait a moment.",
  "Tunggu sebentar, saya ambil tas dulu.",
  "انتظر قليلاً، سآخذ الحقيبة أولاً.",
  "طلب الانتظار القصير."),
 ("Ayo pergi.", "invitation", "neutral", "هيا نذهب", "Let us go.",
  "Ayo pergi sekarang, sudah siang.", "هيا نذهب الآن، صار الوقت ظهراً.",
  "دعوة جماعية بأداتها."),
 ("Mari makan.", "invitation", "neutral", "هيا نأكل", "Let us eat.",
  "Mari makan bersama keluarga.", "هيا نأكل مع الأسرة.",
  "دعوة مهذبة للأكل."),
 ("Enak sekali.", "food", "neutral", "لذيذ جداً", "Very delicious.",
  "Masakan ini enak sekali.", "هذا الطبق لذيذ جداً.",
  "شدة الصفة بأداة بعدها."),
 ("Saya kenyang.", "food", "neutral", "أنا شبعان", "I am full.",
  "Saya kenyang, terima kasih.", "أنا شبعان، شكراً.",
  "الشبع بصفة واحدة."),
 ("Saya haus.", "food", "neutral", "أنا عطشان", "I am thirsty.",
  "Saya haus, boleh minta air?", "أنا عطشان، هل يمكنني الحصول على ماء؟",
  "العطش بلا فعل كون."),
 ("Saya lelah.", "health", "neutral", "أنا متعب", "I am tired.",
  "Saya lelah setelah perjalanan jauh.",
  "أنا متعب بعد رحلة بعيدة.",
  "التعب بلا فعل كون."),
 ("Saya sakit.", "health", "neutral", "أنا مريض", "I am sick.",
  "Dia sakit dan tinggal di rumah.",
  "هو مريض ويبقى في البيت.",
  "المرض بصفة واحدة."),
 ("Tolong panggil dokter.", "health", "neutral",
  "من فضلك ناد الطبيب", "Please call a doctor.",
  "Tolong panggil dokter sekarang juga.",
  "من فضلك ناد الطبيب الآن فوراً.",
  "طلب الاستدعاء مهذباً."),
 ("Saya tersesat.", "travel", "neutral", "أنا تائه", "I am lost.",
  "Saya tersesat di kota ini.", "أنا تائه في هذه المدينة.",
  "بادئة الحدوث غير المقصود للتيه."),
 ("Lurus saja.", "directions", "neutral", "امض مستقيماً فقط",
  "Just go straight.",
  "Lurus saja sampai perempatan.", "امض مستقيماً حتى التقاطع.",
  "اتجاه مستقيم بأداة الحصر."),
 ("Belok kiri.", "directions", "neutral", "انعطف يساراً",
  "Turn left.",
  "Belok kiri di lampu merah.", "انعطف يساراً عند الإشارة الحمراء.",
  "اتجاه اليسار بفعل الانعطاف."),
 ("Belok kanan.", "directions", "neutral", "انعطف يميناً",
  "Turn right.",
  "Belok kanan setelah jembatan.", "انعطف يميناً بعد الجسر.",
  "اتجاه اليمين بفعل الانعطاف."),
 ("Di seberang jalan.", "directions", "neutral", "عبر الشارع",
  "Across the street.",
  "Toko itu di seberang jalan.", "ذلك المتجر عبر الشارع.",
  "حرف مكان مركب للعبور."),
 ("Di dekat sini.", "directions", "neutral", "قرب هنا", "Near here.",
  "Pasar itu di dekat sini.", "ذلك السوق قرب هنا.",
  "القرب بحرف المكان المركب."),
 ("Jam berapa?", "time", "neutral", "كم الساعة؟", "What time is it?",
  "Jam berapa sekarang di sini?", "كم الساعة الآن هنا؟",
  "سؤال الوقت الشائع."),
 ("Pukul tujuh.", "time", "formal", "الساعة السابعة",
  "Seven o'clock.",
  "Kami mulai pukul tujuh pagi.", "نبدأ الساعة السابعة صباحاً.",
  "ذكر الساعة بالصيغة الرسمية."),
 ("Hari ini hari apa?", "time", "neutral", "ما اليوم؟",
  "What day is it today?",
  "Hari ini hari apa, Senin atau Selasa?",
  "ما اليوم، الاثنين أم الثلاثاء؟",
  "سؤال اليوم بتكرار كلمة اليوم."),
 ("Besok pagi.", "time", "neutral", "غداً صباحاً", "Tomorrow morning.",
  "Kita bertemu besok pagi di kantor.",
  "نلتقي غداً صباحاً في المكتب.",
  "ظرف الغد مع الصباح."),
 ("Minggu depan.", "time", "neutral", "الأسبوع المقبل", "Next week.",
  "Saya pergi minggu depan.", "أذهب الأسبوع المقبل.",
  "المقبل بعد اسم الزمان."),
 ("Semoga berhasil!", "encouragement", "neutral", "أتمنى لك النجاح",
  "May you succeed!",
  "Semoga berhasil dalam ujian besok.",
  "أتمنى لك النجاح في امتحان الغد.",
  "تمني النجاح بلا كلمة حظ."),
 ("Kerja bagus!", "encouragement", "neutral", "عمل رائع",
  "Good job!",
  "Kerja bagus, lanjutkan!", "عمل رائع، واصل!",
  "ثناء قصير على العمل."),
 ("Tidak apa-apa.", "response", "neutral", "لا بأس", "It is all right.",
  "Tidak apa-apa, jangan khawatir.", "لا بأس، لا تقلق.",
  "طمأنة بالتكرار المنفي."),
 ("Tentu saja.", "response", "neutral", "بالتأكيد", "Of course.",
  "Tentu saja saya bisa membantu.", "بالتأكيد أستطيع المساعدة.",
  "تأكيد بأداة الحصر."),
 ("Saya setuju.", "opinion", "neutral", "أنا أوافق", "I agree.",
  "Saya setuju dengan pendapat itu.", "أنا أوافق على ذلك الرأي.",
  "الموافقة بفعلها وحرفها."),
 ("Menurut saya...", "opinion", "neutral", "في رأيي", "In my opinion...",
  "Menurut saya, kota ini tenang.", "في رأيي، هذه المدينة هادئة.",
  "إبداء الرأي بحرف خاص."),
 ("Jaga diri baik-baik.", "farewell", "neutral", "اعتن بنفسك جيداً",
  "Take good care of yourself.",
  "Jaga diri baik-baik di perjalanan.",
  "اعتن بنفسك جيداً في الرحلة.",
  "وداع بالعناية والتكرار."),
 ("Maaf mengganggu.", "politeness", "formal", "آسف للإزعاج",
  "Sorry to disturb you.",
  "Maaf mengganggu, boleh saya bertanya?",
  "آسف للإزعاج، هل أستطيع أن أسأل؟",
  "اعتذار رسمي قبل السؤال."),
 ("Sudah siap?", "question", "neutral", "هل أنت جاهز؟", "Are you ready?",
  "Sudah siap berangkat sekarang?", "هل أنت جاهز للانطلاق الآن؟",
  "سؤال الجاهزية بأداة الإتمام."),
 ("Jangan khawatir.", "encouragement", "neutral", "لا تقلق",
  "Do not worry.",
  "Jangan khawatir, semua baik.", "لا تقلق، كل شيء بخير.",
  "النهي بأداته الخاصة."),
]

# prepositions: (form, construction, ar, en, example, example_ar, note)
PREPOSITIONS = [
 ("di", "preposition_simple", "في / عند / على", "in / at / on",
  "Buku itu di meja.", "ذلك الكتاب على الطاولة.",
  "حرف المكان الثابت."),
 ("ke", "preposition_simple", "إلى", "to",
  "Dia pergi ke pasar.", "هو يذهب إلى السوق.",
  "حرف الاتجاه والهدف."),
 ("dari", "preposition_simple", "من", "from",
  "Saya datang dari rumah.", "أجيء من البيت.",
  "حرف الابتداء والمصدر."),
 ("pada", "preposition_simple", "عند / في", "at / on",
  "Kami bertemu pada hari Senin.", "نلتقي يوم الاثنين.",
  "حرف الزمان المحدد والأشخاص في الكتابة الرسمية."),
 ("kepada", "preposition_simple", "إلى شخص", "to a person",
  "Saya mengirim surat kepada guru.", "أرسل رسالة إلى المعلم.",
  "حرف العطاء والخطاب للأشخاص."),
 ("untuk", "preposition_simple", "لأجل", "for",
  "Buku ini untuk kamu.", "هذا الكتاب لك.",
  "حرف الغرض والمنفعة."),
 ("dengan", "preposition_simple", "مع / بواسطة", "with",
  "Dia makan dengan sendok.", "هو يأكل بالملعقة.",
  "حرف المصاحبة والأداة."),
 ("tanpa", "preposition_simple", "بدون", "without",
  "Dia pergi tanpa tas.", "هو يذهب بدون حقيبة.",
  "حرف الخلو."),
 ("tentang", "preposition_simple", "عن / حول", "about",
  "Buku ini tentang kota tua.", "هذا الكتاب عن مدينة قديمة.",
  "حرف الموضوع."),
 ("mengenai", "preposition_simple", "بشأن", "regarding",
  "Kami bicara mengenai rencana itu.",
  "نتكلم بشأن تلك الخطة.",
  "حرف موضوع رسمي."),
 ("bagi", "preposition_simple", "لـ", "for",
  "Air bersih penting bagi semua orang.",
  "الماء النظيف مهم لجميع الناس.",
  "حرف منفعة رسمي."),
 ("oleh", "preposition_simple", "من قبل", "by",
  "Surat itu ditulis oleh guru.", "تلك الرسالة كتبها المعلم.",
  "حرف فاعل المبني للمجهول."),
 ("sejak", "preposition_simple", "منذ", "since",
  "Dia tinggal di sini sejak tahun lalu.",
  "هو يسكن هنا منذ العام الماضي.",
  "حرف ابتداء الزمان."),
 ("sampai", "preposition_simple", "حتى", "until / up to",
  "Kami bekerja sampai sore.", "نعمل حتى العصر.",
  "حرف انتهاء الزمان أو المكان."),
 ("hingga", "preposition_simple", "حتى", "until",
  "Toko buka hingga malam.", "المتجر مفتوح حتى الليل.",
  "حرف انتهاء رسمي."),
 ("selama", "preposition_simple", "خلال", "during",
  "Selama liburan kami di rumah.", "خلال العطلة نحن في البيت.",
  "حرف مدة الزمان."),
 ("sebelum", "preposition_simple", "قبل", "before",
  "Makan sebelum pergi.", "كل قبل الذهاب.",
  "حرف التقدم الزماني."),
 ("sesudah", "preposition_simple", "بعد", "after",
  "Sesudah makan kami berjalan.", "بعد الأكل نمشي.",
  "حرف التأخر الزماني."),
 ("setelah", "preposition_simple", "بعد", "after",
  "Setelah hujan jalan basah.", "بعد المطر الطريق مبتل.",
  "حرف تأخر شائع."),
 ("antara", "preposition_simple", "بين", "between",
  "Rumah itu antara sekolah dan pasar.",
  "ذلك البيت بين المدرسة والسوق.",
  "حرف البينية."),
 ("lewat", "preposition_simple", "عبر / مروراً", "via / past",
  "Kami pergi lewat jembatan.", "نذهب عبر الجسر.",
  "حرف المرور."),
 ("melalui", "preposition_simple", "من خلال", "through",
  "Air mengalir melalui pipa.", "الماء يجري من خلال الأنبوب.",
  "حرف العبور الرسمي."),
 ("sepanjang", "preposition_simple", "على طول", "along",
  "Pohon tumbuh sepanjang jalan.", "الأشجار تنمو على طول الطريق.",
  "حرف الامتداد."),
 ("sekitar", "preposition_simple", "حول / نحو", "around / about",
  "Ada taman di sekitar rumah itu.", "توجد حديقة حول ذلك البيت.",
  "حرف المحيط والتقريب."),
 ("terhadap", "preposition_simple", "تجاه", "toward / regarding",
  "Dia ramah terhadap tetangga.", "هو ودود تجاه الجيران.",
  "حرف الاتجاه المعنوي."),
 ("menurut", "preposition_simple", "وفقاً لـ", "according to",
  "Menurut guru, pelajaran ini mudah.",
  "وفقاً للمعلم، هذا الدرس سهل.",
  "حرف النقل والرأي."),
 ("selain", "preposition_simple", "عدا / إلى جانب", "besides",
  "Selain buku, dia membeli pena.",
  "إلى جانب الكتاب، هو يشتري قلماً.",
  "حرف الاستثناء والإضافة بحسب السياق."),
 ("kecuali", "preposition_simple", "إلا", "except",
  "Semua datang kecuali dia.", "جاء الجميع إلا هو.",
  "حرف الاستثناء."),
 ("demi", "preposition_simple", "من أجل", "for the sake of",
  "Dia bekerja demi keluarga.", "هو يعمل من أجل الأسرة.",
  "حرف غاية رسمي."),
 ("seperti", "preposition_simple", "مثل", "like",
  "Dia cepat seperti angin.", "هو سريع مثل الريح.",
  "حرف التشبيه."),
 ("sebagai", "preposition_simple", "بوصفه", "as",
  "Dia bekerja sebagai guru.", "هو يعمل معلماً.",
  "حرف الصفة والوظيفة."),
 ("daripada", "preposition_simple", "من في المقارنة", "than",
  "Kota ini lebih besar daripada kota itu.",
  "هذه المدينة أكبر من تلك المدينة.",
  "حرف المقارنة الرسمي."),
 ("di atas", "preposition_compound", "فوق", "above / on top of",
  "Lampu di atas meja.", "المصباح فوق الطاولة.",
  "حرف مكان مركب للعلو."),
 ("di bawah", "preposition_compound", "تحت", "under",
  "Kucing tidur di bawah kursi.", "القطة تنام تحت الكرسي.",
  "حرف مكان مركب للأسفل."),
 ("di depan", "preposition_compound", "أمام", "in front of",
  "Mobil berhenti di depan rumah.", "السيارة تقف أمام البيت.",
  "حرف مكان مركب للأمام."),
 ("di belakang", "preposition_compound", "خلف", "behind",
  "Taman ada di belakang sekolah.", "الحديقة خلف المدرسة.",
  "حرف مكان مركب للخلف."),
 ("di samping", "preposition_compound", "بجانب", "beside",
  "Dia duduk di samping saya.", "هو يجلس بجانبي.",
  "حرف مكان مركب للجانب."),
 ("di dalam", "preposition_compound", "داخل", "inside",
  "Buku ada di dalam tas.", "الكتاب داخل الحقيبة.",
  "حرف مكان مركب للداخل."),
 ("di luar", "preposition_compound", "خارج", "outside",
  "Anak bermain di luar rumah.", "الطفل يلعب خارج البيت.",
  "حرف مكان مركب للخارج."),
 ("di seberang", "preposition_compound", "عبر / مقابل", "across from",
  "Toko itu di seberang kantor.", "ذلك المتجر مقابل المكتب.",
  "حرف مكان مركب للعبور والمقابلة."),
]

SCHEMA = """# Schema v1 — id mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af counts
(mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for id: Indonesian (standard Bahasa Indonesia), Latin script
(Latn). Indonesian is not Malay: kereta is a train (car is mobil),
percuma means futile (free of charge is gratis), pejabat is an
official (office is kantor), kursi is a chair, sendok is a spoon,
jadwal is a schedule. Negation: tidak before verbs and adjectives,
bukan before nouns, belum for not yet, jangan for prohibition.
Aspect particles precede the verb: sudah already, sedang in
progress, akan future, pernah ever, masih still. The meN- prefix
assimilates to the root-initial consonant (memukul, menulis,
membaca, mengambil, mengirim, menyapu, memasak); ber- forms
intransitives and activities (belajar study versus ajar teach,
bekerja, bermain); ter- marks accidental or superlative (terjatuh,
terbesar, never paling terbesar); di- marks the passive (dibaca)
while a pronoun agent takes no di- (buku ini saya baca). Suffix
-kan is causative/benefactive (membersihkan, membelikan), suffix
-i is locative (mengunjungi); ke-...-an marks the involuntary
(kehabisan run out) against meN-...-kan deliberate (menghabiskan
spend); pelajaran is a lesson, pembelajaran is learning. Classifiers
seorang (people), seekor (animals), sebuah (things); reduplication
marks plurality and drops after numerals (tiga buku). Adjectives
follow nouns (rumah besar), possessors follow the possessed (buku
saya), demonstratives follow nouns (buku ini), yang introduces
relative clauses, ada marks existence, and there is no copula
before adjectives (dia lelah). kami excludes the listener, kita
includes them; dia is gender-neutral; Anda is formal you, saya is
neutral I; bisa is ability, boleh is permission; kenal is knowing
a person, tahu is knowing a fact; tinggal is residing, hidup is
being alive. Preposition delta: Indonesian governs no nominal
case, so `governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _id suffix.
The common greeting built on the selamat root is excluded by
design under the filter; Halo and Apa kabar are used instead.

Common fields (every record): `id` sequential unique (ID-MIS/ID-PHR/
ID-PREP), `section`, `lang` = "id", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_id`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_id`, `correct_id`, `error_type`.
- phrases adds: `phrase_id`, `category`.
- prepositions adds: `preposition_id`, `governed_case` (construction).

Arabic fields contain Arabic script only. Indonesian fields contain
standard Indonesian letters only (a-z, no Arabic, no IPA — Indonesian
is natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
"""

CARD = """# بطاقة خصوصية اللغة الإندونيسية — id

- التعريف: Bahasa Indonesia، خط Latn. الإندونيسية القياسية وحدها
  في هذا التسليم، واللهجات المنطوقة والعاميات غير مغطاة.
- الإندونيسية ليست الملايوية: كلمة القطار هنا هي كلمة السيارة هناك،
  وكلمة العبث هنا هي كلمة المجاني هناك، وكلمة الموظف هنا هي كلمة
  المكتب هناك، والكرسي والملعقة والجدول كلماتها مختلفة. القدرة غير
  الإذن، ومعرفة الأشخاص غير معرفة الحقائق، والسكن غير الحياة.
- النفي بأدوات بحسب ما بعدها: للفعل والصفة أداة، وللاسم أداة،
  ولم بعد أداة، وللنهي أداة. أدوات الإتمام والاستمرار والمستقبل
  والتجربة والبقاء كلها قبل الفعل.
- بادئة الفاعل تتغير صورتها بحسب أول حرف في الجذر، وقد يسقط ذلك
  الحرف أو يبقى أو يتحول إلى صوت أنفي. بادئة النشاط للتعلم والعمل
  واللعب، وبادئة الحدوث للسقوط غير المقصود ولصيغة القمة بلا جمع
  أداتين، وبادئة المجهول للفعل المبني للمجهول، فإذا كان الفاعل
  ضميراً قدم على الفعل بلا بادئة.
- لاحقة التعدية والمنفعة غير لاحقة المكان، وصيغة النفاد غير
  المقصود غير صيغة الإنفاق المقصود، واسم الدرس غير اسم عملية
  التعلم، واسم الرحلة ببادئة ولاحقة.
- المصنفات قبل الأسماء: للأشخاص مصنف، وللحيوان مصنف، وللأشياء
  مصنف. التكرار للجمع ويسقط بعد العدد. الصفة بعد الاسم، والمالك
  بعد المملوك، واسم الإشارة بعد الاسم، وأداة الصلة بعد الموصوف،
  وأداة الوجود لخبر الوجود، ولا فعل كون قبل الصفة.
- ضمير نحن الشامل للمخاطب غير المستثني له، وضمير الغائب لا جنس
  له، والمخاطب الرسمي ضمير خاص، والمتكلم المحايد ضمير خاص.
- حروف الجر لا تحكم حالة اسمية، فحقل الحالة يحمل نوع التركيب
  مصرّحاً في المخطط: بسيطة ومركبة مكانية.
- التحية الشائعة ذات الجذر الحدودي للفلتر استبعدت من التصميم
  واستعملت تحية عامة وسؤال الحال بدلاً منها.
- لا مراجعة ناطق أصلي: native_reviewed=false لكل سجل.
"""

ERRORS = """# ملف الأخطاء المتراكم — muse-agent3 (id)

كل بند ببطاقة: لغة، وصف، دليل حرفي، تصنيف، حل دائم مطبق وأثره
بالأرقام، خانة حكم أمل.

## ID-ERR-001 — لا حكم حالة لحروف الجر
- اللغة: id. الوصف: لا توجد حالة اسمية تحكمها حروف الجر، فاختراع
  قيم حالة كان سيزيف بنية اللغة.
- الدليل الحرفي: سجلات القسم الأربعون بأنواع تركيب مصرّحة: بسيطة
  ومركبة مكانية، والدلتا موثقة في المخطط والبطاقة.
- التصنيف: مخطط/خصوصية لغة.
- الحل الدائم: تسجيل نوع التركيب بدل الحالة المخترعة، مع فحص
  آلي لقيمه وبنية كل نوع. الأثر: أربعون سجلاً صادق البنية.
- حكم أمل:

## ID-ERR-002 — الإندونيسية ليست الملايوية
- اللغة: id. الوصف: كلمات متقاربة تختلف معانيها بين اللغتين في
  النقل والمجانية والمكتب والأثاث والجدول، والقياس على الملايوية
  ينتج أخطاء مؤكدة.
- الدليل الحرفي: سجلات أخطاء السيارة والمجاني مصححة بالصورة
  الإندونيسية، والفروق الأخرى موثقة في المخطط والبطاقة.
- التصنيف: خصوصية لغة.
- الحل الدائم: سجل خطأ لكل موضع اختلاف ومثال أصلي به، ومراجعة
  مستقلة لكل سجل.
- حكم أمل:

## ID-ERR-003 — السوابق واللواحق والمصنفات
- اللغة: id. الوصف: بادئة الفاعل تتغير بحسب أول الجذر، وبادئات
  النشاط والحدوث والمجهول لكل منها وظيفة، ولاحقتا التعدية والمكان
  لا تتبادلان، والمصنفات بحسب نوع الاسم، والتكرار يسقط بعد العدد.
- الدليل الحرفي: سجلات أخطاء السوابق واللواحق والمصنفات والتكرار
  مصححة كلها في الباني.
- التصنيف: خصوصية لغة.
- الحل الدائم: سجل خطأ لكل قاعدة صرفية ومثال أصلي بها.
- حكم أمل:

## ID-ERR-004 — تحية حدودية الفلتر استبعدت من التصميم
- اللغة: id. الوصف: التحية الشائعة تحمل جذراً حدودياً للفلتر،
  فلم تدخل المسودة أصلاً.
- الدليل الحرفي: قائمة العبارات الستين خالية منها، واستعملت تحية
  عامة وسؤال الحال بدلاً منها.
- التصنيف: فلتر محظورات حدودي.
- الحل الدائم: الاستبعاد من التصميم وإبقاء جذور الفئات في حظر
  QA مع اختبار سلبي حرفي. الأثر: مستبعدات نهائية صفر بعد الإنتاج.
- حكم أمل:

## ID-ERR-005 — مراجعة مستقلة ثانية كاملة
- اللغة: id. الوصف: مراجع مستقل راجع السجلات المئة والخمسين
  كلها فوجد سبعة أخطاء مؤكدة: صيغة مجهول بفاعل ضمير تناقض قاعدة
  السجل التالي، وشرح جذر التعلم مضلل، وملاحظة وداع بلا معنى،
  ومعنى إنجليزي غير سليم، وترجمة طلب الماء مضللة، وشرح حرف
  المكان ناقص عن مثاله، ومثال حرف الأشخاص بلا فعل. وطبقت
  تحسينات من عنده: تباين مصنف أنظف، وفعل عطاء أدق، وترتيب سؤال
  السعر، وحرفا القرب والمحيط بصيغتهما الكاملة، ووسم سجل مهذب.
  صحح الكل في الباني لا في المخرجات، ثم أعيد البناء وQA حتى صفر.
- الدليل الحرفي: سجلات المجهول والتعلم والوداع والقدرة والعطش
  وحرفي المكان والأشخاص، وبقية السجلات نظيفة عنده والفلاتر
  نظيفة في المئة والخمسين كلها.
- التصنيف: Dual-Pass.
- الحل الدائم: لا تسليم قبل مراجعة مستقلة وQA صفر، وقاعدة
  الفاعل الضمير لا تناقض في سجل مجاور.
- حكم أمل:
"""

REPORT_TMPL = """# تقرير لغة id — {section} (muse-agent3)

- الحالة: منجز بانتظار فحص مستقل من أمل. لا اعتماد ذاتي ولا دمج.
- التاريخ: 2026-12-17 (Asia/Amman). المخطط v1 نفسه وأعداد sq وbs
  وmk وbe وis وeu وgl وsw وaf (أخطاء 50، عبارات 60، حروف جر 40)
  بانتظار اعتماد أمل، بالإندونيسية القياسية وحدها. دلتا موثقة:
  نفي بحسب ما بعده، أدوات زمان قبل الفعل، بادئة فاعل متغيرة
  الصورة، بادئات نشاط وحدوث ومجهول، لاحقتا تعدية ومكان، مصنفات،
  تكرار يسقط بعد العدد، ضمير شامل وآخر مستثن، وفروق عن
  الملايوية، ولا حكم حالة بل نوع تركيب مصرّح في حقل الحالة.
- الأعداد الفعلية: المجموع 150 سجلاً. هذا القسم: {count}
  سجلاً بمعرفات متسلسلة فريدة.
- مستبعدات بالفلتر بعد الإنتاج: 0 سجل. التحية الحدودية استبعدت
  من التصميم وموثقة في ERRORS.md. الاختبار السلبي والبراءة في QA.
- كل سجل: معنى عربي وإنجليزي ومثال إندونيسي أصلي وترجمته العربية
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
    return {"id": rid, "section": section, "lang": "id", "script": "Latn",
            "register": register, "ar_meaning": ar, "en_meaning": en,
            "example_id": example, "example_ar": example_ar,
            "note_ar": note, "native_reviewed": False,
            "proprietary_safe": True, "source": "original_authored_v1"}


def records():
    out = {}
    recs = []
    for i, (wrong, correct, etype, ar, en, ex, ex_ar, note) in enumerate(MISTAKES, 1):
        r = base(f"ID-MIS-{i:03d}", "mistakes", "neutral", ar, en, ex, ex_ar, note)
        r.update(wrong_id=wrong, correct_id=correct, error_type=etype)
        recs.append(r)
    out["mistakes"] = recs
    recs = []
    for i, (phrase, cat, reg, ar, en, ex, ex_ar, note) in enumerate(PHRASES, 1):
        r = base(f"ID-PHR-{i:03d}", "phrases", reg, ar, en, ex, ex_ar, note)
        r.update(phrase_id=phrase, category=cat)
        recs.append(r)
    out["phrases"] = recs
    recs = []
    for i, (form, constr, ar, en, ex, ex_ar, note) in enumerate(PREPOSITIONS, 1):
        r = base(f"ID-PREP-{i:03d}", "prepositions", "neutral", ar, en, ex, ex_ar, note)
        r.update(preposition_id=form, governed_case=constr)
        recs.append(r)
    out["prepositions"] = recs
    return out


def main():
    assert len(MISTAKES) == 50 and len(PHRASES) == 60 and len(PREPOSITIONS) == 40, \
        (len(MISTAKES), len(PHRASES), len(PREPOSITIONS))
    all_recs = records()
    builder_src = Path(__file__).read_bytes()
    qa_src = (HERE / "qa_id.py").read_bytes()
    for section in SECTIONS:
        folder = STAGING / section / "id"
        folder.mkdir(parents=True, exist_ok=True)
        payload = {"lang": "id", "language_name": "Indonesian",
                   "script": "Latn", "section": section,
                   "schema": "v1_proposed_pending_amal_approval",
                   "native_reviewed": False, "proprietary_safe": True,
                   "count": len(all_recs[section]),
                   "records": all_recs[section]}
        (folder / f"{section}.json").write_text(
            json.dumps(payload, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        (folder / "build_id.py").write_bytes(builder_src)
        (folder / "qa_id.py").write_bytes(qa_src)
        (folder / "SCHEMA-v1.md").write_text(SCHEMA, encoding="utf-8")
        (folder / "LANGUAGE-CARD-id.md").write_text(CARD, encoding="utf-8")
        (folder / "ERRORS.md").write_text(ERRORS, encoding="utf-8")
        rows = []
        for name in (f"{section}.json", "build_id.py", "qa_id.py",
                     "SCHEMA-v1.md", "LANGUAGE-CARD-id.md", "ERRORS.md"):
            data = (folder / name).read_bytes()
            rows.append(f"| {name} | {len(data)} | "
                        f"{hashlib.sha256(data).hexdigest()} |")
        (folder / "REPORT.md").write_text(
            REPORT_TMPL.format(section=section,
                               count=len(all_recs[section]),
                               rows="\n".join(rows)), encoding="utf-8")
        print(f"BUILT {section}/id: {len(all_recs[section])} records")


if __name__ == "__main__":
    main()
