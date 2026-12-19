"""Phrases batch 145 (wave 7 catch-up, slice 480:523): lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w7 import build
A, B = 480, 523
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['lt'] = """001 Kaip jūsų kalba sakoma ačiū
002 Skauda galvą
003 Skauda ranką
004 Skauda dantį
005 Reikia tvarsčio
006 Kaip tai naudoti
007 Ar turite kosulio sirupo
008 Šaukite pagalbą
009 Tai skubu
010 Prašau greitai ateiti
011 Ar galite man vėliau paskambinti
012 Kas skambina
013 Dabar negaliu kalbėti
014 Prašau man paskambinti
015 Parašysiu vėliau
016 Atsiprašau už vėlyvą atsakymą
017 Mano telefonas neveikia
018 Garsas per tylus
019 Prašau atnaujinti programėlę
020 Reikia pamiegoti
021 Jaučiuosi ramiai
022 Jaučiuosi atsipalaidavęs
023 Skamba įdomiai
024 Spręsk pats
025 Neturiu pageidavimų
026 Turiu artimą draugą
027 Esame kaimynai
028 Susitinkame kas savaitę
029 Užeikite
030 Prašau prisijungti prie mūsų
031 Eikime kartu
032 Kokia šiandien diena
033 Rytoj turiu laiko
034 Turime daug laiko
035 Šiandien šilta
036 Dangus giedras
037 Labai drėgna
038 Prašau nusiplauti rankas
039 Kur rankšluostis
040 Prašau nušluostyti stalą
041 Keliuosi anksti
042 Valau dantis
043 Pietauju vidurdienį"""
LANG['lv'] = """001 Kā jūsu valodā saka paldies
002 Sāp galva
003 Sāp roka
004 Sāp zobs
005 Man vajag pārsēju
006 Kā to lietot
007 Vai jums ir klepus sīrups
008 Sauciet palīgā
009 Tas ir steidzami
010 Lūdzu, nāciet ātri
011 Vai vari man vēlāk piezvanīt
012 Kas zvana
013 Tagad nevaru runāt
014 Lūdzu, piezvani man
015 Es tev vēlāk uzrakstīšu
016 Atvaino par vēlo atbildi
017 Mans telefons nedarbojas
018 Skaņa ir par klusu
019 Lūdzu, atjauniniet lietotni
020 Man vajag izgulēties
021 Jūtos mierīgi
022 Jūtu atslābumu
023 Izklausās interesanti
024 Kā tu vēlies
025 Man nav īpašu vēlmju
026 Man ir tuvs draugs
027 Mēs esam kaimiņi
028 Mēs satiekamies katru nedēļu
029 Nāc iekšā
030 Lūdzu, pievienojies mums
031 Iesim kopā
032 Kāda šodien ir diena
033 Rīt man ir laiks
034 Mums ir daudz laika
035 Šodien ir silts
036 Debesis ir skaidras
037 Ir ļoti mitrs
038 Lūdzu, nomazgā rokas
039 Kur ir dvielis
040 Lūdzu, notīri galdu
041 Es agri celos
042 Es tīru zobus
043 Pusdienoju pusdienlaikā"""
LANG['et'] = """001 Kuidas teie keeles öeldakse aitäh
002 Pea valutab
003 Käsi valutab
004 Hammas valutab
005 Vajan sidet
006 Kuidas seda kasutada
007 Kas teil on köhasiirupit
008 Kutsuge abi
009 See on kiire
010 Palun tulge kiiresti
011 Kas saad mulle hiljem helistada
012 Kes helistab
013 Praegu ei saa rääkida
014 Palun helista mulle
015 Kirjutan sulle hiljem
016 Vabandust hilise vastuse pärast
017 Mu telefon ei tööta
018 Heli on liiga vaikne
019 Palun uuenda rakendust
020 Vajan und
021 Tunnen end rahulikult
022 Tunnen end lõdvestunult
023 See kõlab huvitavalt
024 Otsusta ise
025 Mul pole eelistust
026 Mul on lähedane sõber
027 Oleme naabrid
028 Kohtume iga nädal
029 Tule sisse
030 Palun liitu meiega
031 Lähme koos
032 Mis päev täna on
033 Homme on mul aega
034 Meil on palju aega
035 Täna on soe
036 Taevas on selge
037 On väga niiske
038 Palun pese käsi
039 Kus on rätik
040 Palun pühi laud puhtaks
041 Tõusen vara
042 Pesen hambaid
043 Söön keskpäeval lõunat"""
LANG['af'] = """001 Hoe sê mens dankie in jou taal
002 My kop is seer
003 My arm is seer
004 My tand is seer
005 Ek het 'n verband nodig
006 Hoe moet ek dit gebruik
007 Het julle hoesstroop
008 Roep om hulp
009 Dit is dringend
010 Kom asseblief gou
011 Kan jy my later bel
012 Wie bel
013 Ek kan nou nie praat nie
014 Bel my asseblief
015 Ek sal jou later skryf
016 Jammer oor die laat antwoord
017 My foon werk nie
018 Die klank is te sag
019 Werk asseblief die toepassing by
020 Ek het slaap nodig
021 Ek voel kalm
022 Ek voel ontspanne
023 Dit klink interessant
024 Dit hang van jou af
025 Ek het geen voorkeur nie
026 Ek het 'n goeie vriend
027 Ons is bure
028 Ons ontmoet elke week
029 Kom in
030 Sluit asseblief by ons aan
031 Kom ons gaan saam
032 Watter dag is dit
033 Ek is môre vry
034 Ons het baie tyd
035 Dit is vandag warm
036 Die lug is helder
037 Dit is baie vogtig
038 Was asseblief jou hande
039 Waar is die handdoek
040 Maak asseblief die tafel skoon
041 Ek staan vroeg op
042 Ek borsel my tande
043 Ek eet middagete teen twaalf"""
LANG['gl'] = """001 Como se di grazas na túa lingua
002 Dóeme a cabeza
003 Dóeme o brazo
004 Dóeme o dente
005 Necesito unha venda
006 Como debo usalo
007 Ten xarope para a tose
008 Pide axuda
009 É urxente
010 Ven axiña, por favor
011 Podes chamarme máis tarde
012 Quen chama
013 Agora non podo falar
014 Chámame, por favor
015 Escribireiche máis tarde
016 Desculpa a resposta tardía
017 O meu teléfono non funciona
018 O son está moi baixo
019 Actualiza a aplicación, por favor
020 Necesito durmir
021 Sinto calma
022 Sinto relaxación
023 Soa interesante
024 Como ti queiras
025 Non teño preferencia
026 Teño un amigo achegado
027 Somos veciños
028 Vémonos cada semana
029 Pasa
030 Únete a nós, por favor
031 Imos xuntos
032 Que día é hoxe
033 Mañá estou libre
034 Temos tempo de sobra
035 Hoxe fai calor
036 O ceo está despexado
037 Hai moita humidade
038 Lava as mans, por favor
039 Onde está a toalla
040 Limpa a mesa, por favor
041 Levántome cedo
042 Lavo os dentes
043 Xanto ao mediodía"""
LANG['bs'] = """001 Kako se kaže hvala na vašem jeziku
002 Boli me glava
003 Boli me ruka
004 Boli me zub
005 Treba mi zavoj
006 Kako da ga koristim
007 Imate li sirup za kašalj
008 Zovite pomoć
009 Hitno je
010 Molim dođite brzo
011 Možeš li me nazvati kasnije
012 Ko zove
013 Sada ne mogu govoriti
014 Molim nazovi me
015 Javit ću ti se kasnije
016 Izvini na kasnom odgovoru
017 Telefon mi ne radi
018 Zvuk je pretih
019 Molim ažurirajte aplikaciju
020 Treba mi malo sna
021 Osjećam smirenost
022 Osjećam opuštenost
023 Zvuči zanimljivo
024 Na tebi je
025 Nemam preferencije
026 Imam bliskog prijatelja
027 Mi smo susjedi
028 Sastajemo se svake sedmice
029 Uđi
030 Molim pridruži nam se
031 Idemo zajedno
032 Koji je danas dan
033 Sutra imam vremena
034 Imamo dosta vremena
035 Danas je toplo
036 Nebo je vedro
037 Jako je vlažno
038 Molim operi ruke
039 Gdje je peškir
040 Molim obriši sto
041 Rano ustajem
042 Perem zube
043 Ručam u podne"""
LANG['sq'] = """001 Si thuhet faleminderit në gjuhën tuaj
002 Më dhemb koka
003 Më dhemb krahu
004 Më dhemb dhëmbi
005 Më duhet një fashë
006 Si ta përdor
007 A keni shurup për kollën
008 Thirrni ndihmë
009 Është urgjente
010 Ju lutem, ejani shpejt
011 A mund të më telefonosh më vonë
012 Kush po telefonon
013 Tani nuk mund të flas
014 Ju lutem, më telefononi
015 Do të të shkruaj më vonë
016 Më fal për përgjigjen e vonuar
017 Telefoni im nuk funksionon
018 Zëri është shumë i ulët
019 Ju lutem, përditësoni aplikacionin
020 Më duhet pak gjumë
021 Ndiej qetësi
022 Ndiej çlodhje
023 Tingëllon interesante
024 Si të duash ti
025 Nuk kam preferencë
026 Kam një shok të ngushtë
027 Jemi fqinjë
028 Takohemi çdo javë
029 Hyr brenda
030 Ju lutem, bashkohuni me ne
031 Të shkojmë së bashku
032 Çfarë dite është sot
033 Nesër kam kohë
034 Kemi shumë kohë
035 Sot është ngrohtë
036 Qielli është i kthjellët
037 Është shumë lagësht
038 Ju lutem, lani duart
039 Ku është peshqiri
040 Ju lutem, pastroni tavolinën
041 Ngrihem herët
042 Laj dhëmbët
043 Drekoj në mesditë"""
LANG['mk'] = """001 Како се вели благодарам на вашиот јазик
002 Ме боли главата
003 Ме боли раката
004 Ме боли забот
005 Ми треба завој
006 Како да го користам
007 Имате ли сируп за кашлица
008 Повикајте помош
009 Итно е
010 Те молам, дојди брзо
011 Можеш ли да ми се јавиш подоцна
012 Кој се јавува
013 Сега не можам да зборувам
014 Те молам, јави ми се
015 Ќе ти пишам подоцна
016 Извини за доцниот одговор
017 Телефонот не ми работи
018 Звукот е премногу тивок
019 Те молам, ажурирај ја апликацијата
020 Ми треба малку сон
021 Се чувствувам мирно
022 Се чувствувам опуштено
023 Звучи интересно
024 Како сакаш ти
025 Немам преференција
026 Имам близок пријател
027 Ние сме соседи
028 Се среќаваме секоја недела
029 Влези
030 Те молам, придружи ни се
031 Да одиме заедно
032 Кој ден е денес
033 Утре имам време
034 Имаме многу време
035 Денес е топло
036 Небото е ведро
037 Многу е влажно
038 Те молам, измиј ги рацете
039 Каде е пешкирот
040 Те молам, исчисти ја масата
041 Станувам рано
042 Ги мијам забите
043 Ручам напладне"""
LANG['be'] = """001 Як сказаць дзякуй на вашай мове
002 Баліць галава
003 Баліць рука
004 Баліць зуб
005 Мне патрэбны бінт
006 Як мне гэтым карыстацца
007 Ці ёсць сіроп ад кашлю
008 Клічце на дапамогу
009 Гэта тэрмінова
010 Калі ласка, прыходзьце хутчэй
011 Ці можаш пазваніць мне пазней
012 Хто тэлефануе
013 Зараз не магу размаўляць
014 Калі ласка, пазваніце мне
015 Напішу табе пазней
016 Прабач за позні адказ
017 Мой тэлефон не працуе
018 Гук занадта ціхі
019 Абнавіце, калі ласка, праграму
020 Мне трэба паспаць
021 Адчуваю спакой
022 Адчуваю расслабленасць
023 Гучыць цікава
024 Як хочаш ты
025 У мяне няма пераваг
026 У мяне ёсць блізкі сябар
027 Мы суседзі
028 Мы сустракаемся кожны тыдзень
029 Заходзьце
030 Далучайцеся да нас, калі ласка
031 Пойдзем разам
032 Які сёння дзень
033 Заўтра ў мяне ёсць час
034 У нас шмат часу
035 Сёння цёпла
036 Неба чыстае
037 Вельмі вільготна
038 Памыйце рукі, калі ласка
039 Дзе ручнік
040 Пратрыце стол, калі ласка
041 Я ўстаю рана
042 Я чышчу зубы
043 Абедаю апоўдні"""
T = build(LANG, A, B)
