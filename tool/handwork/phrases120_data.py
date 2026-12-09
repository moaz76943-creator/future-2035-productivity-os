"""Phrases batch 120 (wave 6, slice 240:320): pl tr uk cs sv. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 240, 320
CODES = ['pl', 'tr', 'uk', 'cs', 'sv']
SCRIPT = {'pl': 'Latn', 'tr': 'Latn', 'uk': 'Cyrl', 'cs': 'Latn', 'sv': 'Latn'}
LANG = {}
LANG['pl'] = """001 To mnie cieszy
002 To mnie bardzo zaskakuje
003 Czuję się trochę samotnie
004 Naprawdę nie mogę się doczekać
005 Czuję spokój i odprężenie
006 Mam gorszy nastrój
007 Czuję wielkie podekscytowanie
008 Wolę herbatę od kawy
009 Powinniśmy się wkrótce spotkać
010 Twoja przyjaźń jest wspaniała
011 Tęsknię za tobą
012 Było bardzo wesoło
013 Jacy są twoi przyjaciele
014 Przedstawię cię moim przyjaciołom
015 Zostańmy w kontakcie
016 Dziękuję za twoją przyjaźń
017 Ufam ci
018 Znamy się od lat
019 Zróbmy razem coś fajnego
020 Chcesz do nas dołączyć
021 Masz czas w sobotę
022 Zjedzmy razem kolację
023 Bardzo chętnie przyjdę
024 Dziękuję, ale nie dam rady przyjść
025 O której mam przyjść
026 Czy mogę coś przynieść
027 Wpadnij na kawę
028 Dołącz do nas śmiało
029 Z przyjemnością przyjdę
030 Zjesz ze mną obiad
031 Chcę cię zaprosić
032 Która jest teraz godzina
033 Będę tam w południe
034 Po obiedzie mam czas
035 Co robisz dziś wieczorem
036 Do zobaczenia o zwykłej porze
037 Jutro rano mam czas
038 Spotkajmy się w przyszłym tygodniu
039 Będę trochę wcześniej
040 Jest bardzo wietrznie
041 Jutro może spaść śnieg
042 Weź parasol
043 Jest ciepło i wilgotno
044 Dziś w nocy niebo jest bezchmurne
045 Na dworze jest mróz
046 Robi się pochmurno
047 Deszcz przestał padać
048 Czuć jesień
049 Dziś jest trochę chłodno
050 Muszę ugotować kolację
051 Zamkniesz drzwi
052 Pozmywajmy naczynia
053 Przetrzyj stół, proszę
054 Kto gotuje dziś wieczorem
055 Podleję rośliny
056 Posprzątajmy razem
057 Włączysz ogrzewanie
058 Zwykle wstaję wcześnie
059 Codziennie rano biorę prysznic
060 Myję zęby dwa razy dziennie
061 Do pracy jeżdżę autobusem
062 Obiad jem w południe
063 Po kolacji idę na spacer
064 Czytam przed snem
065 Codziennie porządkuję biurko
066 Piję wodę przez cały dzień
067 Nocą gaszę światła
068 Zwykle kładę się wcześnie
069 Jem śniadanie każdego ranka
070 Dawno się nie widzieliśmy
071 Jak się ma twoja rodzina
072 Znasz już tę okolicę
073 Doceniam twoje miłe słowa
074 Dziękuję za poświęcony czas
075 Dziękuję za wsparcie
076 To była moja wina
077 Dziękuję za szybką odpowiedź
078 Piszę, aby o to zapytać
079 W załączeniu przesyłam dokument
080 Jestem do dyspozycji o dowolnej porze"""
LANG['tr'] = """001 Bu beni mutlu ediyor
002 Çok şaşırdım
003 Kendimi biraz yalnız hissediyorum
004 Gerçekten sabırsızlıkla bekliyorum
005 Sakin ve rahat hissediyorum
006 Biraz keyifsizim
007 Çok heyecanlıyım
008 Çayı kahveye tercih ederim
009 Yakında buluşmalıyız
010 Harika bir arkadaşsın
011 Seni özledim
012 Çok eğlendim
013 Arkadaşların nasıl biri
014 Seni arkadaşlarımla tanıştıracağım
015 İletişimde kalalım
016 Arkadaşım olduğun için teşekkürler
017 Sana güveniyorum
018 Yıllardır birbirimizi tanıyoruz
019 Birlikte eğlenceli bir şey yapalım
020 Bize katılmak ister misin
021 Cumartesi boş musun
022 Birlikte akşam yemeği yiyelim
023 Gelmeyi çok isterim
024 Teşekkürler ama gelemem
025 Saat kaçta gelmeliyim
026 Bir şey getirebilir miyim
027 Kahve içmeye gel
028 Katılmana memnun oluruz
029 Gelmekten memnuniyet duyarım
030 Benimle öğle yemeği yemek ister misin
031 Seni davet etmek istiyorum
032 Şimdi saat kaç
033 Öğlen orada olacağım
034 Öğle yemeğinden sonra boşum
035 Bu akşam ne yapıyorsun
036 Her zamanki saatte görüşürüz
037 Yarın sabah boşum
038 Haftaya buluşalım
039 Biraz erken geleceğim
040 Hava çok rüzgârlı
041 Yarın kar yağabilir
042 Şemsiye getir
043 Hava sıcak ve nemli
044 Bu gece gökyüzü açık
045 Dışarısı dondurucu
046 Hava bulutlanıyor
047 Yağmur durdu
048 Sonbahar gibi hissettiriyor
049 Bugün biraz serin
050 Akşam yemeğini pişirmem gerekiyor
051 Kapıyı kapatır mısın
052 Bulaşıkları yıkayalım
053 Lütfen masayı sil
054 Bu akşam kim yemek yapıyor
055 Bitkileri sulayacağım
056 Birlikte toplayalım
057 Isıtmayı açar mısın
058 Genellikle erken kalkarım
059 Her sabah duş alırım
060 Günde iki kez dişlerimi fırçalarım
061 İşe otobüsle giderim
062 Öğlen yemek yerim
063 Akşam yemeğinden sonra yürüyüşe çıkarım
064 Uyumadan önce okurum
065 Her gün masamı toplarım
066 Gün boyu su içerim
067 Geceleri ışıkları kapatırım
068 Genellikle erken yatarım
069 Her sabah kahvaltı ederim
070 Seni uzun zamandır görmedim
071 Ailen nasıl
072 Daha önce bu bölgeye geldin mi
073 Güzel sözlerini takdir ediyorum
074 Zaman ayırdığınız için teşekkürler
075 Desteğiniz için minnettarım
076 Benim hatamdı
077 Hızlı yanıtınız için teşekkürler
078 Bu konuda bilgi almak için yazıyorum
079 Ekteki belgeyi bulabilirsiniz
080 Size uygun olduğunda müsaitim"""
LANG['uk'] = """001 Це мене тішить
002 Це мене дуже дивує
003 Мені трохи самотньо
004 Я дуже на це чекаю
005 Мені спокійно й легко
006 Мені трохи сумно
007 Мене переповнює хвилювання
008 Чай мені подобається більше за каву
009 Нам варто скоро зустрітися
010 Твоя дружба чудова
011 Мені тебе бракує
012 Було дуже весело
013 Які в тебе друзі
014 Я познайомлю тебе зі своїми друзями
015 Давай залишатися на зв'язку
016 Дякую за твою дружбу
017 Я тобі довіряю
018 Ми знайомі вже багато років
019 Давай зробимо щось веселе разом
020 Хочеш приєднатися до нас
021 У суботу в тебе є час
022 Давай повечеряємо разом
023 Мені дуже хотілося б прийти
024 Дякую, але прийти не вийде
025 О котрій мені прийти
026 Можна щось принести
027 Заходь на каву
028 Приєднуйся до нас
029 Мені буде приємно прийти
030 Хочеш пообідати зі мною
031 Хочу запросити тебе
032 Котра зараз година
033 Я буду там опівдні
034 Після обіду в мене є час
035 Що ти робиш сьогодні ввечері
036 Побачимося в звичний час
037 Завтра вранці в мене є час
038 Давай зустрінемося наступного тижня
039 Я прийду трохи раніше
040 Дуже вітряно
041 Завтра може піти сніг
042 Візьми парасолю
043 Тепло й волого
044 Сьогодні вночі небо ясне
045 На вулиці морозно
046 Стає хмарно
047 Дощ припинився
048 Наче осінь
049 Сьогодні трохи прохолодно
050 Мені потрібно приготувати вечерю
051 Зачини, будь ласка, двері
052 Давай помиємо посуд
053 Протри, будь ласка, стіл
054 Хто готує сьогодні ввечері
055 Я полию рослини
056 Давай разом приберемо
057 Увімкни, будь ласка, опалення
058 Зазвичай я прокидаюся рано
059 Я приймаю душ щоранку
060 Я чищу зуби двічі на день
061 Я їжджу на роботу автобусом
062 Я обідаю опівдні
063 Після вечері я гуляю
064 Я читаю перед сном
065 Я щодня прибираю на столі
066 Я п'ю воду цілий день
067 Уночі я вимикаю світло
068 Зазвичай я лягаю спати рано
069 Я снідаю щоранку
070 Ми так давно не бачилися
071 Як поживає твоя родина
072 Тобі знайомий цей район
073 Я ціную твої добрі слова
074 Дякую, що знайшли час
075 Дякую за вашу підтримку
076 Це була моя помилка
077 Дякую за швидку відповідь
078 Пишу, щоб дізнатися про це
079 Документ додається
080 Я на зв'язку в зручний час"""
LANG['cs'] = """001 To mě těší
002 To mě velmi překvapuje
003 Cítím se trochu osaměle
004 Moc se na to těším
005 Cítím klid a uvolnění
006 Mám trochu špatnou náladu
007 Cítím velké nadšení
008 Mám raději čaj než kávu
009 Měli bychom se brzy sejít
010 Tvé přátelství je skvělé
011 Chybíš mi
012 Bylo to velmi zábavné
013 Jací jsou tvoji přátelé
014 Představím tě svým přátelům
015 Zůstaňme v kontaktu
016 Děkuji za tvé přátelství
017 Věřím ti
018 Známe se už roky
019 Udělejme spolu něco zábavného
020 Chceš se k nám přidat
021 V sobotu máš čas
022 Dejme si spolu večeři
023 Přijít by bylo skvělé
024 Děkuji, ale nemůžu přijít
025 V kolik mám přijít
026 Mohu něco přinést
027 Přijď na kávu
028 Klidně se k nám přidej
029 Přijdu s radostí
030 Dáš si se mnou oběd
031 Chci tě pozvat
032 Kolik je teď hodin
033 Budu tam v poledne
034 Po obědě mám čas
035 Co děláš dnes večer
036 Uvidíme se v obvyklou dobu
037 Zítra ráno mám čas
038 Sejděme se příští týden
039 Přijdu trochu dřív
040 Je velmi větrno
041 Zítra může sněžit
042 Vezmi si deštník
043 Je teplo a vlhko
044 Dnes v noci je jasno
045 Venku mrzne
046 Zatahuje se
047 Přestalo pršet
048 Cítí se podzim
049 Dnes je trochu chladno
050 Musím uvařit večeři
051 Zavřeš dveře
052 Umyjme nádobí
053 Utři prosím stůl
054 Kdo vaří dnes večer
055 Zaliji rostliny
056 Uklidme spolu
057 Zapneš topení
058 Obvykle vstávám brzy
059 Každé ráno se sprchuji
060 Čistím si zuby dvakrát denně
061 Do práce jezdím autobusem
062 V poledne obědvám
063 Po večeři chodím na procházku
064 Před spaním čtu
065 Každý den si uklízím stůl
066 Celý den piji vodu
067 V noci zhasínám světla
068 Obvykle chodím spát brzy
069 Každé ráno snídám
070 Dlouho jsme se neviděli
071 Jak se má tvoje rodina
072 Znáš už tuto oblast
073 Vážím si tvých milých slov
074 Děkuji, že jste si udělali čas
075 Děkuji za vaši podporu
076 Byla to moje chyba
077 Děkuji za rychlou odpověď
078 Píšu kvůli dotazu k tomu
079 V příloze najdete dokument
080 Jsem k dispozici, kdykoli vám to vyhovuje"""
LANG['sv'] = """001 Det gör mig glad
002 Jag är mycket förvånad
003 Jag känner mig lite ensam
004 Jag ser verkligen fram emot det
005 Jag känner mig lugn och avslappnad
006 Jag känner mig lite nere
007 Jag är verkligen upprymd
008 Jag föredrar te framför kaffe
009 Vi borde ses snart
010 Du är en fantastisk vän
011 Jag saknar dig
012 Jag hade jättekul
013 Hur är dina vänner
014 Jag ska presentera dig för mina vänner
015 Låt oss hålla kontakten
016 Tack för att du är min vän
017 Jag litar på dig
018 Vi har känt varandra i många år
019 Låt oss göra något roligt tillsammans
020 Vill du hänga med oss
021 Har du tid på lördag
022 Låt oss äta middag tillsammans
023 Jag skulle gärna komma
024 Tack, men jag kan inte komma
025 Vilken tid ska jag komma
026 Kan jag ta med något
027 Kom förbi på en kaffe
028 Du är välkommen att hänga med
029 Jag kommer gärna
030 Vill du äta lunch med mig
031 Jag vill gärna bjuda in dig
032 Vad är klockan nu
033 Jag är där vid lunchtid
034 Jag har tid efter lunch
035 Vad gör du i kväll
036 Vi ses på den vanliga tiden
037 Jag har tid i morgon förmiddag
038 Låt oss ses nästa vecka
039 Jag kommer lite tidigare
040 Det blåser mycket
041 Det kan snöa i morgon
042 Ta med ett paraply
043 Det är varmt och fuktigt
044 Himlen är klar i natt
045 Det är iskallt ute
046 Det håller på att mulna
047 Regnet har slutat
048 Det känns som höst
049 Det är lite kyligt i dag
050 Jag måste laga middag
051 Kan du stänga dörren
052 Låt oss diska
053 Torka av bordet, tack
054 Vem lagar mat i kväll
055 Jag vattnar blommorna
056 Låt oss städa tillsammans
057 Kan du sätta på värmen
058 Jag brukar vakna tidigt
059 Jag duschar varje morgon
060 Jag borstar tänderna två gånger dagligen
061 Jag åker buss till jobbet
062 Jag äter lunch vid tolv
063 Jag tar en promenad efter middagen
064 Jag läser före sömnen
065 Jag ordnar mitt skrivbord varje dag
066 Jag dricker vatten hela dagen
067 Jag släcker lamporna på natten
068 Jag brukar lägga mig tidigt
069 Jag äter frukost varje morgon
070 Jag har inte sett dig på evigheter
071 Hur mår din familj
072 Har du varit i området förut
073 Jag uppskattar dina vänliga ord
074 Tack för att du tog dig tid
075 Jag är tacksam för ditt stöd
076 Det var mitt fel
077 Tack för ditt snabba svar
078 Jag skriver för att fråga om detta
079 Här bifogas dokumentet
080 Jag är tillgänglig när det passar dig"""
T = build(LANG, A, B)
