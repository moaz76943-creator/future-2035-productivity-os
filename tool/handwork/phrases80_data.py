"""Phrases batch 80 (wave 5, slice 394:474): ro hu fi el bg da. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 394, 474
CODES = ['ro', 'hu', 'fi', 'el', 'bg', 'da']
SCRIPT = {'ro': 'Latn', 'hu': 'Latn', 'fi': 'Latn', 'el': 'Grek', 'bg': 'Cyrl', 'da': 'Latn'}
LANG = {}
LANG['ro'] = """001 Cardul meu de cameră nu funcționează
002 Aveți camere libere
003 Cât costă o cameră pe noapte
004 Pot primi încă un card de cameră
005 Ați putea face curat în cameră, vă rog
006 Pot cere o ieșire mai târzie
007 Cât este chiria lunară
008 Pe cine contactez pentru reparații
009 Clădirea are lift
010 Este un cartier liniștit
011 La ce etaj este apartamentul
012 Scuzați-mă, cum ajung la
013 Virați la stânga la semafor
014 Mă puteți lăsa aici
015 Virați la dreapta la colțul următor
016 Este chiar vizavi de parc
017 Pot merge pe jos de aici
018 Mergeți înainte până vedeți podul
019 Un bilet pentru centru, vă rog
020 Câte stații sunt până la gară
021 Autobuzul acesta merge la aeroport
022 Unde pot cumpăra un card de metrou
023 La ce oră ajunge următorul tren
024 Unde găsesc un cărucior de cumpărături
025 Mă antrenez pentru un maraton
026 Mașina este automată sau manuală
027 Încetinește, urmează un limitator de viteză
028 Unde este cea mai apropiată benzinărie
029 Ține ochii pe drum
030 Locul de parcare este inclus
031 Ce părere ai despre asta
032 Am unele îndoieli în privința asta
033 Este un punct foarte just
034 Sunt de acord cu tine
035 Are foarte mult sens
036 Din păcate nu sunt de acord
037 Eu văd lucrurile puțin diferit
038 Să ne uităm la ambele părți
039 Care sunt locurile de văzut aici
040 La ce oră se deschide muzeul
041 Ne puteți face o fotografie
042 Cât costă intrarea
043 Unde este centrul de informare turistică
044 Există reducere pentru studenți
045 Unde este cea mai apropiată zonă de odihnă
046 Este sigur să te plimbi prin zona asta
047 Vizităm timp de trei zile
048 Mi-a plăcut mult să vizitez acest oraș
049 Unde este cea mai apropiată secție de poliție
050 Aveți o trusă de prim ajutor
051 Trebuie să merg la medic
052 Am febră și tuse
053 Luați de două ori pe zi după mese
054 Trebuie să vă odihniți mult
055 Am nevoie de rețetă pentru asta
056 Cât de des trebuie să iau acest medicament
057 Aș dori să fac o programare
058 De cât timp aveți aceste simptome
059 Azi lucrez de acasă
060 Ați putea să mă actualizați
061 Am nevoie de o zi liberă
062 Care este prioritatea noastră azi
063 Lucrez la raport
064 Trimiteți-mi versiunea finală, vă rog
065 Cine conduce acest proiect
066 Vă mulțumesc pentru munca depusă
067 Spuneți-mi câte ceva despre dumneavoastră
068 De ce doriți să lucrați aici
069 Am cinci ani de experiență
070 Aveți întrebări pentru noi
071 De ce ați părăsit ultimul loc de muncă
072 Când voi primi un răspuns
073 Pot începe luna viitoare
074 Să programăm o ședință de urmărire
075 Voi trimite în curând notițele ședinței
076 Să ne uităm la cifre
077 După cum vedeți în acest grafic
078 Să încheiem ședința
079 Vă mulțumesc pentru contribuția valoroasă
080 Cred că ați greșit numărul"""
LANG['hu'] = """001 A kulcskártyám nem működik
002 Vannak szabad szobák
003 Mennyibe kerül egy szoba egy éjszakára
004 Kaphatok még egy kulcskártyát
005 Kérem, takarítsa ki a szobát
006 Kérhetek késői kijelentkezést
007 Mennyi a havi bérleti díj
008 Kit hívjak karbantartásért
009 Van lift az épületben
010 Csendes környék ez
011 Hányadik emeleten van a lakás
012 Elnézést, hogyan jutok el ide
013 A lámpánál forduljon balra
014 Itt letenne engem
015 A következő sarkon forduljon jobbra
016 Közvetlenül a park átellenében van
017 Elmehetek innen gyalog
018 Menjen tovább, amíg meg nem látja a hidat
019 Egy jegyet kérek a belvárosba
020 Hány megálló van az állomásig
021 Ez a busz megy a repülőtérre
022 Hol vehetek metrókártyát
023 Mikor érkezik a következő vonat
024 Hol kaphatok bevásárlókocsit
025 Maratonra edzek
026 Automata vagy manuális az autó
027 Lassíts, itt fekvőrendőr van
028 Hol van a legközelebbi benzinkút
029 Figyelj az útra
030 A parkolóhely benne van az árban
031 Mit gondolsz erről
032 Vannak kétségeim ezzel kapcsolatban
033 Ez nagyon jogos felvetés
034 Ebben egyetértek veled
035 Ennek sok értelme van
036 Sajnos nem értek egyet
037 Én kicsit másképp látom
038 Nézzük meg mindkét oldalt
039 Mik a látnivalók itt
040 Mikor nyit a múzeum
041 Lefényképezne minket
042 Mennyi a belépő
043 Hol van a turisztikai információs központ
044 Van diákkedvezmény
045 Hol van a legközelebbi pihenőhely
046 Biztonságos itt sétálni
047 Három napig látogatjuk a várost
048 Nagyon élveztem ennek a városnak a megtekintését
049 Hol van a legközelebbi rendőrség
050 Van elsősegély-doboz
051 Orvoshoz kell mennem
052 Lázas vagyok és köhögök
053 Naponta kétszer vegye be étkezés után
054 Sokat kell pihennie
055 Kell ehhez recept
056 Milyen gyakran kell szednem ezt a gyógyszert
057 Szeretnék időpontot foglalni
058 Mióta vannak ezek a tünetei
059 Ma otthonról dolgozom
060 Tudna tájékoztatni az állásról
061 Szükségem van egy szabadnapra
062 Mi ma a legfontosabb dolgunk
063 A jelentésen dolgozom
064 Kérem, küldje el a végleges változatot
065 Ki vezeti ezt a projektet
066 Köszönöm a kemény munkáját
067 Mesélne egy kicsit magáról
068 Miért szeretne itt dolgozni
069 Öt év tapasztalatom van
070 Van kérdése hozzánk
071 Miért hagyta ott az utolsó munkahelyét
072 Mikor kapok választ
073 Jövő hónapban el tudok kezdeni
074 Egyeztessünk egy követő megbeszélést
075 Hamarosan elküldöm a megbeszélés jegyzeteit
076 Nézzük meg a számokat
077 Ahogy ezen az ábrán látható
078 Fejezzük be a megbeszélést
079 Köszönöm az értékes hozzászólását
080 Azt hiszem, rossz számot hívott"""
LANG['fi'] = """001 Avainkorttini ei toimi
002 Onko teillä vapaita huoneita
003 Paljonko huone maksaa yöltä
004 Voinko saada toisen avainkortin
005 Voisitteko siivota huoneen
006 Voinko pyytää myöhäisen uloskirjautumisen
007 Paljonko kuukausivuokra on
008 Keneen otan yhteyttä huoltoasioissa
009 Onko rakennuksessa hissi
010 Onko se rauhallinen alue
011 Missä kerroksessa asunto on
012 Anteeksi, miten pääsen paikkaan
013 Käänny vasemmalle liikennevaloissa
014 Voitko jättää minut tähän
015 Käänny oikealle seuraavassa kulmassa
016 Se on aivan puiston vastapäätä
017 Voinko kävellä sinne täältä
018 Jatka, kunnes näet sillan
019 Yksi lippu keskustaan, kiitos
020 Montako pysäkkiä asemalle
021 Meneekö tämä bussi lentokentälle
022 Mistä voin ostaa metrokortin
023 Mihin aikaan seuraava juna saapuu
024 Mistä saan ostoskärryn
025 Harjoittelen maratonia varten
026 Onko auto automaatti vai manuaali
027 Hidasta, edessä on töyssy
028 Missä on lähin huoltoasema
029 Pidä katse tiellä
030 Kuuluuko pysäköintipaikka hintaan
031 Mitä mieltä olet tästä
032 Minulla on tästä joitakin epäilyksiä
033 Tuo on erittäin oikeutettu huomio
034 Olen kanssasi samaa mieltä
035 Tuo on hyvin järkevää
036 Valitettavasti olen eri mieltä
037 Minä näen asian hieman toisin
038 Katsotaan molemmat puolet
039 Mitkä ovat täällä nähtävyydet
040 Mihin aikaan museo avautuu
041 Voisitko ottaa meistä kuvan
042 Paljonko sisäänpääsy maksaa
043 Missä on matkailuneuvonta
044 Onko opiskelijoille alennusta
045 Missä on lähin levähdysalue
046 Onko täällä turvallista kävellä
047 Vierailemme kolme päivää
048 Pidin todella tämän kaupungin näkemisestä
049 Missä on lähin poliisiasema
050 Onko teillä ensiapulaukku
051 Minun täytyy mennä lääkäriin
052 Minulla on kuumetta ja yskää
053 Ota kaksi kertaa päivässä aterioiden jälkeen
054 Sinun täytyy levätä paljon
055 Tarvitsenko tähän reseptin
056 Kuinka usein minun pitää ottaa tätä lääkettä
057 Haluaisin varata ajan
058 Kuinka kauan oireita on ollut
059 Työskentelen tänään kotoa
060 Voisitko kertoa tilanteen
061 Tarvitsen vapaapäivän
062 Mikä on tänään tärkein tehtävämme
063 Työstän raporttia
064 Lähetä minulle lopullinen versio
065 Kuka johtaa tätä hanketta
066 Kiitos kovasta työstä
067 Kerro vähän itsestäsi
068 Miksi haluat työskennellä täällä
069 Minulla on viiden vuoden kokemus
070 Onko sinulla kysymyksiä meille
071 Miksi lähdit edellisestä työpaikasta
072 Milloin kuulen teistä
073 Voin aloittaa ensi kuussa
074 Sovitaan seurantatapaaminen
075 Lähetän kokousmuistiinpanot pian
076 Katsotaan lukuja
077 Kuten tässä kaaviossa näkyy
078 Päätetään kokous
079 Kiitos arvokkaasta panoksestasi
080 Luulen, että soitit väärään numeroon"""
LANG['el'] = """001 Η κάρτα του δωματίου μου δεν λειτουργεί
002 Έχετε ελεύθερα δωμάτια
003 Πόσο κοστίζει ένα δωμάτιο τη βραδιά
004 Μπορώ να έχω μια επιπλέον κάρτα δωματίου
005 Θα μπορούσατε να καθαρίσετε το δωμάτιο παρακαλώ
006 Μπορώ να ζητήσω αργότερη αναχώρηση
007 Πόσο είναι το μηνιαίο ενοίκιο
008 Ποιον να καλέσω για συντήρηση
009 Το κτίριο έχει ασανσέρ
010 Είναι σε ήσυχη γειτονιά
011 Σε ποιον όροφο είναι το διαμέρισμα
012 Συγγνώμη, πώς πάω στο
013 Στρίψτε αριστερά στο φανάρι
014 Μπορείτε να με αφήσετε εδώ
015 Στρίψτε δεξιά στην επόμενη γωνία
016 Είναι ακριβώς απέναντι από το πάρκο
017 Μπορώ να πάω με τα πόδια από εδώ
018 Συνεχίστε μέχρι να δείτε τη γέφυρα
019 Ένα εισιτήριο για το κέντρο παρακαλώ
020 Πόσες στάσεις είναι μέχρι τον σταθμό
021 Πηγαίνει αυτό το λεωφορείο στο αεροδρόμιο
022 Πού μπορώ να αγοράσω κάρτα μετρό
023 Τι ώρα φτάνει το επόμενο τρένο
024 Πού θα βρω ένα καρότσι αγορών
025 Προπονούμαι για έναν μαραθώνιο
026 Είναι αυτόματο ή χειροκίνητο το αυτοκίνητο
027 Πήγαινε πιο αργά, υπάρχει σαμαράκι
028 Πού είναι το κοντινότερο βενζινάδικο
029 Κράτα τα μάτια σου στο δρόμο
030 Περιλαμβάνεται θέση στάθμευσης
031 Τι γνώμη έχεις γι' αυτό
032 Έχω κάποιες αμφιβολίες γι' αυτό
033 Είναι πολύ δίκαιο σημείο
034 Συμφωνώ μαζί σου σε αυτό
035 Βγάζει πολύ νόημα
036 Δυστυχώς διαφωνώ
037 Εγώ το βλέπω λίγο διαφορετικά
038 Ας δούμε και τις δύο πλευρές
039 Ποια είναι τα αξιοθέατα εδώ
040 Τι ώρα ανοίγει το μουσείο
041 Θα μπορούσατε να μας βγάλετε μια φωτογραφία
042 Πόσο κοστίζει η είσοδος
043 Πού είναι το τουριστικό γραφείο πληροφοριών
044 Υπάρχει έκπτωση για φοιτητές
045 Πού είναι η κοντινότερη στάση ανάπαυσης
046 Είναι ασφαλές να περπατάς εδώ
047 Επισκεπτόμαστε για τρεις μέρες
048 Μου άρεσε πολύ που επισκέφτηκα αυτή την πόλη
049 Πού είναι το κοντινότερο αστυνομικό τμήμα
050 Έχετε κουτί πρώτων βοηθειών
051 Πρέπει να δω έναν γιατρό
052 Έχω πυρετό και βήχα
053 Πάρτε το δύο φορές τη μέρα μετά το φαγητό
054 Πρέπει να ξεκουραστείτε πολύ
055 Χρειάζομαι συνταγή για αυτό
056 Πόσο συχνά πρέπει να παίρνω αυτό το φάρμακο
057 Θα ήθελα να κλείσω ραντεβού
058 Πόσο καιρό έχετε αυτά τα συμπτώματα
059 Σήμερα εργάζομαι από το σπίτι
060 Θα μπορούσατε να με ενημερώσετε
061 Χρειάζομαι μια μέρα άδεια
062 Ποια είναι η προτεραιότητά μας σήμερα
063 Δουλεύω πάνω στην αναφορά
064 Στείλτε μου την τελική έκδοση παρακαλώ
065 Ποιος είναι υπεύθυνος για αυτό το έργο
066 Ευχαριστώ για τη σκληρή δουλειά σας
067 Πείτε μου λίγα λόγια για εσάς
068 Γιατί θέλετε να δουλέψετε εδώ
069 Έχω πέντε χρόνια εμπειρία
070 Έχετε ερωτήσεις για εμάς
071 Γιατί φύγατε από την προηγούμενη δουλειά σας
072 Πότε θα έχω νέα σας
073 Μπορώ να ξεκινήσω τον επόμενο μήνα
074 Ας κανονίσουμε μια συνάντηση παρακολούθησης
075 Θα στείλω σύντομα τα πρακτικά της συνάντησης
076 Ας δούμε τους αριθμούς
077 Όπως βλέπετε σε αυτό το διάγραμμα
078 Ας ολοκληρώσουμε τη συνάντηση
079 Ευχαριστώ για την πολύτιμη συμβολή σας
080 Νομίζω ότι έχετε λάθος αριθμό"""
LANG['bg'] = """001 Ключ-картата ми не работи
002 Имате ли свободни стаи
003 Колко струва стая за нощувка
004 Мога ли да получа още една ключ-карта
005 Бихте ли почистили стаята, моля
006 Мога ли да поискам късно освобождаване
007 Колко е месечният наем
008 При кого да се обадя за поддръжка
009 Сградата има ли асансьор
010 Спокоен квартал ли е
011 На кой етаж е апартаментът
012 Извинете, как да стигна до
013 Завийте наляво на светофара
014 Можете ли да ме оставите тук
015 Завийте надясно на следващия ъгъл
016 Точно срещу парка е
017 Мога ли да отида пеша оттук
018 Вървете, докато видите моста
019 Един билет до центъра, моля
020 Колко спирки има до гарата
021 Този автобус отива ли до летището
022 Къде мога да купя карта за метрото
023 В колко часа пристига следващият влак
024 Къде мога да взема количка за пазаруване
025 Подготвям се за маратон
026 Колата автоматична или ръчна е
027 Намали, има легнал полицай
028 Къде е най-близката бензиностанция
029 Гледай пътя
030 Включено ли е паркомясто
031 Какво мислиш за това
032 Имам някои съмнения по въпроса
033 Това е много справедлива забележка
034 В това съм на твоя страна
035 Има много смисъл
036 Уви, имам различно мнение
037 Аз го виждам малко по-различно
038 Нека погледнем и двете страни
039 Кои са задължителните места тук
040 В колко часа отваря музеят
041 Бихте ли ни снимали
042 Колко струва входът
043 Къде е туристическият информационен център
044 Има ли отстъпка за студенти
045 Къде е най-близката зона за почивка
046 Безопасно ли е да се разхождаме тук
047 Посещаваме за три дни
048 Много ми хареса да посетя този град
049 Къде е най-близкото полицейско управление
050 Имате ли аптечка
051 Трябва да отида на лекар
052 Имам температура и кашлица
053 Приемайте два пъти дневно след хранене
054 Трябва да си почивате много
055 Трябва ли ми рецепта за това
056 Колко често да приемам това лекарство
057 Искам да запиша час
058 От кога имате тези симптоми
059 Днес работя от вкъщи
060 Бихте ли ме информирали за напредъка
061 Имам нужда от почивен ден
062 Какъв е днешният ни приоритет
063 Работя върху доклада
064 Изпратете ми окончателната версия, моля
065 Кой ръководи този проект
066 Благодаря за усилената работа
067 Разкажете ми малко за себе си
068 Защо искате да работите тук
069 Имам пет години опит
070 Имате ли въпроси към нас
071 Защо напуснахте последната си работа
072 Кога ще получа отговор
073 Мога да започна следващия месец
074 Нека насрочим среща за последващи действия
075 Скоро ще изпратя бележките от срещата
076 Нека погледнем цифрите
077 Както виждате на тази диаграма
078 Нека приключим срещата
079 Благодаря за ценния ви принос
080 Мисля, че сте набрали грешен номер"""
LANG['da'] = """001 Mit nøglekort virker ikke
002 Har I ledige værelser
003 Hvad koster et værelse pr. nat
004 Kan jeg få et ekstra nøglekort
005 Kan I gøre værelset rent, tak
006 Kan jeg bede om sen udtjekning
007 Hvad er den månedlige husleje
008 Hvem kontakter jeg ved vedligeholdelse
009 Har bygningen en elevator
010 Er det et roligt kvarter
011 Hvilken etage ligger lejligheden på
012 Undskyld, hvordan kommer jeg til
013 Drej til venstre ved lyskrydset
014 Kan du sætte mig af her
015 Drej til højre ved næste hjørne
016 Det ligger lige overfor parken
017 Kan jeg gå derhen herfra
018 Fortsæt, til du ser broen
019 En billet til centrum, tak
020 Hvor mange stop er der til stationen
021 Kører denne bus til lufthavnen
022 Hvor kan jeg købe et metrokort
023 Hvornår ankommer det næste tog
024 Hvor kan jeg få en indkøbsvogn
025 Jeg træner til et maraton
026 Er det en automatisk eller manuel bil
027 Sæt farten ned, der er en fartbump
028 Hvor er den nærmeste tankstation
029 Hold øjnene på vejen
030 Er en parkeringsplads inkluderet
031 Hvad synes du om det her
032 Jeg har mine tvivl om det
033 Det er et meget rimeligt synspunkt
034 Det er jeg enig med dig i
035 Det giver rigtig god mening
036 Jeg er desværre uenig
037 Jeg ser det lidt anderledes
038 Lad os se på begge sider
039 Hvilke steder er et must her
040 Hvornår åbner museet
041 Kan du tage et billede af os
042 Hvad koster det at komme ind
043 Hvor er turistinformationen
044 Er der rabat til studerende
045 Hvor er den nærmeste rasteplads
046 Er det sikkert at gå rundt her
047 Vi besøger byen i tre dage
048 Jeg nød virkelig at besøge denne by
049 Hvor er den nærmeste politistation
050 Har I en førstehjælpskasse
051 Jeg har brug for at se en læge
052 Jeg har feber og hoste
053 Tag det to gange dagligt efter måltider
054 Du skal hvile dig meget
055 Har jeg brug for en recept til det her
056 Hvor ofte skal jeg tage denne medicin
057 Jeg vil gerne bestille en tid
058 Hvor længe har du haft disse symptomer
059 Jeg arbejder hjemmefra i dag
060 Kan du give mig en opdatering
061 Jeg har brug for en fridag
062 Hvad er vores højeste prioritet i dag
063 Jeg arbejder på rapporten
064 Send mig den endelige version, tak
065 Hvem leder dette projekt
066 Tak for dit hårde arbejde
067 Fortæl mig lidt om dig selv
068 Hvorfor vil du arbejde her
069 Jeg har fem års erfaring
070 Har du spørgsmål til os
071 Hvorfor forlod du dit seneste job
072 Hvornår hører jeg fra jer
073 Jeg kan starte næste måned
074 Lad os planlægge et opfølgningsmøde
075 Jeg sender mødenotaterne snart
076 Lad os se på tallene
077 Som du kan se i dette diagram
078 Lad os afslutte mødet
079 Tak for dit værdifulde bidrag
080 Jeg tror, du har ringet til det forkerte nummer"""
T = build(LANG, A, B)
