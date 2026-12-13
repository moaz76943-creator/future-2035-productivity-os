"""Phrases batch 131 (wave 5, slice 0:80): lt lv et af gl bs sq mk be. Keyed by English; gender-neutral wording; blank = unsure."""
from phrase_columns import anchored
from w5 import build
A, B = 0, 80
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}

LANG, T = anchored(CODES, """
keep in touch=Palaikykime ryšį|Turpināsim sazināties|Hoiame ühendust|Bly in kontak|Mantemos o contacto|Ostanimo u kontaktu|Të mbetemi në kontakt|Да останеме во контакт|Давай заставацца на сувязі
safe travels=Saugios kelionės|Droša ceļojuma|Head reisi|Veilige reis|Boa viaxe|Sretan put|Udhëtim të mbarë|Среќен пат|Шчаслівай дарогі
get home safely=Saugiai parvažiuok namo|Droši nokļūsti mājās|Jõua koju turvaliselt|Kom veilig tuis|Chega a casa san e salvo|Sigurno stigni kući|Arrij shëndoshë në shtëpi|Стигни безбедно дома|Даязджай дадому бяспечна
my pleasure=Man buvo malonu|Ar prieku|Mul on hea meel|My genoeë|É un pracer|Zadovoljstvo je moje|Me kënaqësi|Со задоволство|Мне прыемна
please help yourself=Prašau, vaišinkitės|Lūdzu, ņemiet|Palun võtke|Help jouself asseblief|Sírvase vostede mesmo|Poslužite se|Shërbehuni|Послужете се|Калі ласка, частуйцеся
that makes sense=Tai logiška|Tam ir jēga|See on loogiline|Dit maak sin|Ten sentido|To ima smisla|Ka kuptim|Има смисла|У гэтым ёсць сэнс
by the way=Beje|Starp citu|Muide|Terloops|Por certo|Usput|Meqë ra fjala|Патем|Дарэчы
what a coincidence=Kokia sutaptis|Kāda sakritība|Milline juhus|Wat 'n toeval|Que casualidade|Kakva slučajnost|Çfarë rastësie|Каква случајност|Якое супадзенне
speaking of which=Kalbant apie tai|Runājot par to|Sellest rääkides|Daarvan gepraat|Falando diso|Kad smo već kod toga|Duke folur për këtë|Кога веќе зборуваме за тоа|Калі пра гэта гаворка
take your time=Neskubėk|Neesi steigā|Võta aega|Neem jou tyd|Tómate o teu tempo|Ne žuri|Mos nxito|Не брзај|Не спяшайся
just a second=Vieną sekundę|Vienu sekundi|Üks hetk|Net 'n sekonde|Un segundo|Samo sekund|Një sekondë|Само секунда|Адну секунду
everything was delicious=Viskas buvo skanu|Viss bija garšīgs|Kõik oli maitsev|Alles was heerlik|Todo estaba delicioso|Sve je bilo ukusno|Gjithçka ishte e shijshme|Сѐ беше вкусно|Усё было смачна
it smells amazing=Nuostabiai kvepia|Brīnišķīgi smaržo|See lõhnab imeliselt|Dit ruik wonderlik|Cheira incrible|Divno miriše|Ka aromë të mrekullueshme|Мириса прекрасно|Цудоўна пахне
it fits perfectly=Puikiai tinka|Der lieliski|Sobib suurepäraselt|Dit pas perfek|Queda perfecto|Savršeno pristaje|Përshtatet përsosur|Одлично пристега|Ідэальна падыходзіць
nothing to declare=Nėra ką deklaruoti|Nav ko deklarēt|Deklareerida pole midagi|Niks om te verklaar nie|Nada que declarar|Nemam šta prijaviti|Asgjë për të deklaruar|Немам што да пријавам|Нечага дэкларыраваць
go straight ahead=Eik tiesiai|Ej taisni|Mine otse|Gaan reguit aan|Vai todo recto|Idi pravo|Shko drejt|Оди право|Ідзі прама
watch out=Būk atsargus|Uzmanies|Ole ettevaatlik|Pas op|Coidado|Pazi|Kujdes|Внимавај|Асцярожна
drive safely=Važiuok saugiai|Brauc droši|Sõida ettevaatlikult|Ry veilig|Conduce con coidado|Vozi oprezno|Ngit me kujdes|Вози внимателно|Едзь асцярожна
buckle up, everyone=Visi prisisekite saugos diržus|Visi piesprādzējieties|Kõik panevad turvavöö kinni|Almal maak asseblief vas|Todos póñanse o cinto|Svi vežite pojaseve|Të gjithë lidhni rripat|Сите закопчајте ги појасите|Усе, прышпіліце рамяні
exactly=Būtent|Tieši tā|Täpselt|Presies|Exacto|Tačno|Pikërisht|Токму така|Дакладна
good point=Geras pastebėjimas|Labs novērojums|Hea mõte|Goeie punt|Boa observación|Dobra primjedba|Pikë e mirë|Добра забелешка|Добрая заўвага
I respectfully disagree=Pagarbiai nesutinku|Cieņpilni nepiekrītu|Ma ei nõustu lugupidavalt|Ek verskil met respek|Discrepo respectuosamente|Uz poštovanje se ne slažem|Nuk pajtohem me respekt|Со почит не се согласувам|З павагай не згодны
on the contrary=Priešingai|Gluži otrādi|Vastupidi|Inteendeel|Ao contrario|Naprotiv|Përkundrazi|Напротив|Наадварот
someone is injured=Kažkas sužeistas|Kāds ir ievainots|Keegi on vigastatud|Iemand is beseer|Hai alguén ferido|Neko je povrijeđen|Dikush është i plagosur|Некој е повреден|Хтосьці паранены
is everyone okay=Ar visi gerai|Vai visi ir kārtībā|Kas kõik on korras|Is almal reg|Está todo o mundo ben|Je li svima dobro|A është mirë gjithkush|Дали сите се добро|Ці ўсе ў парадку
watch your step=Žiūrėk po kojomis|Uzmanies, kur kāp|Vaata jalge ette|Pas op waar jy trap|Mira por onde pisas|Pazi kuda hodaš|Shiko ku shkel|Внимавај каде газиш|Глядзі пад ногі
to sum up=Apibendrinant|Kopsavilkumā|Kokkuvõtteks|Om op te som|En resumo|Ukratko|Në përmbledhje|Накратко|Падводзячы вынік
as discussed earlier=Kaip aptarėme anksčiau|Kā jau apspriedām|Nagu varem arutasime|Soos vroeër bespreek|Como comentamos antes|Kako smo ranije razgovarali|Siç diskutuam më parë|Како што разговаравме претходно|Як мы абмяркоўвалі раней
for your information=Jūsų žiniai|Jūsu informācijai|Teadmiseks|Vir jou inligting|Para a súa información|Za vašu informaciju|Për njohjen tuaj|За ваша информација|Для вашага ведама
is attendance mandatory=Ar dalyvavimas privalomas|Vai piedalīšanās ir obligāta|Kas osalemine on kohustuslik|Is bywoning verpligtend|É obrigatoria a asistencia|Je li prisustvo obavezno|A është pjesëmarrja e detyrueshme|Дали присуството е задолжително|Ці абавязковы ўдзел
maybe another time=Galbūt kitą kartą|Varbūt citreiz|Võib-olla mõni teine kord|Miskien 'n ander keer|Quizais outro día|Možda neki drugi put|Ndoshta një herë tjetër|Можеби друг пат|Магчыма, іншым разам
count me in=Skaičiuokite mane|Skaitiet mani klāt|Arvesta mind sisse|Tel my in|Conta comigo|Računajte na mene|Më llogarit edhe mua|Сметај ме|Лічы мяне
no spoilers, please=Be spoilerių, prašau|Lūdzu, bez spoileriem|Ilma spoilerita, palun|Geen verklappers nie, asseblief|Sen spoilers, por favor|Bez spoilera, molim|Pa spoilerë, ju lutem|Без спојлери, те молам|Без спойлераў, калі ласка
my laptop froze=Mano nešiojamasis užstrigo|Mans portatīvais ir iesalis|Mu sülearvuti hangus|My skootrekenaar het vasgesit|O meu portátil bloqueouse|Moj laptop se zamrznuo|Laptopi im u ngrir|Мојот лаптоп се замрзна|Мой ноўтбук завіс
enjoy your vacation=Gerų atostogų|Jauku atvaļinājumu|Nauti puhkust|Geniet jou vakansie|Goza das vacacións|Uživaj na odmoru|Shijo pushimet|Уживај на одмор|Атрымлівай асалоду ад адпачынку
you deserve it=Tu to nusipelnei|Tu to esi pelnījis|Sa väärid seda|Jy verdien dit|Mereces iso|To si zaslužio|E meriton|Го заслужуваш тоа|Ты гэтага заслугоўваеш
welcome home=Sveikas sugrįžęs|Laipni lūdzam mājās|Tere tulemast koju|Welkom tuis|Benvido á casa|Dobro došao kući|Mirë se u ktheve|Добредојде дома|Сардэчна запрашаем дадому
believe in yourself=Tikėk savimi|Tici sev|Usu endasse|Glo in jouself|Cre en ti|Vjeruj u sebe|Beso te vetja|Верувај во себе|Веры ў сябе
practice makes perfect=Pratyba daro meistrą|Vingrinājums dara meistaru|Harjutamine teeb meistriks|Oefening maak meester|A práctica fai a perfección|Vježba čini majstora|Praktika e bën të përsosur|Вежбата прави мајстор|Практыка вядзе да майстэрства
hang in there=Laikykis|Turies|Pea vastu|Hou vol|Aguanta|Izdrži|Mbahu|Издржи|Трымайся
never stop learning=Niekada nenustok mokytis|Nekad nepārstāj mācīties|Ära kunagi lõpeta õppimist|Hou nooit op leer nie|Nunca deixes de aprender|Nikad ne prestaj učiti|Mos reshto kurrë së mësuari|Никогаш не престанувај да учиш|Ніколі не пераставай вучыцца
keep pushing forward=Eik pirmyn|Virzies uz priekšu|Liigu edasi|Hou aan vorentoe beweeg|Segue adiante|Idi naprijed|Vazhdo përpara|Продолжи напред|Рухайся наперад
first of all=Visų pirma|Vispirms|Esiteks|Eerstens|Antes de nada|Prije svega|Para së gjithash|Најпрво|Перш за ўсё
for example=Pavyzdžiui|Piemēram|Näiteks|Byvoorbeeld|Por exemplo|Na primjer|Për shembull|На пример|Напрыклад
as a result=Todėl|Rezultātā|Selle tulemusena|Gevolglik|Como resultado|Kao rezultat|Si rezultat|Како резултат|У выніку
actually=Iš tikrųjų|Patiesībā|Tegelikult|Eintlik|En realidade|Zapravo|Në fakt|Всушност|Насамрэч
basically=Iš esmės|Būtībā|Põhimõtteliselt|Basies|Basicamente|U osnovi|Në thelb|Во основа|У прынцыпе
in other words=Kitaip tariant|Citiem vārdiem|Teisisõnu|Met ander woorde|Noutras palabras|Drugim riječima|Me fjalë të tjera|Со други зборови|Іншымі словамі
after all=Galų gale|Galu galā|Lõppude lõpuks|Ná alles|Despois de todo|Na kraju krajeva|Në fund të fundit|На крајот на краиштата|У рэшце рэшт
anyway=Šiaip ar taip|Jebkurā gadījumā|Igatahes|In elk geval|En todo caso|U svakom slučaju|Sido që të jetë|Во секој случај|У любым выпадку
furthermore=Be to|Turklāt|Lisaks|Verder|Ademais|Osim toga|Për më tepër|Освен тоа|Акрамя таго
however=Tačiau|Tomēr|Siiski|Maar|Porén|Međutim|Megjithatë|Сепак|Аднак
for instance=Pavyzdžiui|Piemēram|Näiteks|Byvoorbeeld|Por exemplo|Na primjer|Për shembull|На пример|Напрыклад
therefore=Todėl|Tāpēc|Seetõttu|Daarom|Polo tanto|Stoga|Prandaj|Затоа|Таму
meanwhile=Tuo tarpu|Tikmēr|Vahepeal|Intussen|Mentres tanto|U međuvremenu|Ndërkohë|Во меѓувреме|Тым часам
in fact=Iš tikrųjų|Faktiski|Tegelikult|Trouens|De feito|Zapravo|Në të vërtetë|Всушност|Фактычна
above all=Visų pirma svarbiausia|Pirmkārt un galvenokārt|Eelkõige|Bowenal|Sobre todo|Prije svega|Mbi të gjitha|Над сѐ|Перш за ўсё
to be clear=Kad būtų aišku|Lai būtu skaidrs|Et oleks selge|Om duidelik te wees|Para que quede claro|Da bude jasno|Për të qenë të qartë|За да биде јасно|Каб было ясна
in conclusion=Apibendrinant|Noslēgumā|Kokkuvõttes|Ten slotte|En conclusión|Zaključno|Në përfundim|На крај|У заключэнне
how are you doing=Kaip sekasi|Kā tev iet|Kuidas läheb|Hoe gaan dit|Como estás|Kako si|Si je|Како си|Як справы
how is it going=Kaip einasi|Kā tev iet|Kuidas läheb|Hoe gaan dit|Como vai todo|Kako ide|Si po shkon|Како оди|Як ідзе
how have you been=Kaip tau sekėsi|Kā tev klājās|Kuidas sul on läinud|Hoe het dit gegaan|Como che foi|Kako ti je bilo|Si ke qenë|Како ти беше|Як у цябе справы
have a great weekend=Gero savaitgalio|Jauku nedēļas nogali|Ilusat nädalavahetust|Lekker naweek|Bo fin de semana|Ugodan vikend|Fundjavë të këndshme|Убав викенд|Добрага тыдня
talk to you later=Pakalbėsime vėliau|Parunāsim vēlāk|Räägime hiljem|Gesels later|Falamos despois|Čujemo se kasnije|Flasim më vonë|Ќе се слушнеме подоцна|Пагаворым пазней
where do you live=Kur gyveni|Kur tu dzīvo|Kus sa elad|Waar woon jy|Onde vives|Gdje živiš|Ku jeton|Каде живееш|Дзе ты жывеш
I speak a little English=Šiek tiek kalbu angliškai|Nedaudz runāju angliski|Räägin veidi inglise keelt|Ek praat 'n bietjie Engels|Falo un pouco de inglés|Pričam malo engleski|Flas pak anglisht|Зборувам малку англиски|Крыху размаўляю па-ангельску
pleased to meet you=Malonu susipažinti|Prieks iepazīties|Meeldiv tutvuda|Aangename kennis|Encantou coñecerte|Drago mi je|Më vjen mirë që u njohëm|Драго ми е|Прыемна пазнаёміцца
are you new here=Ar čia naujas|Vai te esi jauns|Kas oled siin uus|Is jy nuut hier|Es novo por aquí|Jesi li ovdje nov|A je i ri këtu|Дали си нов овде|Ці ты тут новы
no problem at all=Jokių problemų|Nekādu problēmu|Pole probleemi|Geen probleem nie|Ningún problema|Nema problema|Pa problem|Нема проблем|Няма праблем
could you repeat that, please=Ar gali pakartoti|Vai vari atkārtot|Kas ütled seda uuesti|Kan jy dit herhaal asseblief|Podes repetilo, por favor|Možeš li ponoviti|A mund ta përsërisësh|Можеш ли да повториш|Ці можаш паўтарыць
do not worry about it=Nesijaudink dėl to|Neuztraucies par to|Ära selle pärast muretse|Moenie daaroor bekommer nie|Non te preocupes por iso|Ne brini zbog toga|Mos u shqetëso për këtë|Не грижи се за тоа|Не хвалюйся пра гэта
do not mention it=Nėra už ką|Nav par ko|Pole tänu väärt|Geen dank|Non hai de que|Nema na čemu|S'ka përse|Нема на што|Няма за што
thanks for the suggestion=Ačiū už pasiūlymą|Paldies par ieteikumu|Aitäh soovituse eest|Dankie vir die voorstel|Grazas pola suxestión|Hvala na prijedlogu|Faleminderit për sugjerimin|Благодарам за предлогот|Дзякуй за прапанову
I am so sorry=Labai atsiprašau|Ļoti atvainojos|Mul on väga kahju|Ek is baie jammer|Síntoo moitísimo|Jako mi je žao|Më vjen shumë keq|Многу ми е жал|Мне вельмі шкада
it was my mistake=Tai buvo mano klaida|Tā bija mana kļūda|See oli minu viga|Dit was my fout|Foi un erro meu|To je bila moja greška|Ishte gabimi im|Тоа беше моја грешка|Гэта была мая памылка
sorry to keep you waiting=Atsiprašau, kad laukėte|Atvainojos, ka lika gaidīt|Vabandust, et ootama pidid|Jammer dat jy moes wag|Perdón pola espera|Izvini što si čekao|Më vjen keq që pritët|Извини што чекаше|Прабач, што давялося чакаць
any plans for the weekend=Kokie planai savaitgaliui|Kādi plāni nedēļas nogalei|Mis plaanid nädalavahetuseks on|Enige planne vir die naweek|Tes plans para o fin de semana|Imaš li planove za vikend|A ke plane për fundjavën|Имаш ли планови за викендот|Ці ёсць планы на выходныя
nothing much, just working=Nieko ypatingo, tik dirbu|Nekas īpašs, tikai strādāju|Pole midagi erilist, töötan|Nie veel nie, net besig|Nada especial, só traballando|Ništa posebno, samo radim|Asgjë e veçantë, vetëm punoj|Ништо посебно, само работам|Нічога асаблівага, проста працую
tell me more=Papasakok daugiau|Pastāsti vairāk|Räägi rohkem|Vertel my meer|Cóntame máis|Reci mi više|Më trego më shumë|Кажи ми повеќе|Раскажы больш
what a small world=Koks mažas pasaulis|Cik maza ir pasaule|Kui väike on maailm|Wat 'n klein wêreld|Que pequeno é o mundo|Kako je svijet mali|Sa i vogël është bota|Колку е мал светот|Які маленькі свет
""", build, A, B)

# Local overrides include deliberately empty fields.
HINTS = {
    'first of all': 'أولًا وقبل كل شيء',
    'for example': 'على سبيل المثال',
    'furthermore': 'علاوة على ذلك',
    'however': 'مع ذلك',
    'therefore': 'لذلك',
    'meanwhile': 'في هذه الأثناء',
}
