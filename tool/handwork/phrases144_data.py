"""Phrases batch 144 (wave 7 catch-up, slice 400:480): lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w7 import build
A, B = 400, 480
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['lt'] = """001 Paprastai gaminu namie
002 Iki kitos savaitės
003 Gražios dienos
004 Sveiki sugrįžę
005 Esu iš mažo miestelio
006 Kalbu dviem kalbomis
007 Čia esu dėl darbo
008 Ar gerai miegojai
009 Kaip sekėsi kelionė
010 Kokia graži diena
011 Gero savaitgalio
012 Gerų atostogų
013 Linkiu visa ko geriausio
014 Ačiū už patarimą
015 Ačiū už viską
016 Ačiū už supratingumą
017 Atsiprašau, kad vėluoju
018 Prašau man atleisti
019 Tai nebuvo mano tikslas
020 Ar galėtumėte atidaryti duris
021 Ar galėtumėte kalbėti garsiau
022 Ar galėtumėte minutėlę palaukti
023 Žinoma, ne
024 Dar ne
025 Man nesvarbu
026 Tiesa
027 Tikiuosi, kad viskas gerai
028 Atsiprašau už vėlyvą atsakymą
029 Vertinu jūsų supratingumą
030 Kur vaisiai
031 Ar netoliese yra turgus
032 Ar turite krepšį
033 Tai per daug
034 Kokia kaina
035 Kiek kainuoja viskas kartu
036 Atrodo gražiai
037 Reikia kito dydžio
038 Spalva per ryški
039 Dabar sumokėsiu
040 Prašau įdėti į maišelį
041 Ar priimate grynuosius
042 Staliuką, prašau
043 Ar šis staliukas laisvas
044 Norėtume staliuko lauke
045 Norėčiau arbatos
046 Norėčiau kavos
047 Norėčiau duonos
048 Norėčiau vaisių sulčių
049 Nevalgau saldumynų
050 Be svogūnų, prašau
051 Man labiau tinka lengvas maistas
052 Sriuba buvo skani
053 Viskas buvo puiku
054 Ar galėtume gauti kvitą
055 Grįžkite atgal
056 Pereikite gatvę
057 Eikite pirma gatve
058 Kur bilietų kasa
059 Ar tai tinkamas autobusas
060 Kur važiuoja šis traukinys
061 Kur pasų kontrolė
062 Mano krepšys sunkus
063 Kada prasideda įlaipinimas
064 Man reikia ramaus kambario
065 Kur pusryčių salė
066 Ar galėtumėte pažadinti septintą
067 Kur parkas
068 Ar yra žemėlapis
069 Ar čia galima fotografuoti
070 Dirbu iš namų
071 Man reikia trumpos pertraukos
072 Prašau vėliau perskambinti
073 Pradėkime
074 Pritariu šiam planui
075 Padarykime trumpą pertrauką
076 Prašau atversti vadovėlius
077 Ar galiu paklausti
078 Prašau atidžiai klausytis
079 Šiek tiek suprantu
080 Nežinau šio žodžio"""
LANG['lv'] = """001 Parasti gatavoju mājās
002 Tiksimies nākamnedēļ
003 Jauku dienu
004 Laipni lūdzam atpakaļ
005 Esmu no mazas pilsētas
006 Es runāju divās valodās
007 Esmu šeit darba dēļ
008 Vai labi gulēji
009 Kā pagāja ceļojums
010 Kāda skaista diena
011 Jauku nedēļas nogali
012 Jauku atvaļinājumu
013 Novēlu visu to labāko
014 Paldies par padomu
015 Paldies par visu
016 Paldies par sapratni
017 Atvaino, ka kavēju
018 Lūdzu, piedod man
019 Tas nebija mans nolūks
020 Vai varētu atvērt durvis
021 Vai varētu runāt skaļāk
022 Vai varētu mirkli uzgaidīt
023 Protams, ka nē
024 Vēl ne
025 Man nav iebildumu
026 Tā ir taisnība
027 Ceru, ka viss labi
028 Atvainojiet par novēloto atbildi
029 Novērtēju jūsu sapratni
030 Kur ir augļi
031 Vai tuvumā ir tirgus
032 Vai jums ir grozs
033 Tas ir par daudz
034 Kāda ir cena
035 Cik maksā viss kopā
036 Izskatās jauki
037 Man vajag citu izmēru
038 Krāsa ir pārāk spilgta
039 Tagad samaksāšu
040 Lūdzu, ielieciet maisiņā
041 Vai pieņemat skaidru naudu
042 Galdiņu, lūdzu
043 Vai šis galdiņš ir brīvs
044 Vēlamies galdiņu ārā
045 Vēlos tēju
046 Vēlos kafiju
047 Vēlos maizi
048 Vēlos augļu sulu
049 Es neēdu saldumus
050 Bez sīpoliem, lūdzu
051 Man labāk der viegls ēdiens
052 Zupa bija laba
053 Viss bija jauks
054 Vai varam saņemt čeku
055 Dodieties atpakaļ
056 Pārejiet ielu
057 Ejiet pa pirmo ielu
058 Kur ir biļešu kase
059 Vai šis ir pareizais autobuss
060 Uz kurieni brauc šis vilciens
061 Kur ir pasu kontrole
062 Mana soma ir smaga
063 Kad sākas iekāpšana
064 Man vajag mierīgu istabu
065 Kur ir brokastu zāle
066 Vai varat mani pamodināt septiņos
067 Kur ir parks
068 Vai ir karte
069 Vai šeit drīkst fotografēt
070 Strādāju no mājām
071 Man vajag neilgu pārtraukumu
072 Lūdzu, vēlāk piezvaniet
073 Sāksim
074 Piekrītu šim plānam
075 Padarīsim nelielu pauzi
076 Lūdzu, atveriet grāmatas
077 Vai drīkstu pajautāt
078 Lūdzu, klausieties uzmanīgi
079 Mazliet saprotu
080 Es nezinu šo vārdu"""
LANG['et'] = """001 Süüa teen tavaliselt kodus
002 Näeme järgmisel nädalal
003 Ilusat päeva
004 Tere tulemast tagasi
005 Olen pärit väikelinnast
006 Räägin kahte keelt
007 Olen siin tööasjus
008 Kas magasid hästi
009 Kuidas reis läks
010 Milline ilus päev
011 Ilusat nädalavahetust
012 Head puhkust
013 Soovin sulle kõike head
014 Aitäh nõu eest
015 Aitäh kõige eest
016 Aitäh mõistmise eest
017 Vabandust hilinemise pärast
018 Palun anna mulle andeks
019 See polnud minu eesmärk
020 Kas saaksite ukse avada
021 Kas saaksite valjemini rääkida
022 Kas saaksite hetke oodata
023 Muidugi mitte
024 Veel mitte
025 Mul pole midagi selle vastu
026 See on tõsi
027 Loodan, et teil on kõik hästi
028 Vabandust hilise vastuse pärast
029 Hindan teie mõistmist
030 Kus on puuviljad
031 Kas läheduses on turg
032 Kas teil on korv
033 See on liiga palju
034 Mis see maksab
035 Kui palju maksab kõik koos
036 See näeb ilus välja
037 Vajan teist suurust
038 Värv on liiga hele
039 Maksan nüüd
040 Palun pange kotti
041 Kas võtate sularaha
042 Palun laud
043 Kas see laud on vaba
044 Sooviksime lauda õues
045 Sooviksin teed
046 Sooviksin kohvi
047 Sooviksin leiba
048 Sooviksin puuviljamahla
049 Ma ei söö maiustusi
050 Palun ilma sibulata
051 Eelistan kerget toitu
052 Supp oli hea
053 Kõik oli tore
054 Kas saaksime tšeki
055 Mine tagasi
056 Ületa tänav
057 Mine esimesele tänavale
058 Kus on piletikassa
059 Kas see on õige buss
060 Kuhu see rong läheb
061 Kus on passikontroll
062 Mu kott on raske
063 Millal algab pardalemineku
064 Vajan vaikset tuba
065 Kus on hommikusöögisaal
066 Kas saaksite mind seitsmeks äratada
067 Kus on park
068 Kas on kaart
069 Kas siin võib pildistada
070 Töötan kodus
071 Vajan lühikest pausi
072 Palun helistage hiljem tagasi
073 Alustame
074 Nõustun selle plaaniga
075 Teeme lühikese pausi
076 Palun avage oma raamatud
077 Kas tohin küsida
078 Palun kuulake tähelepanelikult
079 Saan veidi aru
080 Ma ei tea seda sõna"""
LANG['af'] = """001 Ek kook gewoonlik tuis
002 Sien jou volgende week
003 Lekker dag
004 Welkom terug
005 Ek is van 'n klein dorpie
006 Ek praat twee tale
007 Ek is hier vir werk
008 Het jy lekker geslaap
009 Hoe was jou reis
010 Wat 'n pragtige dag
011 Lekker naweek
012 Geniet jou vakansie
013 Alles van die beste
014 Dankie vir jou raad
015 Dankie vir alles
016 Dankie vir jou begrip
017 Jammer ek is laat
018 Vergewe my asseblief
019 Dit was nie my bedoeling nie
020 Kan jy die deur oopmaak
021 Kan jy harder praat
022 Kan jy my 'n oomblik gee
023 Natuurlik nie
024 Nog nie
025 Dit pla my nie
026 Dit is waar
027 Ek hoop dit gaan goed met jou
028 Verskoon die laat antwoord
029 Ek waardeer jou begrip
030 Waar is die vrugte
031 Is daar 'n mark naby
032 Het julle 'n mandjie
033 Dit is te veel
034 Wat is die prys
035 Hoeveel vir alles
036 Dit lyk mooi
037 Ek het 'n ander grootte nodig
038 Die kleur is te helder
039 Ek sal nou betaal
040 Sit dit asseblief in 'n sak
041 Neem julle kontant
042 'n Tafel asseblief
043 Is hierdie tafel vry
044 Ons wil graag 'n tafel buite hê
045 Ek wil graag tee hê
046 Ek wil graag koffie hê
047 Ek wil graag brood hê
048 Ek wil graag vrugtesap hê
049 Ek eet nie lekkers nie
050 Geen uie asseblief
051 Ek verkies ligte kos
052 Die sop was goed
053 Alles was heerlik
054 Kan ons 'n kwitansie kry
055 Gaan terug
056 Steek die straat oor
057 Neem die eerste straat
058 Waar is die kaartjiekantoor
059 Is dit die regte bus
060 Waarheen gaan hierdie trein
061 Waar is die paspoortbeheer
062 My tas is swaar
063 Wanneer begin boarding
064 Ek het 'n stil kamer nodig
065 Waar is die ontbytkamer
066 Kan jy my om sewe wakker maak
067 Waar is die park
068 Is daar 'n kaart
069 Kan ek hier foto's neem
070 Ek werk van die huis af
071 Ek het 'n kort pouse nodig
072 Bel my asseblief later terug
073 Kom ons begin
074 Ek stem saam met hierdie plan
075 Kom ons neem 'n kort pouse
076 Maak asseblief jou boeke oop
077 Kan ek 'n vraag vra
078 Luister asseblief mooi
079 Ek verstaan 'n bietjie
080 Ek ken nie hierdie woord nie"""
LANG['gl'] = """001 Normalmente cociño na casa
002 Vémonos a próxima semana
003 Que teñas un bo día
004 Benvido de novo
005 Son dunha vila pequena
006 Falo dous idiomas
007 Estou aquí por traballo
008 Durmiches ben
009 Como foi a viaxe
010 Que día tan fermoso
011 Bo fin de semana
012 Goza das vacacións
013 Desexoche o mellor
014 Grazas polo consello
015 Grazas por todo
016 Grazas pola comprensión
017 Perdón polo atraso
018 Perdóame, por favor
019 Non foi esa a miña intención
020 Podería abrir a porta
021 Podería falar máis alto
022 Podería darme un momento
023 Claro que non
024 Aínda non
025 Non me importa
026 É certo
027 Espero que esteas ben
028 Desculpe a resposta tardía
029 Agradezo a súa comprensión
030 Onde están as froitas
031 Hai un mercado preto
032 Ten unha cesta
033 É demasiado
034 Cal é o prezo
035 Canto é todo xunto
036 Ten bo aspecto
037 Necesito outro tamaño
038 A cor é demasiado viva
039 Pagarei agora
040 Métao nunha bolsa, por favor
041 Aceptan efectivo
042 Unha mesa, por favor
043 Está libre esta mesa
044 Queriamos unha mesa fóra
045 Quero un té
046 Quero un café
047 Quero un pouco de pan
048 Quero un zume de froita
049 Non como doces
050 Sen cebola, por favor
051 Prefiro comida lixeira
052 A sopa estaba boa
053 Todo estaba moi bo
054 Podemos ter un recibo
055 Volva atrás
056 Cruce a rúa
057 Colla a primeira rúa
058 Onde está a billeteira
059 É este o autobús correcto
060 Cara a onde vai este tren
061 Onde está o control de pasaportes
062 A miña mala pesa
063 Cando comeza o embarque
064 Necesito unha habitación tranquila
065 Onde está o comedor do almorzo
066 Podería espertarme ás sete
067 Onde está o parque
068 Hai un mapa
069 Podo sacar fotos aquí
070 Traballo desde a casa
071 Necesito unha pausa curta
072 Chámeme máis tarde, por favor
073 Comecemos
074 Estou de acordo con este plan
075 Fagamos unha pausa curta
076 Abran os libros, por favor
077 Podo facer unha pregunta
078 Escoiten con atención, por favor
079 Entendo un pouco
080 Non coñezo esta palabra"""
LANG['bs'] = """001 Obično kuham kod kuće
002 Vidimo se sljedeće sedmice
003 Ugodan dan
004 Dobro došli nazad
005 Dolazim iz malog grada
006 Govorim dva jezika
007 Ovdje sam zbog posla
008 Je li ti san bio dobar
009 Kako je prošlo putovanje
010 Kakav lijep dan
011 Ugodan vikend
012 Uživajte u odmoru
013 Želim ti sve najbolje
014 Hvala na savjetu
015 Hvala na svemu
016 Hvala na razumijevanju
017 Izvini što kasnim
018 Molim te, oprosti mi
019 To nije bila moja namjera
020 Možete li otvoriti vrata
021 Možete li govoriti glasnije
022 Možete li mi dati trenutak
023 Naravno da ne
024 Još ne
025 Ne smeta mi
026 To je istina
027 Nadam se da ste dobro
028 Izvinite na kasnom odgovoru
029 Cijenim vaše razumijevanje
030 Gdje je voće
031 Ima li pijaca u blizini
032 Imate li korpu
033 To je previše
034 Koja je cijena
035 Koliko je sve zajedno
036 Lijepo izgleda
037 Treba mi druga veličina
038 Boja je previše jaka
039 Sada ću platiti
040 Molim stavite u vrećicu
041 Primate li gotovinu
042 Sto, molim
043 Je li ovaj sto slobodan
044 Željeli bismo sto vani
045 Želim čaj
046 Želim kafu
047 Želim malo hljeba
048 Želim voćni sok
049 Ne jedem slatkiše
050 Bez luka, molim
051 Više volim laganu hranu
052 Supa je bila dobra
053 Sve je bilo divno
054 Možemo li dobiti račun
055 Vratite se nazad
056 Pređite ulicu
057 Idite prvom ulicom
058 Gdje je blagajna za karte
059 Je li ovo pravi autobus
060 Kuda ide ovaj voz
061 Gdje je pasoška kontrola
062 Torba mi je teška
063 Kad počinje ukrcavanje
064 Treba mi miran smještaj
065 Gdje je sala za doručak
066 Možete li me probuditi u sedam
067 Gdje je park
068 Ima li karte
069 Mogu li ovdje slikati
070 Radim od kuće
071 Treba mi kratka pauza
072 Molim nazovite me kasnije
073 Počnimo
074 Slažem se s ovim planom
075 Napravimo kratku pauzu
076 Molim otvorite knjige
077 Mogu li pitati
078 Molim slušajte pažljivo
079 Malo razumijem
080 Ne znam ovu riječ"""
LANG['sq'] = """001 Zakonisht gatuaj në shtëpi
002 Shihemi javën tjetër
003 Ditë të mbarë
004 Mirë se u ktheve
005 Jam nga një qytet i vogël
006 Flas dy gjuhë
007 Jam këtu për punë
008 A fjete mirë
009 Si shkoi udhëtimi
010 Sa ditë e bukur
011 Fundjavë të mbarë
012 Pushime të këndshme
013 Të uroj çdo të mirë
014 Faleminderit për këshillën
015 Faleminderit për gjithçka
016 Faleminderit për mirëkuptimin
017 Më falni për vonesën
018 Më fal, të lutem
019 Nuk ishte qëllimi im
020 A mund ta hapni derën
021 A mund të flisni më fort
022 A mund të më jepni një çast
023 Sigurisht që jo
024 Jo ende
025 Nuk më prish punë
026 Është e vërtetë
027 Shpresoj që jeni mirë
028 Më falni për përgjigjen e vonuar
029 E çmoj mirëkuptimin tuaj
030 Ku janë frutat
031 A ka treg afër
032 A keni një shportë
033 Është shumë
034 Sa është çmimi
035 Sa për të gjitha së bashku
036 Duket bukur
037 Më duhet një madhësi tjetër
038 Ngjyra është shumë e ndritshme
039 Do të paguaj tani
040 Ju lutem, vëreni në qese
041 A pranoni para në dorë
042 Një tavolinë, ju lutem
043 A është e lirë kjo tavolinë
044 Duam një tavolinë jashtë
045 Do të doja çaj
046 Do të doja kafe
047 Do të doja bukë
048 Do të doja lëng frutash
049 Nuk ha ëmbëlsira
050 Pa qepë, ju lutem
051 Preferoj ushqim të lehtë
052 Supa ishte e mirë
053 Gjithçka ishte e bukur
054 A mund të kemi faturën
055 Kthehu mbrapa
056 Kalo rrugën
057 Merr rrugën e parë
058 Ku është arka e biletave
059 A është ky autobusi i duhur
060 Ku shkon ky tren
061 Ku është kontrolli i pasaportave
062 Çanta ime është e rëndë
063 Kur fillon hipja
064 Më duhet një dhomë e qetë
065 Ku është salla e mëngjesit
066 A mund të më zgjoni në shtatë
067 Ku është parku
068 A ka hartë
069 A mund të bëj foto këtu
070 Punoj nga shtëpia
071 Më duhet një pauzë e shkurtër
072 Ju lutem, më telefononi më vonë
073 Le të fillojmë
074 Jam dakord me këtë plan
075 Të bëjmë një pauzë të shkurtër
076 Ju lutem, hapni librat
077 A mund të pyes
078 Ju lutem, dëgjoni me kujdes
079 Kuptoj pak
080 Nuk e di këtë fjalë"""
LANG['mk'] = """001 Обично готвам дома
002 Се гледаме следната недела
003 Убав ден
004 Добре дојдовте назад
005 Сум од мал град
006 Зборувам два јазика
007 Овде сум поради работа
008 Дали спиеше добро
009 Како помина патувањето
010 Каков убав ден
011 Убав викенд
012 Уживајте во одморот
013 Ти посакувам сѐ најдобро
014 Благодарам за советот
015 Благодарам за сѐ
016 Благодарам за разбирањето
017 Извини за доцнењето
018 Те молам, прости ми
019 Тоа не ми беше намера
020 Можете ли да ја отворите вратата
021 Можете ли да зборувате погласно
022 Можете ли да ми дадете момент
023 Се разбира дека не
024 Сѐ уште не
025 Не ми пречи
026 Тоа е вистина
027 Се надевам дека сте добро
028 Извинете за доцниот одговор
029 Го ценам вашето разбирање
030 Каде се овошјата
031 Има ли пазар во близина
032 Имате ли кошница
033 Тоа е премногу
034 Која е цената
035 Колку е сѐ заедно
036 Изгледа убаво
037 Ми треба друга големина
038 Бојата е премногу јасна
039 Сега ќе платам
040 Ве молам, ставете во кеса
041 Примате ли готовина
042 Маса, ве молам
043 Дали е оваа маса слободна
044 Би сакале маса надвор
045 Сакам чај
046 Сакам кафе
047 Сакам леб
048 Сакам овошен сок
049 Не јадам слатки
050 Без кромид, ве молам
051 Повеќе сакам лесна храна
052 Супата беше добра
053 Сѐ беше прекрасно
054 Можеме ли да добиеме сметка
055 Вратете се назад
056 Преминете ја улицата
057 Тргнете по првата улица
058 Каде е билетарницата
059 Дали е ова вистинскиот автобус
060 Каде оди овој воз
061 Каде е пасошката контрола
062 Торбата ми е тешка
063 Кога започнува качувањето
064 Ми треба тивка соба
065 Каде е салата за појадок
066 Можете ли да ме разбудите во седум
067 Каде е паркот
068 Има ли карта
069 Може ли тука да фотографирам
070 Работам од дома
071 Ми треба кратка пауза
072 Ве молам, јавете ми се подоцна
073 Да почнеме
074 Се согласувам со овој план
075 Да направиме кратка пауза
076 Ве молам, отворете ги книгите
077 Може ли да прашам
078 Ве молам, слушајте внимателно
079 Малку разбирам
080 Не го знам овој збор"""
LANG['be'] = """001 Звычайна гатую дома
002 Убачымся на наступным тыдні
003 Добрага дня
004 З вяртаннем
005 Я з маленькага горада
006 Я размаўляю на дзвюх мовах
007 Я тут па працы
008 Ці добра табе спалася
009 Як прайшла паездка
010 Які цудоўны дзень
011 Добрых выхадных
012 Добрага адпачынку
013 Жадаю ўсяго найлепшага
014 Дзякуй за параду
015 Дзякуй за ўсё
016 Дзякуй за разуменне
017 Прабач за спазненне
018 Калі ласка, даруй мне
019 Гэта не было маім намерам
020 Ці можаце адчыніць дзверы
021 Ці можаце гаварыць гучней
022 Ці можаце даць мне хвілінку
023 Вядома, не
024 Яшчэ не
025 Мне ўсё роўна
026 Гэта праўда
027 Спадзяюся, у вас усё добра
028 Прабачце за позні адказ
029 Цаню ваша разуменне
030 Дзе садавіна
031 Ці ёсць паблізу рынак
032 Ці ёсць у вас кошык
033 Гэта занадта
034 Якая цана
035 Колькі каштуе ўсё разам
036 Выглядае прыгожа
037 Мне патрэбны іншы памер
038 Колер занадта яркі
039 Зараз заплачу
040 Пакладзіце ў пакет, калі ласка
041 Ці прымаеце наяўныя
042 Століка, калі ласка
043 Ці вольны гэты столік
044 Хочам столік на вуліцы
045 Хачу гарбаты
046 Хачу кавы
047 Хачу хлеба
048 Хачу садавіннага соку
049 Салодкага не ем
050 Без цыбулі, калі ласка
051 Аддаю перавагу лёгкай ежы
052 Суп быў смачны
053 Усё было цудоўна
054 Ці можна атрымаць чэк
055 Вярніцеся назад
056 Перайдзіце вуліцу
057 Ідзіце па першай вуліцы
058 Дзе білетная каса
059 Ці гэта правільны аўтобус
060 Куды едзе гэты цягнік
061 Дзе пашпартны кантроль
062 Мая сумка цяжкая
063 Калі пачынаецца пасадка
064 Мне патрэбны ціхі пакой
065 Дзе зала для сняданку
066 Ці можаце разбудзіць мяне ў сем
067 Дзе парк
068 Ці ёсць карта
069 Ці можна тут фатаграфаваць
070 Працую з дома
071 Мне патрэбны кароткі перапынак
072 Калі ласка, перазвоніце пазней
073 Пачнём
074 Мяне гэты план задавальняе
075 Зробім кароткі перапынак
076 Адкрыйце, калі ласка, кнігі
077 Ці можна запытацца
078 Слухайце ўважліва, калі ласка
079 Крыху разумею
080 Я не ведаю гэтага слова"""
T = build(LANG, A, B)
