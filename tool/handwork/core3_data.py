"""Third batch: pronouns & question words, numbers, polite requests, link words, work verbs, colour shades
for 24 major languages. Order = EN below."""
EN = {
 'asking': 'I|you|he|she|it|we|they|me|him|her|us|them|my|your|his|our|their|this|that|these|those|what|when|where|which|who|why|how|someone|something|everyone|everything|mine|yours',
 'numbers': 'zero|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|thirteen|fourteen|fifteen|sixteen|seventeen|eighteen|nineteen|twenty|hundred|thousand',
 'polite_ask': "please|thank you|thank you very much|you are welcome|no problem|no worries|let me know|could you help me|could you repeat that|would you mind|if you don't mind|may I ask|I would like to|thank you for your time|I appreciate it|thank you in advance",
 'links_logic': 'and|but|so|also|then|however|although|instead|therefore|unless|still|yet|plus|rather|besides|indeed|otherwise|though|thus|moreover',
 'verbs_work': 'adapt|advise|analyze|collaborate|compare|design|discover|explain|improve|organize|present|research|resolve|consult',
 'shades': 'amber|bronze|copper|crimson|emerald|indigo|lavender|mint|olive|peach|plum|rose|ruby|salmon|sand|scarlet|teal|turquoise|maroon|mustard',
}
K = ('asking', 'numbers', 'polite_ask', 'links_logic', 'verbs_work', 'shades')
L = lambda *a: dict(zip(K, a))
DATA = {
 'pl': ('Latn', L(
  'ja|ty|on|ona|ono|my|oni|mnie|jemu|jej|nam|im|mój|twój|jego|nasz|ich|to|tamto|te|tamte|co|kiedy|gdzie|który|kto|dlaczego|jak|ktoś|coś|każdy|wszystko|moje|twoje',
  'zero|jeden|dwa|trzy|cztery|pięć|sześć|siedem|osiem|dziewięć|dziesięć|jedenaście|dwanaście|trzynaście|czternaście|piętnaście|szesnaście|siedemnaście|osiemnaście|dziewiętnaście|dwadzieścia|sto|tysiąc',
  'proszę|dziękuję|dziękuję bardzo|nie ma za co|nie ma problemu|bez obaw|daj mi znać|czy możesz mi pomóc|czy możesz powtórzyć|czy miałbyś coś przeciwko|jeśli nie masz nic przeciwko|czy mogę zapytać|chciałbym|dziękuję za poświęcony czas|doceniam to|dziękuję z góry',
  'i|ale|więc|także|potem|jednak|chociaż|zamiast|dlatego|chyba że|nadal|jeszcze|plus|raczej|poza tym|rzeczywiście|w przeciwnym razie|choć|zatem|ponadto',
  'dostosować się|doradzać|analizować|współpracować|porównywać|projektować|odkrywać|wyjaśniać|poprawiać|organizować|przedstawiać|badać|rozwiązywać|konsultować',
  'bursztynowy|brązowy|miedziany|karmazynowy|szmaragdowy|indygo|lawendowy|miętowy|oliwkowy|brzoskwiniowy|śliwkowy|różany|rubinowy|łososiowy|piaskowy|szkarłatny|morski|turkusowy|bordowy|musztardowy')),
 'ur': ('Arab', L(
  'میں|تم|وہ (مرد)|وہ (عورت)|یہ|ہم|وہ سب|مجھے|اسے (مرد)|اسے (عورت)|ہمیں|انہیں|میرا|تمہارا|اس کا (مرد)|ہمارا|ان کا|یہ چیز|وہ چیز|یہ سب|وہ سب چیزیں|کیا|کب|کہاں|کون سا|کون|کیوں|کیسے|کوئی|کچھ|ہر کوئی|سب کچھ|میرا والا|تمہارا والا',
  'صفر|ایک|دو|تین|چار|پانچ|چھ|سات|آٹھ|نو|دس|گیارہ|بارہ|تیرہ|چودہ|پندرہ|سولہ|سترہ|اٹھارہ|انیس|بیس|سو|ہزار',
  'براہ مہربانی|شکریہ|بہت شکریہ|خوش آمدید|کوئی مسئلہ نہیں|فکر نہ کریں|مجھے بتائیے|کیا آپ میری مدد کر سکتے ہیں|کیا آپ دہرا سکتے ہیں|کیا آپ کو اعتراض ہوگا|اگر آپ برا نہ مانیں|کیا میں پوچھ سکتا ہوں|میں چاہوں گا|آپ کے وقت کا شکریہ|میں اس کی قدر کرتا ہوں|پیشگی شکریہ',
  'اور|لیکن|اس لیے|بھی|پھر|تاہم|اگرچہ|بجائے|لہٰذا|جب تک کہ نہ|اب بھی|ابھی تک|مزید|بلکہ|علاوہ ازیں|واقعی|ورنہ|گو|یوں|نیز',
  'ڈھلنا|مشورہ دینا|تجزیہ کرنا|مل کر کام کرنا|موازنہ کرنا|ڈیزائن کرنا|دریافت کرنا|وضاحت کرنا|بہتر بنانا|منظم کرنا|پیش کرنا|تحقیق کرنا|حل کرنا|مشورہ لینا',
  'عنبری|کانسی|تانبے جیسا|گہرا سرخ|زمردی|نیلا بنفشی|ہلکا بنفشی|پودینی|زیتونی|آڑو جیسا|آلوچے جیسا|گلابی|یاقوتی|سالمن رنگ|ریتیلا|ارغوانی سرخ|سبز نیلا|فیروزی|مارون|رائی جیسا')),
 'bg': ('Cyrl', L(
  'аз|ти|той|тя|то|ние|те|мен|него|нея|нас|тях|мой|твой|негов|наш|техен|това|онова|тези|онези|какво|кога|къде|кой|кой човек|защо|как|някой|нещо|всеки|всичко|моето|твоето',
  'нула|едно|две|три|четири|пет|шест|седем|осем|девет|десет|единайсет|дванайсет|тринайсет|четиринайсет|петнайсет|шестнайсет|седемнайсет|осемнайсет|деветнайсет|двайсет|сто|хиляда',
  'моля|благодаря|много благодаря|няма за какво|няма проблем|не се притеснявай|кажи ми|можеш ли да ми помогнеш|можеш ли да повториш|имаш ли нещо против|ако нямаш нищо против|мога ли да попитам|бих искал|благодаря за времето|ценя това|благодаря предварително',
  'и|но|така|също|тогава|обаче|въпреки че|вместо|затова|освен ако|все още|още|плюс|по-скоро|освен това|наистина|иначе|макар|следователно|нещо повече',
  'приспособявам се|съветвам|анализирам|сътруднича|сравнявам|проектирам|откривам|обяснявам|подобрявам|организирам|представям|изследвам|решавам|консултирам се',
  'кехлибарен|бронзов|медно-червен|тъмночервен|изумруден|индиго|лавандулов|ментов|маслинен|прасковен|сливов|розов|рубинен|сьомгов|пясъчен|ален|синьозелен|тюркоазен|бордо|горчичен')),
 'sv': ('Latn', L(
  'jag|du|han|hon|den|vi|de|mig|honom|henne|oss|dem|min|din|hans|vår|deras|detta|det där|dessa|de där|vad|när|var|vilken|vem|varför|hur|någon|något|alla|allt|mitt|ditt',
  'noll|ett|två|tre|fyra|fem|sex|sju|åtta|nio|tio|elva|tolv|tretton|fjorton|femton|sexton|sjutton|arton|nitton|tjugo|hundra|tusen',
  'snälla|tack|tack så mycket|varsågod|inga problem|ingen fara|säg till|kan du hjälpa mig|kan du upprepa det|har du något emot|om du inte har något emot|får jag fråga|jag skulle vilja|tack för din tid|jag uppskattar det|tack på förhand',
  'och|men|så|också|sedan|dock|fastän|istället|därför|om inte|fortfarande|ännu|plus|snarare|dessutom|verkligen|annars|trots att|alltså|vidare',
  'anpassa|ge råd|analysera|samarbeta|jämföra|utforma|upptäcka|förklara|förbättra|organisera|presentera|undersöka|lösa|rådfråga',
  'bärnstensfärgad|brons|koppar|karmosin|smaragdgrön|indigo|lavendel|mynta|olivgrön|persika|plommon|rosa|rubinröd|laxrosa|sand|scharlakansröd|blågrön|turkos|rödbrun|senapsgul')),
 'zh': ('Hans', L(
  '我|你|他|她|它|我们|他们|我(宾格)|他(宾格)|她(宾格)|我们(宾格)|他们(宾格)|我的|你的|他的|我们的|他们的|这个|那个|这些|那些|什么|什么时候|哪里|哪个|谁|为什么|怎么|某人|某事|每个人|一切|我的(物)|你的(物)',
  '零|一|二|三|四|五|六|七|八|九|十|十一|十二|十三|十四|十五|十六|十七|十八|十九|二十|一百|一千',
  '请|谢谢|非常感谢|不客气|没问题|别担心|请告诉我|你能帮我吗|你能再说一遍吗|你介意吗|如果你不介意|我可以问一下吗|我想要|谢谢你的时间|我很感激|先谢谢你',
  '和|但是|所以|也|然后|然而|虽然|而不是|因此|除非|仍然|还|加上|宁可|此外|确实|否则|尽管|因而|而且',
  '适应|建议|分析|合作|比较|设计|发现|解释|改进|组织|展示|研究|解决|咨询',
  '琥珀色|青铜色|铜色|深红色|翡翠绿|靛蓝|薰衣草色|薄荷绿|橄榄色|桃色|李子紫|玫瑰色|宝石红|鲑鱼色|沙色|猩红色|蓝绿色|绿松石色|栗色|芥末黄')),
 'el': ('Grek', L(
  'εγώ|εσύ|αυτός|αυτή|αυτό|εμείς|αυτοί|εμένα|αυτόν|αυτήν|εμάς|αυτούς|μου|σου|του|μας|τους|τούτο|εκείνο|αυτά|εκείνα|τι|πότε|πού|ποιος|ποιον|γιατί|πώς|κάποιος|κάτι|όλοι|όλα|δικό μου|δικό σου',
  'μηδέν|ένα|δύο|τρία|τέσσερα|πέντε|έξι|επτά|οκτώ|εννέα|δέκα|έντεκα|δώδεκα|δεκατρία|δεκατέσσερα|δεκαπέντε|δεκαέξι|δεκαεπτά|δεκαοκτώ|δεκαεννέα|είκοσι|εκατό|χίλια',
  'παρακαλώ|ευχαριστώ|ευχαριστώ πολύ|τίποτα|κανένα πρόβλημα|μην ανησυχείς|πες μου|μπορείς να με βοηθήσεις|μπορείς να το επαναλάβεις|θα σε πείραζε|αν δεν έχεις αντίρρηση|μπορώ να ρωτήσω|θα ήθελα|ευχαριστώ για τον χρόνο σου|το εκτιμώ|ευχαριστώ εκ των προτέρων',
  'και|αλλά|έτσι|επίσης|μετά|ωστόσο|αν και|αντί|γι\' αυτό|εκτός αν|ακόμα|ακόμη|συν|μάλλον|εξάλλου|πράγματι|διαφορετικά|μολονότι|άρα|επιπλέον',
  'προσαρμόζομαι|συμβουλεύω|αναλύω|συνεργάζομαι|συγκρίνω|σχεδιάζω|ανακαλύπτω|εξηγώ|βελτιώνω|οργανώνω|παρουσιάζω|ερευνώ|επιλύω|συμβουλεύομαι',
  'κεχριμπαρένιο|μπρονζέ|χάλκινο|βυσσινί|σμαραγδί|λουλακί|λεβάντα|μέντα|ελιά|ροδακινί|μοβ δαμασκηνί|ροζ|ρουμπινί|σομόν|άμμου|κόκκινο της φλόγας|πετρόλ|τιρκουάζ|καστανέρυθρο|μουσταρδί')),
 'ru': ('Cyrl', L(
  'я|ты|он|она|оно|мы|они|меня|его|её|нас|их|мой|твой|ему|наш|им|это|то|эти|те|что|когда|где|который|кто|почему|как|кто-то|что-то|все|всё|мой (мое)|твой (твое)',
  'ноль|один|два|три|четыре|пять|шесть|семь|восемь|девять|десять|одиннадцать|двенадцать|тринадцать|четырнадцать|пятнадцать|шестнадцать|семнадцать|восемнадцать|девятнадцать|двадцать|сто|тысяча',
  'пожалуйста|спасибо|большое спасибо|не за что|нет проблем|не беспокойтесь|дайте мне знать|не могли бы вы мне помочь|не могли бы вы повторить|вы не возражаете|если вы не против|можно спросить|я бы хотел|спасибо за ваше время|я ценю это|заранее спасибо',
  'и|но|поэтому|также|затем|однако|хотя|вместо этого|следовательно|если только не|всё ещё|пока|плюс|скорее|кроме того|действительно|иначе|впрочем|таким образом|более того',
  'адаптироваться|советовать|анализировать|сотрудничать|сравнивать|проектировать|открывать|объяснять|улучшать|организовывать|представлять|исследовать|решать|консультироваться',
  'янтарный|бронзовый|медный|малиновый|изумрудный|индиго|лавандовый|мятный|оливковый|персиковый|сливовый|розовый|рубиновый|лососевый|песочный|алый|бирюзово-зелёный|бирюзовый|бордовый|горчичный')),
 'tr': ('Latn', L(
  'ben|sen|o (erkek)|o (kadın)|o (nesne)|biz|onlar|beni|onu (erkek)|onu (kadın)|bizi|onları|benim|senin|onun (erkek)|bizim|onların|bu|şu|bunlar|şunlar|ne|ne zaman|nerede|hangi|kim|neden|nasıl|biri|bir şey|herkes|her şey|benimki|seninki',
  'sıfır|bir|iki|üç|dört|beş|altı|yedi|sekiz|dokuz|on|on bir|on iki|on üç|on dört|on beş|on altı|on yedi|on sekiz|on dokuz|yirmi|yüz|bin',
  'lütfen|teşekkürler|çok teşekkür ederim|bir şey değil|sorun değil|dert etme|bana haber ver|bana yardım edebilir misiniz|tekrar edebilir misiniz|sakıncası var mı|sakıncası yoksa|sorabilir miyim|istiyorum|zaman ayırdığınız için teşekkürler|bunu takdir ediyorum|şimdiden teşekkürler',
  've|ama|bu yüzden|ayrıca|sonra|ancak|rağmen|yerine|dolayısıyla|olmadıkça|hâlâ|henüz|artı|daha çok|ayrıca da|gerçekten|aksi takdirde|gerçi|böylece|üstelik',
  'uyum sağlamak|tavsiye etmek|analiz etmek|işbirliği yapmak|karşılaştırmak|tasarlamak|keşfetmek|açıklamak|geliştirmek|düzenlemek|sunmak|araştırmak|çözmek|danışmak',
  'kehribar|bronz|bakır|koyu kırmızı|zümrüt|çivit mavisi|lavanta|nane yeşili|zeytin yeşili|şeftali|erik moru|gül rengi|yakut|somon|kum rengi|al|petrol mavisi|turkuaz|vişne çürüğü|hardal')),
 'fa': ('Arab', L(
  'من|تو|او (مرد)|او (زن)|آن|ما|آنها|مرا|او را (مرد)|او را (زن)|ما را|آنها را|من (ملکی)|تو (ملکی)|او (ملکی)|ما (ملکی)|آنها (ملکی)|این|آن چیز|اینها|آنها (اشاره)|چه|کی|کجا|کدام|چه کسی|چرا|چگونه|کسی|چیزی|همه|همه چیز|مال من|مال تو',
  'صفر|یک|دو|سه|چهار|پنج|شش|هفت|هشت|نه|ده|یازده|دوازده|سیزده|چهارده|پانزده|شانزده|هفده|هجده|نوزده|بیست|صد|هزار',
  'لطفاً|متشکرم|بسیار متشکرم|خواهش می‌کنم|مشکلی نیست|نگران نباش|به من خبر بده|می‌توانید به من کمک کنید|می‌توانید تکرار کنید|ایرادی دارد|اگر ایرادی ندارد|می‌توانم بپرسم|دوست دارم|از وقتی که گذاشتید ممنونم|قدردانم|پیشاپیش ممنون',
  'و|اما|پس|همچنین|سپس|با این حال|اگرچه|به جای|بنابراین|مگر اینکه|هنوز|تاکنون|به علاوه|بلکه|گذشته از این|واقعاً|وگرنه|گرچه|درنتیجه|افزون بر این',
  'سازگار شدن|توصیه کردن|تحلیل کردن|همکاری کردن|مقایسه کردن|طراحی کردن|کشف کردن|توضیح دادن|بهبود دادن|سازماندهی کردن|ارائه دادن|پژوهش کردن|حل کردن|مشورت کردن',
  'کهربایی|برنزی|مسی|قرمز تیره|زمردی|نیلی|اسطوخودوسی|نعنایی|زیتونی|هلویی|آلویی|صورتی گل رز|یاقوتی|ماهی قزل‌آلایی|شنی|ارغوانی|سبزآبی|فیروزه‌ای|زرشکی|خردلی')),
}

# Cells that would repeat a word inside the branch (she/he, him/her ...) stay empty on purpose.
_ASK = {
 'bg': 'аз|ти|той|тя|то|ние|те|мен|него|нея|нас|тях|мой|твой|негов|наш|техен|това|онова|тези|онези|какво|кога|къде|който|кой|защо|как|някой|нещо|всеки|всичко|моето|твоето',
 'ur': 'میں|تم|وہ|بی بی|یہ|ہم|وہ لوگ|مجھے|اسے||ہمیں|انہیں|میرا|تمہارا|اس کا|ہمارا|ان کا|یہ والا|وہ والا|یہ سب|وہ سب|کیا|کب|کہاں|کون سا|کون|کیوں|کیسے|کوئی|کچھ|ہر کوئی|سب کچھ|میرا والا|تمہارا والا',
 'zh': '我|你|他|她|它|我们|他们||||||我的|你的|他的|我们的|他们的|这个|那个|这些|那些|什么|什么时候|哪里|哪个|谁|为什么|怎么|某人|某事|每个人|一切||',
 'tr': 'ben|sen|o|||biz|onlar|beni|onu||bizi|onları|benim|senin|onun|bizim|onların|bu|şu|bunlar|şunlar|ne|ne zaman|nerede|hangi|kim|neden|nasıl|biri|bir şey|herkes|her şey|benimki|seninki',
 'fa': 'من|تو|او||آن|ما|ایشان|مرا|او را||ما را|آنان را||||||این|آن چیز|اینها|آنها|چه|کی|کجا|کدام|چه کسی|چرا|چگونه|کسی|چیزی|همه|همه چیز|مال من|مال تو',
 'ru': 'я|ты|он|она|оно|мы|они|меня|его|её|нас|их|мой|твой||наш||это|то|эти|те|что|когда|где|какой|кто|почему|как|кто-то|что-то|каждый|всё||',
}
for _c, _s in _ASK.items():
    _sc, _d = DATA[_c]
    _d['asking'] = _s
