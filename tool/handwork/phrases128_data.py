"""Phrases batch 128 (wave 6, slice 160:240): lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 160, 240
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['lt'] = """001 Kaip vadinasi tas pastatas
002 Ar čia galima fotografuoti
003 Ar ekskursija verta dėmesio
004 Kur geriausia apžvalgos vieta
005 Kokio amžiaus ši vieta
006 Ar sekmadieniais atidaryta
007 Ar liko bilietų
008 Kuo ši vieta garsi
009 Ar yra audiogidas
010 Kiek trunka ekskursija
011 Ar čia gera vieta nuotraukoms
012 Leisk man persiųsti laišką
013 Man reikia daugiau laiko
014 Kur yra posėdžių kambarys
015 Atsiųsiu iki vakaro
016 Dabar vyksta susitikimas
017 Dabar tuo dirbu
018 Pamiršau savo užrašų knygelę
019 Kada kita pamoka
020 Ar galiu išeiti į tualetą
021 Nebaigiau savo darbo
022 Ar gali patikrinti mano atsakymą
023 Ar gali pateikti pavyzdį
024 Man reikia pagalbos
025 Ar gali pakartoti klausimą
026 Ar gali pasakyti dar kartą
027 Ką tai reiškia
028 Ar gali tai paskiemenuoti
029 Dar mokausi
030 Ar gali tai man užrašyti
031 Ar gali kartoti lėčiau
032 Kaip čia sakoma ačiū
033 Labai skauda nugarą
034 Skauda, kai judu
035 Visą dieną čiaudau
036 Jaučiuosi labai pavargus
037 Teka nosis
038 Man reikia prigulti
039 Skauda pilvą
040 Ar tai saugu vaikams
041 Kiek tablečių gerti
042 Ar gerti su maistu
043 Ar turite vitaminų
044 Ar gali ką nors patarti
045 Ar turite vaistų nuo skausmo
046 Ar turite akių lašų
047 Man reikia pagalbos dabar
048 Prašau iškviesti policiją
049 Pamečiau piniginę
050 Čia kažkas apalpo
051 Man skubiai reikia gydytojo
052 Ar galėčiau kalbėtis su vadovu
053 Skambinu dėl rezervacijos
054 Prašau palaukti linijoje
055 Ar gali man vėliau perskambinti
056 Kas skambina
057 Prašau perskambinti man
058 Paskambinsiu vakare
059 Vėliau parašysiu žinutę
060 Ar gavai mano žinutę
061 Parašyk, kai atvyksi
062 Atsiųsiu tau nuotrauką
063 Atsakyk, kai galėsi
064 Patikrink el. paštą
065 Pranešk, kai būsi namie
066 Parašysiu tau vakare
067 Atsiųsk man adresą
068 Pranešiu žinute
069 Mano telefono baterija senka
070 Ekranas užstrigo
071 Kaip atstatyti slaptažodį
072 Neveikia garsas
073 Ar gali perkrauti kompiuterį
074 Negaliu atidaryti failo
075 Prašau atnaujinti programą
076 Ryšys labai lėtas
077 Kaip tai įjungti
078 Kaip prisijungti prie spausdintuvo
079 Šiandien jaučiuosi puikiai
080 Labai noriu miego"""
LANG['lv'] = """001 Kā sauc to ēku
002 Vai šeit drīkst fotografēt
003 Vai ekskursija ir vērta
004 Kur ir labākā apskates vieta
005 Cik veca ir šī vieta
006 Vai svētdienās ir atvērts
007 Vai ir palikušas biļetes
008 Ar ko šī vieta ir slavena
009 Vai ir audiogids
010 Cik ilga ir ekskursija
011 Vai šī ir laba vieta fotogrāfijām
012 Ļauj man pārsūtīt e-pastu
013 Man vajag vairāk laika
014 Kur ir sapulču telpa
015 Nosūtīšu līdz vakaram
016 Man tagad ir sanāksme
017 Tagad ar to strādāju
018 Aizmirsu savu piezīmju grāmatiņu
019 Kad ir nākamā nodarbība
020 Vai drīkstu iet uz tualeti
021 Darbs vēl nav pabeigts
022 Vai vari pārbaudīt manu atbildi
023 Vai vari dot piemēru
024 Man vajag palīdzību
025 Vai vari atkārtot jautājumu
026 Vai vari pateikt vēlreiz
027 Ko tas nozīmē
028 Vai vari to izburtot
029 Es vēl mācos
030 Vai vari to man uzrakstīt
031 Vai vari atkārtot lēnāk
032 Kā te saka paldies
033 Ļoti sāp mugura
034 Sāp, kad kustos
035 Visu dienu šķaudu
036 Jūtos ļoti nogurdinoši
037 Man tek deguns
038 Man jāapguļas
039 Man sāp vēders
040 Vai tas ir drošs bērniem
041 Cik tabletes jālieto
042 Vai jālieto kopā ar ēdienu
043 Vai jums ir vitamīni
044 Vai vari ko ieteikt
045 Vai jums ir kaut kas pret sāpēm
046 Vai jums ir acu pilieni
047 Man tagad vajag palīdzību
048 Lūdzu, izsauciet policiju
049 Man pazuda maks
050 Šeit kāds ir noģībis
051 Man steidzami vajag ārstu
052 Vai varu runāt ar vadītāju
053 Zvanu par savu rezervāciju
054 Lūdzu, uzgaidiet līnijā
055 Vai vari man vēlāk piezvanīt
056 Kas zvana
057 Lūdzu, piezvani man
058 Piezvanīšu vakarā
059 Vēlāk uzrakstīšu ziņu
060 Vai saņēmi manu ziņu
061 Uzraksti, kad atbrauksi
062 Nosūtīšu tev fotogrāfiju
063 Atbildi, kad varēsi
064 Pārbaudi e-pastu
065 Pasaki, kad būsi mājās
066 Šovakar uzrakstīšu
067 Atsūti man adresi
068 Paziņošu ar ziņu
069 Telefona baterija gandrīz tukša
070 Ekrāns ir iesalis
071 Kā atiestatīt paroli
072 Skaņa nedarbojas
073 Vai vari restartēt datoru
074 Nevaru atvērt failu
075 Lūdzu, atjauno programmatūru
076 Savienojums ir ļoti lēns
077 Kā to ieslēgt
078 Kā pieslēgties printerim
079 Šodien jūtos lieliski
080 Man ļoti gribas gulēt"""
LANG['et'] = """001 Mis on selle hoone nimi
002 Kas siin võib pildistada
003 Kas giidiga ekskursioon on seda väärt
004 Kus on parim vaatepunkt
005 Kui vana see koht on
006 Kas pühapäeviti on avatud
007 Kas pileteid on veel
008 Mille poolest see koht kuulus on
009 Kas on audiogiid
010 Kui kaua ekskursioon kestab
011 Kas see on hea koht piltide jaoks
012 Lase mul kiri edasi saata
013 Mul on selleks rohkem aega vaja
014 Kus on koosolekuruum
015 Saadan õhtuks ära
016 Mul on praegu koosolek
017 Töötan sellega praegu
018 Unustasin oma märkmiku
019 Millal on järgmine tund
020 Kas tohin tualetti minna
021 Ma ei saanud tööd valmis
022 Kas vaatad mu vastuse üle
023 Kas annad näite
024 Mul on selle juures abi vaja
025 Kas kordad küsimust
026 Kas ütled seda uuesti
027 Mida see tähendab
028 Kas ütled selle tähthaaval
029 Ma alles õpin
030 Kas kirjutad selle mulle üles
031 Kas kordad aeglasemalt
032 Kuidas siin aitäh öeldakse
033 Selg valutab väga
034 Liikudes valutab
035 Aevastan terve päeva
036 Olen väga väsinud
037 Nina jookseb
038 Pean pikali heitma
039 Kõht valutab
040 Kas see on lastele ohutu
041 Mitu tabletti võtta
042 Kas võtta söögiga
043 Kas teil on vitamiine
044 Kas soovitad midagi
045 Kas teil on midagi valu vastu
046 Kas teil on silmatilku
047 Mul on abi kohe vaja
048 Palun kutsuge politsei
049 Kaotasin rahakoti
050 Siin minestas keegi
051 Mul on kiiresti arsti vaja
052 Kas saaksin vastutajaga rääkida
053 Helistan oma broneeringu pärast
054 Palun jääge liinile
055 Kas helistad mulle hiljem tagasi
056 Kes helistab
057 Palun helista mulle tagasi
058 Helistan õhtul
059 Kirjutan hiljem
060 Kas said mu sõnumi kätte
061 Kirjuta, kui kohale jõuad
062 Saadan sulle foto
063 Vasta, kui saad
064 Vaata e-posti
065 Anna teada, kui oled kodus
066 Kirjutan sulle täna õhtul
067 Saada mulle aadress
068 Annan sõnumiga teada
069 Telefoni aku on peaaegu tühi
070 Ekraan on hangunud
071 Kuidas parooli lähtestada
072 Heli ei tööta
073 Kas taaskäivitad arvuti
074 Ma ei saa faili avada
075 Palun uuenda tarkvara
076 Ühendus on väga aeglane
077 Kuidas seda sisse lülitada
078 Kuidas printeriga ühenduda
079 Täna tunnen end suurepäraselt
080 Olen väga väsinud"""
LANG['af'] = """001 Hoe heet daardie gebou
002 Kan ek hier foto's neem
003 Is die gidstoer die moeite werd
004 Waar is die beste uitkykpunt
005 Hoe oud is hierdie plek
006 Is dit Sondae oop
007 Is daar nog kaartjies
008 Waarvoor is hierdie plek bekend
009 Is daar 'n oudiogids
010 Hoe lank is die toer
011 Is dit 'n goeie plek vir foto's
012 Laat ek die e-pos aanstuur
013 Ek het meer tyd hiervoor nodig
014 Waar is die vergaderkamer
015 Ek sal dit teen aand stuur
016 Ek is nou in 'n vergadering
017 Ek werk nou daaraan
018 Ek het my notaboek vergeet
019 Wanneer is die volgende les
020 Mag ek badkamer toe gaan
021 Ek het nie my werk klaargemaak nie
022 Kan jy my antwoord nagaan
023 Kan jy vir my 'n voorbeeld gee
024 Ek het hulp hiermee nodig
025 Kan jy die vraag herhaal
026 Kan jy dit weer sê
027 Wat beteken dit
028 Kan jy dit vir my spel
029 Ek leer nog
030 Kan jy dit vir my skryf
031 Kan jy dit stadiger herhaal
032 Hoe sê jy dankie hier
033 My rug seer baie
034 Dit maak seer as ek beweeg
035 Ek nies die hele dag
036 Ek voel baie moeg
037 My neus loop
038 Ek moet gaan lê
039 My maag seer
040 Is dit veilig vir kinders
041 Hoeveel tablette moet ek neem
042 Moet ek dit saam met kos neem
043 Het julle vitamiene
044 Kan jy iets aanbeveel
045 Het julle iets teen pyn
046 Het julle oogdruppels
047 Ek het nou hulp nodig
048 Bel asseblief die polisie
049 Ek het my beursie verloor
050 Iemand het hier flou geword
051 Ek het dringend 'n dokter nodig
052 Kan ek met die bestuurder praat
053 Ek bel oor my bespreking
054 Hou asseblief aan
055 Kan jy my later terugbel
056 Wie bel asseblief
057 Bel my asseblief terug
058 Ek sal jou in die aand bel
059 Ek sal jou later sms
060 Het jy my boodskap gekry
061 Stuur my 'n boodskap as jy aankom
062 Ek sal vir jou 'n foto stuur
063 Antwoord asseblief wanneer jy kan
064 Kyk na jou e-pos
065 Laat weet my wanneer jy tuis is
066 Ek sal jou vanaand boodskap
067 Stuur vir my die adres
068 Ek sal jou per boodskap laat weet
069 My foon se battery is amper pap
070 Die skerm het vasgesit
071 Hoe stel ek die wagwoord terug
072 Die klank werk nie
073 Kan jy die rekenaar herbegin
074 Ek kan nie die lêer oopmaak nie
075 Werk asseblief die sagteware op
076 Die verbinding is baie stadig
077 Hoe skakel ek dit aan
078 Hoe koppel ek aan die drukker
079 Ek voel vandag uitstekend
080 Ek is so moeg"""
LANG['gl'] = """001 Como se chama ese edificio
002 Podo facer fotos aquí
003 Vale a pena a visita guiada
004 Onde está o mellor miradoiro
005 Que idade ten este lugar
006 Está aberto os domingos
007 Quedan entradas
008 Polo que é famoso este lugar
009 Hai audioguía
010 Canto dura a visita
011 É un bo lugar para fotos
012 Déixame reenviar o correo
013 Necesito máis tempo para isto
014 Onde está a sala de reunións
015 Enviareino ao serán
016 Estou nunha reunión agora
017 Estou traballando niso agora
018 Esquecín o meu caderno
019 Cando é a próxima clase
020 Podo ir ao baño
021 Non rematei o meu traballo
022 Podes revisar a miña resposta
023 Podes darme un exemplo
024 Necesito axuda con isto
025 Podes repetir a pregunta
026 Podes dicilo outra vez
027 Que significa iso
028 Podes deletrealo para min
029 Aínda estou aprendendo
030 Podes escribilo para min
031 Podes repetilo máis despacio
032 Como se di grazas aquí
033 Dóeme moito a costas
034 Dóeme cando me movo
035 Levo todo o día esbardallando
036 Síntome moi canso
037 Teño moco
038 Necesito deitarme
039 Dóeme o estómago
040 É seguro para nenos
041 Cantos comprimidos debo tomar
042 Hai que tomalo coa comida
043 Tedes vitaminas
044 Podes recomendar algo
045 Tedes algo para a dor
046 Tedes colirio
047 Necesito axuda agora
048 Chame á policía, por favor
049 Perdín a carteira
050 Alguén desmaiouse aquí
051 Necesito un médico axiña
052 Podería falar co responsable
053 Chamo pola miña reserva
054 Agarde na liña, por favor
055 Podes chamarme máis tarde
056 Quen chama, por favor
057 Chámame de volta, por favor
058 Chamareite polo serán
059 Mandareiche unha mensaxe despois
060 Recibiches a miña mensaxe
061 Escríbeme cando cheges
062 Mandareiche unha foto
063 Responde cando poidas
064 Mira o teu correo
065 Avísame cando esteas na casa
066 Escribireiche esta noite
067 Mándame o enderezo
068 Avisareiche por mensaxe
069 A batería do teléfono está baixa
070 A pantalla quedou conxelada
071 Como restablezo o contrasinal
072 O son non funciona
073 Podes reiniciar o ordenador
074 Non podo abrir o ficheiro
075 Actualiza o software, por favor
076 A conexión é moi lenta
077 Como se acende isto
078 Como me conecto á impresora
079 Hoxe síntome moi ben
080 Estou moi canso"""
LANG['bs'] = """001 Kako se zove ta zgrada
002 Mogu li ovdje slikati
003 Vrijedi li obilazak s vodičem
004 Gdje je najbolja vidikovac
005 Koliko je staro ovo mjesto
006 Radi li nedjeljom
007 Ima li još karata
008 Po čemu je ovo mjesto poznato
009 Ima li audio vodič
010 Koliko traje obilazak
011 Je li ovo dobro mjesto za slike
012 Daj da proslijedim mejl
013 Treba mi više vremena za ovo
014 Gdje je sala za sastanke
015 Poslat ću do večeri
016 Trenutno sam na sastanku
017 Radim na tome sada
018 Svezak mi je ostao kod kuće
019 Kada je sljedeći čas
020 Mogu li na toalet
021 Posao nije završen
022 Možeš li provjeriti moj odgovor
023 Možeš li dati primjer
024 Treba mi pomoć s ovim
025 Možeš li ponoviti pitanje
026 Možeš li to ponovo reći
027 Šta to znači
028 Možeš li to slovkati
029 Još učim
030 Možeš li mi to napisati
031 Možeš li ponoviti sporije
032 Kako se ovdje kaže hvala
033 Jako me boli leđa
034 Boli kad se pomjeram
035 Kišem cijeli dan
036 Osjećam veliki umor
037 Curi mi nos
038 Moram leći
039 Boli me stomak
040 Je li ovo sigurno za djecu
041 Koliko tableta trebam uzeti
042 Trebam li uzeti uz hranu
043 Imate li vitamine
044 Možeš li nešto preporučiti
045 Imate li nešto protiv bola
046 Imate li kapi za oči
047 Treba mi pomoć odmah
048 Molim pozovite policiju
049 Nestao mi je novčanik
050 Neko je ovdje pao u nesvijest
051 Hitno mi treba doktor
052 Mogu li govoriti s odgovornom osobom
053 Zovem zbog rezervacije
054 Molim sačekajte na liniji
055 Možeš li me nazvati kasnije
056 Ko zove
057 Molim te nazovi me
058 Nazvat ću te navečer
059 Poslat ću ti poruku kasnije
060 Jesi li dobio moju poruku
061 Pošalji poruku kad stigneš
062 Poslat ću ti sliku
063 Odgovori kad budeš mogao
064 Provjeri mejl
065 Javi kad budeš kod kuće
066 Poslat ću ti poruku večeras
067 Pošalji mi adresu
068 Javit ću ti porukom
069 Baterija na telefonu je slaba
070 Ekran se zamrznuo
071 Kako da resetujem lozinku
072 Zvuk ne radi
073 Možeš li restartovati računar
074 Ne mogu otvoriti datoteku
075 Molim ažuriraj softver
076 Veza je veoma spora
077 Kako ovo uključiti
078 Kako se povezati na štampač
079 Danas se osjećam odlično
080 Obuzima me umor"""
LANG['sq'] = """001 Si quhet ajo ndërtesë
002 A mund të bëj foto këtu
003 A ia vlen turi me guidë
004 Ku është pamja më e mirë
005 Sa e vjetër është ky vend
006 A është hapur të dielave
007 A ka ende bileta
008 Për çfarë është i famshëm ky vend
009 A ka audioguidë
010 Sa zgjat turi
011 Është vend i mirë për foto
012 Më lër ta përcjell emailin
013 Më duhet më shumë kohë për këtë
014 Ku është salla e mbledhjeve
015 Do ta dërgoj deri në mbrëmje
016 Tani jam në një mbledhje
017 Tani po punoj për këtë
018 Harrova fletoren time
019 Kur është mësimi tjetër
020 A mund të dal në tualet
021 Nuk e mbarova punën
022 A mund ta kontrollosh përgjigjen time
023 A mund të më japësh një shembull
024 Kam nevojë për ndihmë me këtë
025 A mund ta përsërisësh pyetjen
026 A mund ta thuash edhe një herë
027 Çfarë do të thotë kjo
028 A mund ta gërmëzosh
029 Ende po mësoj
030 A mund ta shkruash për mua
031 A mund ta përsërisësh më ngadalë
032 Si thuhet faleminderit këtu
033 Më dhemb shumë shpina
034 Më dhemb kur lëviz
035 Kam teshtitur gjithë ditën
036 Më kap lodhje e madhe
037 Më rrjedh hunda
038 Duhet të shtrihem
039 Më dhemb stomaku
040 A është i sigurt për fëmijë
041 Sa tableta duhet të marr
042 A duhet ta marr me ushqim
043 A keni vitamina
044 A mund të më rekomandosh diçka
045 A keni diçka për dhimbjen
046 A keni pika për sytë
047 Kam nevojë për ndihmë tani
048 Ju lutem, thirrni policinë
049 Kam humbur portofolin
050 Këtu dikush ka rënë të fikët
051 Më duhet një mjek menjëherë
052 A mund të flas me përgjegjësin
053 Po telefonoj për rezervimin tim
054 Ju lutem, prisni në linjë
055 A mund të më thërrasësh më vonë
056 Kush po telefonon
057 Ju lutem, më thirr përsëri
058 Do të telefonoj në mbrëmje
059 Do të shkruaj më vonë
060 A e more mesazhin tim
061 Më shkruaj kur të mbërrish
062 Do të dërgoj një foto
063 Përgjigju kur të mundesh
064 Kontrollo emailin
065 Më njofto kur të jesh në shtëpi
066 Do të shkruaj sonte
067 Më dërgo adresën
068 Do të njoftoj me mesazh
069 Bateria e telefonit është e ulët
070 Ekrani u ngrir
071 Si e rivendos fjalëkalimin
072 Zëri nuk funksionon
073 A mund ta rinisësh kompjuterin
074 Nuk mund ta hap skedarin
075 Ju lutem, përditëso programin
076 Lidhja është shumë e ngadaltë
077 Si ta ndez këtë
078 Si lidhem me printerin
079 Sot ndihem shkëlqyeshëm
080 Më kap lodhje e madhe"""
LANG['mk'] = """001 Како се вика таа зграда
002 Смеам ли да фотографирам овде
003 Дали вреди турата со водич
004 Каде е најдобриот видиковец
005 Колку е старо ова место
006 Дали е отворено недела
007 Има ли уште билети
008 По што е познато ова место
009 Има ли аудио водич
010 Колку трае турата
011 Дали е ова добро место за слики
012 Дозволи да ја препратам е-поштата
013 Ми треба повеќе време за ова
014 Каде е салата за состаноци
015 Ќе го испратам до вечер
016 Моментално сум на состанок
017 Сега работам на тоа
018 Тетратката ми остана дома
019 Кога е следниот час
020 Може ли да одам до тоалет
021 Работата не е завршена
022 Можеш ли да го провериш одговорот
023 Можеш ли да дадеш пример
024 Ми треба помош со ова
025 Можеш ли да го повториш прашањето
026 Можеш ли да го кажеш пак
027 Што значи тоа
028 Можеш ли да го наслова
029 Сè уште учам
030 Можеш ли да ми го напишеш
031 Можеш ли да повториш побавно
032 Како се вели благодарам овде
033 Многу ме боли грбот
034 Боли кога се движам
035 Цел ден кивам
036 Ме совладува замор
037 Ми тече носот
038 Треба да легнам
039 Ме боли стомакот
040 Дали е безбедно за деца
041 Колку таблети да земам
042 Дали да се зема со храна
043 Имате ли витамини
044 Можеш ли да препорачаш нешто
045 Имате ли нешто против болка
046 Имате ли капки за очи
047 Ми треба помош веднаш
048 Ве молам, повикајте полиција
049 Ми исчезна паричникот
050 Тука некој се онесвести
051 Итно ми треба лекар
052 Може ли да зборувам со одговорниот
053 Се јавувам за резервацијата
054 Ве молам, почекајте на линија
055 Можеш ли да ми се јавиш подоцна
056 Кој се јавува
057 Те молам, јави ми се
058 Ќе ти се јавам навечер
059 Ќе ти пишам подоцна
060 Ја доби ли мојата порака
061 Пиши ми кога ќе стигнеш
062 Ќе ти испратам слика
063 Одговори кога ќе можеш
064 Провери ја е-поштата
065 Јави кога ќе си дома
066 Ќе ти пишам вечерва
067 Испрати ми ја адресата
068 Ќе те известам со порака
069 Батеријата на телефонот е слаба
070 Екранот се замрзна
071 Како да ја ресетирам лозинката
072 Звукот не работи
073 Можеш ли да го рестартираш компјутерот
074 Не можам да ја отворам датотеката
075 Ве молам, ажурирајте го софтверот
076 Врската е многу бавна
077 Како да го вклучам ова
078 Како да се поврзам со печатачот
079 Денес се чувствувам одлично
080 Ме совладува замор"""
LANG['be'] = """001 Як называецца гэты будынак
002 Ці можна тут фатаграфаваць
003 Ці варта экскурсія з гідам
004 Дзе лепшая праглядная пляцоўка
005 Колькі гадоў гэтаму месцу
006 Ці працуе па нядзелях
007 Ці засталіся білеты
008 Чым вядомае гэтае месца
009 Ці ёсць аўдыягід
010 Колькі доўжыцца экскурсія
011 Ці добрае гэта месца для здымкаў
012 Дай я перашлю ліст
013 Мне трэба больш часу на гэта
014 Дзе пакой для нарад
015 Дашлю да вечара
016 Я зараз на нарадзе
017 Я зараз працую над гэтым
018 Мой сшытак застаўся дома
019 Калі наступны ўрок
020 Ці можна выйсці ў прыбіральню
021 Праца яшчэ не скончана
022 Ці можаш праверыць мой адказ
023 Ці можаш даць прыклад
024 Мне патрэбна дапамога з гэтым
025 Ці можаш паўтарыць пытанне
026 Ці можаш сказаць яшчэ раз
027 Што гэта значыць
028 Ці можаш прагаварыць па літарах
029 Я яшчэ вучуся
030 Ці можаш гэта запісаць для мяне
031 Ці можаш паўтарыць павольней
032 Як тут сказаць дзякуй
033 Моцна баліць спіна
034 Баліць, калі рухаюся
035 Я цэлы дзень чхаю
036 Мяне агортвае стома
037 У мяне насмарк
038 Мне трэба прылегчы
039 Баліць жывот
040 Ці бяспечна гэта для дзяцей
041 Колькі таблетак прымаць
042 Ці прымаць з ежай
043 Ці ёсць у вас вітаміны
044 Ці можаш нешта параіць
045 Ці ёсць у вас нешта ад болю
046 Ці ёсць у вас кроплі для вачэй
047 Мне патрэбна дапамога зараз
048 Калі ласка, выклічце міліцыю
049 Мой кашалёк прапаў
050 Тут некаму стала дрэнна
051 Мне тэрмінова патрэбны доктар
052 Ці можна пагаварыць з адказным
053 Тэлефаную наконт браніравання
054 Калі ласка, не кладзіце трубку
055 Ці можаш пазваніць мне пазней
056 Хто тэлефануе
057 Калі ласка, пазвані мне
058 Пазваню табе ўвечары
059 Напішу табе пазней
060 Ці атрымаў ты маё паведамленне
061 Напішы, калі прыедзеш
062 Дашлю табе фота
063 Адкажы, калі зможаш
064 Праверы пошту
065 Скажы, калі будзеш дома
066 Напішу табе сёння ўвечары
067 Дашлі мне адрас
068 Паведамлю паведамленнем
069 Батарэя тэлефона разраджана
070 Экран завіс
071 Як скінуць пароль
072 Гук не працуе
073 Ці можаш перазагрузіць кампутар
074 Не магу адчыніць файл
075 Калі ласка, абнові праграму
076 Злучэнне вельмі павольнае
077 Як гэта ўключыць
078 Як падключыцца да прынтара
079 Сёння я адчуваю сябе выдатна
080 Мяне агортвае стома"""
T = build(LANG, A, B)
