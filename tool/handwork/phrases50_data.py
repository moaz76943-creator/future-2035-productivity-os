"""Phrases batch 50 (wave 5, slice 74:154): pl tr uk cs sv. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 74, 154
CODES = ['pl', 'tr', 'uk', 'cs', 'sv']
SCRIPT = {'pl': 'Latn', 'tr': 'Latn', 'uk': 'Cyrl', 'cs': 'Latn', 'sv': 'Latn'}
LANG = {}
LANG['pl'] = """001 Jak idzie praca
002 Jak się miewa rodzina
003 Mieszkasz w pobliżu
004 Jak dziś były korki
005
006 Rozumiem, co masz na myśli
007 Jaka dziś data
008 Zaraz wracam
009 Ile to potrwa
010 Masz jutro czas
011 Jak najszybciej
012 Jaki dziś dzień
013 Jest wpół do czwartej
014 To trwa około dwudziestu minut
015 O której to otwierają
016 Pojutrze
017 Kilka dni temu
018 Za parę godzin
019 To piękny dzień
020 Dziś jest upalnie
021 Na dworze jest siarczysty mróz
022 Na dworze leje deszcz
023 Dziś jest bardzo wietrznie
024 Nie zapomnij parasola
025 Jest słonecznie i ciepło
026 Jest trochę chłodno
027 Dziś jest pochmurnie
028 Dziś jest bardzo wilgotno
029 Na dworze jest gęsta mgła
030 Pada obfity śnieg
031 Nadciąga burza
032 Zostańmy dziś w domu
033 Czy możemy prosić o wodę
034 Czy są państwo gotowi zamówić
035 Czy możemy zapłacić osobno
036 Proszę zamknij okno
037 Czy te warzywa są ekologiczne
038 Proszę nakryj do stołu
039 Czy macie dania wegetariańskie
040 Tego nie ma w magazynie
041 Gdzie jest dział nabiałowy
042 Sprawdź datę ważności
043 Czy te owoce są świeże
044 Gdzie jest dział z pieczywem
045 Umyj owoce przed jedzeniem
046 Ile to kosztuje
047 Czy jest jakaś zniżka
048 Czy mogę zapłacić gotówką
049 Jaka jest wasza polityka zwrotów
050 Czy mogę przedłużyć umowę
051 Czy to wasza ostateczna oferta
052 Czy możemy się spotkać w połowie drogi
053 Pomyśl o korzyściach długoterminowych
054 Brzmi to uczciwie
055 Umowa stoi
056 To sytuacja korzystna dla obu stron
057 Przyjmuję propozycje
058 To mi odpowiada
059 Gdzie są przymierzalnie
060 Spróbujmy czegoś nowego
061 Co mam włożyć dziś wieczorem
062 Czy obowiązuje dress code
063 Wolę swobodne ubrania
064 Ta koszula wymaga prasowania
065 Ten kolor naprawdę ci pasuje
066 Dziś wyglądasz naprawdę elegancko
067 Ta tkanina jest bardzo miękka
068 Czy można to prać w pralce
069 Te buty są bardzo wygodne
070 Włóż kurtkę
071 Podwiń rękawy
072 Zapnij suwak w płaszczu
073 Wszystko jest schludne i czyste
074 Ładnie pasuje do twojej koszuli
075 Gdzie jest stanowisko odprawy
076 Czy lot jest planowy
077 Mój lot jest opóźniony
078 Proszę zapiąć pasy
079 Mój bagaż zaginął
080 Wolę miejsce przy przejściu"""
LANG['tr'] = """001 İşler nasıl gidiyor
002 Ailen nasıl
003 Yakınlarda mı yaşıyorsun
004 Bugün trafik nasıldı
005 Daha önce buraya geldin mi
006 Ne demek istediğini anlıyorum
007 Bugün ayın kaçı
008 Hemen döneceğim
009 Ne kadar sürer
010 Yarın müsait misin
011 En kısa zamanda
012 Bugün günlerden ne
013 Saat üç buçuk
014 Yaklaşık yirmi dakika sürer
015 Ne zaman açılıyor
016 Öbür gün
017 Birkaç gün önce
018 Birkaç saat içinde
019 Güzel bir gün
020 Bugün hava çok sıcak
021 Dışarısı çok soğuk
022 Dışarıda sağanak yağmur var
023 Bugün çok rüzgârlı
024 Şemsiyeni unutma
025 Güneşli ve ılık
026 Hava biraz serin
027 Bugün hava bulutlu
028 Bugün hava çok nemli
029 Dışarıda yoğun sis var
030 Yoğun kar yağıyor
031 Fırtına yaklaşıyor
032 Bugün evde kalalım
033 Biraz su alabilir miyiz
034 Sipariş vermeye hazır mısınız
035 Hesabı bölebilir miyiz
036 Lütfen pencereyi kapat
037 Bu sebzeler organik mi
038 Lütfen sofrayı kur
039 Vejetaryen seçenekleriniz var mı
040 Bu ürün tükendi
041 Süt ürünleri reyonu nerede
042 Son kullanma tarihine bak
043 Bu meyve taze mi
044 Fırın reyonu nerede
045 Meyveyi yemeden önce yıka
046 Bunun fiyatı ne kadar
047 İndirim var mı
048 Nakit ödeyebilir miyim
049 İade politikanız nedir
050 Sözleşmeyi yenileyebilir miyim
051 Son teklifiniz bu mu
052 Ortada buluşabilir miyiz
053 Uzun vadeli yararları düşün
054 Bu adil görünüyor
055 Anlaştık
056 Bu herkesin kazandığı bir durum
057 Önerilere açığım
058 Bana uyar
059 Soyunma odaları nerede
060 Yeni bir şey deneyelim
061 Bu akşam ne giymeliyim
062 Kıyafet kuralı var mı
063 Rahat kıyafetleri tercih ederim
064 Bu gömleğin ütülenmesi gerekiyor
065 Bu renk sana çok yakışıyor
066 Bugün çok şık görünüyorsun
067 Bu kumaş çok yumuşak
068 Makinede yıkanabilir mi
069 Bu ayakkabılar çok rahat
070 Ceketini giy
071 Kollarını sıva
072 Montunun fermuarını çek
073 Her şey derli toplu ve temiz
074 Gömleğinle çok güzel uyuyor
075 Check-in tezgâhı nerede
076 Uçuş zamanında mı
077 Uçağım rötar yaptı
078 Lütfen emniyet kemerinizi bağlayın
079 Bagajım kayıp
080 Koridor tarafını tercih ederim"""
LANG['uk'] = """001 Як іде робота
002 Як родина
003 Ти живеш поблизу
004 Які сьогодні затори
005
006 Я розумію, що ти маєш на увазі
007 Яке сьогодні число
008 Я зараз повернуся
009 Скільки це займе
010 Маєш час завтра
011 Якнайшвидше
012 Який сьогодні день
013 Пів на четверту
014 Це займає близько двадцяти хвилин
015 О котрій це відкривається
016 Післязавтра
017 Кілька днів тому
018 За кілька годин
019 Гарний день
020 Сьогодні дуже спекотно
021 На вулиці лютий холод
022 На вулиці ллє дощ
023 Сьогодні дуже вітряно
024 Не забудь парасольку
025 Сонячно й тепло
026 Трохи прохолодно
027 Сьогодні хмарно
028 Сьогодні дуже волого
029 На вулиці густий туман
030 Іде сильний сніг
031 Насувається буря
032 Давай сьогодні залишимося вдома
033 Можна нам води
034 Ви готові замовляти
035 Можна розрахуватися окремо
036 Зачини вікно, будь ласка
037 Ці овочі органічні
038 Накрий на стіл, будь ласка
039 У вас є вегетаріанські страви
040 Цього немає в наявності
041 Де відділ молочних продуктів
042 Перевір термін придатності
043 Ці фрукти свіжі
044 Де відділ випічки
045 Помий фрукти перед їжею
046 Скільки це коштує
047 Чи є знижка
048 Можна заплатити готівкою
049 Які ваші умови повернення
050 Чи можна продовжити договір
051 Це ваша остання пропозиція
052 Давайте знайдемо компроміс
053 Подумай про довгострокові переваги
054 Це звучить справедливо
055 Домовилися
056 Це вигідно для обох сторін
057 Приймаю пропозиції
058 Мені це підходить
059 Де примірочні
060 Давай спробуємо щось нове
061 Що вдягнути ввечері
062 Чи є дрес-код
063 Я віддаю перевагу повсякденному одягу
064 Цю сорочку треба попрасувати
065 Цей колір тобі дуже пасує
066 Сьогодні ти виглядаєш дуже стильно
067 Ця тканина дуже м'яка
068 Чи можна прати в машинці
069 Це взуття дуже зручне
070 Вдягни куртку
071 Засучи рукави
072 Застібни змійку на пальті
073 Усе охайно й чисто
074 Це гарно пасує до твоєї сорочки
075 Де стійка реєстрації
076 Рейс вчасно
077 Мій рейс затримується
078 Пристебніть паски, будь ласка
079 Мій багаж загублено
080 Я віддаю перевагу місцю біля проходу"""
LANG['cs'] = """001 Jak jde práce
002 Jak se má rodina
003 Bydlíš poblíž
004 Jaký byl dnes provoz
005
006 Chápu, co tím myslíš
007 Kolikátého je dnes
008 Hned se vrátím
009 Jak dlouho to bude trvat
010 Máš zítra čas
011 Co nejdřív
012 Jaký je dnes den
013 Je půl čtvrté
014 Trvá to asi dvacet minut
015 V kolik to otevírá
016 Pozítří
017 Před několika dny
018 Za pár hodin
019 Je krásný den
020 Dnes je horko k zalknutí
021 Venku je ukrutná zima
022 Venku leje jako z konve
023 Dnes je velmi větrno
024 Nezapomeň deštník
025 Je slunečno a teplo
026 Je trochu chladno
027 Dnes je zataženo
028 Dnes je velká vlhkost
029 Venku je hustá mlha
030 Hustě sněží
031 Blíží se bouřka
032 Zůstaňme dnes doma
033 Mohli bychom dostat vodu
034 Jste připraveni objednat
035 Můžeme platit zvlášť
036 Zavři prosím okno
037 Je tato zelenina bio
038 Prosím prostři stůl
039 Máte vegetariánská jídla
040 Tohle není skladem
041 Kde je oddělení mléčných výrobků
042 Zkontroluj datum spotřeby
043 Je tohle ovoce čerstvé
044 Kde je pekařství
045 Umyj ovoce před jídlem
046 Kolik to stojí
047 Je nějaká sleva
048 Mohu zaplatit hotově
049 Jaké jsou vaše podmínky vrácení
050 Mohu prodloužit smlouvu
051 Je to vaše poslední nabídka
052 Mohli bychom se potkat na půl cesty
053 Mysli na dlouhodobé výhody
054 Zní to spravedlivě
055 Platí
056 Je to výhodné pro obě strany
057 Přijímám návrhy
058 To mi vyhovuje
059 Kde jsou zkušební kabinky
060 Zkusme něco nového
061 Co si mám dnes večer obléct
062 Je tu dress code
063 Dávám přednost volnějšímu oblečení
064 Tato košile potřebuje vyžehlit
065 Ta barva ti opravdu sluší
066 Dnes ti to moc sluší
067 Tato látka je velmi měkká
068 Dá se prát v pračce
069 Tyto boty jsou velmi pohodlné
070 Obleč si bundu
071 Vyhrň si rukávy
072 Zapni zip u kabátu
073 Všechno je upravené a čisté
074 Hezky ladí s tvou košilí
075 Kde je přepážka odbavení
076 Je let včas
077 Můj let má zpoždění
078 Připoutejte se, prosím
079 Moje zavazadlo se ztratilo
080 Dávám přednost místu u uličky"""
LANG['sv'] = """001 Hur går jobbet
002 Hur mår familjen
003 Bor du i närheten
004 Hur var trafiken i dag
005 Har du varit här förut
006 Jag förstår vad du menar
007 Vilket datum är det i dag
008 Jag kommer strax tillbaka
009 Hur lång tid tar det
010 Har du tid i morgon
011 Så snart som möjligt
012 Vilken dag är det i dag
013 Klockan är halv fyra
014 Det tar ungefär tjugo minuter
015 När öppnar det
016 I övermorgon
017 För några dagar sedan
018 Om ett par timmar
019 Det är en vacker dag
020 Det är jättevarmt i dag
021 Det är iskallt ute
022 Det öser ner ute
023 Det blåser mycket i dag
024 Glöm inte ditt paraply
025 Det är soligt och varmt
026 Det är lite kyligt
027 Det är molnigt i dag
028 Det är väldigt fuktigt i dag
029 Det är tjock dimma ute
030 Det snöar kraftigt
031 Ett oväder är på väg
032 Låt oss stanna inne i dag
033 Kan vi få lite vatten
034 Är ni redo att beställa
035 Kan vi dela notan
036 Stäng fönstret, tack
037 Är de här grönsakerna ekologiska
038 Duka bordet, tack
039 Har ni vegetariska alternativ
040 Den här är slut i lager
041 Var finns mejeriavdelningen
042 Kolla bäst före-datumet
043 Är den här frukten färsk
044 Var finns brödavdelningen
045 Tvätta frukten före ätandet
046 Hur mycket kostar det här
047 Finns det någon rabatt
048 Kan jag betala kontant
049 Hur ser er returpolicy ut
050 Kan jag förnya avtalet
051 Är det ert slutgiltiga erbjudande
052 Kan vi mötas på halva vägen
053 Tänk på fördelarna på lång sikt
054 Det låter rättvist
055 Då har vi en överenskommelse
056 Det är en win-win-situation
057 Jag är öppen för förslag
058 Det passar mig
059 Var är provhytterna
060 Låt oss prova något nytt
061 Vad ska jag ha på mig i kväll
062 Finns det någon klädkod
063 Jag föredrar vardagliga kläder
064 Den här skjortan behöver strykas
065 Den färgen klär dig verkligen
066 Du ser verkligen stilig ut i dag
067 Det här tyget känns mycket mjukt
068 Går det att maskintvätta
069 De här skorna är mycket sköna
070 Ta på dig jackan
071 Kavla upp ärmarna
072 Dra upp blixtlåset på kappan
073 Allt är snyggt och rent
074 Det matchar din skjorta fint
075 Var är incheckningsdisken
076 Går flyget i tid
077 Mitt flyg är försenat
078 Spänn fast säkerhetsbältet, tack
079 Mitt bagage har kommit bort
080 Jag föredrar en plats vid mittgången"""
T = build(LANG, A, B)
