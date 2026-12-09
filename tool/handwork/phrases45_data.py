"""Phrases batch 45 (wave 5, slice 0:74): ro hu fi el bg da. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 0, 74
CODES = ['ro', 'hu', 'fi', 'el', 'bg', 'da']
SCRIPT = {'ro': 'Latn', 'hu': 'Latn', 'fi': 'Latn', 'el': 'Grek', 'bg': 'Cyrl', 'da': 'Latn'}
LANG = {}
LANG['ro'] = """001 Ține legătura
002 Drum bun
003 Ajungi cu bine acasă
004 Cu plăcere
005 Servește-te, te rog
006 Are sens
007 Apropo
008 Ce coincidență
009 Apropo de asta
010 Fără grabă
011 Un moment
012 Totul a fost delicios
013 Miroase minunat
014 Se potrivește perfect
015 Nimic de declarat
016 Mergi drept înainte
017 Ai grijă
018 Condu cu grijă
019 Toți să își pună centura
020 Exact
021 Bună observație
022 Cu respect, am altă părere
023 Dimpotrivă
024 Cineva este rănit
025 Sunt toți bine
026 Ai grijă pe unde calci
027 Pe scurt
028 Cum am discutat mai devreme
029 Pentru informarea ta
030 Este obligatorie prezența
031 Poate altă dată
032 Contează pe mine
033 Fără spoilere, te rog
034 Laptopul meu s-a blocat
035 Vacanță plăcută
036 Meriți asta
037 Bun venit acasă
038 Crede în tine
039 Exercițiul face măiestria
040 Rezistă
041 Nu înceta niciodată să înveți
042 Continuă să mergi înainte
043 Ca rezultat
044 De fapt
045 În esență
046 Cu alte cuvinte
047 Până la urmă
048 Oricum
049 De exemplu
050 În realitate
051 Mai ales
052 Ca să fie clar
053 În concluzie
054 Ce mai faci
055 Cum merge
056 Cum ți-a mers
057 Un weekend plăcut
058 Vorbim mai târziu
059 Unde locuiești
060 Vorbesc puțin engleză
061 Îmi pare bine să te cunosc
062 Este prima ta vizită aici
063 Nicio problemă
064 Poți repeta, te rog
065 Nu-ți face griji
066 Cu plăcere, nu e nimic
067 Mulțumesc pentru sugestie
068 Îmi cer scuze
069 A fost greșeala mea
070 Scuze pentru așteptare
071 Ai planuri pentru weekend
072 Nu prea multe, doar lucrez
073 Spune-mi mai multe
074 Ce mică e lumea"""
LANG['hu'] = """001 Tartsuk a kapcsolatot
002 Jó utat
003 Érj haza épségben
004 Szívesen
005 Kérlek, szolgáld ki magad
006 Van értelme
007 Mellesleg
008 Micsoda véletlen
009 Ha már szóba került
010 Nyugodtan, nem sietünk
011 Egy pillanat
012 Minden finom volt
013 Csodálatos illata van
014 Tökéletesen áll
015 Nincs elvámolnivalóm
016 Menj egyenesen
017 Vigyázz
018 Vezess óvatosan
019 Mindenki csatolja be az övét
020 Pontosan
021 Jó észrevétel
022 Tisztelettel nem értek egyet
023 Épp ellenkezőleg
024 Valaki megsérült
025 Mindenki jól van
026 Vigyázz a lépteidre
027 Összefoglalva
028 Ahogy korábban megbeszéltük
029 Tájékoztatásul
030 Kötelező a részvétel
031 Talán máskor
032 Számíthattok rám
033 Kérlek, ne áruld el a végét
034 Lefagyott a laptopom
035 Kellemes nyaralást
036 Megérdemled
037 Isten hozott itthon
038 Higgy magadban
039 A gyakorlat teszi a mestert
040 Tarts ki
041 Soha ne hagyd abba a tanulást
042 Haladj tovább előre
043 Ennek eredményeként
044 Valójában
045 Alapvetően
046 Más szavakkal
047 Végül is
048 Mindenesetre
049 Például
050 Tényleg
051 Mindenekelőtt
052 Hogy világos legyen
053 Összegzésként
054 Hogy vagy
055 Hogy megy
056 Hogy telt az időd mostanában
057 Kellemes hétvégét
058 Később beszélünk
059 Hol laksz
060 Beszélek egy kicsit angolul
061 Örülök, hogy megismerlek
062 Először jársz itt
063 Egyáltalán nem probléma
064 Meg tudnád ismételni
065 Ne aggódj emiatt
066 Szóra sem érdemes
067 Köszönöm a javaslatot
068 Nagyon sajnálom
069 Az én hibám volt
070 Elnézést a várakozásért
071 Vannak terveid a hétvégére
072 Nincs sok, csak dolgozom
073 Mesélj többet
074 Milyen kicsi a világ"""
LANG['fi'] = """001 Pidetään yhteyttä
002 Hyvää matkaa
003 Pääse turvallisesti kotiin
004 Ole hyvä
005 Ota ihmeessä
006 Siinä on järkeä
007 Muuten
008 Mikä sattuma
009 Siitä puheen ollen
010 Älä kiirehdi
011 Hetkinen
012 Kaikki oli herkullista
013 Tuoksuu ihanalta
014 Sopii täydellisesti
015 Ei ilmoitettavaa
016 Mene suoraan eteenpäin
017 Varo
018 Aja varovasti
019 Kaikki kiinnittäkää turvavyöt
020 Juuri niin
021 Hyvä pointti
022 Olen kunnioittavasti eri mieltä
023 Päinvastoin
024 Joku on loukkaantunut
025 Onko kaikilla kaikki hyvin
026 Varo askeleitasi
027 Yhteenvetona
028 Kuten aiemmin sovittiin
029 Tiedoksesi
030 Onko osallistuminen pakollista
031 Ehkä toisella kertaa
032 Lasketaan minut mukaan
033 Ei juonipaljastuksia, kiitos
034 Kannettavani jäätyi
035 Hyvää lomaa
036 Ansaitset sen
037 Tervetuloa kotiin
038 Usko itseesi
039 Harjoitus tekee mestarin
040 Jaksa vielä
041 Älä koskaan lopeta oppimista
042 Jatka eteenpäin
043 Tämän seurauksena
044 Itse asiassa
045 Pohjimmiltaan
046 Toisin sanoen
047 Lopulta
048 Joka tapauksessa
049 Esimerkiksi
050 Todellisuudessa
051 Ennen kaikkea
052 Selvyyden vuoksi
053 Lopuksi
054 Mitä kuuluu
055 Miten menee
056 Miten sinulla on mennyt
057 Hyvää viikonloppua
058 Jutellaan myöhemmin
059 Missä asut
060 Puhun vähän englantia
061 Hauska tutustua
062 Oletko ensimmäistä kertaa täällä
063 Ei mitään ongelmaa
064 Voitko toistaa sen
065 Älä huolehdi siitä
066 Ei kestä
067 Kiitos ehdotuksesta
068 Olen todella pahoillani
069 Se oli minun virheeni
070 Anteeksi odotus
071 Onko sinulla suunnitelmia viikonlopulle
072 Ei paljon, vain töitä
073 Kerro lisää
074 Kuinka pieni maailma"""
LANG['el'] = """001 Κρατάμε επαφή
002 Καλό ταξίδι
003 Φτάσε σπίτι με ασφάλεια
004 Παρακαλώ
005 Σερβιρίσου, παρακαλώ
006 Βγάζει νόημα
007 Παρεμπιπτόντως
008 Τι σύμπτωση
009 Μιλώντας γι' αυτό
010 Πάρε τον χρόνο σου
011 Μισό λεπτό
012 Όλα ήταν νόστιμα
013 Μυρίζει υπέροχα
014 Ταιριάζει τέλεια
015 Δεν έχω τίποτα να δηλώσω
016 Πήγαινε ευθεία
017 Πρόσεχε
018 Οδήγα προσεκτικά
019 Όλοι δέστε τις ζώνες σας
020 Ακριβώς
021 Καλή παρατήρηση
022 Με σεβασμό έχω διαφορετική άποψη
023 Το αντίθετο
024 Κάποιος είναι τραυματισμένος
025 Είναι όλοι καλά
026 Πρόσεχε τα βήματά σου
027 Συνοπτικά
028 Όπως συζητήσαμε νωρίτερα
029 Για ενημέρωσή σου
030 Είναι υποχρεωτική η παρουσία
031 Ίσως κάποια άλλη φορά
032 Υπολόγισέ με
033 Χωρίς σπόιλερ, παρακαλώ
034 Το λάπτοπ μου κόλλησε
035 Καλές διακοπές
036 Το αξίζεις
037 Καλώς ήρθες σπίτι
038 Πίστεψε στον εαυτό σου
039 Η εξάσκηση φέρνει την τελειότητα
040 Κάνε υπομονή
041 Μη σταματάς ποτέ να μαθαίνεις
042 Συνέχισε προς τα εμπρός
043 Ως αποτέλεσμα
044 Στην πραγματικότητα
045 Βασικά
046 Με άλλα λόγια
047 Εξάλλου
048 Εν πάση περιπτώσει
049 Για παράδειγμα
050 Πράγματι
051 Πάνω απ' όλα
052 Για να είμαστε σαφείς
053 Συμπερασματικά
054 Τι κάνεις
055 Πώς πάει
056 Πώς είσαι τον τελευταίο καιρό
057 Καλό Σαββατοκύριακο
058 Τα λέμε αργότερα
059 Πού μένεις
060 Μιλάω λίγο αγγλικά
061 Χάρηκα για τη γνωριμία
062 Είναι η πρώτη σου φορά εδώ
063 Κανένα πρόβλημα
064 Μπορείς να το επαναλάβεις
065 Μην ανησυχείς γι' αυτό
066 Τίποτα
067 Ευχαριστώ για την πρόταση
068 Λυπάμαι πραγματικά
069 Το λάθος ήταν δικό μου
070 Συγγνώμη για την αναμονή
071 Έχεις σχέδια για το Σαββατοκύριακο
072 Τίποτα ιδιαίτερο, απλώς δουλεύω
073 Πες μου περισσότερα
074 Μικρός ο κόσμος"""
LANG['bg'] = """001 Дръж връзка
002 Приятно пътуване
003 Стигни безопасно до вкъщи
004 Моля
005 Заповядай, сервирай се
006 Има смисъл
007 Между другото
008 Каква случайност
009 Като стана дума
010 Не бързай
011 Един момент
012 Всичко беше вкусно
013 Мирише чудесно
014 Подхожда идеално
015 Нямам нищо за деклариране
016 Върви направо
017 Внимавай
018 Карай внимателно
019 Всички да закопчаят коланите
020 Точно така
021 Добра забележка
022 С уважение имам друго мнение
023 Напротив
024 Някой е ранен
025 Всички добре ли са
026 Внимавай къде стъпваш
027 Накратко
028 Както обсъдихме по-рано
029 За твоя информация
030 Присъствието задължително ли е
031 Може би друг път
032 Разчитай на мен
033 Без спойлери, моля
034 Лаптопът ми забави
035 Приятна почивка
036 Заслужаваш го
037 Радвам се да си отново у дома
038 Вярвай в себе си
039 Упражнението прави майстора
040 Дръж се
041 Никога не спирай да учиш
042 Продължавай напред
043 В резултат
044 Всъщност
045 По принцип
046 С други думи
047 В крайна сметка
048 Както и да е
049 Например
050 В действителност
051 Най-вече
052 За да е ясно
053 В заключение
054 Как си
055 Как върви
056 Как си напоследък
057 Приятен уикенд
058 Ще поговорим по-късно
059 Къде живееш
060 Говоря малко английски
061 Приятно ми е да се запознаем
062 За първи път ли си тук
063 Никакъв проблем
064 Можеш ли да повториш
065 Не се тревожи за това
066 Няма за какво
067 Благодаря за предложението
068 Много съжалявам
069 Грешката беше моя
070 Извинявай за чакането
071 Имаш ли планове за уикенда
072 Нищо особено, просто работя
073 Разкажи ми повече
074 Колко е малък светът"""
LANG['da'] = """001 Hold kontakten
002 God rejse
003 Kom godt hjem
004 Det var så lidt
005 Tag endelig for dig
006 Det giver mening
007 Forresten
008 Sikke et tilfælde
009 Apropos
010 Tag dig god tid
011 Et øjeblik
012 Alt var lækkert
013 Det dufter dejligt
014 Det passer perfekt
015 Intet at fortolde
016 Gå ligeud
017 Pas på
018 Kør forsigtigt
019 Alle skal spænde sikkerhedsbæltet
020 Præcis
021 Godt punkt
022 Jeg er respektfuldt uenig
023 Tværtimod
024 Nogen er kommet til skade
025 Er alle okay
026 Pas på, hvor du træder
027 Kort sagt
028 Som vi talte om tidligere
029 Til din information
030 Er fremmøde obligatorisk
031 Måske en anden gang
032 Regn med mig
033 Ingen spoilere, tak
034 Min bærbare er gået i stå
035 God ferie
036 Det fortjener du
037 Velkommen hjem
038 Tro på dig selv
039 Øvelse gør mester
040 Hold ud
041 Hold aldrig op med at lære
042 Bliv ved med at komme fremad
043 Som følge heraf
044 Faktisk
045 Grundlæggende
046 Med andre ord
047 Når alt kommer til alt
048 Under alle omstændigheder
049 For eksempel
050 I virkeligheden
051 Frem for alt
052 For at være klar
053 Afslutningsvis
054 Hvordan har du det
055 Hvordan går det
056 Hvordan har du haft det
057 God weekend
058 Vi snakkes ved senere
059 Hvor bor du
060 Jeg taler lidt engelsk
061 Rart at møde dig
062 Er du ny her
063 Slet ikke noget problem
064 Kan du gentage det, tak
065 Du skal ikke bekymre dig om det
066 Ingen årsag
067 Tak for forslaget
068 Jeg er virkelig ked af det
069 Det var min fejl
070 Undskyld ventetiden
071 Har du planer for weekenden
072 Ikke så meget, jeg arbejder bare
073 Fortæl mig mere
074 Sikke en lille verden"""
T = build(LANG, A, B)
