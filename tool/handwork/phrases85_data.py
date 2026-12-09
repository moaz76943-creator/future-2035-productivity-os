"""Phrases batch 85 (wave 5, slice 474:554): pl tr uk cs sv. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 474, 554
CODES = ['pl', 'tr', 'uk', 'cs', 'sv']
SCRIPT = {'pl': 'Latn', 'tr': 'Latn', 'uk': 'Cyrl', 'cs': 'Latn', 'sv': 'Latn'}
LANG = {}
LANG['pl'] = """001 Słucham, w czym mogę pomóc
002 Proszę połączyć mnie z obsługą klienta
003 Czy mogę potwierdzić Pana numer telefonu
004 Mam nadzieję, że u Pana wszystko dobrze
005 Czekam na odpowiedź
006 Proszę się kontaktować w każdej chwili
007 Proszę potwierdzić otrzymanie tej wiadomości
008 Aktualizujmy tę korespondencję na bieżąco
009 Przygotowuję się do egzaminów
010 Ta część była dla mnie niejasna
011 Uczmy się razem w bibliotece
012 Muszę skończyć pracę badawczą
013 Powtórzmy ostatni rozdział
014 Czy mogę zadać pytanie po zajęciach
015 Przyjaźnimy się od lat
016 Zawsze możesz na mnie liczyć
017 Czy plan na dziś wieczór jest aktualny
018 Dzięki, że zawsze jesteś przy mnie
019 Pozdrów wszystkich ode mnie
020 Mam dwóch braci i jedną siostrę
021 Mamy spotkanie rodzinne
022 Odwiedźmy ich w ten weekend
023 Cieszy mnie, że utrzymujemy kontakt
024 Zaprośmy ich na kolację
025 To mnie naprawdę ekscytuje
026 Czuję lekki stres
027 Jest mi to obojętne
028 Bardzo za to dziękuję
029 To trochę mnie niepokoi
030 Miło mi to słyszeć
031 Teraz czuję się znacznie pewniej
032 Czy mogę zadać szybkie pytanie
033 Może zjemy razem lunch
034 Co powiesz na spacer
035 Podaj mi tę książkę
036 Pomóż mi
037 Co proponujesz, żebyśmy zrobili
038 Wygląda na to, że jest tu problem
039 Ta usługa mnie nie satysfakcjonuje
040
041 Czy mogę porozmawiać z kierownikiem
042 Wyjaśnijmy to razem
043 Zajmę się tym od razu
044 Proszę przyjąć reklamację
045 Czy mógłby Pan to dla mnie wymienić
046 Jak szybko można to rozwiązać
047 Wstaję codziennie o siódmej rano
048 Szykuję się do pracy
049 Idę teraz spać
050 Muszę pościelić łóżko
051 Nastaw budzik na szóstą
052 Idę na siłownię
053 Nie zapomnij najpierw się rozgrzać
054 Kto wygrał mecz wczoraj wieczorem
055 Zagrajmy w piłkę nożną
056 Mecz zakończył się remisem
057 Pływanie jest świetne na plecy
058 Zrób krótką przerwę między seriami
059 Jakie filmy lubisz
060 Czy możesz polecić dobrą książkę
061 Co teraz oglądasz
062 Chodźmy dziś wieczorem do kina
063 Lubię podróżować i odkrywać nowe miejsca
064 Chodźmy w ten weekend na wędrówkę
065 Uczę się nowego języka
066 Weekendy spędzam z rodziną
067 Szukam dwupokojowego mieszkania
068 Czy drzwi wejściowe są zamknięte na klucz
069 Muszę zrobić pranie
070 Czy mógłbyś wynieść śmieci
071 Posprzątajmy salon
072 Zamiotę podłogę
073 Muszę wyprasować ubrania
074 Czy możesz dać mi przepis
075 Włóż zakupy do lodówki
076 Gotuj na wolnym ogniu dziesięć minut
077 Internet jest dziś naprawdę wolny
078 Czy możesz wysłać mi link
079 Pamiętaj o kopii zapasowej plików
080 Jak połączyć się z internetem bezprzewodowym"""
LANG['tr'] = """001 Dinliyorum, nasıl yardımcı olabilirim
002 Lütfen beni müşteri hizmetlerine aktarın
003 Telefon numaranızı doğrulayabilir miyim
004 Umarım bu e-posta sizi iyi bulur
005 Yanıtınızı bekliyorum
006 İstediğiniz zaman bana ulaşabilirsiniz
007 Lütfen bu e-postanın alındığını onaylayın
008 Bu yazışmayı güncel tutalım
009 Sınavlarıma hazırlanıyorum
010 Bu kısmı anlamadım
011 Kütüphanede birlikte ders çalışalım
012 Araştırma ödevimi bitirmem gerekiyor
013 Son bölümü gözden geçirelim
014 Dersten sonra bir soru sorabilir miyim
015 Yıllardır arkadaşız
016 Bana her zaman güvenebilirsin
017 Bu akşam hâlâ planımız geçerli mi
018 Hep yanımda olduğun için teşekkürler
019 Herkese benden selam söyle
020 İki erkek kardeşim ve bir kız kardeşim var
021 Bir aile toplantımız var
022 Bu hafta sonu onları ziyaret edelim
023 İletişimde kaldığımıza sevindim
024 Onları yemeğe davet edelim
025 Bu beni gerçekten heyecanlandırıyor
026 Biraz stres hissediyorum
027 Benim için fark etmez
028 Bunun için gerçekten minnettarım
029 Bu beni biraz endişelendiriyor
030 Bunu duyduğuma sevindim
031 Şimdi kendimi çok daha güvende hissediyorum
032 Sana hızlı bir soru sorabilir miyim
033 Birlikte öğle yemeği yesek nasıl olur
034 Yürüyüşe çıksak nasıl olur
035 O kitabı bana uzatır mısın
036 Bana yardım edebilir misin
037 Ne yapmamızı öneriyorsun
038 Burada bir sorun var gibi görünüyor
039 Bu hizmetten memnun değilim
040 Parasını verdiğim şey bu değil
041 Müdürle görüşebilir miyim
042 Bunu birlikte çözelim
043 Hemen ilgileneceğim
044 Şikâyette bulunmak istiyorum
045 Bunu benim için değiştirebilir misiniz
046 Bu ne kadar sürede çözülebilir
047 Her sabah yedide uyanırım
048 İşe gitmek için hazırlanıyorum
049 Şimdi yatmaya gidiyorum
050 Yatağımı toplamam gerekiyor
051 Alarmı altıya kur
052 Spor salonuna gidiyorum
053 Önce ısınmayı unutma
054 Dün gece maçı kim kazandı
055 Hadi bir futbol maçı oynayalım
056 Maç berabere bitti
057 Yüzmek sırt için harika
058 Setler arasında kısa bir mola ver
059 Ne tür filmleri seversin
060 İyi bir kitap önerir misin
061 Bu günlerde ne izliyorsun
062 Bu akşam sinemaya gidelim
063 Seyahat etmeyi ve yeni yerler keşfetmeyi severim
064 Bu hafta sonu doğa yürüyüşüne çıkalım
065 Yeni bir dil öğreniyorum
066 Hafta sonlarımı ailemle geçiririm
067 İki odalı bir daire arıyorum
068 Ön kapıyı kilitledin mi
069 Çamaşır yıkamam gerekiyor
070 Çöpü çıkarır mısın
071 Oturma odasını toplayalım
072 Yeri süpüreceğim
073 Kıyafetlerimi ütülemem gerekiyor
074 Bana tarifi verebilir misin
075 Alışverişi buzdolabına koy
076 On dakika kısık ateşte pişmeye bırak
077 İnternet bugün gerçekten yavaş
078 Bana bağlantıyı gönderebilir misin
079 Dosyalarının yedeğini aldığından emin ol
080 Kablosuz ağa nasıl bağlanırım"""
LANG['uk'] = """001 Слухаю вас, чим можу допомогти
002 Будь ласка, переключіть мене на службу підтримки
003 Чи можу я підтвердити ваш номер телефону
004 Сподіваюся, у вас усе добре
005 Чекатиму на вашу відповідь
006 Звертайтеся в будь-який час
007 Будь ласка, підтвердьте отримання цього листа
008 Підтримуймо цю переписку в актуальному стані
009 Я готуюся до іспитів
010 Ця частина мені незрозуміла
011 Давай вчитися разом у бібліотеці
012 Мені потрібно закінчити курсову роботу
013 Повторімо останній розділ
014 Чи можна поставити запитання після уроку
015 Ми дружимо вже багато років
016 Ти завжди можеш на мене розраховувати
017 Вечірня зустріч у силі
018 Дякую, що ти завжди поруч
019 Передай усім привіт від мене
020 У мене двоє братів і одна сестра
021 У нас буде сімейна зустріч
022 Відвідаймо їх цими вихідними
023 Добре, що ми не втратили зв'язок
024 Запросімо їх на вечерю
025 Мене це дуже тішить
026 Я трохи нервую
027 Мені байдуже
028 Щиро дякую за це
029 Мене це трохи турбує
030 Приємно це чути
031 Тепер у мене набагато більше впевненості
032 Можна поставити тобі швидке запитання
033 Може, пообідаємо разом
034 Як щодо прогулянки
035 Чи не міг би ти подати мені ту книгу
036 Чи не міг би ти мені допомогти
037 Що ти пропонуєш зробити
038 Здається, тут є проблема
039 Цей сервіс мене не влаштовує
040
041 Чи можу я поговорити з керівником
042 Давай розберемося разом
043 Я одразу цим займуся
044 Я хочу подати скаргу
045 Чи не могли б ви замінити це
046 Як швидко це можна вирішити
047 Я прокидаюся о сьомій щоранку
048 Я збираюся на роботу
049 Я лягаю спати
050 Мені потрібно заправити ліжко
051 Постав будильник на шосту
052 Я йду в спортзал
053 Не забудь спочатку розім'ятися
054 Хто виграв матч учора ввечері
055 Давай зіграємо у футбол
056 Матч закінчився внічию
057 Плавання дуже корисне для спини
058 Трохи відпочивай між підходами
059 Які фільми ти любиш
060 Чи можеш порадити гарну книгу
061 Що ти дивишся ці дні
062 Підемо сьогодні ввечері в кіно
063 Я люблю подорожувати й відкривати нові місця
064 Підемо в похід цими вихідними
065 Я вивчаю нову мову
066 Вихідні я проводжу з родиною
067 Я шукаю двокімнатну квартиру
068 Вхідні двері замкнені на ключ
069 Мені потрібно випрати
070 Чи не міг би ти винести сміття
071 Приберімо у вітальні
072 Я підмету підлогу
073 Мені потрібно випрасувати одяг
074 Чи можеш дати мені рецепт
075 Поклади продукти в холодильник
076 Дай потушкуватися десять хвилин
077 Сьогодні інтернет дуже повільний
078 Чи можеш надіслати мені посилання
079 Обов'язково зроби копію своїх файлів
080 Як підключитися до бездротової мережі"""
LANG['cs'] = """001 Poslouchám, jak mohu pomoci
002 Přepojte mě prosím na zákaznický servis
003 Mohu potvrdit vaše telefonní číslo
004 Doufám, že se vám daří dobře
005 Těším se na vaši odpověď
006 Neváhejte se na mě kdykoli obrátit
007 Potvrďte prosím přijetí této zprávy
008 Udržujme tuto konverzaci aktuální
009 Připravuji se na zkoušky
010 Tato část mi nebyla jasná
011 Učme se spolu v knihovně
012 Musím dokončit výzkumnou práci
013 Projděme si poslední kapitolu
014 Mohu se po hodině na něco zeptat
015 Jsme přátelé už léta
016 Vždy se na mě můžeš spolehnout
017 Platí to dnes večer
018 Díky, že tu pro mě vždy jsi
019 Pozdravuj všechny ode mě
020 Mám dva bratry a jednu sestru
021 Máme rodinné setkání
022 Navštivme je tento víkend
023 Těší mě, že jsme zůstali v kontaktu
024 Pozvěme je na večeři
025 Opravdu se na to těším
026 Cítím trochu stresu
027 Je mi to jedno
028 Moc za to děkuji
029 Trochu mě to znepokojuje
030 To je dobré slyšet
031 Teď mám mnohem větší jistotu
032 Mohu se tě na něco rychle zeptat
033 Co kdybychom spolu poobědvali
034 Co takhle jít na procházku
035 Mohl bys mi podat tu knihu
036 Mohl bys mi pomoci
037 Co navrhuješ, abychom udělali
038 Zdá se, že je tu problém
039 Tato služba mě neuspokojuje
040
041 Mohu mluvit s vedoucím
042 Vyřešme to společně
043 Hned se na to podívám
044 Podávám stížnost
045 Mohli byste mi to vyměnit
046 Jak brzy se to dá vyřešit
047 Každé ráno vstávám v sedm
048 Připravuji se do práce
049 Jdu teď spát
050 Musím ustlat postel
051 Nastav budík na šestou
052 Jdu do posilovny
053 Nezapomeň se nejdřív rozcvičit
054 Kdo vyhrál včera večer zápas
055 Zahrajme si fotbal
056 Zápas skončil remízou
057 Plavání je skvělé pro záda
058 Mezi sériemi si krátce odpočiň
059 Jaké filmy se ti líbí
060 Můžeš doporučit dobrou knihu
061 Na co se v poslední době díváš
062 Pojďme dnes večer do kina
063 Cestování a objevování nových míst mě baví
064 Pojďme tento víkend na túru
065 Učím se nový jazyk
066 Víkendy trávím s rodinou
067 Hledám byt se dvěma pokoji
068 Jsou vchodové dveře zamčené
069 Musím vyprat prádlo
070 Mohl bys vynést odpadky
071 Uklidíme obývací pokoj
072 Zameť podlahu
073 Musím vyžehlit oblečení
074 Můžeš mi dát recept
075 Dej nákup do lednice
076 Nech to deset minut vařit na mírném ohni
077 Internet je dnes opravdu pomalý
078 Můžeš mi poslat odkaz
079 Nezapomeň si zálohovat soubory
080 Jak se připojím k wi-fi"""
LANG['sv'] = """001 Det är jag, hur kan jag hjälpa dig
002 Koppla mig till kundtjänst, tack
003 Kan jag bekräfta ditt telefonnummer
004 Jag hoppas att du mår bra
005 Jag ser fram emot ditt svar
006 Tveka inte att höra av dig när som helst
007 Bekräfta gärna mottagandet av detta mejl
008 Låt oss hålla den här tråden uppdaterad
009 Jag förbereder mig inför mina prov
010 Jag förstod inte den här delen
011 Låt oss plugga ihop på biblioteket
012 Jag måste göra klart min uppsats
013 Låt oss gå igenom sista kapitlet
014 Kan jag ställa en fråga efter lektionen
015 Vi har varit vänner i flera år
016 Du kan alltid lita på mig
017 Gäller det fortfarande ikväll
018 Tack för att du alltid finns där för mig
019 Hälsa alla från mig
020 Jag har två bröder och en syster
021 Vi har en familjesammankomst
022 Låt oss besöka dem i helgen
023 Skönt att vi har hållit kontakten
024 Låt oss bjuda hem dem på middag
025 Jag ser verkligen fram emot det här
026 Jag känner mig lite stressad
027 Det spelar ingen roll för mig
028 Jag är verkligen tacksam för det här
029 Det oroar mig lite
030 Det var roligt att höra
031 Nu känner jag mig mycket tryggare
032 Kan jag ställa en snabb fråga
033 Ska vi äta lunch tillsammans
034 Vad sägs om en promenad
035 Kan du räcka mig den boken
036 Skulle du kunna hjälpa mig
037 Vad föreslår du att vi gör
038 Det verkar vara ett problem här
039 Jag är inte nöjd med den här tjänsten
040 Det här är inte vad jag betalade för
041 Kan jag få prata med chefen
042 Låt oss lösa det här tillsammans
043 Jag tittar på det direkt
044 Jag vill lämna ett klagomål
045 Kan du byta ut det här åt mig
046 Hur snart kan det här lösas
047 Jag går upp klockan sju varje morgon
048 Jag gör mig redo för jobbet
049 Jag går och lägger mig nu
050 Jag måste bädda sängen
051 Ställ klockan på sex
052 Jag ska till gymmet
053 Glöm inte att värma upp först
054 Vem vann matchen i går kväll
055 Låt oss spela fotboll
056 Matchen slutade oavgjort
057 Simning är bra för ryggen
058 Ta en kort paus mellan seten
059 Vilken sorts filmer gillar du
060 Kan du rekommendera en bra bok
061 Vad tittar du på nuförtiden
062 Låt oss gå på bio ikväll
063 Jag gillar att resa och utforska nya platser
064 Låt oss gå på vandring i helgen
065 Jag lär mig ett nytt språk
066 Jag tillbringar helgerna med familjen
067 Jag letar efter en tvåa
068 Har du låst ytterdörren
069 Jag måste tvätta
070 Kan du ta ut soporna
071 Låt oss städa vardagsrummet
072 Jag ska sopa golvet
073 Jag måste stryka mina kläder
074 Kan du ge mig receptet
075 Lägg matvarorna i kylen
076 Låt det sjuda i tio minuter
077 Internet är riktigt långsamt i dag
078 Kan du skicka mig länken
079 Se till att säkerhetskopiera dina filer
080 Hur ansluter jag till wifi"""
T = build(LANG, A, B)
