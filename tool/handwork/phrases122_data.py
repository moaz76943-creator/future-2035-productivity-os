"""Phrases batch 122 (wave 6, slice 240:320): ro hu fi el bg da. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 240, 320
CODES = ['ro', 'hu', 'fi', 'el', 'bg', 'da']
SCRIPT = {'ro': 'Latn', 'hu': 'Latn', 'fi': 'Latn', 'el': 'Grek', 'bg': 'Cyrl', 'da': 'Latn'}
LANG = {}
LANG['ro'] = """001 Asta mă bucură
002 Asta mă surprinde foarte mult
003 Simt puțină singurătate
004 Abia aștept
005 Simt calm și relaxare
006 Simt puțină tristețe
007 Simt multă emoție
008 Prefer ceaiul cafelei
009 Ar trebui să ne vedem curând
010 Prietenia ta este minunată
011 Mi-e dor de tine
012 Mi-a făcut mare plăcere
013 Cum sunt prietenii tăi
014 Îți voi prezenta prietenii mei
015 Să păstrăm legătura
016 Mulțumesc pentru prietenia ta
017 Am încredere în tine
018 Ne cunoaștem de ani de zile
019 Să facem ceva distractiv împreună
020 Vrei să ni te alături
021 Ai timp sâmbătă
022 Să luăm cina împreună
023 Mi-ar plăcea foarte mult să vin
024 Mulțumesc, dar nu pot veni
025 La ce oră să vin
026 Pot aduce ceva
027 Vino la o cafea
028 Alătură-te nouă cu drag
029 Vin cu mare plăcere
030 Vrei să luăm prânzul împreună
031 Aș vrea să te invit
032 Cât este ceasul acum
033 Voi fi acolo la prânz
034 Am timp după prânz
035 Ce faci diseară
036 Ne vedem la ora obișnuită
037 Mâine dimineață am timp
038 Să ne vedem săptămâna viitoare
039 Voi ajunge puțin mai devreme
040 Bate un vânt puternic
041 Mâine ar putea ninge
042 Ia o umbrelă
043 E cald și umed
044 Cerul este senin în noaptea asta
045 Afară este foarte frig
046 Se înnorează
047 Ploaia s-a oprit
048 Se simte toamna
049 Azi este puțin răcoare
050 Trebuie să gătesc cina
051 Poți închide ușa
052 Să spălăm vasele
053 Șterge masa, te rog
054 Cine gătește diseară
055 Voi uda plantele
056 Să facem ordine împreună
057 Poți porni încălzirea
058 De obicei mă trezesc devreme
059 Fac duș în fiecare dimineață
060 Mă spăl pe dinți de două ori
061 Merg la muncă cu autobuzul
062 Prânzesc la amiază
063 Mă plimb după cină
064 Citesc înainte de culcare
065 Îmi ordonez biroul în fiecare zi
066 Beau apă toată ziua
067 Sting luminile noaptea
068 De obicei mă culc devreme
069 Iau micul dejun în fiecare dimineață
070 Nu ne-am mai văzut de mult
071 Ce mai face familia ta
072 Cunoști deja zona aceasta
073 Apreciez cuvintele tale amabile
074 Vă mulțumesc pentru timpul acordat
075 Vă mulțumesc pentru sprijin
076 A fost greșeala mea
077 Vă mulțumesc pentru răspunsul rapid
078 Scriu pentru a mă informa despre asta
079 Găsiți atașat documentul
080 Mă puteți contacta când vă convine"""
LANG['hu'] = """001 Ez boldoggá tesz
002 Ez nagyon meglep
003 Kicsit magányosnak érzem magam
004 Nagyon várom
005 Nyugodt és kiegyensúlyozott vagyok
006 Kicsit lehangolt vagyok
007 Nagyon izgatott vagyok
008 A teát jobban szeretem a kávénál
009 Hamarosan találkoznunk kellene
010 Nagyszerű barát vagy
011 Hiányzol
012 Nagyon jól szórakoztam
013 Milyenek a barátaid
014 Bemutatlak a barátaimnak
015 Maradjunk kapcsolatban
016 Köszönöm, hogy a barátom vagy
017 Bízom benned
018 Évek óta ismerjük egymást
019 Csináljunk valami vidámat együtt
020 Csatlakoznál hozzánk
021 Szabad vagy szombaton
022 Vacsorázzunk együtt
023 Nagyon szívesen elmegyek
024 Köszönöm, de nem tudok eljönni
025 Hánykor jöjjek
026 Hozhatok valamit
027 Jöjj át egy kávéra
028 Szívesen látunk, csatlakozz
029 Szívesen elmegyek
030 Ebédelnél velem
031 Meg szeretnélek hívni
032 Hány óra van most
033 Délben ott leszek
034 Ebéd után ráérek
035 Mit csinálsz ma este
036 A szokott időben találkozunk
037 Holnap reggel ráérek
038 Találkozzunk jövő héten
039 Kicsit korábban érkezem
040 Nagyon szeles van
041 Holnap havazhat
042 Vigyél esernyőt
043 Meleg és párás az idő
044 Ma éjjel tiszta az ég
045 Odakint fagyos az idő
046 Egyre borúsabb
047 Elállt az eső
048 Őszies érzés
049 Ma kissé hűvös van
050 Meg kell főznöm a vacsorát
051 Becsukod az ajtót
052 Mosogassunk el
053 Töröld le az asztalt
054 Ki főz ma este
055 Megöntözöm a növényeket
056 Takarítsunk együtt
057 Bekapcsolod a fűtést
058 Általában korán kelek
059 Minden reggel zuhanyozom
060 Naponta kétszer fogat mosok
061 Busszal járok dolgozni
062 Délben ebédelek
063 Vacsora után sétálok
064 Alvás előtt olvasok
065 Minden nap rendet rakok az asztalomon
066 Egész nap vizet iszom
067 Éjszaka lekapcsolom a lámpákat
068 Általában korán fekszem le
069 Minden reggel reggelizem
070 Rég nem találkoztunk
071 Hogy van a családod
072 Ismered már ezt a környéket
073 Értékelem kedves szavaidat
074 Köszönöm, hogy időt szánt rám
075 Hálás vagyok a támogatásáért
076 Az én hibám volt
077 Köszönöm a gyors választ
078 Azért írok, hogy erről érdeklődjek
079 Mellékelten találja a dokumentumot
080 Bármikor rendelkezésére állok"""
LANG['fi'] = """001 Se ilahduttaa minua
002 Se yllättää minut kovasti
003 Tunnen oloni hieman yksinäiseksi
004 Odotan sitä todella innolla
005 Tunnen oloni rauhalliseksi ja rentoutuneeksi
006 Minulla on hieman matala mieli
007 Olen todella innoissani
008 Pidän teestä enemmän kuin kahvista
009 Meidän pitäisi tavata pian
010 Olet hieno ystävä
011 Kaipaan sinua
012 Minulla oli todella hauskaa
013 Millaisia ystäväsi ovat
014 Esittelen sinut ystävilleni
015 Pidetään yhteyttä
016 Kiitos, että olet ystäväni
017 Luotan sinuun
018 Olemme tunteneet vuosia
019 Tehdään jotain hauskaa yhdessä
020 Haluatko liittyä seuraamme
021 Onko sinulla aikaa lauantaina
022 Syödään illallinen yhdessä
023 Tulisin mielelläni
024 Kiitos, mutta en pääse tulemaan
025 Mihin aikaan minun pitäisi tulla
026 Voinko tuoda jotain
027 Tule kahville
028 Liity mukaan ihan vapaasti
029 Tulen mielelläni
030 Haluatko lounastaa kanssani
031 Haluaisin kutsua sinut
032 Paljonko kello on nyt
033 Olen siellä keskipäivällä
034 Minulla on aikaa lounaan jälkeen
035 Mitä teet tänä iltana
036 Nähdään tavalliseen aikaan
037 Huomenaamuna minulla on aikaa
038 Tavataan ensi viikolla
039 Tulen hieman aikaisemmin
040 On hyvin tuulista
041 Huomenna voi sataa lunta
042 Ota sateenvarjo mukaan
043 On lämmin ja kostea
044 Taivas on kirkas tänä yönä
045 Ulkona on jäätävän kylmä
046 Alkaa pilvistyä
047 Sade on loppunut
048 Tuntuu syksyltä
049 Tänään on hieman viileää
050 Minun täytyy laittaa illallinen
051 Voisitko sulkea oven
052 Tehdään tiskit
053 Pyyhi pöytä, kiitos
054 Kuka laittaa ruokaa tänä iltana
055 Kastelen kasvit
056 Siivotaan yhdessä
057 Voisitko laittaa lämmityksen päälle
058 Herään yleensä aikaisin
059 Käyn suihkussa joka aamu
060 Harjaan hampaat kahdesti päivässä
061 Menen töihin bussilla
062 Syön lounaan keskipäivällä
063 Käyn kävelyllä illallisen jälkeen
064 Luen ennen nukkumaanmenoa
065 Siivoan työpöytäni joka päivä
066 Juon vettä koko päivän
067 Sammutan valot yöllä
068 Menen yleensä aikaisin nukkumaan
069 Syön aamiaisen joka aamu
070 En ole nähnyt sinua pitkään aikaan
071 Mitä perheellesi kuuluu
072 Oletko käynyt tällä alueella aiemmin
073 Arvostan ystävällisiä sanojasi
074 Kiitos, että käytit aikaasi
075 Olen kiitollinen tuestasi
076 Se oli minun virheeni
077 Kiitos nopeasta vastauksestasi
078 Kirjoitan tiedustellakseni tästä
079 Liitteenä on asiakirja
080 Olen tavoitettavissa sopivana ajankohtana"""
LANG['el'] = """001 Αυτό με ευχαριστεί
002 Αυτό με εκπλήσσει πολύ
003 Νιώθω λίγη μοναξιά
004 Το περιμένω με ανυπομονησία
005 Νιώθω ηρεμία και χαλάρωση
006 Νιώθω λίγη στεναχώρια
007 Νιώθω μεγάλο ενθουσιασμό
008 Προτιμώ το τσάι από τον καφέ
009 Πρέπει να τα πούμε σύντομα
010 Η φιλία σου είναι υπέροχη
011 Μου λείπεις
012 Πέρασα πολύ καλά
013 Πώς είναι οι φίλοι σου
014 Θα σε συστήσω στους φίλους μου
015 Ας κρατήσουμε επαφή
016 Ευχαριστώ για τη φιλία σου
017 Σε εμπιστεύομαι
018 Γνωριζόμαστε εδώ και χρόνια
019 Ας κάνουμε κάτι διασκεδαστικό μαζί
020 Θα ήθελες να έρθεις μαζί μας
021 Έχεις χρόνο το Σάββατο
022 Ας φάμε βραδινό μαζί
023 Θα ήθελα πολύ να έρθω
024 Ευχαριστώ, αλλά δεν μπορώ να έρθω
025 Τι ώρα να έρθω
026 Μπορώ να φέρω κάτι
027 Έλα για καφέ
028 Έλα μαζί μας με χαρά
029 Θα έρθω με χαρά
030 Θα ήθελες να φάμε μεσημεριανό μαζί
031 Θα ήθελα να σε προσκαλέσω
032 Τι ώρα είναι τώρα
033 Θα είμαι εκεί το μεσημέρι
034 Έχω χρόνο μετά το μεσημεριανό
035 Τι κάνεις απόψε
036 Τα λέμε στην συνηθισμένη ώρα
037 Αύριο το πρωί έχω χρόνο
038 Ας συναντηθούμε την επόμενη εβδομάδα
039 Θα φτάσω λίγο νωρίτερα
040 Φυσάει πολύ
041 Αύριο ίσως χιονίσει
042 Πάρε μια ομπρέλα
043 Κάνει ζέστη και υγρασία
044 Ο ουρανός είναι καθαρός απόψε
045 Έξω παγώνει
046 Αρχίζει να συννεφιάζει
047 Η βροχή σταμάτησε
048 Μοιάζει με φθινόπωρο
049 Σήμερα κάνει λίγο δροσιά
050 Πρέπει να μαγειρέψω το βραδινό
051 Μπορείς να κλείσεις την πόρτα
052 Ας πλύνουμε τα πιάτα
053 Σκούπισε το τραπέζι, σε παρακαλώ
054 Ποιος μαγειρεύει απόψε
055 Θα ποτίσω τα φυτά
056 Ας συγυρίσουμε μαζί
057 Μπορείς να ανάψεις τη θέρμανση
058 Συνήθως ξυπνάω νωρίς
059 Κάνω ντους κάθε πρωί
060 Βουρτσίζω τα δόντια μου δύο φορές
061 Πηγαίνω στη δουλειά με το λεωφορείο
062 Τρώω μεσημεριανό το μεσημέρι
063 Κάνω βόλτα μετά το βραδινό
064 Διαβάζω πριν κοιμηθώ
065 Τακτοποιώ το γραφείο μου κάθε μέρα
066 Πίνω νερό όλη μέρα
067 Σβήνω τα φώτα το βράδυ
068 Συνήθως πηγαίνω νωρίς για ύπνο
069 Παίρνω πρωινό κάθε πρωί
070 Έχω πολύ καιρό να σε δω
071 Πώς είναι η οικογένειά σου
072 Έχεις ξανάρθει σε αυτή την περιοχή
073 Εκτιμώ τα καλά σου λόγια
074 Ευχαριστώ που διαθέσατε χρόνο
075 Ευχαριστώ για την υποστήριξή σας
076 Ήταν δικό μου λάθος
077 Ευχαριστώ για την άμεση απάντηση
078 Γράφω για να ρωτήσω σχετικά με αυτό
079 Επισυνάπτεται το έγγραφο
080 Είμαι στη διάθεσή σας όποτε βολεύει"""
LANG['bg'] = """001 Това ме радва
002 Това ме изненадва много
003 Чувствам леко самота
004 Много очаквам това
005 Чувствам спокойствие и отпускане
006 Чувствам лека тъга
007 Чувствам силно вълнение
008 Предпочитам чай пред кафе
009 Трябва да се видим скоро
010 Приятелството ти е прекрасно
011 Липсваш ми
012 Прекарах много добре
013 Какви са приятелите ти
014 Ще те запозная с приятелите си
015 Да поддържаме връзка
016 Благодаря за приятелството ти
017 Имам ти доверие
018 Познаваме се от години
019 Да направим нещо забавно заедно
020 Искаш ли да се присъединиш към нас
021 Имаш ли време в събота
022 Да вечеряме заедно
023 Много ми се иска да дойда
024 Благодаря, но не мога да дойда
025 В колко часа да дойда
026 Мога ли да донеса нещо
027 Заповядай на кафе
028 Присъединявай се с удоволствие
029 Ще дойда с удоволствие
030 Искаш ли да обядваме заедно
031 Искам да те поканя
032 Колко е часът сега
033 Ще бъда там по обяд
034 След обяд имам време
035 Какво правиш тази вечер
036 Ще се видим в обичайния час
037 Утре сутрин имам време
038 Да се срещнем следващата седмица
039 Ще пристигна малко по-рано
040 Много е ветровито
041 Утре може да завали сняг
042 Вземи чадър
043 Топло и влажно е
044 Небето е ясно тази нощ
045 Навън е ледено студено
046 Става облачно
047 Дъждът спря
048 Усеща се есен
049 Днес е малко прохладно
050 Трябва да сготвя вечеря
051 Можеш ли да затвориш вратата
052 Да измием чиниите
053 Избърши масата, моля
054 Кой готви тази вечер
055 Ще полея растенията
056 Да почистим заедно
057 Можеш ли да пуснеш отоплението
058 Обикновено ставам рано
059 Вземам душ всяка сутрин
060 Мия зъбите си два пъти на ден
061 Ходя на работа с автобус
062 Обядвам по обяд
063 Разхождам се след вечеря
064 Чета преди сън
065 Подреждам бюрото си всеки ден
066 Пия вода през целия ден
067 Изключвам светлините през нощта
068 Обикновено лягам рано
069 Закусвам всяка сутрин
070 Не сме се виждали отдавна
071 Как е семейството ти
072 Познаваш ли вече този район
073 Ценя добрите ти думи
074 Благодаря, че отделихте време
075 Благодаря за подкрепата ви
076 Беше моя грешка
077 Благодаря за бързия отговор
078 Пиша, за да попитам за това
079 В прикачения файл е документът
080 На разположение съм, когато ви е удобно"""
LANG['da'] = """001 Det gør mig glad
002 Jeg er meget overrasket
003 Jeg føler mig lidt ensom
004 Jeg glæder mig virkelig til det
005 Jeg føler mig rolig og afslappet
006 Jeg er lidt nedtrykt
007 Jeg er virkelig spændt
008 Jeg foretrækker te frem for kaffe
009 Vi burde ses snart
010 Du er en fantastisk ven
011 Jeg savner dig
012 Jeg havde det rigtig sjovt
013 Hvordan er dine venner
014 Jeg præsenterer dig for mine venner
015 Lad os holde kontakten
016 Tak fordi du er min ven
017 Jeg stoler på dig
018 Vi har kendt hinanden i årevis
019 Lad os gøre noget sjovt sammen
020 Vil du være med
021 Har du tid på lørdag
022 Lad os spise aftensmad sammen
023 Jeg kommer meget gerne
024 Tak, men jeg kan ikke komme
025 Hvornår skal jeg komme
026 Kan jeg tage noget med
027 Kom forbi på en kop kaffe
028 Du er velkommen til at være med
029 Jeg kommer gerne
030 Vil du spise frokost med mig
031 Jeg vil gerne invitere dig
032 Hvad er klokken nu
033 Jeg er der ved middagstid
034 Jeg har tid efter frokost
035 Hvad skal du i aften
036 Vi ses på det sædvanlige tidspunkt
037 Jeg har tid i morgen tidlig
038 Lad os mødes næste uge
039 Jeg kommer lidt tidligere
040 Det blæser meget
041 Det kan sne i morgen
042 Tag en paraply med
043 Det er varmt og fugtigt
044 Himlen er klar i nat
045 Det er iskoldt udenfor
046 Det er ved at blive overskyet
047 Regnen er stoppet
048 Det føles som efterår
049 Det er lidt køligt i dag
050 Jeg skal lave aftensmad
051 Kan du lukke døren
052 Lad os vaske op
053 Tør bordet af, tak
054 Hvem laver mad i aften
055 Jeg vander planterne
056 Lad os rydde op sammen
057 Kan du tænde for varmen
058 Jeg vågner som regel tidligt
059 Jeg tager brusebad hver morgen
060 Jeg børster tænder to gange dagligt
061 Jeg tager bussen på arbejde
062 Jeg spiser frokost ved tolv
063 Jeg går en tur efter aftensmaden
064 Jeg læser, før jeg sover
065 Jeg rydder mit skrivebord hver dag
066 Jeg drikker vand hele dagen
067 Jeg slukker lyset om natten
068 Jeg går som regel tidligt i seng
069 Jeg spiser morgenmad hver morgen
070 Jeg har ikke set dig i evigheder
071 Hvordan har din familie det
072 Har du været i området før
073 Jeg sætter pris på dine venlige ord
074 Tak fordi du tog dig tid
075 Jeg er taknemmelig for din støtte
076 Det var min fejl
077 Tak for dit hurtige svar
078 Jeg skriver for at spørge om dette
079 Dokumentet er vedhæftet
080 Jeg er tilgængelig, når det passer dig"""
T = build(LANG, A, B)
