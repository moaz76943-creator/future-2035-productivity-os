"""Phrases batch 110 (wave 6, slice 80:160): sr sl nb fil. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 80, 160
CODES = ['sr', 'sl', 'nb', 'fil']
SCRIPT = {'sr': 'Cyrl', 'sl': 'Latn', 'nb': 'Latn', 'fil': 'Latn'}
LANG = {}
LANG['sr'] = """001 Колико кошта ово
002 Имате ли студентски попуст
003 Ово је сувише широко
004 Свиђа ми се боја
005 Имате ли ово у црној
006 Мало је кратко
007 Где могу ово да пробам
008 Таман је
009 Кесу, молим
010 Задржите кусур
011 Могу ли да добијем поклон рачун
012 Могу ли да платим на каси
013 Имате ли кесу за ово
014 Могу ли да добијем кесу за ово
015 Можемо ли да седнемо напољу
016 Можемо ли да добијемо мирнији сто
017 Да ли је ово место заузето
018 Има нас пет
019 Можемо ли да пређемо за други сто
020 Има ли стола за четворо
021 Желели бисмо сто поред прозора
022 Узећу супу
023 Могу ли да добијем мало воде
024 Без лука, молим
025 Које је јело дана
026 Узећу исто
027 Спремни смо да наручимо
028 Можемо ли да добијемо још хлеба
029 Служи ли се са пиринчем
030 То је све, хвала
031 Могу ли поново да видим мени
032 Рибу, молим
033 Да ли ово садржи орахе
034 Имате ли јела без глутена
035 Имам алергију на морске плодове
036 Без шећера, молим
037 Да ли је ово погодно за децу
038 Волим мање соли
039 Има ли нечег без белог лука
040 Поделимо рачун
041 Ово плаћам ја
042 Могу ли да добијем признаницу
043 Оброк је био одличан
044 Желели бисмо сада да платимо
045 Рачун, молим
046 Хвала, било је дивно
047 Можемо ли да платимо одвојено
048 Храна је била веома укусна
049 Којим путем до станице
050 С ваше леве стране је
051 Колико траје пешице
052 Има ли пречица
053 Да ли је близу трга
054 Да ли је то дуго пешачење
055 Где је најближи излаз
056 Где стаје овај аутобус
057 У колико сати иде последњи воз
058 Колико кошта дневна карта
059 Да ли овај воз стаје на аеродрому
060 Пробудите ме на следећој станици
061 Која линија иде до центра
062 Морам ли да преседам
063 Који аутобус иде до музеја
064 Где треба да изађем
065 Где је излаз за укрцавање
066 Кофер ми је нестао
067 Је ли ово ред за проверу
068 Морам да променим седиште
069 Када почиње укрцавање
070 Где могу да нађем колица
071 Да ли је мој лет на време
072 Где је сала за долазак
073 Где се пријављујем
074 Мој лет полеће у подне
075 Имам резервацију за вечерас
076 Могу ли да добијем јутарњи позив
077 Могу ли да добијем још један пешкир
078 Могу ли да оставим торбу овде
079 Могу ли да добијем мирнију собу
080 Могу ли да добијем додатне јастуке"""
LANG['sl'] = """001 Koliko stane to
002 Imate študentski popust
003 Je preohlapno
004 Všeč mi je barva
005 Ali imate v črni barvi
006 Malo je kratko
007 Kje lahko to pomerim
008 Prav pride
009 Vrečko, prosim
010 Ostanek obdržite
011 Ali lahko dobim darilni račun
012 Ali lahko plačam pri blagajni
013 Imate vrečko za to
014 Ali lahko dobim vrečko za to
015 Ali lahko sedimo zunaj
016 Ali lahko dobimo mirnejšo mizo
017 Je ta sedež zaseden
018 Nas je pet
019 Ali lahko gremo k drugi mizi
020 Je miza za štiri
021 Želeli bi mizo ob oknu
022 Prosim za juho
023 Ali lahko dobim malo vode
024 Brez čebule, prosim
025 Kaj je jed dneva
026 Prosim za isto
027 Pripravljeni smo naročiti
028 Ali lahko dobimo še kruha
029 Ali ga strežete z rižem
030 To je vse, hvala
031 Ali lahko znova vidim jedilnik
032 Prosim za ribo
033 Ali to vsebuje oreščke
034 Imate jedi brez glutena
035 Imam alergijo na školjke
036 Brez sladkorja, prosim
037 Je to primerno za otroke
038 Raje imam manj soli
039 Je kaj brez česna
040 Razdelimo račun
041 To plačam jaz
042 Ali lahko dobim račun
043 Obrok je bil odličen
044 Želimo plačati zdaj
045 Račun, prosim
046 Hvala, bilo je čudovito
047 Ali lahko plačamo ločeno
048 Hrana je bila zelo okusna
049 V katero smer je postaja
050 Na vaši levi strani je
051 Koliko traja peš
052 Je kakšna bližnjica
053 Je blizu trga
054 Je to dolg sprehod
055 Kje je najbližji izhod
056 Kje ustavi ta avtobus
057 Kdaj odpelje zadnji vlak
058 Koliko stane dnevna vozovnica
059 Ali ta vlak ustavi na letališču
060 Zbudite me na naslednji postaji
061 Katera linija pelje v center
062 Ali moram prestopiti
063 Kateri avtobus pelje do muzeja
064 Kje moram izstopiti
065 Kje so vrata za vkrcanje
066 Kovček se mi je izgubil
067 Je to vrsta za varnostni pregled
068 Moram zamenjati sedež
069 Kdaj se začne vkrcavanje
070 Kje najdem voziček
071 Ali moj let leti pravočasno
072 Kje je prihodna dvorana
073 Kje se prijavim
074 Moj let odleti opoldne
075 Imam rezervacijo za nocoj
076 Ali lahko dobim budilni klic
077 Ali lahko dobim še eno brisačo
078 Ali lahko tukaj pustim torbo
079 Ali lahko dobim mirnejšo sobo
080 Ali lahko dobim dodatne blazine"""
LANG['nb'] = """001 Hva koster denne
002 Har dere studentrabatt
003 Den er for løs
004 Jeg liker fargen
005 Har dere den i svart
006 Den er litt kort
007 Hvor kan jeg prøve denne
008 Den passer akkurat
009 Jeg vil gjerne ha en pose
010 Behold vekslepengene
011 Kan jeg få en gavekvittering
012 Kan jeg betale i kassen
013 Har dere en pose til dette
014 Kan jeg få en pose til dette
015 Kan vi sitte ute
016 Kan vi få et roligere bord
017 Er denne plassen opptatt
018 Vi er fem personer
019 Kan vi flytte til et annet bord
020 Er det et bord til fire
021 Vi vil ha et bord ved vinduet
022 Jeg tar suppen
023 Kan jeg få litt vann
024 Jeg vil gjerne ha den uten løk
025 Hva er dagens rett
026 Kan jeg få det samme
027 Vi er klare til å bestille
028 Kan vi få mer brød
029 Serveres den med ris
030 Det var alt, takk
031 Kan jeg få se menyen igjen
032 Jeg vil gjerne ha fisken
033 Inneholder dette nøtter
034 Har dere glutenfrie alternativer
035 Jeg er allergisk mot skalldyr
036 Uten sukker, takk
037 Er dette egnet for barn
038 Jeg foretrekker mindre salt
039 Er det noe uten hvitløk
040 La oss dele regningen
041 Jeg betaler for denne
042 Kan jeg få en kvittering
043 Maten var utmerket
044 Vi vil gjerne betale nå
045 Regningen, takk
046 Takk, det var herlig
047 Kan vi få separate regninger
048 Maten var veldig god
049 Hvilken vei er det til stasjonen
050 Den er til venstre
051 Hvor lang tid tar det til fots
052 Finnes det en snarvei
053 Er det nær torget
054 Er det en lang gåtur
055 Hvor er nærmeste utgang
056 Hvor stopper denne bussen
057 Når går siste tog
058 Hva koster en dagsbillett
059 Stopper dette toget på flyplassen
060 Vekk meg ved neste stopp
061 Hvilken linje går til sentrum
062 Må jeg bytte tog
063 Hvilken buss går til museet
064 Hvor skal jeg gå av
065 Hvor er avgangsutgangen
066 Kofferten min er borte
067 Er dette køen til sikkerhetskontrollen
068 Jeg må bytte sete
069 Når starter ombordstigningen
070 Hvor finner jeg en tralle
071 Er flyet mitt i rute
072 Hvor er ankomsthallen
073 Hvor sjekker jeg inn
074 Flyet mitt går ved middagstid
075 Jeg har en bestilling for i kveld
076 Kan jeg få en vekking
077 Kan jeg få et håndkle til
078 Kan jeg la vesken bli her
079 Kan jeg få et roligere rom
080 Kan jeg få ekstra puter"""
LANG['fil'] = """001 Magkano ito
002 May diskwento ba para sa estudyante
003 Masyadong maluwag ito
004 Gusto ko ang kulay
005 May itim ba nito
006 Medyo maikli ito
007 Saan ko ito masusukat
008 Sakto lang ito
009 Isang supot, pakiusap
010 Sa inyo na ang sukli
011 Pwede bang makahingi ng resibong pang-regalo
012 Pwede ba akong magbayad sa kahera
013 May supot ba para dito
014 Pwede bang makahingi ng supot para dito
015 Pwede ba kaming umupo sa labas
016 Pwede bang mas tahimik na mesa
017 May nakaupo na ba rito
018 Lima kaming magkakasama
019 Pwede ba kaming lumipat ng mesa
020 May mesa ba para sa apat
021 Gusto namin ng mesang malapit sa bintana
022 Sopas ang kukunin ko
023 Pwede bang makahingi ng tubig
024 Walang sibuyas, pakiusap
025 Ano ang espesyal ngayon
026 Pareho ang sa akin
027 Gusto na naming umorder
028 Pwede pa ba kaming makahingi ng tinapay
029 Inihahain ba ito kasama ng kanin
030 Iyon lang, salamat
031 Pwede ko bang makita muli ang menu
032 Isda ang gusto ko, pakiusap
033 May mani ba ito
034 May mga opsyon ba kayong walang gluten
035 Allergic ako sa lamang-dagat
036 Walang asukal, pakiusap
037 Angkop ba ito sa mga bata
038 Mas gusto ko ang mas kaunting asin
039 May pagkain ba na walang bawang
040 Hatiin natin ang bill
041 Ako ang magbabayad nito
042 Pwede bang makahingi ng resibo
043 Mahusay ang pagkaing inihain
044 Gusto na naming magbayad
045 Ang bill, pakiusap
046 Salamat, napakaganda nito
047 Pwede ba naming bayaran nang hiwalay
048 Napakasarap ng pagkain
049 Saan ang daan papuntang istasyon
050 Nasa kaliwa ninyo ito
051 Gaano katagal kung lalakarin
052 May shortcut ba
053 Malapit ba ito sa plaza
054 Malayo ba itong lakarin
055 Nasaan ang pinakamalapit na labasan
056 Saan humihinto ang bus na ito
057 Anong oras ang huling tren
058 Magkano ang tiket sa buong araw
059 Humihinto ba sa paliparan ang tren
060 Pakigising ako sa susunod na hintuan
061 Aling linya ang papunta sa sentro
062 Kailangan ko bang magpalit ng tren
063 Aling bus ang papunta sa museo
064 Saan ako dapat bumaba
065 Nasaan ang gate ng pag-alis
066 Nawala ang maleta ko
067 Ito ba ang pila para sa seguridad
068 Kailangan kong palitan ang upuan ko
069 Anong oras magsisimula ang pagsakay
070 Saan ako makakahanap ng kariton
071 Nasa oras ba ang flight ko
072 Nasaan ang bulwagan ng pagdating
073 Saan ako magche-check in
074 Aalis ang flight ko ng tanghali
075 May reserbasyon ako para ngayong gabi
076 Pwede ba akong makahingi ng tawag-gising
077 Pwede bang makahingi ng isa pang tuwalya
078 Pwedeng iwan ang bag ko rito
079 Pwede bang mas tahimik na kuwarto
080 Pwede bang makahingi ng dagdag na unan"""
T = build(LANG, A, B)
