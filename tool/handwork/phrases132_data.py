"""Phrases batch 132 (wave 5, slice 80:160): lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 80, 160
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['lt'] = """001 Kaip sekasi darbe
002 Kaip šeima
003 Ar gyveni netoli
004 Koks šiandien buvo eismas
005 Ar esi čia buvęs anksčiau
006 Suprantu, ką turi omenyje
007 Kokia šiandien data
008 Tuoj grįšiu
009 Kiek tai užtruks
010 Ar rytoj laisvas
011 Kuo greičiau
012 Kokia šiandien diena
013 Pusė ketvirtos
014 Tai užtrunka apie dvidešimt minučių
015 Kada atidaroma
016 Poryt
017 Prieš kelias dienas
018 Po poros valandų
019 Graži diena
020 Šiandien tvyro karštis
021 Lauke labai šalta
022 Lauke lyja kaip iš kibiro
023 Šiandien labai vėjuota
024 Nepamiršk skėčio
025 Saulėta ir šilta
026 Kiek vėsu
027 Šiandien debesuota
028 Šiandien labai drėgna
029 Lauke tirštas rūkas
030 Smarkiai sninga
031 Artėja audra
032 Pabūkime šiandien namie
033 Ar galėtume gauti vandens
034 Ar pasiruošę užsakyti
035 Ar galime pasidalyti sąskaitą
036 Prašau uždaryti langą
037 Ar šios daržovės ekologiškos
038 Prašau padengti stalą
039 Ar turite vegetariškų patiekalų
040 Šios prekės nebėra
041 Kur pieno produktų skyrius
042 Patikrink galiojimo laiką
043 Ar šie vaisiai šviežūs
044 Kur kepyklos skyrius
045 Nuplauk vaisius prieš valgydamas
046 Kiek tai kainuoja
047 Ar yra nuolaida
048 Ar galiu sumokėti grynaisiais
049 Kokia jūsų grąžinimo tvarka
050 Ar galiu pratęsti sutartį
051 Ar tai jūsų galutinis pasiūlymas
052 Ar galėtumėte nusileisti
053 Pagalvok apie ilgalaikę naudą
054 Man tai atrodo teisinga
055 Susitarėme
056 Tai abiem naudinga
057 Esu atviras pasiūlymams
058 Man tai tinka
059 Kur matavimosi kabinos
060 Išbandykime ką nors naujo
061 Ką rengtis šį vakarą
062 Ar yra aprangos kodas
063 Man patinka laisvi drabužiai
064 Šiuos marškinius reikia lyginti
065 Ši spalva tau labai tinka
066 Šiandien atrodai labai elegantiškai
067 Šis audinys labai minkštas
068 Ar galima skalbti mašinoje
069 Šie batai labai patogūs
070 Apsivilk švarką
071 Atsiraitok rankoves
072 Užsegk paltą
073 Viskas tvarkinga ir švaru
074 Tai gražiai dera prie marškinių
075 Kur registracijos stalas
076 Ar skrydis laiku
077 Mano skrydis vėluoja
078 Prašau užsisegti saugos diržą
079 Dingo mano bagažas
080 Man labiau patinka vieta prie praėjimo"""
LANG['lv'] = """001 Kā klājas darbā
002 Kā klājas ģimenei
003 Vai dzīvo tuvu
004 Kāda šodien bija satiksme
005 Vai esi šeit bijis
006 Es saprotu, ko tu domā
007 Kāds šodien datums
008 Drīz būšu atpakaļ
009 Cik ilgs laiks nepieciešams
010 Vai rīt esi brīvs
011 Cik ātri vien iespējams
012 Kāda šodien diena
013 Ir pusčetri
014 Tas aizņem apmēram divdesmit minūtes
015 Cikos atver
016 Parīt
017 Pirms dažām dienām
018 Pēc pāris stundām
019 Skaista diena
020 Šodien ir pārlieku karsts
021 Ārā ir ļoti auksts
022 Ārā līst kā ar spaiņiem
023 Šodien ir ļoti vējains
024 Neaizmirsti lietussargu
025 Ir saulaini un silti
026 Mazliet vēsi
027 Šodien ir mākoņains
028 Šodien ir ļoti mitrs
029 Ārā ir bieza migla
030 Spēcīgi snieg
031 Tuvojas vētra
032 Palieksim šodien mājās
033 Vai varam saņemt ūdeni
034 Vai esat gatavi pasūtīt
035 Vai varam sadalīt rēķinu
036 Lūdzu, aizver logu
037 Vai šie dārzeņi ir bioloģiski
038 Lūdzu, uzklāj galdu
039 Vai ir veģetāri ēdieni
040 Tā vairs nav pieejama
041 Kur ir piena produktu nodaļa
042 Pārbaudi derīguma termiņu
043 Vai šie augļi ir svaigi
044 Kur ir maizes nodaļa
045 Nomazgā augļus pirms ēšanas
046 Cik tas maksā
047 Vai ir atlaide
048 Vai varu maksāt skaidrā naudā
049 Kāda ir jūsu atgriešanas kārtība
050 Vai varu pagarināt līgumu
051 Vai tas ir jūsu galīgais piedāvājums
052 Vai varat mums pietuvoties
053 Padomā par ilgtermiņa ieguvumiem
054 Man tas šķiet godīgi
055 Vienojāmies
056 Tā ir abpusēji izdevīga situācija
057 Esmu atvērts ieteikumiem
058 Man tas der
059 Kur ir pielaikošanas kabīnes
060 Izmēģināsim ko jaunu
061 Ko šovakar vilkt
062 Vai ir apģērba prasības
063 Man patīk ikdienišķas drēbes
064 Šis krekls jāizgludina
065 Šī krāsa tev ļoti piestāv
066 Šodien izskaties ļoti elegants
067 Šis audums ir ļoti mīksts
068 Vai to var mazgāt veļasmašīnā
069 Šie apavi ir ļoti ērti
070 Uzvelc jaku
071 Uzrullē piedurknes
072 Aizvelc mēteļa rāvējslēdzēju
073 Viss ir tīrs un kārtīgs
074 Tas jauki saderas ar kreklu
075 Kur ir reģistrācijas lete
076 Vai lidojums ir laikā
077 Mans lidojums ir aizkavēts
078 Lūdzu, piesprādzējies
079 Mana bagāža ir pazudusi
080 Es labāk izvēlos vietu pie ejas"""
LANG['et'] = """001 Kuidas tööl läheb
002 Kuidas perel läheb
003 Kas elad lähedal
004 Milline oli täna liiklus
005 Kas oled siin varem käinud
006 Saan aru, mida sa mõtled
007 Mis kuupäev täna on
008 Tulen kohe tagasi
009 Kui kaua see aega võtab
010 Kas oled homme vaba
011 Nii kiiresti kui võimalik
012 Mis päev täna on
013 Pool neli
014 See võtab umbes kakskümmend minutit
015 Mis kell see avatakse
016 Ülehomme
017 Mõni päev tagasi
018 Paari tunni pärast
019 Ilus päev
020 Täna on lõõmavalt kuum
021 Väljas on väga külm
022 Väljas sajab kallab
023 Täna on väga tuuline
024 Ära unusta vihmavarju
025 On päikeseline ja soe
026 On veidi jahe
027 Täna on pilvine
028 Täna on väga niiske
029 Väljas on paks udu
030 Sajab tugevasti lund
031 Tormi on tulemas
032 Jääme täna sisse
033 Kas saaksime vett
034 Kas olete valmis tellima
035 Kas saame arve pooleks jagada
036 Palun sule aken
037 Kas need köögiviljad on mahe
038 Palun kata laud
039 Kas teil on taimetoite
040 See on otsas
041 Kus on piimatoodete riiul
042 Kontrolli kõlblikkusaega
043 Kas see puuvili on värske
044 Kus on pagariosakond
045 Pese puuvili enne söömist ära
046 Kui palju see maksab
047 Kas on allahindlust
048 Kas saan sularahas maksta
049 Mis on teie tagastuspoliitika
050 Kas saan lepingut pikendada
051 Kas see on teie lõplik pakkumine
052 Kas tuleksite meile vastu
053 Mõtle pikaajalistele hüvedele
054 See tundub mulle õiglane
055 Meil on kokkulepe
056 See on kahepoolselt kasulik
057 Olen ettepanekutele avatud
058 See sobib mulle
059 Kus on proovikabiinid
060 Proovime midagi uut
061 Mida täna õhtul selga panna
062 Kas on riietuskoodi
063 Eelistan vabaaja riideid
064 See särk vajab triikimist
065 See värv sobib sulle väga
066 Täna näed väga elegantne välja
067 See kangas on väga pehme
068 Kas seda võib masinas pesta
069 Need kingad on väga mugavad
070 Pane jope selga
071 Keera varrukad üles
072 Tõmba mantel kinni
073 Kõik on korras ja puhas
074 See sobib su särgiga kenasti
075 Kus on registreerimisleti
076 Kas lend on ajas
077 Mu lend on hilinenud
078 Palun kinnita turvavöö
079 Mu pagas on kadunud
080 Eelistan istet vahekäigu ääres"""
LANG['af'] = """001 Hoe gaan dit by die werk
002 Hoe is die gesin
003 Woon jy naby
004 Hoe was die verkeer vandag
005 Was jy al hier
006 Ek weet wat jy bedoel
007 Wat is vandag se datum
008 Ek is dadelik terug
009 Hoe lank sal dit neem
010 Is jy môre vry
011 So gou as moontlik
012 Watter dag is dit vandag
013 Dit is halfvier
014 Dit neem omtrent twintig minute
015 Hoe laat maak dit oop
016 Oormôre
017 'n Paar dae gelede
018 Oor 'n paar uur
019 Dit is 'n pragtige dag
020 Dit is vandag kokend warm
021 Dit is yskoud buite
022 Dit stort buite
023 Dit is vandag baie winderig
024 Moenie jou sambreel vergeet nie
025 Dit is sonnig en warm
026 Dit is 'n bietjie koel
027 Dit is vandag bewolk
028 Dit is vandag baie vogtig
029 Daar is dik mis buite
030 Dit sneeu swaar
031 Daar kom 'n storm
032 Kom ons bly vandag binne
033 Kan ons water kry
034 Is julle gereed om te bestel
035 Kan ons die rekening verdeel
036 Maak asseblief die venster toe
037 Is hierdie groente organies
038 Dek asseblief die tafel
039 Het julle vegetariese opsies
040 Dit is uit voorraad
041 Waar is die suiwelgang
042 Kyk na die vervaldatum
043 Is hierdie vrugte vars
044 Waar is die bakkery-afdeling
045 Was die vrugte voor jy eet
046 Hoeveel kos dit
047 Is daar enige afslag
048 Kan ek kontant betaal
049 Wat is julle terugbetalingsbeleid
050 Kan ek die kontrak hernu
051 Is dit julle finale aanbod
052 Kan julle ons halfpad ontmoet
053 Dink aan die langtermynvoordele
054 Dit klink vir my billik
055 Ons het 'n ooreenkoms
056 Dit is 'n wen-wen-situasie
057 Ek is oop vir voorstelle
058 Dit werk vir my
059 Waar is die pasmaats
060 Kom ons probeer iets nuuts
061 Wat moet ek vanaand dra
062 Is daar 'n kleredrag
063 Ek verkies informele klere
064 Hierdie hemp moet gestryk word
065 Daardie kleur pas jou regtig
066 Jy lyk vandag baie netjies
067 Hierdie stof voel baie sag
068 Kan dit in die wasmasjien gewas word
069 Hierdie skoene is baie gemaklik
070 Trek jou baadjie aan
071 Rol jou moue op
072 Trek jou jas se ritssluiter toe
073 Alles is netjies en skoon
074 Dit pas mooi by jou hemp
075 Waar is die inklokkantoor
076 Is die vlug betyds
077 My vlug is vertraag
078 Maak asseblief jou veiligheidsgordel vas
079 My bagasie is weg
080 Ek verkies 'n gangsitplek"""
LANG['gl'] = """001 Como vai o traballo
002 Como está a familia
003 Vives preto
004 Como estivo o tráfico hoxe
005 Estiveches aquí antes
006 Sei o que queres dicir
007 Que data é hoxe
008 Volvo agora mesmo
009 Canto vai levar
010 Estás libre mañá
011 O antes posible
012 Que día é hoxe
013 Son as tres e media
014 Leva uns vinte minutos
015 A que hora abre
016 Pasadomañá
017 Hai uns días
018 Dentro de un par de horas
019 Fai un día precioso
020 Hoxe fai unha calor abrasadora
021 Fai un frío xeado fóra
022 Está a chover a cántaros
023 Hoxe fai moito vento
024 Non esquezas o paraugas
025 Fai sol e calor
026 Fai un pouco de fresco
027 Hoxe está nubrado
028 Hoxe hai moita humidade
029 Hai unha néboa espesa fóra
030 Neva con forza
031 Vén unha tormenta
032 Quedemos hoxe na casa
033 Poderiamos ter auga
034 Estades listos para pedir
035 Podemos dividir a conta
036 Pecha a fiestra, por favor
037 Son orgánicas estas verduras
038 Pon a mesa, por favor
039 Tedes opcións vexetarianas
040 Está esgotado
041 Onde está o corredor dos lácteos
042 Comproba a data de caducidade
043 Está fresca esta froita
044 Onde está a sección da panadaría
045 Lava a froita antes de comer
046 Canto custa isto
047 Hai algún desconto
048 Podo pagar en efectivo
049 Cal é a vosa política de devolucións
050 Podo renovar o contrato
051 É esa a vosa oferta final
052 Poderiades achegarvos a nós
053 Pensa nos beneficios a longo prazo
054 Paréceme xusto
055 Temos un trato
056 É unha situación vantaxosa para todos
057 Estou aberto a suxestións
058 Iso convén
059 Onde están os probadores
060 Probemos algo novo
061 Que me poño esta noite
062 Hai código de vestimenta
063 Prefiro a roupa informal
064 Esta camisa precisa planchado
065 Esa cor che queda moi ben
066 Hoxe estás moi elegante
067 Este tecido é moi suave
068 Pódese lavar na lavadora
069 Estes zapatos son moi cómodos
070 Ponte a chaqueta
071 Arremanga as mangas
072 Pecha a cremalleira do abrigo
073 Todo está ordenado e limpo
074 Combina moi ben coa túa camisa
075 Onde está o mostrador de facturación
076 Vai o voo a tempo
077 O meu voo sufriu un atraso
078 Abróchate o cinto, por favor
079 A miña equipaxe desapareceu
080 Prefiro un asento de corredor"""
LANG['bs'] = """001 Kako ide posao
002 Kako je porodica
003 Živiš li u blizini
004 Kakav je bio saobraćaj danas
005 Jesi li već bio ovdje
006 Znam šta misliš
007 Koji je danas datum
008 Odmah se vraćam
009 Koliko će trajati
010 Jesi li slobodan sutra
011 Što prije
012 Koji je danas dan
013 Pola četiri je
014 Traje otprilike dvadeset minuta
015 U koliko sati otvara
016 Prekosutra
017 Prije nekoliko dana
018 Za nekoliko sati
019 Lijep je dan
020 Danas je užasno vruće
021 Vani je ledeno
022 Vani lije kao iz kabla
023 Danas je veoma vjetrovito
024 Ne zaboravi kišobran
025 Sunčano je i toplo
026 Malo je hladno
027 Danas je oblačno
028 Danas je veoma vlažno
029 Vani je gusta magla
030 Jako sniježi
031 Dolazi oluja
032 Ostanimo danas unutra
033 Možemo li dobiti vode
034 Jeste li spremni naručiti
035 Možemo li podijeliti račun
036 Molim zatvori prozor
037 Je li ovo povrće organsko
038 Molim postavi sto
039 Imate li vegetarijanskih opcija
040 Ovog nema na zalihama
041 Gdje je odjel mliječnih proizvoda
042 Provjeri rok trajanja
043 Je li ovo voće svježe
044 Gdje je odjel pekare
045 Operi voće prije jela
046 Koliko ovo košta
047 Ima li popusta
048 Mogu li platiti gotovinom
049 Kakva je vaša politika povrata
050 Mogu li produžiti ugovor
051 Je li to vaša konačna ponuda
052 Možete li nam izaći ususret
053 Razmisli o dugoročnim koristima
054 To mi zvuči pošteno
055 Imamo dogovor
056 To je situacija u kojoj svi dobivaju
057 Otvoren sam za prijedloge
058 To mi odgovara
059 Gdje su kabine za presvlačenje
060 Probajmo nešto novo
061 Šta obući večeras
062 Ima li dress code
063 Više volim opuštenu odjeću
064 Ova košulja treba peglanje
065 Ta boja ti zaista pristaje
066 Danas izgledaš veoma elegantno
067 Ova tkanina je veoma mekana
068 Može li se prati u mašini
069 Ove cipele su veoma udobne
070 Obuci jaknu
071 Zavrni rukave
072 Zakopčaj kaput
073 Sve je uredno i čisto
074 Lijepo ide uz tvoju košulju
075 Gdje je šalter za prijavu
076 Je li let na vrijeme
077 Moj let kasni
078 Molim zakopčaj sigurnosni pojas
079 Moj prtljag je nestao
080 Više volim sjedište do prolaza"""
LANG['sq'] = """001 Si po shkon puna
002 Si është familja
003 A banon afër
004 Si ishte trafiku sot
005 A ke qenë këtu më parë
006 E di çfarë dëshiron të thuash
007 Cila është data e sotme
008 Kthehem menjëherë
009 Sa do të zgjasë
010 A je i lirë nesër
011 Sa më shpejt të jetë e mundur
012 Çfarë dite është sot
013 Është tre e gjysmë
014 Zgjat rreth njëzet minuta
015 Në ç'orë hapet
016 Pasnesër
017 Para disa ditësh
018 Pas disa orësh
019 Është një ditë e bukur
020 Sot është nxehtë përvëluese
021 Jashtë është ftohtë akull
022 Jashtë po bie shi me shtëllunga
023 Sot ka shumë erë
024 Mos harro çadrën
025 Është diell dhe ngrohtë
026 Është pak freskët
027 Sot është me re
028 Sot është shumë lagësht
029 Jashtë ka mjegull të dendur
030 Po bie borë e dendur
031 Po vjen një stuhi
032 Të qëndrojmë brenda sot
033 A mund të kemi ujë
034 A jeni gati të porosisni
035 A mund ta ndajmë faturën
036 Ju lutem, mbyll dritaren
037 A janë organike këto perime
038 Ju lutem, shtro tavolinën
039 A keni opsione vegjetariane
040 Kjo ka mbaruar
041 Ku është korsia e qumështit
042 Kontrollo datën e skadimit
043 A janë të freskëta këto fruta
044 Ku është seksioni i furrës
045 Lani frutat para se t'i hani
046 Sa kushton kjo
047 A ka ulje çmimi
048 A mund të paguaj me kesh
049 Cila është politika juaj e kthimit
050 A mund ta rinovoj kontratën
051 A është ky oferta juaj përfundimtare
052 A mund të na dilni përpara
053 Mendo për përfitimet afatgjata
054 Kjo më duket e drejtë
055 Kemi një marrëveshje
056 Është situatë ku fitojmë të gjithë
057 Jam i hapur ndaj sugjerimeve
058 Kjo më përshtatet
059 Ku janë kabinat e provës
060 Të provojmë diçka të re
061 Çfarë të vishem sonte
062 A ka kod veshjeje
063 Preferoj rrobat e rastit
064 Kjo këmishë duhet hekurosur
065 Ajo ngjyrë të shkon shumë
066 Sot dukesh shumë elegant
067 Ky stof është shumë i butë
068 A lahet në lavatriçe
069 Këto këpucë janë shumë të rehatshme
070 Vish xhaketën
071 Mblidh mëngët
072 Mbylle zinxhirin e palltos
073 Gjithçka është e rregullt dhe e pastër
074 Shkon bukur me këmishën tënde
075 Ku është banaka e regjistrimit
076 A është fluturimi në kohë
077 Fluturimi im ka vonuar
078 Ju lutem, lidhni rripin e sigurisë
079 Bagazhi im ka humbur
080 Preferoj një vend pranë korridorit"""
LANG['mk'] = """001 Како оди работата
002 Како е семејството
003 Дали живееш блиску
004 Каков беше сообраќајот денес
005 Дали си веќе бил овде
006 Знам што мислиш
007 Кој датум е денес
008 Веднаш се враќам
009 Колку ќе трае
010 Дали си слободен утре
011 Што поскоро
012 Кој ден е денес
013 Три и половина е
014 Трае околу дваесет минути
015 Во колку часот отвора
016 Задутре
017 Пред неколку дена
018 За неколку часа
019 Убав ден
020 Денес е врело
021 Надвор е ледено
022 Надвор врне како из кофа
023 Денес многу дува ветер
024 Не го заборавај чадорот
025 Сончево е и топло
026 Малку е ладно
027 Денес е облачно
028 Денес е многу влажно
029 Надвор има густа магла
030 Силно врне снег
031 Доаѓа бура
032 Да останеме внатре денес
033 Можеме ли да добиеме вода
034 Дали сте подготвени да нарачате
035 Можеме ли да ја поделиме сметката
036 Те молам, затвори го прозорецот
037 Дали овие зеленчуци се органски
038 Те молам, постави ја масата
039 Имате ли вегетаријански опции
040 Ова го нема на залиха
041 Каде е делот за млечни производи
042 Провери го рокот на траење
043 Дали ова овошје е свежо
044 Каде е пекарата
045 Измиј го овошјето пред јадење
046 Колку чини ова
047 Има ли попуст
048 Можам ли да платам во готово
049 Каква е вашата политика за враќање
050 Можам ли да го обновам договорот
051 Дали ова е вашата конечна понуда
052 Можете ли да ни излезете во пресрет
053 Размисли за долгорочните придобивки
054 Ми звучи праведно
055 Имаме договор
056 Тоа е ситуација во која сите добиваат
057 Отворен сум за предлози
058 Ми одговара
059 Каде се кабините за пробување
060 Да пробаме нешто ново
061 Што да облечам вечерва
062 Има ли кодекс за облекување
063 Претпочитам неформална облека
064 Оваа кошула треба да се пегла
065 Таа боја навистина ти пристојува
066 Денес изгледаш многу елегантно
067 Оваа ткаенина е многу мека
068 Може ли да се пере во машина
069 Овие чевли се многу удобни
070 Облечи ја јакната
071 Засучи ги ракавите
072 Затвори го палтото
073 Сѐ е уредно и чисто
074 Убаво се комбинира со твојата кошула
075 Каде е шалтерот за пријавување
076 Дали летот е на време
077 Мојот лет доцни
078 Те молам, врзи го појасот
079 Мојот багаж исчезна
080 Претпочитам седиште до премин"""
LANG['be'] = """001 Як ідзе праца
002 Як сям'я
003 Ці жывеш побач
004 Якім быў сёння рух
005 Ці быў ты тут раней
006 Я ведаю, што ты маеш на ўвазе
007 Якое сёння чысло
008 Хутка вярнуся
009 Колькі гэта зойме
010 Ці вольны ты заўтра
011 Як мага хутчэй
012 Які сёння дзень
013 Палова чацвёртай
014 Гэта займае каля дваццаці хвілін
015 Калі адчыняецца
016 Паслязаўтра
017 Некалькі дзён таму
018 Праз пару гадзін
019 Цудоўны дзень
020 Сёння вельмі горача
021 На вуліцы вельмі холадна
022 На вуліцы льё як з вядра
023 Сёння вельмі ветрана
024 Не забудзь парасон
025 Сонечна і цёпла
026 Крыху прахалодна
027 Сёння воблачна
028 Сёння вельмі вільготна
029 На вуліцы густы туман
030 Моцна ідзе снег
031 Набліжаецца навальніца
032 Давай застанемся дома
033 Ці можна вады
034 Ці гатовыя вы зрабіць заказ
035 Ці можна падзяліць рахунак
036 Калі ласка, зачыні акно
037 Ці арганічная гэтая гародніна
038 Калі ласка, накрый стол
039 Ці ёсць вегетарыянскія стравы
040 Гэтага няма ў наяўнасці
041 Дзе аддзел малочных прадуктаў
042 Праверы тэрмін прыдатнасці
043 Ці свежая гэтая садавіна
044 Дзе аддзел пякарні
045 Вымый садавіну перад ядой
046 Колькі гэта каштуе
047 Ці ёсць зніжка
048 Ці магу заплаціць наяўнымі
049 Якая ваша палітыка вяртання
050 Ці магу прадоўжыць дагавор
051 Ці гэта ваша канчатковая прапанова
052 Ці можаце пайсці нам насустрач
053 Падумай пра доўгатэрміновую карысць
054 Гэта здаецца справядлівым
055 Мы дамовіліся
056 Гэта выгадная сітуацыя для ўсіх
057 Я адкрыты для прапаноў
058 Мне гэта падыходзіць
059 Дзе кабіны для прымеркі
060 Паспрабуем нешта новае
061 Што апрануць сёння ўвечары
062 Ці ёсць дрэс-код
063 Я аддаю перавагу штодзённай вопратцы
064 Гэтую кашулю трэба прасаваць
065 Гэты колер вельмі табе пасуе
066 Сёння ты выглядаеш вельмі элегантна
067 Гэтая тканіна вельмі мяккая
068 Ці можна мыць у машыне
069 Гэтыя чаравікі вельмі зручныя
070 Апрані куртку
071 Засучы рукавы
072 Зашпілі паліто
073 Усё ахайна і чыста
074 Гэта прыгожа пасуе да тваёй кашулі
075 Дзе стойка рэгістрацыі
076 Ці рэйс па раскладзе
077 Мой рэйс затрымліваецца
078 Калі ласка, прышпіліся
079 Мой багаж прапаў
080 Я аддаю перавагу месца каля праходу"""
T = build(LANG, A, B)
