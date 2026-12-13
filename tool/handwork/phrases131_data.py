"""Phrases batch 131 (wave 5, slice 0:80): lt lv et af gl bs sq mk be. Keyed by English; gender-neutral wording; blank = unsure."""
from phrase_columns import anchored
from w5 import build
A, B = 0, 80
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}

LANG, T = anchored(CODES, """
keep in touch=Palaikykime ryšį|Turpināsim sazināties|Hoiame ühendust|Bly in kontak|Sigamos en contacto|Ostanimo u kontaktu|Të mbajmë lidhje|Да останеме во контакт|Будзем на сувязі
safe travels=Saugios kelionės|Drošu ceļu|Head reisi|Veilige reis|Boa viaxe|Sretan put|Udhëtim të mbarë|Среќен пат|Шчаслівай дарогі
get home safely=Saugiai parvažiuok namo|Lai tev drošs mājupceļš|Jõua koju turvaliselt|Kom veilig tuis|Que chegues ben á casa|Sretno se vrati kući|Mbërrifsh shëndoshë e mirë në shtëpi|Стигни безбедно дома|Шчасліва дабрацца дадому
my pleasure=Man buvo malonu|Ar prieku|Hea meelega|My genoeë|É un pracer|Zadovoljstvo je moje|Me kënaqësi|Со задоволство|З задавальненнем
please help yourself=Prašau, vaišinkitės|Lūdzu, ņemiet|Palun võtke|Help jouself asseblief|Sírvase ao seu gusto|Poslužite se|Shërbehuni|Послужете се|Калі ласка, частуйцеся
that makes sense=Tai logiška|Tam ir jēga|See on loogiline|Dit maak sin|Ten sentido|To ima smisla|Ka kuptim|Има смисла|У гэтым ёсць сэнс
by the way=Beje|Starp citu|Muide|Terloops|Por certo|Usput|Meqë ra fjala|Патем|Дарэчы
what a coincidence=Koks sutapimas|Kāda sakritība|Milline juhus|Wat 'n toeval|Que casualidade|Kakva slučajnost|Çfarë rastësie|Каква случајност|Якое супадзенне
speaking of which=Kalbant apie tai|Runājot par to|Sellest rääkides|Daarvan gepraat|Falando diso|Kad smo već kod toga|Duke folur për këtë|Кога веќе зборуваме за тоа|Дарэчы пра гэта
take your time=Neskubėk|Nesteidzies|Võta aega|Neem jou tyd|Tómate o teu tempo|Ne žuri|Mos nxito|Не брзај|Не спяшайся
just a second=Vieną sekundę|Vienu sekundi|Üks hetk|Net 'n sekonde|Un segundo|Samo sekund|Një sekondë|Само секунда|Адну секунду
everything was delicious=Viskas buvo skanu|Viss bija ļoti garšīgs|Kõik oli maitsev|Alles was heerlik|Todo estaba delicioso|Sve je bilo ukusno|Gjithçka ishte e shijshme|Сè беше вкусно|Усё было смачна
it smells amazing=Nuostabiai kvepia|Brīnišķīgi smaržo|See lõhnab imeliselt|Dit ruik wonderlik|Que ben cheira|Divno miriše|Ka aromë të mrekullueshme|Мириса прекрасно|Цудоўна пахне
it fits perfectly=Puikiai tinka|Der lieliski|Sobib suurepäraselt|Dit pas perfek|Queda perfecto|Savršeno pristaje|Më rri për mrekulli|Совршено ми стои|Ідэальна падыходзіць
nothing to declare=Nėra ką deklaruoti|Nav ko deklarēt|Deklareerida pole midagi|Niks om te verklaar nie|Nada que declarar|Nemam šta prijaviti|Asgjë për të deklaruar|Немам што да пријавам|Мне няма чаго дэклараваць
go straight ahead=Eik tiesiai|Ej taisni|Mine otse|Gaan reguit aan|Vai todo recto|Idi pravo|Shko drejt|Оди право|Ідзі прама
watch out=Atsargiai|Uzmanies|Ole ettevaatlik|Pas op|Coidado|Pazi|Kujdes|Внимавај|Асцярожна
drive safely=Važiuok saugiai|Brauc droši|Sõida ettevaatlikult|Ry veilig|Conduce con coidado|Vozi oprezno|Drejto makinën me kujdes|Вози внимателно|Едзь асцярожна
buckle up, everyone=Visi prisisekite saugos diržus|Visi piesprādzējieties|Kinnitage kõik turvavööd|Maak almal julle veiligheidsgordels vas|Poñede todos o cinto de seguridade|Svi vežite pojaseve|Lidhni të gjithë rripat e sigurimit|Сите закопчајте ги појасите|Усе, прышпіліце рамяні
exactly=Būtent|Tieši tā|Täpselt|Presies|Exacto|Tačno|Pikërisht|Токму така|Дакладна
good point=Geras pastebėjimas|Labs novērojums|Hea tähelepanek|Goeie punt|Boa observación|Dobra primjedba|Vërejtje me vend|Добра забелешка|Добрая заўвага
I respectfully disagree=Leisiu sau nesutikti|Atļaušos nepiekrist|Jään lugupidamisega eriarvamusele|Met alle respek verskil ek van jou|Discrepo respectuosamente|Uz dužno poštovanje ne slažem se|Me gjithë respektin nuk jam dakord|Со сета почит не се согласувам|Дазвольце з вамі не пагадзіцца
on the contrary=Priešingai|Gluži otrādi|Vastupidi|Inteendeel|Ao contrario|Naprotiv|Përkundrazi|Напротив|Наадварот
someone is injured=Kažkas sužeistas|Kāds ir ievainots|Keegi on vigastatud|Iemand is beseer|Hai alguén ferido|Neko je povrijeđen|Dikush është i plagosur|Некој е повреден|Хтосьці паранены
is everyone okay=Ar visiems viskas gerai|Vai visiem viss kārtībā|Kas kõigiga on kõik korras|Gaan dit goed met almal|Está todo o mundo ben|Je li svima dobro|A janë të gjithë mirë|Дали сите се добро|Ці ўсе ў парадку
watch your step=Žiūrėk po kojomis|Uzmanies, kur kāp|Vaata jalge ette|Pas op waar jy trap|Mira por onde pisas|Pazi kuda hodaš|Shiko ku shkel|Внимавај каде газиш|Глядзі пад ногі
to sum up=Apibendrinant|Kopsavilkumā|Kokkuvõtteks|Om op te som|En resumo|Ukratko|Në përmbledhje|Накратко|Падводзячы вынік
as discussed earlier=Kaip aptarėme anksčiau|Kā jau apspriedām|Nagu varem arutasime|Soos vroeër bespreek|Como comentamos antes|Kako smo ranije razgovarali|Siç diskutuam më parë|Како што разговаравме претходно|Як мы абмяркоўвалі раней
for your information=Jūsų žiniai|Jūsu informācijai|Teadmiseks|Vir jou inligting|Para a súa información|Za vašu informaciju|Për dijeninë tuaj|За ваша информација|Для вашага ведама
is attendance mandatory=Ar dalyvavimas privalomas|Vai piedalīšanās ir obligāta|Kas osalemine on kohustuslik|Is bywoning verpligtend|É obrigatoria a asistencia|Je li prisustvo obavezno|A është pjesëmarrja e detyrueshme|Дали присуството е задолжително|Ці абавязковы ўдзел
maybe another time=Galbūt kitą kartą|Varbūt citreiz|Võib-olla mõni teine kord|Miskien 'n ander keer|Quizais outro día|Možda neki drugi put|Ndoshta një herë tjetër|Можеби друг пат|Магчыма, іншым разам
count me in=Aš irgi prisidedu|Es arī piedalos|Ma löön ka kaasa|Tel my in|Conta comigo|I ja sam za|Më llogarit edhe mua|И јас сум за|Я з вамі
no spoilers, please=Be spoilerių, prašau|Lūdzu, bez spoileriem|Ilma spoilerita, palun|Moenie die storie verklap nie, asseblief|Sen spoilers, por favor|Bez spoilera, molim|Pa spoilerë, ju lutem|Без спојлери, те молам|Без спойлераў, калі ласка
my laptop froze=Mano nešiojamasis kompiuteris užstrigo|Mans klēpjdators uzkārās|Mu sülearvuti hangus|My skootrekenaar het gevries|O meu portátil bloqueouse|Laptop mi se zamrznuo|Më ka ngecur laptopi|Мојот лаптоп се замрзна|Мой ноўтбук завіс
enjoy your vacation=Gerų atostogų|Jauku atvaļinājumu|Nauti puhkust|Geniet jou vakansie|Goza das vacacións|Uživaj na odmoru|Shijo pushimet|Уживај во одморот|Атрымлівай асалоду ад адпачынку
you deserve it=Tu to nusipelnei|Tev tas pienākas|Sa väärid seda|Jy verdien dit|Merécelo|Zaslužuješ to|E meriton|Го заслужуваш тоа|Ты гэтага заслугоўваеш
welcome home=Smagu vėl matyti tave namie|Laipni lūdzam mājās|Tere tulemast koju|Welkom tuis|Que ben que xa estás na casa|Lijepo je što si opet kod kuće|Mirë se u ktheve në shtëpi|Добредојде дома|З вяртаннем дадому
believe in yourself=Tikėk savimi|Tici sev|Usu endasse|Glo in jouself|Cre en ti|Vjeruj u sebe|Beso te vetja|Верувај во себе|Вер у сябе
practice makes perfect=Meistriškumas ateina su praktika|Vingrinoties kļūst par meistaru|Harjutamine teeb meistriks|Oefening maak meester|A práctica fai o mestre|Vježba čini majstora|Me ushtrime bëhesh mjeshtër|Вежбата прави мајстор|Практыка вядзе да майстэрства
hang in there=Laikykis|Turies|Pea vastu|Hou vol|Ánimo|Izdrži|Mbahu|Издржи|Трымайся
never stop learning=Niekada nenustok mokytis|Nekad nepārstāj mācīties|Ära kunagi lõpeta õppimist|Moet nooit ophou leer nie|Nunca deixes de aprender|Nikad ne prestaj učiti|Mos reshto kurrë së mësuari|Никогаш не престанувај да учиш|Ніколі не пераставай вучыцца
keep pushing forward=Eik pirmyn|Virzies uz priekšu|Liigu edasi|Hou aan vorentoe beweeg|Segue adiante|Idi naprijed|Vazhdo përpara|Продолжи напред|Рухайся наперад
first of all=Visų pirma|Vispirms|Esiteks|Eerstens|Antes de nada|Prije svega|Para së gjithash|Најпрво|Перш за ўсё
for example=Pavyzdžiui|Piemēram|Näiteks|Byvoorbeeld|Por exemplo|Na primjer|Për shembull|На пример|Напрыклад
as a result=Todėl|Rezultātā|Selle tulemusena|Gevolglik|Como resultado|Kao rezultat|Si rezultat|Како резултат|У выніку
actually=Iš tikrųjų|Patiesībā|Tegelikult|Eintlik|En realidade|Zapravo|Në fakt|Всушност|Насамрэч
basically=Iš esmės|Būtībā|Põhimõtteliselt|Basies|Basicamente|U osnovi|Në thelb|Во основа|У прынцыпе
in other words=Kitaip tariant|Citiem vārdiem|Teisisõnu|Met ander woorde|Noutras palabras|Drugim riječima|Me fjalë të tjera|Со други зборови|Іншымі словамі
after all=Galų gale|Galu galā|Lõppude lõpuks|Per slot van rekening|Despois de todo|Na kraju krajeva|Në fund të fundit|На крајот на краиштата|У рэшце рэшт
anyway=Šiaip ar taip|Jebkurā gadījumā|Igatahes|In elk geval|En todo caso|U svakom slučaju|Sido që të jetë|Во секој случај|У любым выпадку
furthermore=Be to|Turklāt|Lisaks|Verder|Ademais|Osim toga|Për më tepër|Освен тоа|Акрамя таго
however=Tačiau|Tomēr|Siiski|Egter|Porén|Međutim|Megjithatë|Сепак|Аднак
for instance=Pavyzdžiui|Piemēram|Näiteks|Byvoorbeeld|Por exemplo|Na primjer|Për shembull|На пример|Напрыклад
therefore=Todėl|Tāpēc|Seetõttu|Daarom|Polo tanto|Stoga|Prandaj|Затоа|Таму
meanwhile=Tuo tarpu|Tikmēr|Vahepeal|Intussen|Mentres tanto|U međuvremenu|Ndërkohë|Во меѓувреме|Тым часам
in fact=Iš tikrųjų|Faktiski|Tegelikult|Trouens|De feito|Zapravo|Në të vërtetë|Всушност|Фактычна
above all=Svarbiausia|Pirmkārt un galvenokārt|Eelkõige|Bowenal|Sobre todo|Prije svega|Mbi të gjitha|Пред сè|Перш за ўсё
to be clear=Kad būtų aišku|Lai būtu skaidrs|Et oleks selge|Om duidelik te wees|Para que quede claro|Da bude jasno|Për të qenë të qartë|За да биде јасно|Каб было ясна
in conclusion=Apibendrinant|Noslēgumā|Kokkuvõttes|Ten slotte|En conclusión|Zaključno|Në përfundim|На крај|У заключэнне
how are you doing=Kaip sekasi|Kā tev iet|Kuidas sul läheb|Hoe gaan dit met jou|Como estás|Kako si|Si je|Како си|Як справы
how is it going=Kaip einasi|Kā sokas|Kuidas läheb|Hoe gaan dit|Como vai todo|Kako ide|Si po shkon|Како оди|Як ідуць справы
how have you been=Kaip sekėsi pastaruoju metu|Kā tev pēdējā laikā klājas|Kuidas sul on läinud|Hoe gaan dit die afgelope tyd met jou|Como che vai ultimamente|Kako si u posljednje vrijeme|Si ke qenë|Како си во последно време|Як у цябе справы апошнім часам
have a great weekend=Gero savaitgalio|Jauku nedēļas nogali|Ilusat nädalavahetust|Lekker naweek|Boa fin de semana|Ugodan vikend|Fundjavë të këndshme|Убав викенд|Добрых выходных
talk to you later=Pakalbėsime vėliau|Parunāsim vēlāk|Räägime hiljem|Ons gesels later|Falamos despois|Čujemo se kasnije|Flasim më vonë|Ќе се слушнеме подоцна|Пагаворым пазней
where do you live=Kur gyveni|Kur tu dzīvo|Kus sa elad|Waar woon jy|Onde vives|Gdje živiš|Ku jeton|Каде живееш|Дзе ты жывеш
I speak a little English=Šiek tiek kalbu angliškai|Nedaudz runāju angliski|Räägin veidi inglise keelt|Ek praat 'n bietjie Engels|Falo un pouco de inglés|Govorim malo engleski|Flas pak anglisht|Зборувам малку англиски|Крыху размаўляю па-ангельску
pleased to meet you=Malonu susipažinti|Prieks iepazīties|Meeldiv tutvuda|Aangename kennis|Encántame coñecerte|Drago mi je što smo se upoznali|Më vjen mirë që u njohëm|Драго ми е|Прыемна пазнаёміцца
are you new here=Ar neseniai čia atvykai|Vai tu šeit esi nesen|Kas oled siin uus|Is jy nuut hier|Levas pouco tempo aquí|Jesi li odnedavno ovdje|A ke ardhur së fundmi këtu|Од неодамна си тука|Ты тут нядаўна
no problem at all=Jokių problemų|Nekādu problēmu|Pole probleemi|Geen probleem nie|Ningún problema|Nema problema|Pa problem|Нема проблем|Няма праблем
could you repeat that, please=Ar galėtum tai pakartoti|Vai vari atkārtot|Kas saaksid seda palun korrata|Kan jy dit asseblief herhaal|Podes repetilo, por favor|Možeš li ponoviti|A mund ta përsërisësh|Можеш ли да повториш|Ці можаш паўтарыць
do not worry about it=Nesijaudink dėl to|Neuztraucies par to|Ära selle pärast muretse|Moenie jou daaroor bekommer nie|Non te preocupes por iso|Ne brini zbog toga|Mos u shqetëso për këtë|Не грижи се за тоа|Не хвалюйся пра гэта
do not mention it=Nėra už ką|Nav par ko|Pole tänu väärt|Geen dank|Non hai de que|Nema na čemu|S'ka përse|Нема на што|Няма за што
thanks for the suggestion=Ačiū už pasiūlymą|Paldies par ieteikumu|Aitäh soovituse eest|Dankie vir die voorstel|Grazas pola suxestión|Hvala na prijedlogu|Faleminderit për sugjerimin|Благодарам за предлогот|Дзякуй за прапанову
I am so sorry=Labai atsiprašau|Ļoti atvainojos|Mul on väga kahju|Ek is baie jammer|Síntoo moitísimo|Jako mi je žao|Më vjen shumë keq|Многу ми е жал|Мне вельмі шкада
it was my mistake=Tai buvo mano klaida|Tā bija mana kļūda|See oli minu viga|Dit was my fout|Foi un erro meu|To je bila moja greška|Ishte gabimi im|Тоа беше моја грешка|Гэта была мая памылка
sorry to keep you waiting=Atsiprašau, kad teko palaukti|Atvainojos, ka liku jums gaidīt|Vabandust, et ootama pidid|Jammer dat jy moes wag|Perdón pola espera|Izvini zbog čekanja|Më falni që ju lashë të prisnit|Извини што чекаше|Прабач, што давялося чакаць
any plans for the weekend=Kokie planai savaitgaliui|Kādi plāni nedēļas nogalei|Mis plaanid nädalavahetuseks on|Enige planne vir die naweek|Tes plans para o fin de semana|Imaš li planove za vikend|A ke plane për fundjavën|Имаш ли планови за викендот|Ці ёсць планы на выходныя
nothing much, just working=Nieko ypatingo, tik dirbu|Nekas īpašs, tikai strādāju|Pole midagi erilist, töötan|Nie veel nie, ek werk net|Nada especial, só traballando|Ništa posebno, samo radim|Asgjë e veçantë, vetëm punoj|Ништо посебно, само работам|Нічога асаблівага, проста працую
tell me more=Papasakok daugiau|Pastāsti vairāk|Räägi rohkem|Vertel my meer|Cóntame máis|Reci mi više|Më trego më shumë|Кажи ми повеќе|Раскажы больш
what a small world=Koks mažas pasaulis|Cik maza ir pasaule|Kui väike on maailm|Wat 'n klein wêreld|Que pequeno é o mundo|Kako je svijet mali|Sa e vogël është bota|Колку е мал светот|Які маленькі свет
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
