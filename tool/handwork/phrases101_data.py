"""Phrases batch 101 (wave 6, slice 0:80): ro hu fi el bg da. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 0, 80
CODES = ['ro', 'hu', 'fi', 'el', 'bg', 'da']
SCRIPT = {'ro': 'Latn', 'hu': 'Latn', 'fi': 'Latn', 'el': 'Grek', 'bg': 'Cyrl', 'da': 'Latn'}
LANG = {}
LANG['ro'] = """001 Ne vedem luni
002 Pe mâine
003 Acesta este colegul meu
004 Sigur
005 Mi-a părut bine să te văd
006 Salută-ți familia din partea mea
007 Trebuie să plec acum
008 Mi-a făcut plăcere să vorbesc cu tine
009 Ne mai vedem
010 Drum bun spre casă
011 Mi-a făcut plăcere să te văd
012 Mi-a făcut plăcere să te cunosc
013 Bucură-te de restul zilei
014 Predau la școală
015 Este prima dată când vin aici
016 Ce limbi vorbești
017 Și mie îmi pare bine
018 Sunt aici în vacanță
019 Studiez aici
020 Locuiesc aproape de centrul orașului
021 Învăț engleza
022 Ce planuri ai pentru azi
023 E o zi frumoasă azi
024 Ce îți place să faci
025 Ce faci în weekenduri
026 Însănătoșire grabnică
027 Zbor plăcut
028 La mulți ani de ziua ta
029 Vacanță plăcută
030 Cele mai bune urări pentru anul nou
031 Bucură-te de călătorie
032 Distracție plăcută la petrecere
033 Mulțumesc că m-ai condus
034 Mulțumesc mult pentru cină
035 A fost foarte atent din partea ta
036 Mulțumesc că m-ai ajutat
037 Scuze pentru încurcătură
038 Nu te-am auzit bine
039 Scuze, am greșit
040 Scuză-mă o clipă
041 Scuze pentru zgomot
042 Îmi pare rău pentru ieri
043 Ai putea să mă ajuți cu asta
044 Ai putea vorbi mai rar
045 Ai putea să-mi scrii asta
046 Ai putea deschide fereastra
047 Te superi dacă aștepți o clipă
048 Dă mai încet, te rog
049 Poți să-mi arăți cum funcționează
050 Pot să te întreb ceva
051 Poți să-mi dai sarea
052 Ajută-mă, te rog
053 Ai putea să te uiți la geanta mea
054 Ai putea ține asta
055 Desigur, nicio problemă
056 Cu plăcere
057 Mi se pare bine
058 Mi-e teamă că nu pot
059 Verific pentru tine
060 Nu în acest moment
061 Voi face tot posibilul
062 Încă nu știu
063 Vindeți huse pentru telefon
064 În ce raion este orezul
065 Acest articol este în stoc
066 Unde găsesc lactatele
067 Este o farmacie în apropiere
068 Unde găsesc casa
069 Aveți unul mai mare
070 Unde sunt pungile de cumpărături
071 Unde găsesc bateriile
072 Vindeți umbrele
073 E puțin scump
074 Există o opțiune mai ieftină
075 Livrarea este inclusă
076 Care este prețul final
077 Cât costă două
078 Există reducere azi
079 Este un preț corect
080 Este cel mai bun preț"""
LANG['hu'] = """001 Hétfőn találkozunk
002 Holnapig
003 Ő a kollégám
004 Persze
005 Nagyszerű volt látni téged
006 Add át üdvözletem a családodnak
007 Most mennem kell
008 Jó volt beszélgetni veled
009 Még találkozunk
010 Jó utat hazafelé
011 Jó volt téged látni
012 Örültem, hogy megismertelek
013 Élvezd a nap hátralévő részét
014 Tanítok
015 Először vagyok itt
016 Milyen nyelveken beszélsz
017 Én is örülök
018 Itt vagyok nyaralni
019 Itt tanulok
020 A városközpont közelében lakom
021 Angolt tanulok
022 Mik a terveid mára
023 Ma gyönyörű nap van
024 Mit szeretsz csinálni
025 Mit csinálsz hétvégén
026 Jobbulást
027 Kellemes repülést
028 Boldog születésnapot
029 Kellemes nyaralást
030 Minden jót kívánok az új évre
031 Élvezd az utazást
032 Jó szórakozást a bulin
033 Köszönöm, hogy elvittél
034 Nagyon köszönöm a vacsorát
035 Ez nagyon figyelmes volt tőled
036 Köszönöm, hogy segítettél
037 Elnézést a félreértésért
038 Nem hallottalak jól
039 Bocsánat, hibáztam
040 Bocsáss meg egy pillanatra
041 Bocsánat a zajért
042 Sajnálom a tegnapit
043 Segítenél ebben
044 Tudnál lassabban beszélni
045 Le tudnád ezt nekem írni
046 Kinyitnád az ablakot
047 Nem bánod, ha várunk egy percet
048 Kérlek, halkítsd le
049 Meg tudnád mutatni, hogyan működik
050 Kérdezhetek valamit
051 Odaadnád a sót
052 Kérlek, segíts
053 Vigyáznál a táskámra
054 Tartanád ezt egy kicsit
055 Persze, semmi gond
056 Szívesen
057 Jónak hangzik nekem
058 Sajnos nem tudom
059 Megnézem neked
060 Most nem
061 Megteszem, ami tőlem telik
062 Még nem tudom
063 Árusítotok telefontokot
064 Melyik sorban van a rizs
065 Ez a termék raktáron van
066 Hol találom a tejtermékeket
067 Van a közelben gyógyszertár
068 Hol találom a pénztárat
069 Van nagyobb
070 Hol vannak a bevásárlótáskák
071 Hol találom az elemeket
072 Árusítotok esernyőt
073 Ez kicsit drága
074 Van olcsóbb lehetőség
075 Benne van a szállítás
076 Mi a végleges ár
077 Mennyibe kerül kettő
078 Van ma kedvezmény
079 Ez tisztességes ár
080 Ez a legjobb ár"""
LANG['fi'] = """001 Nähdään maanantaina
002 Huomiseen
003 Tässä on kollegani
004 Totta kai
005 Oli hienoa nähdä sinut
006 Terveisiä perheellesi minulta
007 Minun täytyy mennä nyt
008 Oli mukava jutella kanssasi
009 Nähdään taas
010 Hyvää kotimatkaa
011 Oli ilo nähdä sinut
012 Oli ilo tavata sinut
013 Nauti päivän loppuosasta
014 Työskentelen opettajana
015 Olen täällä ensimmäistä kertaa
016 Mitä kieliä puhut
017 Samoin, hauska tavata
018 Olen täällä lomalla
019 Opiskelen täällä
020 Asun lähellä kaupungin keskustaa
021 Opiskelen englantia
022 Mitä suunnitelmia sinulla on tälle päivälle
023 On ihana päivä tänään
024 Mistä pidät
025 Mitä teet viikonloppuisin
026 Pikaista paranemista
027 Hyvää lentoa
028 Hyvää syntymäpäivää
029 Hyvää lomaa
030 Parhaat toivotukset uudelle vuodelle
031 Nauti matkasta
032 Pidä hauskaa juhlissa
033 Kiitos kyydistä
034 Kiitos paljon päivällisestä
035 Se oli hyvin huomaavaista sinulta
036 Kiitos avusta
037 Anteeksi sekaannus
038 En kuullut sinua kunnolla
039 Anteeksi, tein virheen
040 Hetkinen
041 Anteeksi melu
042 Olen pahoillani eilisestä
043 Voisitko auttaa minua tässä
044 Voisitko puhua hitaammin
045 Voisitko kirjoittaa sen minulle
046 Voisitko avata ikkunan
047 Voisitko odottaa hetken
048 Hiljennä, kiitos
049 Voisitko näyttää, miten tämä toimii
050 Saanko kysyä jotain
051 Voisitko ojentaa suolan
052 Auta minua, kiitos
053 Voisitko katsoa laukkuani
054 Voisitko pitää tätä hetken
055 Totta kai, ei ongelmaa
056 Mielelläni
057 Kuulostaa hyvältä
058 Valitettavasti en voi
059 Tarkistan sen sinulle
060 Ei juuri nyt
061 Teen parhaani
062 En ole vielä varma
063 Myyttekö puhelinkoteloita
064 Missä käytävässä riisi on
065 Onko tämä tuote varastossa
066 Mistä löydän maitotuotteet
067 Onko lähellä apteekkia
068 Missä on kassa
069 Onko teillä isompaa
070 Missä ovat ostoskassit
071 Mistä löydän paristot
072 Myyttekö sateenvarjoja
073 Tämä on vähän kallis
074 Onko edullisempaa vaihtoehtoa
075 Kuuluuko toimitus hintaan
076 Mikä on loppuhinta
077 Mitä kaksi maksaa
078 Onko tänään alennusta
079 Se on kohtuullinen hinta
080 Onko se paras hinta"""
LANG['el'] = """001 Τα λέμε τη Δευτέρα
002 Μέχρι αύριο
003 Αυτός είναι ο συνάδελφός μου
004 Φυσικά
005 Ήταν υπέροχο που σε είδα
006 Χαιρέτα την οικογένειά σου εκ μέρους μου
007 Πρέπει να φύγω τώρα
008 Χάρηκα που μιλήσαμε
009 Τα λέμε
010 Καλό ταξίδι στο σπίτι
011 Χάρηκα που σε είδα
012 Χάρηκα που σε γνώρισα
013 Απόλαυσε την υπόλοιπη μέρα
014 Διδάσκω
015 Είναι η πρώτη φορά που έρχομαι εδώ
016 Ποιες γλώσσες μιλάς
017 Κι εγώ χάρηκα
018 Είμαι εδώ διακοπές
019 Σπουδάζω εδώ
020 Μένω κοντά στο κέντρο της πόλης
021 Μαθαίνω αγγλικά
022 Τι σχέδια έχεις για σήμερα
023 Σήμερα έχει μια όμορφη μέρα
024 Τι σου αρέσει να κάνεις
025 Τι κάνεις τα Σαββατοκύριακα
026 Περαστικά
027 Καλή πτήση
028 Χρόνια πολλά για τα γενέθλιά σου
029 Καλές διακοπές
030 Τις καλύτερες ευχές για τη νέα χρονιά
031 Απόλαυσε το ταξίδι
032 Να περάσεις καλά στο πάρτι
033 Ευχαριστώ που με πήγες
034 Ευχαριστώ πολύ για το δείπνο
035 Ήταν πολύ ευγενικό εκ μέρους σου
036 Ευχαριστώ που με βοήθησες
037 Συγγνώμη για τη σύγχυση
038 Δεν σε άκουσα καλά
039 Συγγνώμη, έγινε λάθος
040 Συγγνώμη για μια στιγμή
041 Συγγνώμη για τον θόρυβο
042 Λυπάμαι για χθες
043 Θα μπορούσες να με βοηθήσεις σε αυτό
044 Θα μπορούσες να μιλήσεις πιο αργά
045 Θα μπορούσες να μου το γράψεις
046 Θα μπορούσες να ανοίξεις το παράθυρο
047 Σε πειράζει να περιμένεις λίγο
048 Χαμήλωσε την ένταση, παρακαλώ
049 Μπορείς να μου δείξεις πώς λειτουργεί
050 Μπορώ να σε ρωτήσω κάτι
051 Θα μπορούσες να μου δώσεις το αλάτι
052 Βοήθησέ με, παρακαλώ
053 Θα μπορούσες να προσέχεις την τσάντα μου
054 Θα μπορούσες να κρατήσεις αυτό
055 Φυσικά, κανένα πρόβλημα
056 Με χαρά
057 Μου φαίνεται καλό
058 Φοβάμαι ότι δεν μπορώ
059 Θα το ελέγξω για σένα
060 Όχι αυτή τη στιγμή
061 Θα κάνω ό,τι μπορώ
062 Δεν ξέρω ακόμα
063 Πουλάτε θήκες κινητών
064 Σε ποιον διάδρομο είναι το ρύζι
065 Υπάρχει διαθέσιμο αυτό το προϊόν
066 Πού θα βρω τα γαλακτοκομικά
067 Υπάρχει φαρμακείο κοντά
068 Πού θα βρω το ταμείο
069 Έχετε μεγαλύτερο
070 Πού είναι οι τσάντες για ψώνια
071 Πού θα βρω τις μπαταρίες
072 Πουλάτε ομπρέλες
073 Είναι λίγο ακριβό
074 Υπάρχει φθηνότερη επιλογή
075 Περιλαμβάνεται η παράδοση
076 Ποια είναι η τελική τιμή
077 Πόσο κάνουν δύο
078 Υπάρχει έκπτωση σήμερα
079 Είναι δίκαιη τιμή
080 Είναι η καλύτερη τιμή"""
LANG['bg'] = """001 Ще се видим в понеделник
002 До утре
003 Това е моят колега
004 Разбира се
005 Беше чудесно да те видя
006 Поздрави семейството си от мен
007 Трябва да тръгвам
008 Беше приятно да си поговорим
009 До скоро
010 Приятен път към дома
011 Радвам се, че те видях
012 Радвам се, че се запознахме
013 Наслаждавай се на останалата част от деня
014 Преподавам
015 За първи път съм тук
016 Какви езици говориш
017 И аз се радвам
018 Тук съм на почивка
019 Уча тук
020 Живея близо до центъра на града
021 Уча английски
022 Какви са плановете ти за днес
023 Днес е прекрасен ден
024 Какво обичаш да правиш
025 Какво правиш през почивните дни
026 Бързо оздравяване
027 Приятен полет
028 Честит рожден ден
029 Приятна ваканция
030 Най-добри пожелания за новата година
031 Наслаждавай се на пътуването
032 Приятно прекарване на партито
033 Благодаря, че ме закара
034 Много благодаря за вечерята
035 Беше много внимателно от твоя страна
036 Благодаря, че ми помогна
037 Извинявай за объркването
038 Не те чух добре
039 Извинявай, стана грешка
040 Извинявай за момент
041 Извинявай за шума
042 Съжалявам за вчера
043 Помогни ми с това
044 Говори по-бавно, моля
045 Запиши ми го, моля
046 Отвори прозореца, моля
047 Не възразяваш ли да почакаш малко
048 Намали звука, моля
049 Покажи ми как работи
050 Мога ли да те попитам нещо
051 Подай ми солта, моля
052 Помогни ми, моля
053 Погледни чантата ми, моля
054 Дръж това, моля
055 Разбира се, няма проблем
056 С удоволствие
057 Звучи ми добре
058 Страхувам се, че не мога
059 Ще проверя за теб
060 Не в момента
061 Ще направя всичко по силите си
062 Още не знам
063 Продавате ли калъфи за телефони
064 В коя пътека е ориза
065 Има ли този артикул в наличност
066 Къде мога да намеря млечните продукти
067 Има ли аптека наблизо
068 Къде е касата
069 Имате ли по-голям
070 Къде са торбите за пазаруване
071 Къде мога да намеря батериите
072 Продавате ли чадъри
073 Малко е скъпо
074 Има ли по-евтина възможност
075 Включена ли е доставката
076 Каква е крайната цена
077 Колко струват две
078 Има ли отстъпка днес
079 Това е справедлива цена
080 Това ли е най-добрата цена"""
LANG['da'] = """001 Vi ses mandag
002 Til i morgen
003 Det er min kollega
004 Selvfølgelig
005 Det var dejligt at se dig
006 Hils din familie fra mig
007 Jeg må gå nu
008 Det var rart at tale med dig
009 Vi ses
010 God tur hjem
011 Det var rart at se dig
012 Det var hyggeligt at møde dig
013 Nyd resten af dagen
014 Jeg arbejder som lærer
015 Det er første gang, jeg er her
016 Hvilke sprog taler du
017 I lige måde, hyggeligt at møde dig
018 Jeg er her på ferie
019 Jeg studerer her
020 Jeg bor tæt på bymidten
021 Jeg lærer engelsk
022 Hvad har du af planer i dag
023 Det er en dejlig dag i dag
024 Hvad kan du lide at lave
025 Hvad laver du i weekenderne
026 God bedring
027 God flyvetur
028 Tillykke med fødselsdagen
029 God ferie
030 De bedste ønsker for det nye år
031 Nyd turen
032 Hav det sjovt til festen
033 Tak for turen
034 Mange tak for middagen
035 Det var meget omtænksomt af dig
036 Tak for hjælpen
037 Undskyld forvirringen
038 Jeg hørte dig ikke ordentligt
039 Undskyld, jeg lavede en fejl
040 Undskyld mig et øjeblik
041 Undskyld støjen
042 Jeg er ked af det i går
043 Kan du hjælpe mig med det her
044 Kan du tale langsommere
045 Kan du skrive det ned til mig
046 Kan du åbne vinduet
047 Har du noget imod at vente et øjeblik
048 Skru ned for lyden, tak
049 Kan du vise mig, hvordan det virker
050 Må jeg spørge dig om noget
051 Kan du række mig saltet
052 Hjælp mig, tak
053 Kan du holde øje med min taske
054 Kan du holde det her
055 Selvfølgelig, ikke noget problem
056 Gerne
057 Det lyder godt for mig
058 Jeg kan desværre ikke
059 Jeg tjekker for dig
060 Ikke lige nu
061 Jeg gør mit bedste
062 Jeg ved det ikke endnu
063 Sælger I telefoncovers
064 I hvilken gang er risene
065 Er den her vare på lager
066 Hvor finder jeg mejeriprodukterne
067 Er der et apotek i nærheden
068 Hvor finder jeg kassen
069 Har I en større
070 Hvor er indkøbsposerne
071 Hvor finder jeg batterierne
072 Sælger I paraplyer
073 Det er lidt dyrt
074 Er der en billigere mulighed
075 Er levering inkluderet
076 Hvad er slutprisen
077 Hvad koster to af dem
078 Er der rabat i dag
079 Det er en rimelig pris
080 Er det den bedste pris"""
T = build(LANG, A, B)
