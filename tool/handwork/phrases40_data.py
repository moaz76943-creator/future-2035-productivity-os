"""Phrases batch 40 (wave 4): sr sl nb fil for the 122 seeds of phrases35 (Arabic column reused). sr Cyrillic ekavian; gender-neutral rewrites for sr/sl."""
from w4 import build
CODES = ['sr', 'sl', 'nb', 'fil']
SCRIPT = {'sr': 'Cyrl', 'sl': 'Latn', 'nb': 'Latn', 'fil': 'Latn'}
LANG = {}
LANG['sr'] = """001 Видимо се следеће недеље
002 Леп дан
003 Добро дошли назад
004 Долазим из малог града
005 Говорим два језика
006 Овде сам због посла
007 Да ли вам се лепо спавало
008 Како је прошло путовање
009 Какав леп дан
010 Леп викенд
011 Пријатан одмор
012 Желим вам све најбоље
013 Хвала на савету
014 Хвала на свему
015 Хвала на разумевању
016 Извините на кашњењу
017 Молим вас опростите ми
018 То није била намера
019 Можете ли да отворите врата
020 Можете ли да говорите гласније
021 Имате ли тренутак за мене
022 Наравно да не
023 Још не
024 Не смета ми
025 То је истина
026 Надам се да сте добро
027 Извините на касном одговору
028 Ценим ваше разумевање
029 Где је воће
030 Има ли у близини пијаца
031 Имате ли корпу
032 То је превише
033 Колика је цена
034 Колико кошта све
035 Изгледа лепо
036 Треба ми друга величина
037 Боја је превише јарка
038 Плаћам сада
039 Ставите то у кесу молим
040 Примате ли готовину
041 Сто молим
042 Да ли је овај сто слободан
043 Молимо сто напољу
044 Чај молим
045 Кафу молим
046 Мало хлеба молим
047 Воћни сок молим
048 Не једем слаткише
049 Без лука молим
050 Више волим лаку храну
051 Супа је била добра
052 Све је било дивно
053 Можемо ли добити рачун
054 Вратите се
055 Пређите улицу
056 Скрените у прву улицу
057 Где је благајна за карте
058 Да ли је ово прави аутобус
059 Куда иде овај воз
060 Где је пасошка контрола
061 Моја торба је тешка
062 Када почиње укрцавање
063 Треба ми мирна соба
064 Где је сала за доручак
065 Можете ли да ме пробудите у седам
066 Где је парк
067 Има ли мапе
068 Смем ли овде да сликам
069 Радим од куће
070 Треба ми кратка пауза
071 Позовите ме касније молим
072 Почнимо
073 Слажем се са овим планом
074 Направимо кратку паузу
075 Отворите књиге молим
076 Смем ли да поставим питање
077 Слушајте пажљиво молим
078 Разумем мало
079 Не знам ову реч
080 Како се каже хвала на вашем језику
081 Боли ме глава
082 Боли ме рука
083 Боли ме зуб
084 Треба ми завој
085 Како се то користи
086 Имате ли сируп за кашаљ
087 Зовите у помоћ
088 То је хитно
089 Дођите брзо молим
090 Можете ли да ме позовете касније
091 Ко зове
092 Сада не могу да говорим
093 Позовите ме молим
094 Писаћу вам касније
095 Извините на закаснелом одговору
096 Мој телефон не ради
097 Звук је преслаб
098 Ажурирајте апликацију молим
099 Треба ми мало сна
100 Осећам мир
101 Осећам се опуштено
102 Звучи занимљиво
103 На вама је одлука
104 Немам преференцију
105 Имам блиског пријатеља
106 Суседи смо
107 Виђамо се сваке недеље
108 Уђите
109 Придружите нам се молим
110 Идемо заједно
111 Који је данас дан
112 Сутра имам времена
113 Имамо пуно времена
114 Данас је топло
115 Небо је ведро
116 Веома је влажно
117 Оперите руке молим
118 Где је пешкир
119 Обришите сто молим
120 Рано устајем
121 Перем зубе
122 Ручам у подне"""
LANG['sl'] = """001 Se vidimo naslednji teden
002 Lep dan
003 Dobrodošli nazaj
004 Prihajam iz majhnega mesta
005 Govorim dva jezika
006 Tukaj sem zaradi dela
007 Ali ste imeli mirno noč
008 Kako je bilo potovanje
009 Kako lep dan
010 Lep vikend
011 Prijetne počitnice
012 Želim vam vse najboljše
013 Hvala za nasvet
014 Hvala za vse
015 Hvala za razumevanje
016 Oprostite za zamudo
017 Prosim, oprostite mi
018 To ni bil moj namen
019 Bi lahko odprli vrata
020 Bi lahko govorili glasneje
021 Imate trenutek za mene
022 Seveda ne
023 Še ne
024 Ne moti me
025 To je res
026 Upam, da ste dobro
027 Oprostite za pozen odgovor
028 Cenim vaše razumevanje
029 Kje je sadje
030 Ali je v bližini tržnica
031 Imate košaro
032 To je preveč
033 Kakšna je cena
034 Koliko stane vse skupaj
035 Videti je lepo
036 Potrebujem drugo velikost
037 Barva je preveč živa
038 Zdaj plačam
039 Dajte to v vrečko prosim
040 Sprejemate gotovino
041 Mizo prosim
042 Je ta miza prosta
043 Prosimo za mizo zunaj
044 Čaj prosim
045 Kavo prosim
046 Malo kruha prosim
047 Sadni sok prosim
048 Ne jem sladkarij
049 Brez čebule prosim
050 Raje imam lahko hrano
051 Juha je bila dobra
052 Vse je bilo čudovito
053 Lahko dobimo račun
054 Vrnite se
055 Prečkajte cesto
056 Zavijte v prvo ulico
057 Kje je blagajna za vozovnice
058 Je to pravi avtobus
059 Kam gre ta vlak
060 Kje je nadzor potnih listov
061 Moja torba je težka
062 Kdaj se začne vkrcavanje
063 Potrebujem mirno sobo
064 Kje je jedilnica za zajtrk
065 Me lahko zbudite ob sedmih
066 Kje je park
067 Ali je zemljevid
068 Lahko tukaj fotografiram
069 Delam od doma
070 Potrebujem kratek odmor
071 Pokličite me kasneje prosim
072 Začnimo
073 Strinjam se s tem načrtom
074 Naredimo kratek odmor
075 Odprite knjige prosim
076 Lahko postavim vprašanje
077 Poslušajte pozorno prosim
078 Malo razumem
079 Te besede ne poznam
080 Kako se reče hvala v vašem jeziku
081 Boli me glava
082 Boli me roka
083 Boli me zob
084 Potrebujem povoj
085 Kako se to uporablja
086 Imate sirup proti kašlju
087 Pokličite na pomoč
088 To je nujno
089 Pridite hitro prosim
090 Me lahko pokličete kasneje
091 Kdo kliče
092 Zdaj ne morem govoriti
093 Pokličite me prosim
094 Javim se vam pozneje
095 Oprostite za zakasnel odgovor
096 Moj telefon ne deluje
097 Zvok je prešibek
098 Posodobite aplikacijo prosim
099 Potrebujem spanje
100 Čutim mir
101 Počutim se sproščeno
102 Zveni zanimivo
103 Odločitev je vaša
104 Nimam posebne želje
105 Imam tesnega prijatelja
106 Smo sosedje
107 Srečamo se vsak teden
108 Vstopite
109 Pridružite se nam prosim
110 Pojdimo skupaj
111 Kateri dan je danes
112 Jutri imam čas
113 Imamo veliko časa
114 Danes je toplo
115 Nebo je jasno
116 Zelo je vlažno
117 Umijte si roke prosim
118 Kje je brisača
119 Obrišite mizo prosim
120 Zgodaj vstajam
121 Umivam si zobe
122 Kosilo imam opoldne"""
LANG['nb'] = """001 Vi ses neste uke
002 Ha en fin dag
003 Velkommen tilbake
004 Jeg kommer fra en liten by
005 Jeg snakker to språk
006 Jeg er her på grunn av jobb
007 Sov du godt
008 Hvordan var turen
009 For en fin dag
010 God helg
011 God ferie
012 Jeg ønsker deg alt godt
013 Takk for rådet
014 Takk for alt
015 Takk for forståelsen
016 Beklager at jeg er sen
017 Tilgi meg
018 Det var ikke meningen
019 Kan du åpne døren
020 Kan du snakke høyere
021 Har du et øyeblikk
022 Selvfølgelig ikke
023 Ikke ennå
024 Det gjør meg ikke noe
025 Det er sant
026 Jeg håper dere har det bra
027 Beklager det sene svaret
028 Jeg setter pris på forståelsen deres
029 Hvor er frukten
030 Er det et marked i nærheten
031 Har dere en kurv
032 Det er for mye
033 Hva er prisen
034 Hva koster alt sammen
035 Det ser pent ut
036 Jeg trenger en annen størrelse
037 Fargen er for sterk
038 Jeg betaler nå
039 Legg det i en pose takk
040 Tar dere imot kontanter
041 Et bord takk
042 Er dette bordet ledig
043 Vi vil gjerne ha et bord ute
044 Jeg vil gjerne ha te
045 Jeg vil gjerne ha kaffe
046 Jeg vil gjerne ha litt brød
047 Jeg vil gjerne ha fruktjuice
048 Jeg spiser ikke søtsaker
049 Uten løk takk
050 Jeg foretrekker lett mat
051 Suppen var god
052 Alt var nydelig
053 Kan vi få en kvittering
054 Gå tilbake
055 Kryss gaten
056 Ta den første gaten
057 Hvor er billettkontoret
058 Er dette riktig buss
059 Hvor går dette toget
060 Hvor er passkontrollen
061 Vesken min er tung
062 Når starter påstigningen
063 Jeg trenger et stille rom
064 Hvor er frokostsalen
065 Kan dere vekke meg klokken sju
066 Hvor er parken
067 Finnes det et kart
068 Kan jeg ta bilder her
069 Jeg jobber hjemmefra
070 Jeg trenger en kort pause
071 Ring meg senere takk
072 La oss begynne
073 Jeg er enig i denne planen
074 La oss ta en kort pause
075 Åpne bøkene deres takk
076 Kan jeg stille et spørsmål
077 Lytt nøye takk
078 Jeg forstår litt
079 Jeg kjenner ikke dette ordet
080 Hvordan sier man takk på språket ditt
081 Jeg har vondt i hodet
082 Jeg har vondt i armen
083 Jeg har vondt i tannen
084 Jeg trenger en bandasje
085 Hvordan bruker jeg det
086 Har dere hostesaft
087 Rop om hjelp
088 Det haster
089 Kom raskt takk
090 Kan du ringe meg senere
091 Hvem ringer
092 Jeg kan ikke snakke nå
093 Ring meg gjerne
094 Jeg skriver til deg senere
095 Beklager at svaret tok tid
096 Telefonen min virker ikke
097 Lyden er for lav
098 Oppdater appen takk
099 Jeg trenger søvn
100 Jeg føler meg rolig
101 Jeg føler meg avslappet
102 Det høres interessant ut
103 Det er opp til deg
104 Jeg har ingen preferanse
105 Jeg har en nær venn
106 Vi er naboer
107 Vi møtes hver uke
108 Kom inn
109 Bli gjerne med oss
110 La oss gå sammen
111 Hvilken dag er det
112 I morgen har jeg tid
113 Vi har god tid
114 Det er varmt i dag
115 Himmelen er klar
116 Det er veldig fuktig
117 Vask hendene dine takk
118 Hvor er håndkleet
119 Tørk av bordet takk
120 Jeg står opp tidlig
121 Jeg pusser tennene
122 Jeg spiser lunsj ved tolvtiden"""
LANG['fil'] = """001 Magkita tayo sa susunod na linggo
002 Magandang araw sa iyo
003 Maligayang pagbabalik
004 Mula ako sa isang maliit na bayan
005 Nagsasalita ako ng dalawang wika
006 Narito ako para sa trabaho
007 Maayos ba ang tulog mo
008 Kumusta ang biyahe mo
009 Ang ganda ng araw
010 Masayang katapusan ng linggo
011 Masayang bakasyon
012 Nawa maging maayos ang lahat para sa iyo
013 Salamat sa payo
014 Salamat sa lahat
015 Salamat sa pag-unawa
016 Pasensya na at huli ako
017 Pakipatawad ako
018 Hindi iyon ang intensyon ko
019 Maaari mo bang buksan ang pinto
020 Maaari ka bang magsalita nang mas malakas
021 May oras ka ba sandali
022 Siyempre hindi
023 Hindi pa
024 Wala akong tutol
025 Totoo iyan
026 Sana ay maayos kayo
027 Pasensya na sa huling sagot
028 Pinahahalagahan ko ang inyong pag-unawa
029 Nasaan ang mga prutas
030 May palengke ba malapit dito
031 Mayroon ba kayong basket
032 Sobra iyan
033 Magkano ang presyo
034 Magkano lahat
035 Mukhang maganda
036 Kailangan ko ng ibang sukat
037 Masyadong matingkad ang kulay
038 Magbabayad ako ngayon
039 Pakilagay sa supot
040 Tumatanggap ba kayo ng cash
041 Isang mesa pakiusap
042 Bakante ba ang mesang ito
043 Gusto namin ng mesa sa labas
044 Gusto ko ng tsaa
045 Gusto ko ng kape
046 Gusto ko ng kaunting tinapay
047 Gusto ko ng katas ng prutas
048 Hindi ako kumakain ng matamis
049 Walang sibuyas pakiusap
050 Mas gusto ko ang magaang pagkain
051 Masarap ang sabaw
052 Napakaganda ng lahat
053 Maaari bang humingi ng resibo
054 Bumalik ka
055 Tumawid ka sa kalsada
056 Pumasok sa unang kalye
057 Nasaan ang tanggapan ng tiket
058 Ito ba ang tamang bus
059 Saan pupunta ang tren na ito
060 Nasaan ang pagsusuri ng pasaporte
061 Mabigat ang bag ko
062 Kailan magsisimula ang sakay
063 Kailangan ko ng tahimik na silid
064 Nasaan ang lugar ng almusal
065 Maaari mo ba akong gisingin nang alas siyete
066 Nasaan ang parke
067 May mapa ba
068 Puwede bang kumuha ng larawan dito
069 Nagtatrabaho ako sa bahay
070 Kailangan ko ng maikling pahinga
071 Pakitawagan ako mamaya
072 Simulan na natin
073 Pumapayag ako sa planong ito
074 Magpahinga tayo sandali
075 Buksan ninyo ang inyong mga aklat
076 Puwede ba akong magtanong
077 Makinig kayo nang mabuti
078 Kaunti lang ang naiintindihan ko
079 Hindi ko alam ang salitang ito
080 Paano sabihin ang salamat sa wika mo
081 Masakit ang ulo ko
082 Masakit ang braso ko
083 Masakit ang ngipin ko
084 Kailangan ko ng benda
085 Paano ito gamitin
086 Mayroon ba kayong syrup sa ubo
087 Humingi kayo ng tulong
088 Madalian ito
089 Pakiusap pumunta kayo agad
090 Maaari mo ba akong tawagan mamaya
091 Sino ang tumatawag
092 Hindi ako makapagsalita ngayon
093 Tawagan mo ako pakiusap
094 Susulatan kita mamaya
095 Pasensya na sa matagal na tugon
096 Hindi gumagana ang telepono ko
097 Masyadong mahina ang tunog
098 Pakiupdate ang app
099 Kailangan ko ng tulog
100 Payapa ang pakiramdam ko
101 Relaks ang pakiramdam ko
102 Mukhang nakakawili
103 Ikaw ang bahala
104 Wala akong partikular na gusto
105 Mayroon akong malapit na kaibigan
106 Magkapitbahay kami
107 Nagkikita kami tuwing linggo
108 Pasok ka
109 Sumama ka sa amin
110 Sabay tayong pumunta
111 Anong araw ngayon
112 Bukas may oras ako
113 Marami tayong oras
114 Banayad na init ngayon
115 Maaliwalas ang langit
116 Mahalumigmig ang hangin
117 Maghugas ka ng kamay
118 Nasaan ang tuwalya
119 Punasan mo ang mesa
120 Maaga akong gumigising
121 Nagsisipilyo ako ng ngipin
122 Kumakain ako ng tanghalian nang alas dose"""
T = build(LANG)
