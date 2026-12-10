"""Phrases batch 143 (wave 7 catch-up, slice 320:400): lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w7 import build
A, B = 320, 400
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['lt'] = """001 Prašau uždaryti duris
002 Kasdien einu pasivaikščioti
003 Prieš miegą skaitau
004 Kaip tau sekėsi šiandien
005 Ką manai apie šį miestą
006 Ar tau čia patinka
007 Malonu tave matyti
008 Gero vakaro
009 Perduok linkėjimus šeimai
010 Džiaugiuosi, kad esu čia
011 Čia viskas man nauja
012 Turiu du brolius
013 Čia gyvenu jau metus
014 Ar tu iš čia
015 Ar dažnai čia ateini
016 Kas tave čia atvedė
017 Sėkmės per egzaminą
018 Tikiuosi, viskas bus gerai
019 Atsiprašau, kad trukdau
020 Suklydau
021 Ar galėtumėte atidaryti langą
022 Leiskite pagalvoti
023 Malonu susipažinti
024 Kur galima rasti batų
025 Ar turite šito mėlynos spalvos
026 Ieškau dovanos
027 Ar galiu pasimatuoti
028 Ar turite kitos spalvos
029 Imsiu šiuos du
030 Ar turite maišelį
031 Ar galėtumėte supakuoti kaip dovaną
032 Ar galime sėsti prie lango
033 Norėčiau sriubos
034 Ar šis patiekalas aštrus
035 Ar galima be svogūnų
036 Turiu alergiją riešutams
037 Negaliu valgyti nieko su kiaušiniais
038 Ar galime mokėti atskirai
039 Ar aptarnavimas įskaičiuotas
040 Kada išvyksta kitas traukinys
041 Nuo kurio perono jis išvyksta
042 Kiek stotelių
043 Kur registracijos stalas
044 Praleidau persėdimą
045 Norėčiau užsiregistruoti
046 Ar galėčiau gauti dar vieną rankšluostį
047 Ar čia galima fotografuoti
048 Kokia šios vietos istorija
049 Kur geriausias vaizdas
050 Atsiųsiu jums ataskaitą
051 Šiandien jums atsakysiu
052 Prašau atsiųsti iki rytojaus
053 Ar visi mato mano ekraną
054 Norėčiau kai ką pridėti
055 Iš mano pusės tai viskas
056 Ar galite paaiškinti dar kartą
057 Kaip tariamas šis žodis
058 Koks namų darbas
059 Reikia vaistų nuo galvos skausmo
060 Ar gerti valgant
061 Ar galiu kalbėti su vadovu
062 Ar galėtumėte man perskambinti
063 Paskambinsiu vėliau
064 Neveikia wifi
065 Koks wifi slaptažodis
066 Ar padėsite man su šia programėle
067 Šiek tiek nerimauju
068 Man irgi taip atrodo
069 Aš tai matau kitaip
070 Kaip praėjo savaitgalis
071 Malonu vėl tave matyti
072 Netrukus pasikalbėkime
073 Ar nori ateiti
074 Labai norėčiau, bet turiu darbų
075 Ką veiki rytoj
076 Prašau nusiauti batus
077 Ar galėtumėte įjungti šviesą
078 Aš išplausiu indus
079 Kiekvieną rytą plaunu veidą
080 Iš namų išeinu aštuntą"""
LANG['lv'] = """001 Lūdzu, aizver durvis
002 Katru dienu eju pastaigāties
003 Pirms miega lasu
004 Kā tev gāja šodien
005 Ko tu domā par šo pilsētu
006 Vai tev šeit patīk
007 Prieks tevi redzēt
008 Jauku vakaru
009 Pasveicini savu ģimeni
010 Prieks būt šeit
011 Šeit esmu nesen
012 Man ir divi brāļi
013 Šeit dzīvoju jau gadu
014 Vai tu esi no šejienes
015 Vai tu bieži šeit nāc
016 Kas tevi šeit atveda
017 Veiksmi eksāmenā
018 Ceru, ka viss noritēs labi
019 Atvainojiet par traucējumu
020 Es kļūdījos
021 Vai varētu atvērt logu
022 Ļaujiet apdomāt
023 Prieks iepazīties
024 Kur var atrast apavus
025 Vai jums šis ir zilā krāsā
026 Meklēju dāvanu
027 Vai varu pielaikot
028 Vai jums ir cita krāsa
029 Ņemšu šos divus
030 Vai jums ir maisiņš
031 Vai varētu iesaiņot kā dāvanu
032 Vai varam sēdēt pie loga
033 Vēlos zupu
034 Vai šis ēdiens ir ass
035 Vai var bez sīpoliem
036 Man ir alerģija pret riekstiem
037 Es nevaru ēst neko ar olām
038 Vai varam maksāt atsevišķi
039 Vai apkalpošana ir iekļauta
040 Cikos atiet nākamais vilciens
041 No kuras platformas tas atiet
042 Cik pieturas
043 Kur ir reģistrācijas galds
044 Nokavēju pārsēšanos
045 Vēlos reģistrēties
046 Vai varu saņemt vēl dvieli
047 Vai šeit drīkst fotografēt
048 Kāda ir šīs vietas vēsture
049 Kur ir labākais skats
050 Nosūtīšu jums atskaiti
051 Šodien jums atbildēšu
052 Lūdzu, nosūtiet līdz rītam
053 Vai visi redz manu ekrānu
054 Vēlos kaut ko piebilst
055 No manas puses tas ir viss
056 Vai varat paskaidrot vēlreiz
057 Kā izrunā šo vārdu
058 Kāds ir mājasdarbs
059 Man vajag kaut ko pret galvassāpēm
060 Vai to lietot ēdienreizē
061 Vai varu runāt ar vadītāju
062 Vai varat man atzvanīt
063 Piezvanīšu vēlāk
064 Wifi nedarbojas
065 Kāda ir wifi parole
066 Vai palīdzēsiet ar šo lietotni
067 Mazliet uztraucos
068 Man arī tā šķiet
069 Es to redzu citādi
070 Kā pagāja nedēļas nogale
071 Prieks tevi atkal redzēt
072 Drīz sarunāsim
073 Vai vēlies nākt
074 Ļoti gribētu, bet man ir darāmā
075 Ko tu dari rīt
076 Lūdzu, novelc kurpes
077 Vai varētu ieslēgt gaismu
078 Es nomazgāšu traukus
079 Katru rītu mazgāju seju
080 Es izeju no mājas astoņos"""
LANG['et'] = """001 Palun sulge uks
002 Käin iga päev jalutamas
003 Loen enne uinumist
004 Kuidas su päev oli
005 Mida sa sellest linnast arvad
006 Kas sulle siin meeldib
007 Tore sind näha
008 Ilusat õhtut
009 Edasta tervitusi oma perele
010 Mul on hea meel siin olla
011 Olen siin uus
012 Mul on kaks venda
013 Elan siin juba aasta
014 Kas sa oled siit pärit
015 Kas käid siin tihti
016 Mis sind siia tõi
017 Edu eksamil
018 Loodan, et kõik läheb hästi
019 Vabandust segamast
020 Tegin vea
021 Kas te viitsiksite akna avada
022 Lubage mul mõelda
023 Meeldiv tutvuda
024 Kust ma kingi leian
025 Kas teil on seda sinisena
026 Otsin kingitust
027 Kas võin proovida
028 Kas teil on teist värvi
029 Võtan need kaks
030 Kas teil on kott
031 Kas saaksite kingituseks pakkida
032 Kas saame istuda akna äärde
033 Sooviksin suppi
034 Kas see roog on terav
035 Kas saaks ilma sibulata
036 Mul on pähklite allergia
037 Ma ei tohi süüa midagi munaga
038 Kas saame eraldi maksta
039 Kas teenindus on arvestatud
040 Mis kell läheb järgmine rong
041 Millelt platvormilt see väljub
042 Mitu peatust
043 Kus on registreerimislaud
044 Jäin ümberistumisest maha
045 Sooviksin registreeruda
046 Kas saaksin veel ühe rätiku
047 Kas siin võib pildistada
048 Mis on selle koha ajalugu
049 Kus on parim vaade
050 Saadan teile aruande
051 Vastan teile täna
052 Palun saatke homseks
053 Kas kõik näevad mu ekraani
054 Sooviksin midagi lisada
055 Minu poolt see ongi kõik
056 Kas saate uuesti selgitada
057 Kuidas seda sõna öeldakse
058 Mis on kodutöö
059 Vajan midagi peavalu vastu
060 Kas võtta koos toiduga
061 Kas saan juhatajaga rääkida
062 Kas saate mulle tagasi helistada
063 Helistan hiljem
064 Wifi ei tööta
065 Mis on wifi parool
066 Kas aitate selle rakendusega
067 Olen veidi närviline
068 Mina arvan ka nii
069 Mina näen seda teisiti
070 Kuidas nädalavahetus oli
071 Tore sind jälle näha
072 Räägime peagi
073 Kas tahad tulla
074 Tahaksin väga, aga mul on kiire
075 Mida sa homme teed
076 Palun võta kingad ära
077 Kas saaksite tule põlema panna
078 Pesen nõud ära
079 Pesen igal hommikul nägu
080 Lahkun kodust kaheksa ajal"""
LANG['af'] = """001 Maak asseblief die deur toe
002 Ek gaan elke dag stap
003 Ek lees voor slaaptyd
004 Hoe was jou dag
005 Wat dink jy van hierdie stad
006 Hou jy van dit hier
007 Goed om jou te sien
008 Lekker aand
009 Groet asseblief jou gesin
010 Ek is bly om hier te wees
011 Ek is nuut hier
012 Ek het twee broers
013 Ek woon al 'n jaar hier
014 Is jy van hier
015 Kom jy gereeld hierheen
016 Wat bring jou hierheen
017 Sterkte met jou eksamen
018 Ek hoop alles gaan goed
019 Jammer om te pla
020 Ek het 'n fout gemaak
021 Maak asseblief die venster oop
022 Laat ek daaroor dink
023 Aangename kennis
024 Waar kry ek skoene
025 Het julle dit in blou
026 Ek soek 'n geskenk
027 Kan ek dit aanpas
028 Het julle dit in 'n ander kleur
029 Ek neem hierdie twee
030 Het julle 'n sak
031 Kan jy dit as geskenk toedraai
032 Kan ons by die venster sit
033 Ek wil graag die sop hê
034 Is hierdie gereg pittig
035 Kan ek dit sonder uie kry
036 Ek is allergies vir neute
037 Ek kan niks met eiers eet nie
038 Kan ons apart betaal
039 Is die diens ingesluit
040 Wanneer vertrek die volgende trein
041 Van watter perron vertrek dit
042 Hoeveel stops is dit
043 Waar is die inboekkantoor
044 Ek het my aansluiting gemis
045 Ek wil graag inboek
046 Kan ek 'n ekstra handdoek kry
047 Kan ons hier 'n foto neem
048 Wat is die geskiedenis van hierdie plek
049 Waar is die beste uitsig
050 Ek sal die verslag aan jou stuur
051 Ek antwoord jou vandag
052 Stuur dit asseblief teen môre
053 Kan almal my skerm sien
054 Ek wil graag iets byvoeg
055 Dit is alles van my kant
056 Kan jy dit weer verduidelik
057 Hoe sê mens hierdie woord
058 Wat is die huiswerk
059 Ek het iets vir 'n hoofpyn nodig
060 Moet ek dit saam met kos neem
061 Kan ek met die bestuurder praat
062 Kan jy my terugbel
063 Ek sal jou later bel
064 Die wifi werk nie
065 Wat is die wifi-wagwoord
066 Kan jy my met hierdie toepassing help
067 Ek is 'n bietjie senuagtig
068 Ek dink ook so
069 Ek sien dit anders
070 Hoe was jou naweek
071 Dis lekker om jou weer te sien
072 Kom ons gesels binnekort
073 Wil jy kom
074 Graag, maar ek is besig
075 Wat doen jy môre
076 Trek asseblief jou skoene uit
077 Kan jy die lig aanskakel
078 Ek sal die skottelgoed was
079 Ek was elke oggend my gesig
080 Ek vertrek agtuur van die huis af"""
LANG['gl'] = """001 Pecha a porta, por favor
002 Vou pasear todos os días
003 Leo antes de durmir
004 Como che foi o día
005 Que opinas desta cidade
006 Gústache estar aquí
007 Que ben verte
008 Boa tarde
009 Saúda a túa familia
010 Alégrome de estar aquí
011 Cheguei hai pouco
012 Teño dous irmáns
013 Levo aquí un ano
014 Es de aquí
015 Veste moito por aquí
016 Que te trouxo aquí
017 Sorte co exame
018 Espero que todo vaia ben
019 Perdoa a molestia
020 Equivoqueime
021 Podería abrir a fiestra
022 Déixame pensalo
023 Un pracer coñecerte
024 Onde podo atopar zapatos
025 Tena en azul
026 Busco un regalo
027 Podo probalo
028 Tena noutra cor
029 Levo estes dous
030 Ten unha bolsa
031 Podería envolvelo para regalo
032 Podemos sentar xunto á fiestra
033 Quero a sopa
034 Este prato é picante
035 Podería ser sen cebola
036 Teño alerxia ás noces
037 Non podo comer nada con ovos
038 Podemos pagar por separado
039 O servizo está incluído
040 Cando sae o seguinte tren
041 De que andén sae
042 Cantas paradas son
043 Onde está o mostrador de rexistro
044 Perdín o enlace
045 Quero facer o rexistro
046 Podería traerme outra toalla
047 Podemos facer unha foto aquí
048 Cal é a historia deste lugar
049 Onde está a mellor vista
050 Enviareiche o informe
051 Respondereiche hoxe
052 Envíeo antes de mañá, por favor
053 Todos ven a miña pantalla
054 Quero engadir algo
055 Por parte miña, isto é todo
056 Podería explicalo outra vez
057 Como se di esta palabra
058 Cal é a tarefa
059 Necesito algo para a dor de cabeza
060 Débese tomar coa comida
061 Podo falar co responsable
062 Podería devolverme a chamada
063 Chamareite máis tarde
064 O wifi non funciona
065 Cal é o contrasinal do wifi
066 Podes axudarme con esta aplicación
067 Teño un pouco de nervios
068 Eu tamén o creo
069 Eu vexo isto doutro xeito
070 Como foi a fin de semana
071 Que ben verte de novo
072 Falemos pronto
073 Queres vir
074 Encantaríame, pero teño traballo
075 Que fas mañá
076 Descálzate, por favor
077 Podería acender a luz
078 Lavarei os pratos
079 Lavo a cara todas as mañás
080 Saio da casa ás oito"""
LANG['bs'] = """001 Molim zatvori vrata
002 Svaki dan idem u šetnju
003 Čitam prije spavanja
004 Kako ti je prošao dan
005 Šta misliš o ovom gradu
006 Sviđa li ti se ovdje
007 Drago mi je što te vidim
008 Ugodno veče
009 Pozdravi svoju porodicu
010 Drago mi je što sam ovdje
011 Ovdje je sve novo za mene
012 Imam dva brata
013 Ovdje živim već godinu
014 Jesi li odavde
015 Dolaziš li često ovdje
016 Šta te dovodi ovamo
017 Sretno na ispitu
018 Nadam se da će sve proći dobro
019 Izvini što smetam
020 Desila mi se greška
021 Biste li otvorili prozor
022 Dopusti da razmislim
023 Drago mi je upoznati te
024 Gdje mogu naći cipele
025 Imate li ovo u plavoj boji
026 Tražim poklon
027 Mogu li ovo probati
028 Imate li u drugoj boji
029 Uzimam ova dva
030 Imate li vrećicu
031 Možete li zapakovati kao poklon
032 Možemo li sjesti kraj prozora
033 Želim supu
034 Je li ovo jelo ljuto
035 Može li bez luka
036 Alergija na orašaste plodove
037 Ne smijem ništa s jajima
038 Možemo li platiti odvojeno
039 Je li usluga uključena
040 Kad polazi sljedeći voz
041 Sa kojeg perona polazi
042 Koliko je stanica
043 Gdje je šalter za prijavu
044 Veza mi je promakla
045 Želim se prijaviti
046 Mogu li dobiti još jedan peškir
047 Može li se ovdje fotografisati
048 Kakva je historija ovog mjesta
049 Gdje je najbolji pogled
050 Poslat ću vam izvještaj
051 Odgovorit ću vam danas
052 Molim pošaljite do sutra
053 Vide li svi moj ekran
054 Želim nešto dodati
055 S moje strane to je sve
056 Možete li objasniti ponovo
057 Kako se izgovara ova riječ
058 Šta je domaća zadaća
059 Treba mi nešto za glavobolju
060 Da li to uzimati uz hranu
061 Mogu li razgovarati s upraviteljem
062 Možete li me nazvati
063 Nazvat ću te kasnije
064 Wifi ne radi
065 Koja je wifi lozinka
066 Možete li mi pomoći s ovom aplikacijom
067 Pomalo me hvata trema
068 I meni se tako čini
069 Ja to vidim drugačije
070 Kako je prošao vikend
071 Drago mi je što te opet vidim
072 Uskoro se javimo
073 Želiš li doći
074 Rado bih, ali imam obaveze
075 Šta radiš sutra
076 Molim skini cipele
077 Možete li upaliti svjetlo
078 Ja ću oprati suđe
079 Svako jutro perem lice
080 Iz kuće izlazim u osam"""
LANG['sq'] = """001 Mbylle derën, të lutem
002 Çdo ditë dal për shëtitje
003 Lexoj para gjumit
004 Si të shkoi dita
005 Çfarë mendon për këtë qytet
006 Të pëlqen këtu
007 Gëzohem që të shoh
008 Mirëmbrëma
009 Përshëndet familjen tënde
010 Gëzohem që jam këtu
011 Për mua është e re këtu
012 Kam dy vëllezër
013 Jetoj këtu prej një viti
014 A je nga këtu
015 A vjen shpesh këtu
016 Çfarë të solli këtu
017 Fat në provim
018 Shpresoj që gjithçka të shkojë mirë
019 Më falni që ju shqetësoj
020 Bëra një gabim
021 A mund ta hapni dritaren
022 Më lër të mendoj
023 Kënaqësi që u njohëm
024 Ku mund të gjej këpucë
025 A e keni në ngjyrë blu
026 Po kërkoj një dhuratë
027 A mund ta provoj
028 A e keni në ngjyrë tjetër
029 I marr këta të dy
030 A keni një qese
031 A mund ta paketoni si dhuratë
032 A mund të ulemi te dritarja
033 Do të doja supën
034 A është ky pjatë e fortë
035 A mund pa qepë
036 Kam alergji ndaj arrave
037 Nuk mund të ha asgjë me vezë
038 A mund të paguajmë veç e veç
039 A është shërbimi i përfshirë
040 Kur niset treni tjetër
041 Nga cila platformë niset
042 Sa stacione janë
043 Ku është sporteli i regjistrimit
044 E humba lidhjen
045 Dua të regjistrohem
046 A mund të marr një peshqir tjetër
047 A lejohet fotografimi këtu
048 Cila është historia e këtij vendi
049 Ku është pamja më e mirë
050 Do t'ju dërgoj raportin
051 Do t'ju përgjigjem sot
052 Ju lutem, dërgojeni deri nesër
053 A e shohin të gjithë ekranin tim
054 Dua të shtoj diçka
055 Nga ana ime kaq
056 A mund ta shpjegoni përsëri
057 Si thuhet kjo fjalë
058 Cila është detyra e shtëpisë
059 Më duhet diçka për dhimbjen e kokës
060 A merret me ushqim
061 A mund të flas me drejtuesin
062 A mund të më telefononi
063 Do të telefonoj më vonë
064 Wifi nuk funksionon
065 Cili është fjalëkalimi i wifi
066 Më ndihmoni me aplikacionin
067 Po tensionohem pak
068 Edhe mua kështu më duket
069 Unë e shoh ndryshe
070 Si ishte fundjava
071 Gëzohem që të shoh përsëri
072 Të flasim së shpejti
073 A do të vish
074 Do të doja, por kam punë
075 Çfarë bën nesër
076 Hiqi këpucët, të lutem
077 A mund ta ndizni dritën
078 Do t'i laj enët
079 Çdo mëngjes laj fytyrën
080 Largohem nga shtëpia në tetë"""
LANG['mk'] = """001 Те молам, затвори ја вратата
002 Секој ден излегувам на прошетка
003 Читам пред спиење
004 Како ти помина денот
005 Што мислиш за овој град
006 Ти се допаѓа ли овде
007 Мило ми е што те гледам
008 Пријатна вечер
009 Поздрави го своето семејство
010 Мило ми е што сум тука
011 Ова ми е ново
012 Имам двајца браќа
013 Овде живеам веќе една година
014 Дали си од тука
015 Дали често доаѓаш тука
016 Што те донесе тука
017 Среќно на испитот
018 Се надевам дека сѐ ќе помине добро
019 Извини што пречам
020 Направив грешка
021 Би ли го отвориле прозорецот
022 Дај ми да размислам
023 Мило ми е да се запознаеме
024 Каде можам да најдам чевли
025 Го имате ли ова во сина боја
026 Барам подарок
027 Може ли да го пробам
028 Го имате ли во друга боја
029 Ги земам овие два
030 Имате ли кесичка
031 Можете ли да го завиткате како подарок
032 Може ли да седнеме до прозорецот
033 Ќе земам супа
034 Дали е јадењето љуто
035 Може ли без кромид
036 Имам алергија на ореви
037 Не смеам ништо со јајца
038 Можеме ли да платиме одделно
039 Дали услугата е вклучена
040 Кога тргнува следниот воз
041 Од кој перон тргнува
042 Колку станици се
043 Каде е шалтерот за пријавување
044 Ја пропуштив врската
045 Сакам да се пријавам
046 Може ли уште еден пешкир
047 Може ли тука да се фотографира
048 Каква е историјата на ова место
049 Каде е најубавиот поглед
050 Ќе ви го испратам извештајот
051 Ќе ви одговорам денес
052 Ве молам, испратете до утре
053 Дали сите го гледаат мојот екран
054 Сакам нешто да додадам
055 Од моја страна тоа е сѐ
056 Можете ли да објасните повторно
057 Како се изговара овој збор
058 Што е домашната задача
059 Ми треба нешто за главоболка
060 Дали да се зема со храна
061 Може ли да зборувам со раководителот
062 Можете ли да ми се јавите
063 Ќе ти се јавам подоцна
064 Вајфајот не работи
065 Која е вајфај лозинката
066 Можете ли да ми помогнете со апликацијава
067 Малку ме фаќа трема
068 И мене така ми се чини
069 Јас го гледам поинаку
070 Како помина викендот
071 Мило ми е повторно да те видам
072 Наскоро да се чуеме
073 Сакаш ли да дојдеш
074 Со задоволство, но имам обврски
075 Што правиш утре
076 Те молам, соблечи ги чевлите
077 Можете ли да ја запалите светлината
078 Јас ќе ги измијам садовите
079 Секое утро го мијам лицето
080 Од дома заминувам во осум"""
LANG['be'] = """001 Калі ласка, зачыні дзверы
002 Кожны дзень хаджу гуляць
003 Чытаю перад сном
004 Як прайшоў твой дзень
005 Што ты думаеш пра гэты горад
006 Табе тут падабаецца
007 Прыемна цябе бачыць
008 Прыемнага вечара
009 Перадай прывітанне сям'і
010 Мне прыемна быць тут
011 Тут для мяне ўсё новае
012 У мяне два браты
013 Я жыву тут ужо год
014 Ты адсюль
015 Ты часта тут бываеш
016 Што цябе сюды прывяло
017 Поспехаў на экзамене
018 Спадзяюся, усё пройдзе добра
019 Прабачце, што турбую
020 Здарылася памылка
021 Ці не маглі б вы адчыніць акно
022 Дай падумаць
023 Прыемна пазнаёміцца
024 Дзе можна знайсці абутак
025 Ці ёсць гэта ў сінім колеры
026 Шукаю падарунак
027 Ці магу прымерыць
028 Ці ёсць іншы колер
029 Вазьму гэтыя два
030 Ці ёсць пакет
031 Ці можаце запакаваць як падарунак
032 Ці можам сесці каля акна
033 Хачу суп
034 Ці вострая гэтая страва
035 Ці можна без цыбулі
036 У мяне алергія на арэхі
037 Я не магу есці нічога з яйкамі
038 Ці можам плаціць асобна
039 Ці ўключана абслугоўванне
040 Калі адпраўляецца наступны цягнік
041 З якой платформы ён адпраўляецца
042 Колькі прыпынкаў
043 Дзе стойка рэгістрацыі
044 Перасадка прапушчана
045 Хачу зарэгістравацца
046 Ці можна яшчэ адзін ручнік
047 Ці можна тут фатаграфаваць
048 Якая гісторыя гэтага месца
049 Дзе найлепшы від
050 Дашлю вам справаздачу
051 Адкажу вам сёння
052 Дашліце, калі ласка, да заўтра
053 Ці ўсе бачаць мой экран
054 Хачу нешта дадаць
055 З майго боку гэта ўсё
056 Ці можаце растлумачыць яшчэ раз
057 Як вымаўляецца гэта слова
058 Што задана дадому
059 Мне трэба нешта ад галаўнога болю
060 Ці прымаць з ежай
061 Ці можна пагаварыць з кіраўніком
062 Ці можаце мне перазваніць
063 Я пазваню пазней
064 Вайфай не працуе
065 Які пароль ад вайфай
066 Ці можаце дапамагчы з гэтай праграмай
067 Крыху нервуюся
068 Мне таксама так здаецца
069 Я бачу гэта інакш
070 Як прайшлі выхадныя
071 Прыемна зноў цябе бачыць
072 Хутка пагаворым
073 Хочаш прыйсці
074 Было б добра, але ў мяне справы
075 Што ты робіш заўтра
076 Калі ласка, здымі абутак
077 Ці можаце ўключыць святло
078 Я памыю посуд
079 Кожную раніцу мыю твар
080 З дома выходжу ў восем"""
T = build(LANG, A, B)
