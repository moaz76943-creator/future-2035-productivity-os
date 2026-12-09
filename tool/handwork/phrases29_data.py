"""Phrases batch 29 (wave 3): ro hu fi el bg da. One translation per line in the order of phrases25_data; gender-neutral wording; blank line = unsure."""
from w3 import build
CODES = ['ro', 'hu', 'fi', 'el', 'bg', 'da']
SCRIPT = {'ro': 'Latn', 'hu': 'Latn', 'fi': 'Latn', 'el': 'Grek', 'bg': 'Cyrl', 'da': 'Latn'}
LANG = {
'ro': """Mă bucur să te văd
Seară plăcută
Transmite-le salutări familiei tale
Mă bucur că sunt aici
Am ajuns de curând aici
Am doi frați
Locuiesc aici de un an
E frumos aici
Ești de aici
Vii des pe aici
Ce te aduce aici
Succes la examen
Sper ca totul să meargă bine
Mulțumesc pentru așteptare
Scuzați deranjul
Am făcut o greșeală
Ați putea deschide fereastra
E în regulă
Încă nu știu
Lasă-mă să mă gândesc
Bună dimineața tuturor
Vă mulțumesc că ați venit
Îmi pare bine să vă cunosc
Unde găsesc pantofi
Aveți asta în albastru
Caut un cadou
Cât costă asta
Pot să probez asta
Aveți și altă culoare
Le iau pe astea două
Aveți o pungă
Puteți să o împachetați cadou
O masă pentru doi, vă rog
Putem sta lângă fereastră
Avem o rezervare
Aș dori supa
E picant acest fel de mâncare
Se poate fără ceapă
Am alergie la nuci
Conține lapte
Nu pot mânca nimic cu ouă
Putem plăti separat
Serviciul este inclus
Cât de departe e
Un bilet, vă rog
Când pleacă următorul tren
De la ce peron pleacă
Câte stații sunt
Unde este biroul de check-in
Am pierdut legătura
Aș dori să fac check-in
La ce oră este micul dejun
Camera este prea zgomotoasă
Pot primi încă un prosop
Putem face o poză aici
Care este istoria acestui loc
Unde este cea mai frumoasă priveliște
Vă trimit raportul
Vă răspund astăzi
Trimiteți-l, vă rog, până mâine
Vede toată lumea ecranul meu
Aș vrea să adaug ceva
Asta e tot din partea mea
Puteți explica din nou
Cum se spune acest cuvânt
Care este tema pentru acasă
Vorbiți rar, vă rog
Nu mă simt bine
Am febră de ieri
Am nevoie de ceva pentru durere de cap
Să-l iau în timpul mesei
Chemați un medic
Chemați o ambulanță, vă rog
Cineva este rănit
Alo, cine este
Pot vorbi cu managerul
Vă rog să așteptați un moment
Puteți să mă sunați înapoi
Te sun mai târziu
Mulțumesc pentru mesaj
Ne vedem acolo
Wi-Fi-ul nu funcționează
Care este parola de Wi-Fi
Puteți să mă ajutați cu această aplicație
Am puțin trac
Cred și eu
Eu văd altfel
Cum a fost weekendul
Mă bucur să te revăd
Hai să ne vedem curând
Vrei să vii
Mulțumesc pentru invitație
Aș veni cu plăcere, dar am treabă
Ce faci mâine
Ne vedem la șase
Azi e cald
O să plouă
Vremea se schimbă
Scoate-ți pantofii, te rog
Poți aprinde lumina
Eu spăl vasele
Mă spăl pe față în fiecare dimineață
Plec de acasă la opt
De obicei gătesc acasă""",
'hu': """Jó látni téged
Kellemes estét
Add át üdvözletem a családodnak
Örülök, hogy itt vagyok
Új vagyok itt
Két fivérem van
Egy éve élek itt
Szép itt
Innen származol
Gyakran jössz ide
Mi hozott ide
Sok sikert a vizsgához
Remélem, minden jól megy
Köszönöm a várakozást
Elnézést a zavarásért
Hibáztam
Kinyitná az ablakot
Rendben van
Még nem tudom
Hadd gondolkodjam rajta
Jó reggelt mindenkinek
Köszönöm, hogy eljöttek
Örülök, hogy megismerhetem
Hol találok cipőt
Megvan ez kék színben
Ajándékot keresek
Mennyibe kerül ez
Felpróbálhatom ezt
Van másik színben is
Ezt a kettőt kérem
Van szatyruk
Becsomagolná ajándéknak
Egy asztalt kérnék két főre
Leülhetünk az ablaknál
Van foglalásunk
A levest kérem
Csípős ez az étel
Lehet hagyma nélkül
Allergiás vagyok a diófélékre
Van benne tej
Nem ehetek tojásos ételt
Fizethetünk külön
A kiszolgálás benne van
Milyen messze van
Egy jegyet kérek
Mikor indul a következő vonat
Melyik vágányról indul
Hány megálló van odáig
Hol van a bejelentkezési pult
Lekéstem a csatlakozást
Szeretnék bejelentkezni
Hánykor van a reggeli
A szoba túl zajos
Kaphatok még egy törölközőt
Fényképezhetünk itt
Mi ennek a helynek a története
Hol a legszebb a kilátás
Elküldöm a jelentést
Ma visszajelzek
Kérem, holnapig küldje el
Mindenki látja a képernyőmet
Szeretnék hozzátenni valamit
Részemről ennyi
Elmagyarázná újra
Hogyan mondják ezt a szót
Mi a házi feladat
Kérem, beszéljen lassan
Nem érzem jól magam
Tegnap óta lázam van
Fejfájásra kérnék valamit
Étellel együtt kell bevenni
Hívjon orvost
Kérem, hívjon mentőt
Valaki megsérült
Halló, ki az
Beszélhetek a vezetővel
Kérem, várjon egy pillanatot
Visszahívna
Később hívlak
Köszönöm az üzenetet
Ott találkozunk
Nem működik a wifi
Mi a wifi jelszava
Segítene ezzel az alkalmazással
Kicsit izgulok
Én is így gondolom
Én másként látom
Milyen volt a hétvégéd
Jó újra látni téged
Beszéljünk hamarosan
Eljössz velünk
Köszönöm a meghívást
Szívesen jönnék, de dolgom van
Mit csinálsz holnap
Hatkor találkozzunk
Ma meleg van
Esni fog az eső
Változik az idő
Vedd le a cipődet
Felkapcsolnád a lámpát
Én elmosogatok
Minden reggel megmosom az arcom
Nyolckor indulok otthonról
Általában otthon főzök""",
'fi': """Mukava nähdä sinua
Mukavaa iltaa
Terveisiä perheellesi
Olen iloinen, että olen täällä
Olen uusi täällä
Minulla on kaksi veljeä
Olen asunut täällä vuoden
Täällä on mukavaa
Oletko täältä
Käytkö täällä usein
Mikä sinut toi tänne
Onnea kokeeseen
Toivottavasti kaikki menee hyvin
Kiitos odottamisesta
Anteeksi häiriö
Tein virheen
Voisitteko avata ikkunan
Se on okei
En vielä tiedä
Anna minun miettiä
Hyvää huomenta kaikille
Kiitos, kun tulitte
Hauska tutustua
Mistä löydän kenkiä
Onko tätä sinisenä
Etsin lahjaa
Paljonko tämä maksaa
Voinko sovittaa tätä
Onko tätä toisena värinä
Otan nämä kaksi
Onko teillä kassia
Voisitteko paketoida tämän lahjaksi
Pöytä kahdelle, kiitos
Voisimmeko istua ikkunan vieressä
Meillä on pöytävaraus
Haluaisin keiton
Onko tämä ruoka tulista
Voisinko saada sen ilman sipulia
Olen allerginen pähkinöille
Sisältääkö tämä maitoa
En voi syödä mitään, missä on kananmunaa
Voimmeko maksaa erikseen
Onko palvelu mukana hinnassa
Kuinka kaukana se on
Yksi lippu, kiitos
Milloin seuraava juna lähtee
Miltä laiturilta se lähtee
Montako pysäkkiä sinne on
Missä on lähtöselvitys
Myöhästyin jatkoyhteydestä
Haluaisin kirjautua sisään
Mihin aikaan on aamiainen
Huone on liian meluisa
Saisinko ylimääräisen pyyhkeen
Saako täällä ottaa kuvia
Mikä on tämän paikan historia
Missä on paras näkymä
Lähetän teille raportin
Palaan asiaan tänään
Lähettäkää se huomiseen mennessä
Näkevätkö kaikki näyttöni
Haluaisin lisätä jotain
Siinä kaikki minun osaltani
Voisitteko selittää sen uudelleen
Miten tämä sana sanotaan
Mikä on kotitehtävä
Puhukaa hitaasti, kiitos
En voi hyvin
Minulla on ollut kuumetta eilisestä asti
Tarvitsen jotain päänsärkyyn
Pitääkö se ottaa ruoan kanssa
Kutsukaa lääkäri
Soittakaa ambulanssi, kiitos
Joku on loukkaantunut
Haloo, kuka siellä on
Saisinko puhua esimiehelle
Odottakaa hetki, kiitos
Voisitteko soittaa takaisin
Soitan sinulle myöhemmin
Kiitos viestistäsi
Nähdään siellä
Wifi ei toimi
Mikä on wifin salasana
Voisitko auttaa minua tämän sovelluksen kanssa
Jännittää vähän
Minäkin ajattelen niin
Minä näen sen toisin
Millainen viikonloppu oli
On hyvä nähdä sinua taas
Jutellaan pian
Tuletko mukaan
Kiitos kutsusta
Tulisin mielelläni, mutta minulla on menoa
Mitä teet huomenna
Tavataan kuudelta
Tänään on kuuma
Alkaa sataa
Sää on muuttumassa
Ota kengät pois, kiitos
Voisitko laittaa valon päälle
Minä tiskaan
Pesen kasvoni joka aamu
Lähden kotoa kahdeksalta
Yleensä laitan ruokaa kotona""",
'el': """Χαίρομαι που σε βλέπω
Καλό βράδυ
Στείλε χαιρετίσματα στην οικογένειά σου
Χαίρομαι που είμαι εδώ
Μόλις ήρθα εδώ
Έχω δύο αδελφούς
Μένω εδώ έναν χρόνο
Είναι ωραία εδώ
Είσαι από εδώ
Έρχεσαι συχνά εδώ
Τι σε φέρνει εδώ
Καλή επιτυχία στις εξετάσεις
Ελπίζω να πάνε όλα καλά
Ευχαριστώ για την αναμονή
Συγγνώμη για την ενόχληση
Έκανα λάθος
Θα μπορούσατε να ανοίξετε το παράθυρο
Είναι εντάξει
Δεν ξέρω ακόμα
Άσε με να το σκεφτώ
Καλημέρα σε όλους
Ευχαριστούμε που ήρθατε
Χαίρω πολύ
Πού μπορώ να βρω παπούτσια
Το έχετε σε μπλε
Ψάχνω ένα δώρο
Πόσο κάνει αυτό
Μπορώ να το δοκιμάσω
Το έχετε σε άλλο χρώμα
Θα πάρω αυτά τα δύο
Έχετε σακούλα
Μπορείτε να το τυλίξετε για δώρο
Ένα τραπέζι για δύο, παρακαλώ
Μπορούμε να καθίσουμε δίπλα στο παράθυρο
Έχουμε κράτηση
Θα ήθελα τη σούπα
Είναι πικάντικο αυτό το πιάτο
Μπορώ να το έχω χωρίς κρεμμύδι
Έχω αλλεργία στους ξηρούς καρπούς
Περιέχει γάλα
Δεν μπορώ να φάω τίποτα με αυγά
Μπορούμε να πληρώσουμε ξεχωριστά
Περιλαμβάνεται το σέρβις
Πόσο μακριά είναι
Ένα εισιτήριο, παρακαλώ
Πότε φεύγει το επόμενο τρένο
Από ποια αποβάθρα φεύγει
Πόσες στάσεις είναι
Πού είναι η έκδοση καρτών επιβίβασης
Έχασα τη σύνδεση
Θα ήθελα να δηλώσω άφιξη
Τι ώρα είναι το πρωινό
Το δωμάτιο έχει πολύ θόρυβο
Μπορώ να έχω μια επιπλέον πετσέτα
Μπορούμε να βγάλουμε φωτογραφία εδώ
Ποια είναι η ιστορία αυτού του τόπου
Πού είναι η καλύτερη θέα
Θα σας στείλω την αναφορά
Θα επικοινωνήσω μαζί σας σήμερα
Στείλτε το, παρακαλώ, μέχρι αύριο
Βλέπουν όλοι την οθόνη μου
Θα ήθελα να προσθέσω κάτι
Αυτά από μέρους μου
Μπορείτε να το εξηγήσετε ξανά
Πώς λέγεται αυτή η λέξη
Ποια είναι η εργασία για το σπίτι
Μιλήστε αργά, παρακαλώ
Δεν νιώθω καλά
Έχω πυρετό από χθες
Χρειάζομαι κάτι για πονοκέφαλο
Να το πάρω με φαγητό
Καλέστε γιατρό
Καλέστε ασθενοφόρο, παρακαλώ
Κάποιος τραυματίστηκε
Εμπρός, ποιος είναι
Μπορώ να μιλήσω με τον διευθυντή
Περιμένετε μια στιγμή, παρακαλώ
Μπορείτε να με καλέσετε πίσω
Θα σε πάρω αργότερα
Ευχαριστώ για το μήνυμά σου
Τα λέμε εκεί
Το ασύρματο δίκτυο δεν λειτουργεί
Ποιος είναι ο κωδικός του ασύρματου δικτύου
Μπορείτε να με βοηθήσετε με αυτή την εφαρμογή
Έχω λίγο άγχος
Το ίδιο πιστεύω κι εγώ
Εγώ το βλέπω διαφορετικά
Πώς πέρασε το Σαββατοκύριακό σου
Χαίρομαι που σε ξαναβλέπω
Να τα πούμε σύντομα
Θέλεις να έρθεις
Ευχαριστώ για την πρόσκληση
Θα ήθελα πολύ, αλλά έχω δουλειές
Τι κάνεις αύριο
Θα βρεθούμε στις έξι
Σήμερα έχει ζέστη
Θα βρέξει
Ο καιρός αλλάζει
Βγάλε τα παπούτσια σου, σε παρακαλώ
Μπορείς να ανάψεις το φως
Εγώ θα πλύνω τα πιάτα
Πλένω το πρόσωπό μου κάθε πρωί
Φεύγω από το σπίτι στις οκτώ
Συνήθως μαγειρεύω στο σπίτι""",
'bg': """Радвам се да те видя
Приятна вечер
Предай поздрави на семейството си
Радвам се, че съм тук
Скоро дойдох тук
Имам двама братя
Живея тук от една година
Хубаво е тук
Ти от тук ли си
Често ли идваш тук
Какво те води тук
Успех на изпита
Надявам се всичко да мине добре
Благодаря за изчакването
Извинете за безпокойството
Допуснах грешка
Бихте ли отворили прозореца
Всичко е наред
Още не знам
Нека си помисля
Добро утро на всички
Благодаря, че дойдохте
Приятно ми е да се запознаем
Къде мога да намеря обувки
Имате ли това в синьо
Търся подарък
Колко струва това
Мога ли да пробвам това
Имате ли го в друг цвят
Ще взема тези две
Имате ли торбичка
Можете ли да го опаковате като подарък
Маса за двама, моля
Можем ли да седнем до прозореца
Имаме резервация
Моля, супата
Лютива ли е тази храна
Може ли без лук
Имам алергия към ядки
Съдържа ли мляко
Не мога да ям нищо с яйца
Можем ли да платим поотделно
Включено ли е обслужването
Колко е далеч
Един билет, моля
Кога тръгва следващият влак
От кой перон тръгва
Колко спирки са
Къде е гишето за регистрация
Изпуснах връзката си
Искам да се регистрирам
В колко часа е закуската
Стаята е твърде шумна
Може ли още една кърпа
Може ли да снимаме тук
Каква е историята на това място
Къде е най-хубавата гледка
Ще ви изпратя доклада
Ще ви отговоря днес
Моля, изпратете го до утре
Всички ли виждат екрана ми
Искам да добавя нещо
Това е всичко от моя страна
Можете ли да обясните отново
Как се казва тази дума
Каква е домашната работа
Говорете бавно, моля
Не се чувствам добре
Имам температура от вчера
Трябва ми нещо за главоболие
Да го приема ли с храна
Извикайте лекар
Извикайте линейка, моля
Някой е ранен
Ало, кой е
Мога ли да говоря с управителя
Моля, изчакайте за момент
Можете ли да ми се обадите обратно
Ще ти се обадя по-късно
Благодаря за съобщението
Ще се видим там
Безжичната мрежа не работи
Каква е паролата за безжичната мрежа
Можете ли да ми помогнете с това приложение
Малко се вълнувам
И аз така мисля
Аз го виждам по друг начин
Как мина уикендът ти
Радвам се да те видя пак
Да се чуем скоро
Искаш ли да дойдеш
Благодаря за поканата
С удоволствие, но имам ангажимент
Какво правиш утре
Да се видим в шест
Днес е горещо
Ще вали дъжд
Времето се променя
Събуй обувките си, моля
Можеш ли да включиш лампата
Аз ще измия чиниите
Мия лицето си всяка сутрин
Тръгвам от вкъщи в осем
Обикновено готвя вкъщи""",
'da': """Dejligt at se dig
Rigtig god aften
Hils din familie fra mig
Jeg er glad for at være her
Jeg er ny her
Jeg har to brødre
Jeg har boet her i et år
Her er dejligt
Er du herfra
Kommer du ofte her
Hvad bringer dig hertil
Held og lykke med eksamen
Jeg håber, alt går godt
Tak fordi I ventede
Undskyld forstyrrelsen
Jeg lavede en fejl
Kunne I åbne vinduet
Det er i orden
Jeg ved det ikke endnu
Lad mig tænke over det
God morgen allesammen
Tak, fordi I kom
Det er dejligt at møde jer
Hvor kan jeg finde sko
Har I den her i blå
Jeg leder efter en gave
Hvad koster den her
Må jeg prøve den her
Har I den i en anden farve
Jeg tager de to her
Har I en pose
Kan I pakke den ind som gave
Et bord til to, tak
Kan vi sidde ved vinduet
Vi har en reservation
Jeg vil gerne have suppen
Er retten stærk
Kan jeg få den uden løg
Jeg er allergisk over for nødder
Indeholder den mælk
Jeg må ikke spise noget med æg
Kan vi betale hver for sig
Er service inkluderet
Hvor langt er der
En billet, tak
Hvornår går næste tog
Fra hvilket spor går det
Hvor mange stop er der
Hvor er check-in-skranken
Jeg missede min forbindelse
Jeg vil gerne checke ind
Hvornår er der morgenmad
Værelset er for støjende
Kan jeg få et ekstra håndklæde
Må vi tage billeder her
Hvad er stedets historie
Hvor er den bedste udsigt
Jeg sender jer rapporten
Jeg vender tilbage i dag
Send den senest i morgen, tak
Kan alle se min skærm
Jeg vil gerne tilføje noget
Det var alt fra min side
Kan I forklare det igen
Hvordan siger man det her ord
Hvad er lektien
Tal langsomt, tak
Jeg har det ikke godt
Jeg har haft feber siden i går
Jeg har brug for noget mod hovedpine
Skal jeg tage den med mad
Ring efter en læge
Ring efter en ambulance, tak
Nogen er kommet til skade
Hallo, hvem er det
Må jeg tale med lederen
Vent et øjeblik, tak
Kan I ringe tilbage
Jeg ringer til dig senere
Tak for din besked
Vi ses der
Wifi virker ikke
Hvad er adgangskoden til wifi
Kan I hjælpe mig med den her app
Jeg er lidt nervøs
Det synes jeg også
Jeg ser det anderledes
Hvordan var din weekend
Godt at se dig igen
Lad os snart snakke sammen
Vil du med
Tak for invitationen
Det vil jeg gerne, men jeg har noget andet
Hvad skal du i morgen
Vi ses klokken seks
Det er varmt i dag
Det kommer til at regne
Vejret er ved at skifte
Tag dine sko af, tak
Kan du tænde lyset
Jeg vasker op
Jeg vasker mit ansigt hver morgen
Jeg går hjemmefra klokken otte
Normalt laver jeg mad hjemme""",
}
T = build(LANG)
