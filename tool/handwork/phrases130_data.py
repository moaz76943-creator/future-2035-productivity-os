"""Phrases batch 130 (wave 6, slice 320:345): ar lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 320, 345
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['ar'] = """001 يرجى تأكيد حضورك
002 هذا لا يناسبني
003 كم مرة تعمل الحافلات
004 هل يمكنك مراجعة مسودتي
005 سأحدّث الجدول
006 يرجى مشاركة المستند مع الفريق
007 دعني أراجع التقويم
008 سأعود إليك قريبا
009 لنبدأ بجدول الأعمال
010 سأدوّن الملاحظات اليوم
011 شكرا للجميع على الانضمام
012 لنسمع أفكار الجميع
013 لنحدد موعد الاجتماع القادم
014 هل يمكنك إعادة السؤال
015 في رأيي هذه فكرة جيدة
016 لدي مشاعر متباينة تجاهها
017 هذا أمر يعود إلى الذوق
018 هذا بالضبط ما أفكر فيه
019 أعتقد أنه ينبغي أن ننتظر
020 هذا سؤال جيد
021 سنكون ممتنين لمساعدتكم
022 يرجى قبول اعتذارنا الصادق
023 نأسف على أي إزعاج
024 أخبرنا إن احتجت إلى شيء آخر
025 أفهم وجهة نظرك"""
LANG['lt'] = """001 Maloniai patvirtinkite dalyvavimą
002 Man tai netinka
003 Kaip dažnai važiuoja autobusai
004 Ar gali peržiūrėti mano juodraštį
005 Atnaujinsiu tvarkaraštį
006 Prašau pasidalyti dokumentu su komanda
007 Leisk patikrinti kalendorių
008 Netrukus jums atsakysiu
009 Pradėkime nuo darbotvarkės
010 Šiandien rašysiu pastabas
011 Ačiū visiems, kad prisijungėte
012 Išklausykime visų idėjas
013 Suplanuokime kitą susitikimą
014 Ar galėtumėte pakartoti klausimą
015 Mano nuomone, tai gera mintis
016 Turiu prieštaringų jausmų dėl to
017 Tai skonio reikalas
018 Būtent taip ir manau
019 Manau, turėtume palaukti
020 Geras klausimas
021 Būtume dėkingi už jūsų pagalbą
022 Prašome priimti nuoširdų atsiprašymą
023 Apgailestaujame dėl nepatogumų
024 Praneškite, jei dar ko nors reikės
025 Suprantu, ką turi omenyje"""
LANG['lv'] = """001 Lūdzu, apstipriniet dalību
002 Tas man neder
003 Cik bieži kursē autobusi
004 Vai vari pārskatīt manu melnrakstu
005 Atjaunināšu grafiku
006 Lūdzu, kopīgojiet dokumentu ar komandu
007 Ļauj pārbaudīt kalendāru
008 Drīz jums atbildēšu
009 Sāksim ar darba kārtību
010 Šodien veikšu piezīmes
011 Paldies visiem, ka pievienojāties
012 Uzklausīsim visu idejas
013 Ieplānosim nākamo sanāksmi
014 Vai varētu atkārtot jautājumu
015 Pēc manām domām, tā ir laba ideja
016 Man par to ir pretrunīgas izjūtas
017 Tā ir gaumes lieta
018 Tieši tā es domāju
019 Domāju, ka mums jāgaida
020 Tas ir labs jautājums
021 Būtu pateicīgi par jūsu palīdzību
022 Lūdzu, pieņemiet mūsu sirsnīgu atvainošanos
023 Atvainojamies par sagādātajām neērtībām
024 Dodiet ziņu, ja vajag vēl ko
025 Saprotu, ko tu domā"""
LANG['et'] = """001 Palun kinnitage oma osalemine
002 See ei sobi mulle
003 Kui tihti bussid sõidavad
004 Kas vaatad mu mustandi üle
005 Uuendan ajakava
006 Palun jagage dokumenti meeskonnaga
007 Lase mul kalendrit vaadata
008 Vastan teile peagi
009 Alustame päevakorrast
010 Teen täna märkmeid
011 Aitäh kõigile osalemast
012 Kuulame kõigi ideid
013 Planeerime järgmise kohtumise
014 Kas kordaksite küsimust
015 Minu arvates on see hea mõte
016 Mul on selle suhtes segased tunded
017 See on maitse asi
018 Täpselt nii ma arvan
019 Arvan, et peaksime ootama
020 See on hea küsimus
021 Oleksime abi eest tänulikud
022 Palun võtke vastu meie siiras vabandus
023 Vabandame tekitatud ebamugavuse pärast
024 Anna teada, kui vajad veel midagi
025 Saan aru, mida sa mõtled"""
LANG['af'] = """001 Bevestig asseblief jou bywoning
002 Dit pas my nie
003 Hoe gereeld ry die busse
004 Kan jy my konsep hersien
005 Ek sal die skedule bywerk
006 Deel asseblief die dokument met die span
007 Laat ek my kalender nagaan
008 Ek sal gou terugkom by jou
009 Kom ons begin met die agenda
010 Ek sal vandag notas neem
011 Dankie almal dat julle aangesluit het
012 Kom ons hoor almal se idees
013 Kom ons skeduleer die volgende vergadering
014 Kan jy die vraag herhaal
015 Volgens my is dit 'n goeie idee
016 Ek het gemengde gevoelens daaroor
017 Dit is 'n kwessie van smaak
018 Dit is presies wat ek dink
019 Ek dink ons moet wag
020 Dit is 'n goeie vraag
021 Ons sal dankbaar wees vir jou hulp
022 Aanvaar asseblief ons opregte verskoning
023 Ons is jammer vir enige ongerief
024 Sê vir ons as jy enigiets anders nodig het
025 Ek verstaan jou standpunt"""
LANG['gl'] = """001 Confirme a súa asistencia, por favor
002 Non me convén
003 Cada canto pasan os autobuses
004 Podes revisar o meu borrador
005 Actualizarei o calendario
006 Comparte o documento co equipo, por favor
007 Déixame mirar o calendario
008 Respondereille en breve
009 Comecemos pola orde do día
010 Hoxe tomarei notas
011 Grazas a todos por unirvos
012 Escoitemos as ideas de todos
013 Fixemos a próxima reunión
014 Podería repetir a pregunta
015 Na miña opinión é unha boa idea
016 Teño sentimentos encontrados niso
017 É cuestión de gustos
018 Iso é exactamente o que penso
019 Penso que deberiamos esperar
020 É unha boa pregunta
021 Agradeceriamos a súa axuda
022 Acepte as nosas sinceras desculpas
023 Lamentamos as molestias causadas
024 Avísenos se precisa algo máis
025 Entendo o teu punto de vista"""
LANG['bs'] = """001 Molimo potvrdite svoje prisustvo
002 To mi ne odgovara
003 Koliko često voze autobusi
004 Možeš li pregledati moju skicu
005 Ažurirat ću raspored
006 Molim podijelite dokument s timom
007 Da provjerim kalendar
008 Uskoro ću vam se javiti
009 Počnimo s dnevnim redom
010 Danas ću bilježiti
011 Hvala svima na pridruživanju
012 Čujmo ideje svih
013 Zakažimo sljedeći sastanak
014 Možete li ponoviti pitanje
015 Po mom mišljenju, to je dobra ideja
016 Imam pomiješane osjećaje o tome
017 To je stvar ukusa
018 Upravo to i ja mislim
019 Mislim da bismo trebali sačekati
020 To je dobro pitanje
021 Bili bismo zahvalni na vašoj pomoći
022 Molimo prihvatite naše iskrene isprike
023 Žao nam je zbog neugodnosti
024 Javite nam ako vam treba još nešto
025 Razumijem na šta misliš"""
LANG['sq'] = """001 Ju lutem, konfirmoni praninë tuaj
002 Nuk më përshtatet
003 Sa shpesh kalojnë autobusët
004 A mund ta shqyrtosh draftin tim
005 Do ta përditësoj orarin
006 Ju lutem, ndajeni dokumentin me ekipin
007 Më lër të shoh kalendarin
008 Do t'ju përgjigjem së shpejti
009 Të fillojmë me axhendën
010 Sot do të mbaj shënime
011 Faleminderit të gjithëve që u bashkuat
012 Të dëgjojmë idetë e të gjithëve
013 Të caktojmë takimin tjetër
014 A mund ta përsërisni pyetjen
015 Sipas mendimit tim, është ide e mirë
016 Kam ndjenja të përziera për këtë
017 Është çështje shijeje
018 Pikërisht kështu mendoj
019 Mendoj se duhet të presim
020 Është pyetje e mirë
021 Do të ishim mirënjohës për ndihmën tuaj
022 Ju lutem, pranoni falje të sinqerta
023 Na vjen keq për shqetësimin e shkaktuar
024 Na thoni nëse keni nevojë për diçka tjetër
025 E kuptoj çfarë do të thuash"""
LANG['mk'] = """001 Ве молам, потврдете го присуството
002 Не ми одговара
003 Колку често возат автобусите
004 Можеш ли да го прегледаш нацртот
005 Ќе го ажурирам распоредот
006 Ве молам, споделете го документот со тимот
007 Дозволи да го проверам календарот
008 Наскоро ќе ви одговорам
009 Да почнеме со дневниот ред
010 Денес ќе водам белешки
011 Благодарам на сите што се придружија
012 Да ги слушнеме идеите на сите
013 Да закажеме следен состанок
014 Можете ли да го повторите прашањето
015 Според мене, тоа е добра идеја
016 Имам мешани чувства за тоа
017 Тоа е работа на вкус
018 Токму тоа и јас го мислам
019 Мислам дека треба да почекаме
020 Тоа е добро прашање
021 Би ви биле благодарни за помошта
022 Ве молам, прифатете ги нашите искрени извинувања
023 Жалиме за предизвиканата непријатност
024 Кажете ни ако ви треба нешто друго
025 Разбирам што мислиш"""
LANG['be'] = """001 Калі ласка, пацвердзіце ўдзел
002 Мне гэта не падыходзіць
003 Як часта ходзяць аўтобусы
004 Ці можаш праглядзець мой чарнавік
005 Абнаўлю расклад
006 Калі ласка, падзяліцеся дакументам з камандай
007 Дай я праверу каляндар
008 Хутка вам адкажу
009 Пачнем з парадку дня
010 Сёння буду весці нататкі
011 Дзякуй усім за далучэнне
012 Паслухаем ідэі ўсіх
013 Прызначым наступную сустрэчу
014 Ці можаце паўтарыць пытанне
015 На мой погляд, гэта добрая ідэя
016 У мяне супярэчлівыя пачуцці
017 Гэта справа густу
018 Менавіта так я і думаю
019 Думаю, нам варта пачакаць
020 Гэта добрае пытанне
021 Мы былі б удзячныя за вашу дапамогу
022 Калі ласка, прыміце нашы шчырыя прабачэнні
023 Шкадуем за нязручнасці
024 Скажыце нам, калі патрэбна яшчэ нешта
025 Разумею, што ты маеш на ўвазе"""
T = build(LANG, A, B)
