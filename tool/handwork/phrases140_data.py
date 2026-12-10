"""Phrases batch 140 (wave 7 catch-up, slice 80:160): lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w7 import build
A, B = 80, 160
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['lt'] = """001 Negaliu valgyti pieno produktų
002 Ar galite paruošti be aliejaus
003 Aš to neužsakiau
004 Ar aptarnavimas įskaičiuotas
005 Ar galime mokėti atskirai
006 Maistas buvo šaltas
007 Perduokite komplimentus šefui
008 Aš pasiklydau
009 Ar gali parodyti žemėlapyje
010 Ar tai pasiekiama pėsčiomis
011 Kuria kryptimi centras
012 Ar galite nurodyti kelią į
013 Ar ši vieta laisva
014 Kuris autobusas važiuoja į
015 Prašau nuvežti šiuo adresu
016 Kelintą valandą išvyksta traukinys
017 Ar šis traukinys sustoja
018 Norėčiau bilieto į abi puses
019 Praleidome persėdimą
020 Ar galėtumėte pranešti, kai atvyksime
021 Kur išlaipinimo vartai
022 Mano skrydis vėluoja
023 Neturiu ką deklaruoti
024 Kur bagažo atsiėmimas
025 Kelintą valandą įlaipinimas
026 Turiu jungiamąjį skrydį
027 Turiu pakeisti skrydį
028 Esu darbe
029 Ar galime pasikalbėti vėliau
030 Turiu susitikimą
031 Dabar turiu daug darbo
032 Terminas rytoj
033 Ar galite atsiųsti failą
034 Atsiųsiu laišką
035 Suplanuokime susitikimą
036 Man reikia daugiau laiko
037 Netrukus jums atsakysiu
038 Ar visi mane girdi
039 Turiu klausimą
040 Pradėkime susitikimą
041 Prašau, žiūrėkite pridėtą ataskaitą
042 Ačiū, kad prisijungėte
043 Leiskite apibendrinti pagrindinius punktus
044 Mielai išgirsiu jūsų nuomonę
045 Norėčiau atkreipti dėmesį į
046 Pereikime prie kito punkto
047 Kaip tai rašoma
048 Kaip tai pasakyti angliškai
049 Ar galite paaiškinti dar kartą
050 Turiu klausimą dėl namų darbų
051 Ar galiu išeiti iš kambario
052 Ar galite pateikti pavyzdį
053 Aš mokausi
054 Nedaug kalbu
055 Ar galite tai užrašyti
056 Ar kas nors kalba mano kalba
057 Pataisykite mane, jei suklysiu
058 Atsiprašau, mano tarimas dar nėra geras
059 Svaigsta galva
060 Kosiu
061 Tai trunka jau dvi dienas
062 Pastaruoju metu jaučiu nuovargį
063 Ar galite duoti kažko nuo skausmo
064 Turiu vizitą
065 Man reikia vaistų
066 Kur vaistinė
067 Kaip dažnai vartoti
068 Ar turėčiau ilsėtis
069 Ar yra šalutinių poveikių
070 Ar reikia recepto
071 Ar galite paaiškinti gydymą
072 Kiek užtruks pasveikti
073 Mano krepšį pavogė
074 Pamečiau pasą
075 Kažkam reikia medicininės pagalbos
076 Turiu pranešti apie avariją
077 Labas, kas čia
078 Prašau palaukti
079 Ar galiu kalbėti su
080 Ar galite kalbėti garsiau"""
LANG['lv'] = """001 Es nevaru ēst piena produktus
002 Vai varat pagatavot bez eļļas
003 Tas nav tas, ko pasūtīju
004 Vai apkalpošana ir iekļauta
005 Vai varam maksāt atsevišķi
006 Ēdiens bija auksts
007 Lūdzu, nododiet komplimentus šefpavāram
008 Es esmu apmaldījies
009 Vai vari parādīt kartē
010 Vai tas ir sasniedzams kājām
011 Kurā virzienā ir centrs
012 Vai varat pateikt ceļu uz
013 Vai šī vieta ir brīva
014 Kurš autobuss iet uz
015 Lūdzu, aizvediet mani uz šo adresi
016 Cikos atiet vilciens
017 Vai šis vilciens apstājas
018 Vēlos biļeti turp un atpakaļ
019 Nokavējām pārsēšanos
020 Vai varētu pateikt, kad ieradīsimies
021 Kur ir izeja uz lidmašīnu
022 Mans lidojums ir aizkavēts
023 Man nav ko deklarēt
024 Kur ir bagāžas izdošana
025 Cikos sākas iekāpšana
026 Man ir savienojuma lidojums
027 Man jāmaina lidojums
028 Esmu darbā
029 Vai varam parunāt vēlāk
030 Man ir sanāksme
031 Šobrīd man ir daudz darāmā
032 Termiņš ir rīt
033 Vai varat atsūtīt failu
034 Atsūtīšu e-pastu
035 Ieplānosim sanāksmi
036 Man vajag vairāk laika
037 Drīz jums atbildēšu
038 Vai visi mani dzird
039 Man ir jautājums
040 Sāksim sanāksmi
041 Lūdzu, skatiet pievienoto atskaiti
042 Paldies, ka pievienojāties
043 Ļaujiet apkopot galvenos punktus
044 Priecāšos par jūsu atsauksmēm
045 Vēlos vērst uzmanību uz
046 Pāriesim pie nākamā punkta
047 Kā to raksta
048 Kā to pateikt angliski
049 Vai varat paskaidrot vēlreiz
050 Man ir jautājums par mājasdarbu
051 Vai drīkstu iziet no telpas
052 Vai varat dot piemēru
053 Es mācos
054 Nerunāju daudz
055 Vai varat to pierakstīt
056 Vai ir kāds, kas runā manā valodā
057 Lūdzu, izlabojiet mani, ja kļūdos
058 Atvainojiet, mana izruna vēl nav laba
059 Man reibst galva
060 Man ir klepus
061 Tas ir jau divas dienas
062 Pēdējā laikā jūtu nogurumu
063 Vai varat iedot kaut ko pret sāpēm
064 Man ir pieraksts
065 Man vajag zāles
066 Kur ir aptieka
067 Cik bieži jālieto
068 Vai man jāatpūšas
069 Vai ir blakusefekti
070 Vai vajag recepti
071 Vai varat paskaidrot ārstēšanu
072 Cik ilgi jāatveseļojas
073 Man nozaga somu
074 Pazaudēju pasi
075 Kādam vajag medicīnisku palīdzību
076 Man jāziņo par avāriju
077 Sveiki, kas tur
078 Lūdzu, uzgaidiet
079 Vai varu runāt ar
080 Vai varat runāt skaļāk"""
LANG['et'] = """001 Ma ei saa piimatooteid süüa
002 Kas saate selle ilma õlita valmistada
003 See pole see, mida ma tellisin
004 Kas teenindus on hinna sees
005 Kas saame eraldi maksta
006 Toit oli külm
007 Palun andke minu komplimendid kokale
008 Olen eksinud
009 Kas näitad kaardil
010 Kas see on jalutuskäigu kaugusel
011 Mis suunas kesklinn on
012 Kas saate mulle teed juhatada
013 Kas see koht on vaba
014 Mis buss sõidab
015 Palun viige mind sellele aadressile
016 Mis kell rong väljub
017 Kas see rong peatub
018 Soovin edasi-tagasi piletit
019 Jäime ülesõidust maha
020 Kas annate teada, kui kohale jõuame
021 Kus on väljumisvärav
022 Mu lend hilineb
023 Mul pole midagi deklareerida
024 Kus on pagasi väljastus
025 Mis kell algab pardalemineks
026 Mul on ühendav lend
027 Pean oma lendu muutma
028 Olen tööl
029 Kas räägime hiljem
030 Mul on koosolek
031 Olen praegu hõivatud
032 Tähtaeg on homme
033 Kas saadate mulle faili
034 Saadan teile e-kirja
035 Paneme koosoleku paika
036 Vajan selle lõpetamiseks rohkem aega
037 Vastan teile peagi
038 Kas kõik kuulevad mind
039 Mul on küsimus
040 Alustame koosolekut
041 Palun vaadake lisatud aruannet
042 Aitäh, et meiega liitusite
043 Võtan peamised punktid kokku
044 Ootan hea meelega teie tagasisidet
045 Juhin teie tähelepanu
046 Liigume järgmise punkti juurde
047 Kuidas seda kirjutatakse
048 Kuidas seda inglise keeles öelda
049 Kas selgitaksite uuesti
050 Mul on küsimus kodutöö kohta
051 Kas tohin toast välja minna
052 Kas annate näite
053 Ma õpin
054 Räägin vähe
055 Kas kirjutaksite selle üles
056 Kas on kedagi, kes räägib minu keelt
057 Palun parandage mind, kui eksin
058 Vabandust, mu hääldus pole veel hea
059 Mul on pea ringi
060 Mul on köha
061 See on kestnud kaks päeva
062 Viimasel ajal olen väsinud
063 Kas saate midagi valu vastu anda
064 Mul on aeg broneeritud
065 Mul on ravimeid vaja
066 Kus on apteek
067 Kui tihti seda võtta
068 Kas ma peaksin puhkama
069 Kas on kõrvaltoimeid
070 Kas on retsepti vaja
071 Kas selgitaksite ravi
072 Kui kaua paranemine aega võtab
073 Mu kott varastati
074 Kaotasin passi
075 Kellelgi on meditsiinilist abi vaja
076 Pean teatama õnnetusest
077 Tere, kes seal on
078 Palun oodake
079 Kas ma saaksin rääkida
080 Kas räägiksite valjemini"""
LANG['af'] = """001 Ek kan nie suiwel eet nie
002 Kan jy dit sonder olie voorberei
003 Dit is nie wat bestel is nie
004 Is diens ingesluit
005 Kan ons apart betaal
006 Die maaltyd was koud
007 Gee asseblief my komplimente aan die sjef
008 Ek het my pad verloor
009 Kan jy my op die kaart wys
010 Is dit op loopafstand
011 Watter kant is die middestad
012 Kan jy my die pad na wys
013 Is hierdie sitplek vry
014 Watter bus gaan na
015 Neem my asseblief na hierdie adres
016 Hoe laat vertrek die trein
017 Stop hierdie trein by
018 Ek wil 'n retoerkaartjie hê
019 Ons het ons aansluiting gemis
020 Laat weet my as ons aankom
021 Waar is die hek
022 My vlug is vertraag
023 Ek het niks om te verklaar nie
024 Waar is die bagasie-opeising
025 Hoe laat begin boarding
026 Ek het 'n aansluitingsvlug
027 Ek moet my vlug verander
028 Ek is by die werk
029 Kan ons later praat
030 Ek het 'n vergadering
031 Ek het nou baie werk
032 Die sperdatum is môre
033 Kan jy die lêer vir my stuur
034 Ek sal vir jou 'n e-pos stuur
035 Kom ons skeduleer 'n vergadering
036 Ek het meer tyd nodig
037 Ek kom gou by jou terug
038 Kan almal my hoor
039 Ek het 'n vraag
040 Kom ons begin die vergadering
041 Sien asseblief die verslag aangeheg
042 Dankie dat julle by ons aangesluit het
043 Laat ek die hoofpunte opsom
044 Ek sal jou terugvoer verwelkom
045 Ek wil jou aandag vestig op
046 Kom ons gaan na die volgende punt
047 Hoe skryf jy dit
048 Hoe sê jy dit in Engels
049 Kan jy dit weer verduidelik
050 Ek het 'n vraag oor die huiswerk
051 Mag ek die kamer verlaat
052 Kan jy vir my 'n voorbeeld gee
053 Ek leer
054 Ek praat nie veel nie
055 Kan jy dit neerskryf
056 Is daar iemand wat my taal praat
057 Verbeter my as ek foute maak
058 Jammer, my uitspraak is nog swak
059 Ek voel duiselig
060 Ek het 'n hoes
061 Dit is al twee dae so
062 Ek voel onlangs moeg
063 Het jy iets vir pyn
064 Ek het 'n afspraak
065 Ek het medisyne nodig
066 Waar is die apteek
067 Hoe dikwels moet ek dit neem
068 Moet ek rus
069 Is daar newe-effekte
070 Het ek 'n voorskrif nodig
071 Kan jy die behandeling verduidelik
072 Hoe lank sal herstel neem
073 My sak is gesteel
074 Ek het my paspoort verloor
075 Iemand het mediese hulp nodig
076 Ek moet 'n ongeluk rapporteer
077 Hallo, wie is dit
078 Wag asseblief
079 Kan ek met ... praat
080 Kan jy harder praat"""
LANG['gl'] = """001 Non podo comer lácteos
002 Podería prepararo sen aceite
003 Isto non é o que pedín
004 O servizo está incluído
005 Podemos pagar por separado
006 A comida estaba fría
007 Dea os meus parabéns ao cociñeiro
008 Perdín o rumbo
009 Podes amosarmo no mapa
010 Está a distancia a pé
011 Cara a onde está o centro
012 Podería dicirme como chegar a
013 Está libre este asento
014 Que autobús vai a
015 Lévame a este enderezo, por favor
016 A que hora sae o tren
017 Para este tren en
018 Quero un billete de ida e volta
019 Perdemos a conexión
020 Poderíame avisar cando cheguemos
021 Onde está a porta de embarque
022 O meu voo está atrasado
023 Non teño nada que declarar
024 Onde está a recollida de equipaxe
025 A que hora é o embarque
026 Teño un voo de conexión
027 Necesito cambiar o meu voo
028 Estou no traballo
029 Falamos máis tarde
030 Teño unha reunión
031 Agora teño moito traballo
032 O prazo é mañá
033 Podería enviarme o ficheiro
034 Enviareille un correo
035 Programemos unha reunión
036 Necesito máis tempo para rematar isto
037 Respondereille en breve
038 Todos me escoitan
039 Teño unha pregunta
040 Comecemos a reunión
041 Consulte o informe adxunto
042 Grazas por unirvos a nós
043 Resumo os puntos principais
044 Agradeceríame a súa opinión
045 Chamo a súa atención sobre
046 Pasemos ao seguinte punto
047 Como se escribe
048 Como se di isto en inglés
049 Podería explicalo de novo
050 Teño unha pregunta sobre os deberes
051 Podo saír da sala
052 Podería poñer un exemplo
053 Estou en aprendizaxe
054 Falo pouco
055 Podería escribilo
056 Hai alguén que fale o meu idioma
057 Corríxame se me equivoco
058 Perdón, a pronuncia aínda non é boa
059 Teño mareos
060 Teño tose
061 Levo así dous días
062 Últimamente síntome canso
063 Podería darme algo para a dor
064 Teño unha cita
065 Necesito medicamento
066 Onde está a farmacia
067 Con que frecuencia debo tomalo
068 Debo descansar
069 Hai efectos secundarios
070 Necesito receita
071 Podería explicar o tratamento
072 Canto tardará a recuperación
073 Roubáronme a bolsa
074 Perdín o pasaporte
075 Alguén necesita axuda médica
076 Teño que informar dun accidente
077 Ola, quen é
078 Agarde, por favor
079 Podo falar con
080 Podería falar máis alto"""
LANG['bs'] = """001 Ne mogu jesti mliječne proizvode
002 Možete li pripremiti bez ulja
003 Ovo nije naručeno
004 Je li usluga uključena
005 Možemo li platiti odvojeno
006 Obrok je bio hladan
007 Prenesite komplimente kuharu
008 Izgubila mi se orijentacija
009 Možeš li mi pokazati na karti
010 Je li na pješačkoj udaljenosti
011 Gdje je centar
012 Možete li mi reći put do
013 Je li ovo mjesto slobodno
014 Koji autobus ide do
015 Molim odvezite me na ovu adresu
016 U koliko sati polazi voz
017 Staje li ovaj voz u
018 Želim povratnu kartu
019 Propustili smo vezu
020 Možete li mi javiti kad stignemo
021 Gdje je izlaz
022 Moj let kasni
023 Nemam šta prijaviti
024 Gdje je preuzimanje prtljaga
025 U koliko sati je ukrcavanje
026 Imam povezani let
027 Moram promijeniti let
028 Na poslu sam
029 Možemo li razgovarati kasnije
030 Imam sastanak
031 Trenutno imam puno posla
032 Rok je sutra
033 Možete li mi poslati datoteku
034 Poslat ću vam mejl
035 Zakažimo sastanak
036 Treba mi više vremena
037 Uskoro ću vam se javiti
038 Čuju li me svi
039 Imam pitanje
040 Počnimo sastanak
041 Molim pogledajte priloženi izvještaj
042 Hvala što ste nam se pridružili
043 Dozvolite da sumiram glavne tačke
044 Rado ću čuti vaše povratne informacije
045 Želim skrenuti pažnju na
046 Pređimo na sljedeću tačku
047 Kako se to piše
048 Kako se ovo kaže na engleskom
049 Možete li objasniti ponovo
050 Imam pitanje o zadaći
051 Mogu li napustiti prostoriju
052 Možete li dati primjer
053 Učim
054 Ne govorim mnogo
055 Možete li to zapisati
056 Ima li neko ko govori moj jezik
057 Ispravite me ako pogriješim
058 Izvinite, moj izgovor još nije dobar
059 Vrti mi se u glavi
060 Kašljem
061 Ovako je već dva dana
062 U posljednje vrijeme osjećam umor
063 Možete li mi dati nešto protiv bolova
064 Imam termin
065 Trebaju mi lijekovi
066 Gdje je apoteka
067 Koliko često to uzimati
068 Trebam li se odmarati
069 Ima li nuspojava
070 Treba li mi recept
071 Možete li objasniti liječenje
072 Koliko će trajati oporavak
073 Ukrali su mi torbu
074 Izgubio sam pasoš
075 Nekome treba medicinska pomoć
076 Moram prijaviti nesreću
077 Halo, ko je to
078 Molim sačekajte
079 Mogu li govoriti sa
080 Možete li govoriti glasnije"""
LANG['sq'] = """001 Nuk mund të ha qumësht
002 A mund ta përgatitni pa vaj
003 Kjo nuk është ajo që porosita
004 A është shërbimi i përfshirë
005 A mund të paguajmë veç e veç
006 Ushqimi ishte i ftohtë
007 Ju lutem, jepini komplimentet kuzhinierit
008 Kam humbur rrugën
009 A mund të më tregosh në hartë
010 A është në distancë këmbësore
011 Nga është qendra
012 A mund të më drejtoni te
013 A është i lirë ky vend
014 Cili autobus shkon te
015 Ju lutem, më çoni në këtë adresë
016 Në ç'orë niset treni
017 A ndalon ky tren te
018 Dua një biletë vajtje-ardhje
019 E humbëm lidhjen
020 Më njoftoni kur të mbërrijmë
021 Ku është porta
022 Fluturimi im ka vonuar
023 Nuk kam gjë për të deklaruar
024 Ku është marrja e bagazheve
025 Në ç'orë është hipja
026 Kam një fluturim lidhës
027 Duhet ta ndryshoj fluturimin
028 Jam në punë
029 A mund të flasim më vonë
030 Kam një takim
031 Tani kam shumë punë
032 Afati është nesër
033 A mund të më dërgoni skedarin
034 Do t'ju dërgoj një email
035 Të caktojmë një takim
036 Më duhet më shumë kohë
037 Do t'ju përgjigjem së shpejti
038 A më dëgjon kushdo
039 Kam një pyetje
040 Të fillojmë takimin
041 Ju lutem, shihni raportin bashkëngjitur
042 Faleminderit që u bashkuat
043 Më lejoni të përmbledh pikat kryesore
044 Do të dëshiroja komentet tuaja
045 Dua të tërheq vëmendjen te
046 Të kalojmë te pika tjetër
047 Si shkruhet
048 Si thuhet kjo në anglisht
049 A mund ta shpjegoni përsëri
050 Kam një pyetje për detyrat
051 A mund të dal nga dhoma
052 A mund të jepni një shembull
053 Po mësoj
054 Nuk flas shumë
055 A mund ta shkruani
056 A ka dikush që flet gjuhën time
057 Më korrigjoni nëse gaboj
058 Më falni, shqiptimi nuk është i mirë
059 Më merren mendtë
060 Kam kollë
061 Është kështu prej dy ditësh
062 Kohët e fundit ndiej lodhje
063 A keni diçka për dhimbjen
064 Kam një takim
065 Më duhen ilaçe
066 Ku është farmacia
067 Sa shpesh ta marr
068 A duhet të pushoj
069 A ka efekte anësore
070 A më duhet recetë
071 A mund ta shpjegoni trajtimin
072 Sa do të zgjasë shërimi
073 Më vodhën çantën
074 Kam humbur pasaportën
075 Dikush ka nevojë për ndihmë mjekësore
076 Duhet të raportoj një aksident
077 Alo, kush është
078 Ju lutem, prisni
079 A mund të flas me
080 A mund të flisni më fort"""
LANG['mk'] = """001 Не можам да јадам млечни производи
002 Можете ли да го подготвите без масло
003 Ова не е она што го нарачав
004 Дали услугата е вклучена
005 Можеме ли да платиме одделно
006 Оброкот беше студен
007 Ве молам, пренесете комплименти на готвачот
008 Ми се изгуби ориентацијата
009 Можеш ли да ми покажеш на картата
010 Дали е на пешачко растојание
011 Во која насока е центарот
012 Можете ли да ме упатите до
013 Дали е ова место слободно
014 Кој автобус оди до
015 Ве молам, однесете ме на оваа адреса
016 Во колку часот тргнува возот
017 Дали овој воз запира во
018 Сакам повратна карта
019 Ја пропуштивме врската
020 Кажете ми кога ќе пристигнеме
021 Каде е излезот
022 Мојот лет доцни
023 Немам што да пријавам
024 Каде е подигнувањето багаж
025 Во колку часот е качувањето
026 Имам поврзувачки лет
027 Морам да го сменам летот
028 Сум на работа
029 Можеме ли да разговараме подоцна
030 Имам состанок
031 Сега имам многу работа
032 Рокот е утре
033 Можете ли да ми ја испратите датотеката
034 Ќе ви испратам е-пошта
035 Да закажеме состанок
036 Ми треба повеќе време
037 Наскоро ќе ви одговорам
038 Дали сите ме слушаат
039 Имам прашање
040 Да го започнеме состанокот
041 Погледнете го приложениот извештај
042 Благодарам што ни се придруживте
043 Дозволете да ги сумирам главните точки
044 Вашите повратни информации се добредојдени
045 Сакам да ви го свртам вниманието на
046 Да преминеме на следната точка
047 Како се пишува
048 Како се вели ова на англиски
049 Можете ли да објасните повторно
050 Имам прашање за домашната задача
051 Можам ли да ја напуштам просторијата
052 Можете ли да дадете пример
053 Учам
054 Не зборувам многу
055 Можете ли да го запишете
056 Има ли некој со мојот јазик
057 Поправете ме ако згрешам
058 Извинете, изговорот не ми е добар
059 Ми се врти во глава
060 Кашлам
061 Вака е веќе два дена
062 Во последно време чувствувам замор
063 Имате ли нешто за болка
064 Имам термин
065 Ми требаат лекови
066 Каде е аптеката
067 Колку често да го земам
068 Дали да се одморам
069 Има ли несакани ефекти
070 Дали ми треба рецепт
071 Можете ли да го објасните третманот
072 Колку ќе трае закрепнувањето
073 Ми ја украдоа торбата
074 Го изгубив пасошот
075 На некого му треба медицинска помош
076 Морам да пријавам несреќа
077 Ало, кој е
078 Ве молам, почекајте
079 Можам ли да зборувам со
080 Можете ли да зборувате погласно"""
LANG['be'] = """001 Не магу ёсці малочнае
002 Ці можаце прыгатаваць без алею
003 Гэта не тое, што замоўлена
004 Ці ўключана абслугоўванне
005 Ці можам плаціць асобна
006 Ежа была халоднай
007 Перадайце камплімент шэф-кухару
008 Мне патрэбна дапамога з дарогай
009 Ці можаш паказаць на карце
010 Ці гэта ў пешай даступнасці
011 Дзе цэнтр
012 Ці можаце падказаць дарогу да
013 Ці вольнае гэта месца
014 Які аўтобус ідзе да
015 Калі ласка, завязіце мяне па гэтым адрасе
016 Калі адпраўляецца цягнік
017 Ці спыняецца гэты цягнік у
018 Хачу білет туды і назад
019 Мы прапусцілі перасадку
020 Ці можаце паведаміць, калі прыедзем
021 Дзе выхад на пасадку
022 Мой рэйс затрымліваецца
023 Мне няма чаго дэкларыраць
024 Дзе атрыманне багажу
025 Калі пасадка
026 У мяне перасадачны рэйс
027 Мне трэба змяніць рэйс
028 Я на працы
029 Ці можам пагаварыць пазней
030 У мяне нарада
031 Зараз у мяне шмат спраў
032 Тэрмін заўтра
033 Ці можаце даслаць файл
034 Дашлю вам ліст
035 Давайце прызначым сустрэчу
036 Мне трэба больш часу
037 Хутка вам адкажу
038 Ці ўсе мяне чуюць
039 У мяне пытанне
040 Пачнём сустрэчу
041 Калі ласка, гл. далучаную справаздачу
042 Дзякуй, што далучыліся
043 Дазвольце абагульніць галоўныя пункты
044 Буду рады вашым водгукам
045 Звяртаю вашу ўвагу на
046 Перайдзем да наступнага пункта
047 Як гэта пішацца
048 Як сказаць гэта па-ангельску
049 Ці можаце растлумачыць яшчэ раз
050 У мяне пытанне наконт хатняга задання
051 Ці можна выйсці з пакоя
052 Ці можаце прывесці прыклад
053 Я вучуся
054 Я мала размаўляю
055 Ці можаце гэта запісаць
056 Ці ёсць хто-небудзь з маёй мовай
057 Папраўце мяне, калі памылюся
058 Прабачце, вымаўленне пакуль нявыразнае
059 У мяне круціцца галава
060 У мяне кашаль
061 Так ужо два дні
062 Апошнім часам адчуваю стому
063 Ці можаце даць нешта ад болю
064 У мяне запіс
065 Мне патрэбныя лекі
066 Дзе аптэка
067 Як часта прымаць
068 Ці трэба адпачываць
069 Ці ёсць пабочныя эфекты
070 Ці патрэбен рэцэпт
071 Ці можаце растлумачыць лячэнне
072 Колькі доўжыцца аднаўленне
073 У мяне скралі сумку
074 Мой пашпарт прапаў
075 Каму-небудзь патрэбна медыцынская дапамога
076 Мне трэба паведаміць пра аварыю
077 Алё, хто гэта
078 Калі ласка, пачакайце
079 Ці можна пагаварыць з
080 Ці можаце гаварыць гучней"""
T = build(LANG, A, B)
