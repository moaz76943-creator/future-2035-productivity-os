"""Phrases batch 33 (wave 3, Tier B): lt lv et af gl bs sq mk be, 30 short common seeds from the wave-3 list. One translation per line in the order of SEL (numbers = position in phrases25_data). Only simple, certain phrases; blank line = unsure."""
import phrases25_data as _S
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
SEL = [8, 14, 18, 19, 21, 22, 27, 33, 35, 40, 44, 45, 52, 53, 67, 68, 69, 72, 73, 74, 75, 77, 80, 81, 92, 95, 96, 97, 98]
LANG = {
'lt': """Čia gražu
Ačiū, kad palaukėte
Viskas gerai
Dar nežinau
Labas rytas visiems
Ačiū, kad atėjote
Kiek tai kainuoja
Staliuką dviem, prašau
Mes turime rezervaciją
Ar jame yra pieno
Ar tai toli
Vieną bilietą, prašau
Kelintą valandą pusryčiai
Kambaryje per daug triukšmo
Kalbėkite lėčiau, prašau
Man negera
Nuo vakar karščiuoju
Iškvieskite gydytoją
Iškvieskite greitąją pagalbą, prašau
Kažkas sužeistas
Alio, kas skambina
Luktelėkite, prašau
Ačiū už žinutę
Pasimatysime ten
Ačiū už kvietimą
Susitikime šeštą valandą
Šiandien karšta
Lis lietus
Oras keičiasi""",
'lv': """Šeit ir jauki
Paldies, ka pagaidījāt
Viss kārtībā
Es vēl nezinu
Labrīt visiem
Paldies, ka atnācāt
Cik tas maksā
Galdiņu diviem, lūdzu
Mums ir rezervācija
Vai tajā ir piens
Cik tālu tas ir
Vienu biļeti, lūdzu
Cikos ir brokastis
Istabā ir pārāk trokšņaini
Runājiet lēnāk, lūdzu
Es jūtos slikti
Kopš vakardienas man ir drudzis
Izsauciet ārstu
Izsauciet ātro palīdzību, lūdzu
Kāds ir ievainots
Hallo, kas zvana
Lūdzu, uzgaidiet brīdi
Paldies par ziņu
Tiksimies tur
Paldies par ielūgumu
Tiksimies sešos
Šodien ir karsts
Līs lietus
Laiks mainās""",
'et': """Siin on mõnus
Aitäh ootamast
See on korras
Ma ei tea veel
Tere hommikust kõigile
Aitäh, et tulite
Kui palju see maksab
Laud kahele, palun
Meil on broneering
Kas selles on piima
Kui kaugel see on
Üks pilet, palun
Mis kell on hommikusöök
Toas on liiga lärmakas
Rääkige palun aeglasemalt
Mul pole hea olla
Mul on eilsest saadik palavik
Kutsuge arst
Kutsuge palun kiirabi
Keegi on viga saanud
Halloo, kes seal on
Palun oodake hetk
Aitäh sõnumi eest
Näeme seal
Aitäh kutse eest
Kohtume kell kuus
Täna on kuum
Hakkab sadama
Ilm muutub""",
'af': """Dit is mooi hier
Dankie dat julle gewag het
Dit is reg
Ek weet nog nie
Goeiemôre almal
Dankie dat julle gekom het
Hoeveel kos dit
'n Tafel vir twee, asseblief
Ons het 'n bespreking
Bevat dit melk
Hoe ver is dit
Een kaartjie, asseblief
Hoe laat is ontbyt
Daar is te veel geraas in die kamer
Praat asseblief stadiger
Ek voel nie goed nie
Ek het sedert gister koors
Bel 'n dokter
Bel asseblief 'n ambulans
Iemand is beseer
Hallo, wie is dit
Wag asseblief 'n oomblik
Dankie vir jou boodskap
Sien jou daar
Dankie vir die uitnodiging
Kom ons ontmoet mekaar om sesuur
Dit is warm vandag
Dit gaan reën
Die weer verander""",
'gl': """Aquí está ben
Grazas por esperar
Está ben
Aínda non o sei
Bos días a todos
Grazas por vir
Canto custa isto
Unha mesa para dous, por favor
Temos unha reserva
Leva leite
A que distancia está
Un billete, por favor
A que hora é o almorzo
A habitación é demasiado ruidosa
Fale amodo, por favor
Non me atopo ben
Teño febre desde onte
Chame a un médico
Chame a unha ambulancia, por favor
Hai alguén ferido
Ola, quen é
Agarde un momento, por favor
Grazas pola túa mensaxe
Vémonos alí
Grazas polo convite
Quedamos ás seis
Hoxe fai calor
Vai chover
O tempo está cambiando""",
'bs': """Ovdje je lijepo
Hvala što ste pričekali
U redu je
Još ne znam
Dobro jutro svima
Hvala što ste došli
Koliko ovo košta
Stol za dvoje, molim
Imamo rezervaciju
Sadrži li mlijeko
Koliko je daleko
Jednu kartu, molim
U koliko sati je doručak
U sobi je previše buke
Govorite sporo, molim
Ne osjećam se dobro
Imam temperaturu od jučer
Pozovite ljekara
Pozovite hitnu pomoć, molim
Neko je povrijeđen
Halo, ko je
Pričekajte trenutak, molim
Hvala na poruci
Vidimo se tamo
Hvala na pozivu
Nađimo se u šest
Danas je vruće
Padat će kiša
Vrijeme se mijenja""",
'sq': """Këtu është bukur
Faleminderit për pritjen
Është në rregull
Ende nuk e di
Mirëmëngjes të gjithëve
Faleminderit që erdhët
Sa kushton kjo
Një tavolinë për dy, ju lutem
Kemi një rezervim
A përmban qumësht
Sa larg është
Një biletë, ju lutem
Në çfarë ore është mëngjesi
Ka shumë zhurmë në dhomë
Flisni ngadalë, ju lutem
Nuk ndihem mirë
Kam ethe që nga dje
Thirrni një mjek
Thirrni ambulancën, ju lutem
Dikush është plagosur
Alo, kush është
Prisni një çast, ju lutem
Faleminderit për mesazhin
Shihemi atje
Faleminderit për ftesën
Takohemi në orën gjashtë
Sot është nxehtë
Do të bjerë shi
Moti po ndryshon""",
'mk': """Тука е убаво
Ви благодарам за чекањето
Во ред е
Сѐ уште не знам
Добро утро на сите
Ви благодарам што дојдовте
Колку чини ова
Маса за двајца, ве молам
Имаме резервација
Дали содржи млеко
Колку е далеку
Една карта, ве молам
Во колку часот е појадокот
Собата е премногу бучна
Зборувајте полека, ве молам
Не се чувствувам добро
Имам температура од вчера
Повикајте лекар
Повикајте брза помош, ве молам
Некој е повреден
Ало, кој е
Почекајте момент, ве молам
Благодарам за пораката
Се гледаме таму
Благодарам за поканата
Да се сретнеме во шест
Денес е жешко
Ќе врне дожд
Времето се менува""",
'be': """Тут добра
Дзякуй за чаканне
Усё добра
Я яшчэ не ведаю
Добрай раніцы ўсім
Дзякуй, што прыйшлі
Колькі гэта каштуе
Столік на дваіх, калі ласка
У нас ёсць браніраванне
Ці ёсць у гэтым малако
Ці далёка да гэтага месца
Адзін квіток, калі ласка
А якой гадзіне сняданак
У нумары занадта шумна
Размаўляйце павольней, калі ласка
Мне дрэнна
У мяне тэмпература з учорашняга дня
Выклічце лекара
Выклічце хуткую дапамогу, калі ласка
Хтосьці пацярпеў
Алё, хто гэта
Пачакайце хвілінку, калі ласка
Дзякуй за паведамленне
Убачымся там
Дзякуй за запрашэнне
Сустрэнемся ў шэсць
Сёння горача
Будзе дождж
Надвор'е змяняецца""",
}
_order = [(sec, l.split('=', 1)[0]) for sec, b in _S.T.items() for l in b.split('\n')]
for _c, _b in LANG.items():
    assert len(_b.strip().split('\n')) == len(SEL), (_c, len(_b.strip().split('\n')), len(SEL))
_cols = {c: b.strip().split('\n') for c, b in LANG.items()}
T = {}
for _k, _n in enumerate(SEL):
    _sec, _en = _order[_n - 1]
    T.setdefault(_sec, []).append(_en + '=' + '|'.join(_cols[c][_k].strip() for c in LANG))
T = {s: '\n'.join(v) for s, v in T.items()}
