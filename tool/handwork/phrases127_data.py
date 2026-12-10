"""Phrases batch 127 (wave 6, slice 80:160): lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 80, 160
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['lt'] = """001 Kiek kainuoja šis
002 Ar turite studentų nuolaidą
003 Per laisva
004 Man patinka spalva
005 Ar turite juodos spalvos
006 Šiek tiek per trumpa
007 Kur galiu pasimatuoti
008 Kaip tik tinka
009 Norėčiau maišelio, prašau
010 Prašau, grąžos nereikia
011 Ar galiu gauti dovanų čekį
012 Ar galiu sumokėti prie kasos
013 Ar turite maišelį šiam daiktui
014 Ar galiu gauti maišelį
015 Ar galime sėdėti lauke
016 Ar galime gauti ramesnį staliuką
017 Ar ši vieta laisva
018 Mūsų penkių grupė
019 Ar galime persikelti prie kito stalo
020 Ar yra staliukas keturiems
021 Norėtume staliuko prie lango
022 Valgysiu sriubą
023 Ar galėčiau vandens
024 Norėčiau be svogūnų
025 Koks šiandienos patiekalas
026 Ar galiu to paties
027 Esame pasiruošę užsakyti
028 Ar galėtume gauti dar duonos
029 Ar tai patiekiama su ryžiais
030 Viskas, ačiū
031 Ar galėčiau dar kartą pamatyti meniu
032 Norėčiau žuvies, prašau
033 Ar tame yra riešutų
034 Ar turite produktų be glitimo
035 Man alergija jūros gėrybėms
036 Prašau be cukraus
037 Ar tai tinka vaikams
038 Man labiau patinka mažiau druskos
039 Ar yra kas nors be česnako
040 Pasidalinkime sąskaitą
041 Už šį sumokėsiu aš
042 Ar galėčiau gauti kvitą
043 Maistas buvo puikus
044 Norėtume sumokėti dabar
045 Prašau atnešti sąskaitą
046 Ačiū, buvo nuostabu
047 Ar galime gauti atskiras sąskaitas
048 Maistas buvo labai skanus
049 Kur geležinkelio stotis
050 Tai kairėje
051 Kiek tai užtrunka pėsčiomis
052 Ar yra trumpesnis kelias
053 Ar tai netoli aikštės
054 Ar tai ilgas kelias pėsčiomis
055 Kur artimiausias išėjimas
056 Kur sustoja šis autobusas
057 Kada išeina paskutinis traukinys
058 Kiek kainuoja dienos bilietas
059 Ar šis traukinys sustoja oro uoste
060 Prašau pažadinti kitoje stotelėje
061 Kuri linija važiuoja į centrą
062 Ar reikia persėsti
063 Kuris autobusas važiuoja į muziejų
064 Kur turiu išlipti
065 Kur išvykimo vartai
066 Pamečiau lagaminą
067 Ar tai eilė prie apsaugos
068 Turiu pakeisti vietą
069 Kada prasideda įlaipinimas
070 Kur rasti vežimėlį
071 Ar mano skrydis laiku
072 Kur atvykimo salė
073 Kur registruotis
074 Mano skrydis išvyksta vidurdienį
075 Turiu rezervaciją šiam vakarui
076 Ar galėčiau pažadinimo skambučio
077 Ar galėčiau dar vieno rankšluosčio
078 Ar galiu čia palikti krepšį
079 Ar galėčiau ramesnio kambario
080 Ar galėčiau papildomų pagalvių"""
LANG['lv'] = """001 Cik maksā šis
002 Vai ir atlaide studentiem
003 Tas ir par brīvu
004 Man patīk krāsa
005 Vai ir melnā krāsā
006 Mazliet par īsu
007 Kur varu to pielaikot
008 Tieši piemērots
009 Vēlos maisiņu, lūdzu
010 Lūdzu, atlikumu paturiet
011 Vai varu saņemt dāvanu čeku
012 Vai varu samaksāt pie kases
013 Vai ir maisiņš šim priekšmetam
014 Vai varu saņemt maisiņu
015 Vai varam sēdēt ārā
016 Vai varam saņemt mierīgāku galdiņu
017 Vai šī vieta ir brīva
018 Mēs esam piecu cilvēku grupa
019 Vai varam pāriet pie cita galda
020 Vai ir galdiņš četriem
021 Vēlamies galdiņu pie loga
022 Es ņemšu zupu
023 Vai varētu ūdeni
024 Vēlos bez sīpoliem
025 Kāds ir šodienas ēdiens
026 Vai varu to pašu
027 Esam gatavi pasūtīt
028 Vai varam saņemt vēl maizi
029 Vai to pasniedz ar rīsiem
030 Tas ir viss, paldies
031 Vai varu vēlreiz redzēt ēdienkarti
032 Vēlos zivi, lūdzu
033 Vai tas satur riekstus
034 Vai ir ēdieni bez glutēna
035 Man ir alerģija pret vēžveidīgajiem
036 Lūdzu, bez cukura
037 Vai tas der bērniem
038 Man labāk patīk mazāk sāls
039 Vai ir kaut kas bez ķiplokiem
040 Sadalīsim rēķinu
041 Par šo samaksāšu es
042 Vai varu saņemt čeku
043 Ēdiens bija lielisks
044 Vēlamies maksāt tagad
045 Lūdzu, atnesiet rēķinu
046 Paldies, bija jauki
047 Vai varam saņemt atsevišķus rēķinus
048 Ēdiens bija ļoti garšīgs
049 Kur ir stacija
050 Tas ir pa kreisi
051 Cik ilgi tas aizņem kājām
052 Vai ir saīsne
053 Vai tas ir tuvu laukumam
054 Vai tas ir garš gājiens
055 Kur ir tuvākā izeja
056 Kur šis autobuss apstājas
057 Cikos iet pēdējais vilciens
058 Cik maksā dienas biļete
059 Vai šis vilciens apstājas lidostā
060 Lūdzu, pamodiniet mani nākamajā pieturā
061 Kura līnija iet uz centru
062 Vai man jāpārsēžas
063 Kurš autobuss iet uz muzeju
064 Kur man jāizkāpj
065 Kur ir izlidošanas vārti
066 Man pazuda ceļasoma
067 Vai šī ir rinda uz drošības kontroli
068 Man jāmaina vieta
069 Cikos sākas iekāpšana
070 Kur atrast ratiņus
071 Vai mans lidojums ir laikā
072 Kur ir atlidošanas zāle
073 Kur reģistrēties
074 Mans lidojums ir pusdienlaikā
075 Man ir rezervācija šovakar
076 Vai varētu pamošanās zvanu
077 Vai varētu vēl dvieli
078 Vai varu šeit atstāt somu
079 Vai varētu mierīgāku istabu
080 Vai varētu papildu spilvenus"""
LANG['et'] = """001 Kui palju see maksab
002 Kas teil on üliõpilassoodustus
003 See on liiga lai
004 Mulle meeldib see värv
005 Kas teil on seda mustana
006 See on veidi lühike
007 Kus ma saan seda proovida
008 See on paras
009 Soovin kotti, palun
010 Palun jätke jääk endale
011 Kas saan kingituse tšeki
012 Kas saan kassas maksta
013 Kas teil on selle jaoks kott
014 Kas saan selle jaoks koti
015 Kas saame õues istuda
016 Kas saame vaiksema laua
017 Kas see koht on vaba
018 Meid on viis inimest
019 Kas saame teise lauda minna
020 Kas on laud neljale
021 Soovime lauda akna all
022 Võtan supi
023 Kas saaksin vett
024 Soovin seda ilma sibulata
025 Mis on tänane eripakkumine
026 Kas saan sama
027 Oleme valmis tellima
028 Kas saaksime veel leiba
029 Kas seda serveeritakse riisiga
030 See on kõik, aitäh
031 Kas saaksin menüüd uuesti vaadata
032 Soovin kala, palun
033 Kas selles on pähkleid
034 Kas teil on gluteenivabu valikuid
035 Mul on allergia mereandide vastu
036 Palun ilma suhkruta
037 Kas see sobib lastele
038 Eelistan vähem soola
039 Kas on midagi ilma küüslauguta
040 Jagame arve pooleks
041 Selle eest maksan mina
042 Kas saaksin tšeki
043 Söök oli suurepärane
044 Soovime nüüd maksta
045 Palun tooge arve
046 Aitäh, oli tore
047 Kas saame eraldi arved
048 Söök oli väga maitsev
049 Kus on jaam
050 See on vasakut kätt
051 Kui kaua see jalgsi võtab
052 Kas on otsetee
053 Kas see on platsi lähedal
054 Kas see on pikk jalutuskäik
055 Kus on lähim väljapääs
056 Kus see buss peatub
057 Mis kell läheb viimane rong
058 Kui palju maksab päevapilet
059 Kas see rong peatub lennujaamas
060 Palun äratage mind järgmises peatuses
061 Mis liin läheb kesklinna
062 Kas pean ümber istuma
063 Mis buss läheb muuseumi
064 Kus ma peaksin maha minema
065 Kus on väljumisvärav
066 Mu kohver kadus ära
067 Kas see on turvakontrolli järjekord
068 Pean oma kohta vahetama
069 Mis kell algab pardalemineks
070 Kust leian käru
071 Kas minu lend on ajas
072 Kus on saabumissaal
073 Kus ma registreerin
074 Mu lend väljub keskpäeval
075 Mul on broneering tänaseks õhtuks
076 Kas saaksin äratuskõne
077 Kas saaksin veel rätiku
078 Kas ma võin koti siia jätta
079 Kas saaksin vaiksema toa
080 Kas saaksin lisapatju"""
LANG['af'] = """001 Hoeveel kos hierdie een
002 Het julle 'n studentekorting
003 Dit is te los
004 Ek hou van die kleur
005 Het julle dit in swart
006 Dit is 'n bietjie kort
007 Waar kan ek dit aanpas
008 Dit pas net reg
009 Ek wil graag 'n sak hê, asseblief
010 Hou asseblief die kleingeld
011 Kan ek 'n geskenkkwitansie kry
012 Kan ek by die toonbank betaal
013 Het julle 'n sak hiervoor
014 Kan ek 'n sak hiervoor kry
015 Kan ons buite sit
016 Kan ons 'n rustiger tafel kry
017 Is hierdie sitplek beset
018 Ons is 'n groep van vyf
019 Kan ons na 'n ander tafel skuif
020 Is daar 'n tafel vir vier
021 Ons wil by die venster sit
022 Ek sal die sop hê
023 Kan ek asseblief water kry
024 Ek wil dit graag sonder uie hê
025 Wat is vandag se spesiaal
026 Kan ek dieselfde kry
027 Ons is gereed om te bestel
028 Kan ons nog brood kry
029 Word dit saam met rys bedien
030 Dit is al, dankie
031 Kan ek die spyskaart weer sien
032 Ek wil graag die vis hê, asseblief
033 Bevat dit neute
034 Het julle glutenvrye opsies
035 Ek is allergies vir skaaldiere
036 Asseblief geen suiker nie
037 Is dit geskik vir kinders
038 Ek verkies minder sout
039 Is daar iets sonder knoffel
040 Kom ons deel die rekening
041 Ek betaal vir hierdie een
042 Kan ek 'n kwitansie kry
043 Die maaltyd was uitstekend
044 Ons wil nou graag betaal
045 Bring asseblief die rekening
046 Dankie, dit was heerlik
047 Kan ons aparte rekenings kry
048 Die kos was baie lekker
049 Watter kant is die stasie
050 Dit is aan jou linkerkant
051 Hoe lank neem dit te voet
052 Is daar 'n kortpad
053 Is dit naby die plein
054 Is dit 'n lang stap
055 Waar is die naaste uitgang
056 Waar stop hierdie bus
057 Hoe laat is die laaste trein
058 Hoeveel kos 'n dagkaartjie
059 Stop hierdie trein by die lughawe
060 Wek my by die volgende halte
061 Watter lyn gaan na die middestad
062 Moet ek van trein verwissel
063 Watter bus gaan na die museum
064 Waar moet ek afklim
065 Waar is die vertrekhek
066 Ek het my koffer verloor
067 Is dit die tou vir sekuriteit
068 Ek moet my sitplek verander
069 Hoe laat begin boarding
070 Waar kan ek 'n trollie kry
071 Is my vlug betyds
072 Waar is die aankomssaal
073 Waar teken ek in
074 My vlug vertrek middag
075 Ek het 'n bespreking vir vanaand
076 Kan ek 'n wakker-bel kry
077 Kan ek nog 'n handdoek kry
078 Kan ek my sak hier los
079 Kan ek 'n rustiger kamer kry
080 Kan ek ekstra kussings kry"""
LANG['gl'] = """001 Canto custa este
002 Tedes desconto para estudantes
003 Queda moi solto
004 Gústame a cor
005 Tedes en negro
006 Queda un pouco curto
007 Onde podo probalo
008 Queda xusto
009 Quero unha bolsa, por favor
010 Quédese co troco
011 Podo pedir un tícket agasallo
012 Podo pagar no mostrador
013 Tedes unha bolsa para isto
014 Podo ter unha bolsa para isto
015 Podemos sentar fóra
016 Podemos ter unha mesa máis tranquila
017 Está ocupado este asento
018 Somos un grupo de cinco
019 Podemos cambiar a outra mesa
020 Hai unha mesa para catro
021 Queremos unha mesa xunto á fiestra
022 Tomarei a sopa
023 Podería traerme auga
024 Quéroo sen cebola
025 Cal é o prato do día
026 Podo tomar o mesmo
027 Xa podemos pedir
028 Podería traernos máis pan
029 Sérvese con arroz
030 Iso é todo, grazas
031 Podería ver a carta outra vez
032 Quero o peixe, por favor
033 Leva froitos secos
034 Tedes opcións sen glute
035 Teño alerxia ao marisco
036 Sen azucre, por favor
037 É axeitado para nenos
038 Prefiro menos sal
039 Hai algo sen allo
040 Dividamos a conta
041 Pagarei eu esta
042 Podería darme o recibo
043 A comida estaba excelente
044 Queremos pagar agora
045 Traia a conta, por favor
046 Grazas, estaba delicioso
047 Podemos ter contas separadas
048 A comida estaba moi saborosa
049 Por onde queda a estación
050 Está á túa esquerda
051 Canto se tarda a pé
052 Hai algún atallo
053 Está preto da praza
054 É un camiño longo a pé
055 Onde está a saída máis próxima
056 Onde para este autobús
057 A que hora sae o último tren
058 Canto custa un billete de día
059 Para este tren no aeroporto
060 Esperte na seguinte parada, por favor
061 Que liña vai ao centro
062 Teño que facer transbordo
063 Que autobús vai ao museo
064 Onde me baixo
065 Onde está a porta de embarque
066 Perdín a maleta
067 É esta a cola da seguridade
068 Necesito cambiar de asento
069 A que hora comeza o embarque
070 Onde podo atopar un carriño
071 O meu voo sae a tempo
072 Onde está a sala de chegadas
073 Onde fago o check-in
074 O meu voo sae ao mediodía
075 Teño unha reserva para esta noite
076 Podería pedir unha chamada de espertar
077 Podería ter outra toalla
078 Podo deixar aquí a bolsa
079 Podería ter unha habitación máis tranquila
080 Podería ter almofadas extra"""
LANG['bs'] = """001 Koliko košta ovo
002 Imate li studentski popust
003 Preširoko je
004 Sviđa mi se boja
005 Imate li u crnoj
006 Malo je kratko
007 Gdje mogu probati ovo
008 Taman mi odgovara
009 Želim vrećicu, molim
010 Zadržite ostatak
011 Mogu li dobiti poklon račun
012 Mogu li platiti na šalteru
013 Imate li vrećicu za ovo
014 Mogu li dobiti vrećicu za ovo
015 Možemo li sjediti vani
016 Možemo li dobiti mirniji stol
017 Je li ovo mjesto zauzeto
018 Mi smo grupa od petero
019 Možemo li preći za drugi stol
020 Ima li stola za četvero
021 Željeli bismo stol kraj prozora
022 Uzet ću supu
023 Mogu li dobiti vode
024 Želim to bez luka
025 Šta je današnja specijalna ponuda
026 Mogu li dobiti isto
027 Spremni smo naručiti
028 Možemo li dobiti još hljeba
029 Služi li se to s rižom
030 To je sve, hvala
031 Mogu li ponovo vidjeti meni
032 Želim ribu, molim
033 Sadrži li ovo orahe
034 Imate li opcije bez glutena
035 Alergija na školjke
036 Molim bez šećera
037 Je li ovo prikladno za djecu
038 Više volim manje soli
039 Ima li nešto bez bijelog luka
040 Podijelimo račun
041 Ja plaćam ovo
042 Mogu li dobiti račun
043 Obrok je bio odličan
044 Željeli bismo sada platiti
045 Molim donesite račun
046 Hvala, bilo je divno
047 Možemo li dobiti odvojene račune
048 Hrana je bila veoma ukusna
049 Kojim putem je stanica
050 To je s vaše lijeve strane
051 Koliko traje pješice
052 Ima li prečica
053 Je li blizu trga
054 Je li to dug put pješice
055 Gdje je najbliži izlaz
056 Gdje staje ovaj autobus
057 U koliko sati ide zadnji voz
058 Koliko košta dnevna karta
059 Staje li ovaj voz na aerodromu
060 Molim probudite me na sljedećoj stanici
061 Koja linija ide u centar
062 Trebam li presjedati
063 Koji autobus ide do muzeja
064 Gdje trebam sići
065 Gdje je izlaz za polazak
066 Nestao mi je kofer
067 Je li ovo red za sigurnosnu kontrolu
068 Trebam promijeniti sjedište
069 Kada počinje ukrcavanje
070 Gdje mogu naći kolica
071 Je li moj let na vrijeme
072 Gdje je hala za dolaske
073 Gdje se prijavljujem
074 Moj let polijeće u podne
075 Imam rezervaciju za večeras
076 Mogu li dobiti jutarnji poziv
077 Mogu li dobiti još jedan ručnik
078 Mogu li ostaviti torbu ovdje
079 Mogu li dobiti mirniju sobu
080 Mogu li dobiti dodatne jastuke"""
LANG['sq'] = """001 Sa kushton ky
002 A keni zbritje për studentë
003 Është shumë i gjerë
004 Më pëlqen ngjyra
005 A e keni në të zezë
006 Është pak i shkurtër
007 Ku mund ta provoj
008 Është pikërisht si duhet
009 Dua një çantë, ju lutem
010 Mbajeni kusurin
011 A mund të marr një faturë dhurate
012 A mund të paguaj në arkë
013 A keni një çantë për këtë
014 A mund të marr një çantë
015 A mund të ulemi jashtë
016 A ka tavolinë më të qetë
017 A është i zënë ky vend
018 Jemi një grup prej pesë vetash
019 A mund të ndërrojmë tavolinë
020 A ka tavolinë për katër
021 Dëshirojmë një tavolinë pranë dritares
022 Do të marr supën
023 A mund të kem pak ujë
024 E dua pa qepë
025 Cili është specialiteti i ditës
026 A mund të kem të njëjtën gjë
027 Jemi gati të porosisim
028 A mund të kemi edhe bukë
029 A shërbehet me oriz
030 Kaq, faleminderit
031 A mund ta shoh përsëri menunë
032 Dua peshkun, ju lutem
033 A përmban arra
034 A keni opsione pa gluten
035 Kam alergji ndaj butakëve
036 Pa sheqer, ju lutem
037 A është i përshtatshëm për fëmijë
038 Preferoj më pak kripë
039 A ka diçka pa hudhër
040 Ta ndajmë faturën
041 Këtë do ta paguaj unë
042 A mund të marr një faturë
043 Vakti ishte shkëlqyer
044 Dëshirojmë të paguajmë tani
045 Ju lutem, sillni faturën
046 Faleminderit, ishte e mrekullueshme
047 A mund të kemi fatura të ndara
048 Ushqimi ishte shumë i shijshëm
049 Nga ta gjej stacionin
050 Është në të majtë tuaj
051 Sa zgjat në këmbë
052 A ka një rrugë të shkurtër
053 A është afër sheshit
054 A është një shëtitje e gjatë
055 Ku është dalja më e afërt
056 Ku ndalon ky autobus
057 Në ç'orë niset treni i fundit
058 Sa kushton një biletë ditore
059 A ndalon ky tren në aeroport
060 Më zgjoni në ndalesën tjetër, ju lutem
061 Cila linjë shkon në qendër
062 A duhet të ndërroj tren
063 Cili autobus shkon në muze
064 Ku duhet të zbres
065 Ku është porta e nisjes
066 Kam humbur valixhen
067 A është kjo radha për sigurinë
068 Duhet ta ndërroj vendin
069 Kur fillon hipja
070 Ku mund të gjej një karrocë
071 A është fluturimi im në kohë
072 Ku është salla e mbërritjeve
073 Ku bëj regjistrimin
074 Fluturimi im niset në mesditë
075 Kam një rezervim për sonte
076 A mund të kem një telefonatë zgjimi
077 A mund të kem edhe një peshqir
078 A mund ta le çantën këtu
079 A ka dhomë më të qetë
080 A mund të kem jastëkë shtesë"""
LANG['mk'] = """001 Колку чини овој
002 Имате ли студентски попуст
003 Премногу е широко
004 Ми се допаѓа бојата
005 Го имате ли во црно
006 Малку е кратко
007 Каде можам да го пробам
008 Токму како што треба
009 Сакам кесичка, ве молам
010 Задржете го кусурот
011 Можам ли да добијам подарок сметка
012 Можам ли да платам на касата
013 Имате ли кеса за ова
014 Можам ли да добијам кеса за ова
015 Можеме ли да седнеме надвор
016 Можеме ли да добиеме потивка маса
017 Дали е ова место зафатено
018 Ние сме група од петмина
019 Можеме ли друга маса
020 Има ли маса за четворица
021 Би сакале маса покрај прозорецот
022 Ќе земам супа
023 Може ли малку вода
024 Го сакам без кромид
025 Што е денешниот специјалитет
026 Можам ли да добијам исто
027 Подготвени сме да нарачаме
028 Можеме ли да добиеме уште леб
029 Дали се служи со ориз
030 Тоа е сѐ, благодарам
031 Може ли повторно да го видам менито
032 Сакам риба, ве молам
033 Дали содржи ореви
034 Имате ли опции без глутен
035 Имам алергија на школки
036 Ве молам, без шеќер
037 Дали е погодно за деца
038 Претпочитам помалку сол
039 Има ли нешто без лук
040 Да ја поделиме сметката
041 Ова го плаќам јас
042 Можам ли да добијам сметка
043 Оброкот беше одличен
044 Би сакале да платиме сега
045 Ве молам, донесете ја сметката
046 Благодарам, беше прекрасно
047 Можеме ли да добиеме одделни сметки
048 Храната беше многу вкусна
049 Кој пат води до станицата
050 Лево од вас е
051 Колку трае пешки
052 Има ли пократок пат
053 Дали е близу до плоштадот
054 Дали е долга прошетка
055 Каде е најблискиот излез
056 Каде запира овој автобус
057 Во колку часот тргнува последниот воз
058 Колку чини дневна карта
059 Запира ли овој воз на аеродромот
060 Разбудете ме на следната станица
061 Која линија оди во центарот
062 Треба ли да се префрлам
063 Кој автобус оди до музејот
064 Каде да слезам
065 Каде е излезот за поаѓање
066 Го изгубив куферот
067 Дали е ова редот за безбедност
068 Треба да го сменам седиштето
069 Кога почнува качувањето
070 Каде можам да најдам количка
071 Дали е мојот лет навреме
072 Каде е салата за пристигнување
073 Каде се пријавувам
074 Мојот лет тргнува напладне
075 Имам резервација за вечерва
076 Може ли повик за будење
077 Може ли уште еден пешкир
078 Можам ли да ја оставам торбата тука
079 Може ли поспокојна соба
080 Може ли дополнителни перници"""
LANG['be'] = """001 Колькі каштуе гэты
002 Ці ёсць зніжка для студэнтаў
003 Занадта вольна
004 Мне падабаецца колер
005 Ці ёсць чорны
006 Крыху кароткае
007 Дзе можна гэта прымерыць
008 Якраз
009 Мне патрэбны пакет, калі ласка
010 Пакіньце рэшту сабе
011 Ці можна падарункавы чэк
012 Ці можна заплаціць на касе
013 Ці ёсць пакет для гэтага
014 Ці можна атрымаць пакет
015 Ці можна сесці звонку
016 Ці можна больш ціхі столік
017 Ці вольнае гэта месца
018 Нас пяцёра
019 Ці можна перасесці за іншы столік
020 Ці ёсць столік на чацвярых
021 Нам патрэбны столік каля акна
022 Вазьму суп
023 Ці можна вады
024 Хачу без цыбулі
025 Што сёння ў меню дня
026 Ці можна тое самае
027 Мы гатовыя замовіць
028 Ці можна яшчэ хлеба
029 Ці падаецца гэта з рысам
030 Гэта ўсё, дзякуй
031 Ці можна яшчэ раз паглядзець меню
032 Мне рыбу, калі ласка
033 Ці ёсць тут арэхі
034 Ці ёсць стравы без глютэну
035 У мяне алергія на малюскаў
036 Калі ласка, без цукру
037 Ці падыходзіць гэта дзецям
038 Мне лепш менш солі
039 Ці ёсць нешта без часнаку
040 Давайце падзелім рахунак
041 За гэта заплачу я
042 Ці можна атрымаць чэк
043 Яда была цудоўная
044 Мы хочам заплаціць зараз
045 Прынясіце рахунак, калі ласка
046 Дзякуй, было цудоўна
047 Ці можна асобныя рахункі
048 Яда была вельмі смачная
049 Як дайсці да вакзала
050 Гэта злева ад вас
051 Колькі гэта пешкі
052 Ці ёсць кароткі шлях
053 Ці гэта блізка да плошчы
054 Ці гэта доўгая прагулка
055 Дзе бліжэйшы выхад
056 Дзе спыняецца гэты аўтобус
057 Калі апошні цягнік
058 Колькі каштуе праязны на дзень
059 Ці спыняецца цягнік у аэрапорце
060 Разбудзіце мяне на наступным прыпынку
061 Якая лінія ідзе ў цэнтр
062 Ці трэба перасаджвацца
063 Які аўтобус ідзе ў музей
064 Дзе мне выходзіць
065 Дзе выхад на пасадку
066 Мой чамадан прапаў
067 Ці гэта чарга на кантроль
068 Мне трэба памяняць месца
069 Калі пачынаецца пасадка
070 Дзе знайсці вазок
071 Ці мой рэйс па раскладзе
072 Дзе зала прыбыцця
073 Дзе рэгістрацыя
074 Мой рэйс адлятае апоўдні
075 У мяне браніраванне на сёння
076 Ці можна званок для абуджэння
077 Ці можна яшчэ ручнік
078 Ці можна пакінуць тут сумку
079 Ці можна больш ціхі нумар
080 Ці можна дадатковыя падушкі"""
T = build(LANG, A, B)
