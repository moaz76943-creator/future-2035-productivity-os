"""Phrases batch 31 (wave 3): sr sl nb fil. One translation per line in the order of phrases25_data; gender-neutral wording; blank line = unsure."""
from w3 import build
CODES = ['sr', 'sl', 'nb', 'fil']
SCRIPT = {'sr': 'Cyrl', 'sl': 'Latn', 'nb': 'Latn', 'fil': 'Latn'}
LANG = {
'sr': """Лепо је видети те
Пријатно вече
Поздрави своју породицу
Драго ми је што сам овде
Овде сам тек недавно
Имам два брата
Овде живим већ годину дана
Овде је лепо
Јеси ли одавде
Долазиш ли често овамо
Шта те доводи овамо
Срећно на испиту
Надам се да ће све проћи добро
Хвала што сте причекали
Извините на сметњи
То је моја грешка
Можете ли да отворите прозор
У реду је
Још не знам
Пусти ме да размислим
Добро јутро свима
Хвала што сте дошли
Драго ми је што смо се упознали
Где могу да нађем ципеле
Имате ли ово у плавој боји
Тражим поклон
Колико ово кошта
Могу ли ово да пробам
Имате ли другу боју
Узимам ова два
Имате ли кесу
Можете ли то да упакујете као поклон
Сто за двоје, молим
Можемо ли да седнемо поред прозора
Имамо резервацију
Молим супу
Да ли је ово јело љуто
Може ли без лука
Имам алергију на орашасте плодове
Да ли садржи млеко
Не смем да једем ништа с јајима
Можемо ли да платимо одвојено
Да ли је услуга урачуната
Колико је далеко
Једну карту, молим
Када полази следећи воз
Са ког перона полази
Колико је станица
Где је шалтер за пријаву
Пропао ми је прикључни лет
Желим да се пријавим
У колико сати је доручак
Соба је превише бучна
Могу ли да добијем још један пешкир
Смемо ли овде да фотографишемо
Каква је историја овог места
Где је најлепши поглед
Послаћу вам извештај
Јавићу вам се данас
Пошаљите то до сутра, молим
Да ли сви виде мој екран
Желим нешто да додам
С моје стране то је све
Можете ли то поново да објасните
Како се каже ова реч
Шта је за домаћи
Говорите споро, молим
Не осећам се добро
Имам температуру од јуче
Треба ми нешто за главобољу
Да ли да га узмем уз храну
Позовите лекара
Позовите хитну помоћ, молим
Неко је повређен
Хало, ко је
Могу ли да разговарам с управником
Сачекајте тренутак, молим
Можете ли да ме позовете назад
Позваћу те касније
Хвала на поруци
Видимо се тамо
Вај-фај не ради
Која је лозинка за вај-фај
Можете ли да ми помогнете са овом апликацијом
Помало ме хвата трема
И ја тако мислим
Ја то видим другачије
Како је прошао викенд
Лепо је опет те видети
Чујмо се ускоро
Хоћеш ли да дођеш
Хвала на позиву
Радо бих, али имам обавезе
Шта радиш сутра
Нађимо се у шест
Данас је вруће
Пашће киша
Време се мења
Изуј ципеле, молим те
Можеш ли да упалиш светло
Ја ћу да оперем судове
Сваког јутра перем лице
Из куће одлазим у осам
Обично кувам код куће""",
'sl': """Lepo te je videti
Prijeten večer
Pozdravi svojo družino
Veseli me, da sem tukaj
Tu sem šele nedavno
Imam dva brata
Tu živim že eno leto
Tukaj je lepo
Si od tod
Pogosto prihajaš sem
Kaj te pripelje sem
Srečno pri izpitu
Upam, da bo vse dobro
Hvala, ker ste počakali
Oprostite za motnjo
To je moja napaka
Bi lahko odprli okno
V redu je
Še ne vem
Naj premislim
Dobro jutro vsem
Hvala, da ste prišli
Veseli me, da vas spoznam
Kje najdem čevlje
Imate to v modri barvi
Iščem darilo
Koliko to stane
Lahko to pomerim
Imate to v drugi barvi
Vzamem ta dva
Imate vrečko
Lahko to zapakirate kot darilo
Mizo za dva, prosim
Lahko sedimo ob oknu
Imamo rezervacijo
Juho, prosim
Je ta jed pekoča
Lahko brez čebule
Imam alergijo na oreščke
Ali vsebuje mleko
Ne smem jesti ničesar z jajci
Lahko plačamo ločeno
Je postrežba všteta
Kako daleč je
Eno vozovnico, prosim
Kdaj odpelje naslednji vlak
Iz katerega perona odpelje
Koliko postaj je
Kje je okence za prijavo
Povezava mi je ušla
Želim se prijaviti
Ob kateri uri je zajtrk
Soba je preglasna
Lahko dobim še eno brisačo
Smemo tukaj fotografirati
Kakšna je zgodovina tega kraja
Kje je najlepši razgled
Poročilo vam pošljem
Danes se vam oglasim
Pošljite to do jutri, prosim
Ali vsi vidijo moj zaslon
Želim nekaj dodati
S moje strani je to vse
Lahko to razložite še enkrat
Kako se reče ta beseda
Kaj je za domačo nalogo
Govorite počasi, prosim
Ne počutim se dobro
Od včeraj imam vročino
Potrebujem nekaj proti glavobolu
Ali naj to vzamem s hrano
Pokličite zdravnika
Pokličite reševalce, prosim
Nekdo je poškodovan
Halo, kdo je
Lahko govorim z vodjo
Počakajte trenutek, prosim
Lahko me pokličete nazaj
Pokličem te pozneje
Hvala za sporočilo
Se vidimo tam
Wi-Fi ne deluje
Kakšno je geslo za Wi-Fi
Mi lahko pomagate s to aplikacijo
Imam malo treme
Tudi jaz tako mislim
Jaz to vidim drugače
Kakšen je bil vikend
Lepo te je spet videti
Kmalu se spet slišimo
Ali greš zraven
Hvala za povabilo
Z veseljem, a imam obveznosti
Kaj počneš jutri
Dobimo se ob šestih
Danes je vroče
Deževalo bo
Vreme se spreminja
Sezuj čevlje, prosim
Lahko prižgeš luč
Jaz bom pomil posodo
Vsako jutro si umijem obraz
Od doma odidem ob osmih
Običajno kuham doma""",
'nb': """Hyggelig å se deg
Ha en fin kveld
Hils familien din fra meg
Jeg er glad for å være her
Jeg er ny her
Jeg har to brødre
Jeg har bodd her i ett år
Det er fint her
Er du herfra
Kommer du ofte hit
Hva bringer deg hit
Lykke til med eksamen
Jeg håper alt går bra
Takk for at dere ventet
Beklager at jeg forstyrrer
Jeg gjorde en feil
Kan dere åpne vinduet
Det går bra
Jeg vet ikke ennå
La meg tenke på det
God morgen alle sammen
Takk for at dere kom
Hyggelig å møte dere
Hvor finner jeg sko
Har dere denne i blått
Jeg leter etter en gave
Hvor mye koster denne
Kan jeg prøve denne
Har dere den i en annen farge
Jeg tar disse to
Har dere en pose
Kan dere pakke den inn som gave
Et bord for to, takk
Kan vi sitte ved vinduet
Vi har en reservasjon
Jeg vil gjerne ha suppen
Er denne retten sterk
Kan jeg få den uten løk
Jeg er allergisk mot nøtter
Inneholder den melk
Jeg kan ikke spise noe med egg
Kan vi betale hver for oss
Er service inkludert
Hvor langt er det
En billett, takk
Når går neste tog
Fra hvilket spor går det
Hvor mange stopp er det
Hvor er innsjekkingsskranken
Jeg rakk ikke tilkoblingen
Jeg vil gjerne sjekke inn
Når er det frokost
Rommet er for bråkete
Kan jeg få et ekstra håndkle
Kan vi ta bilder her
Hva er historien til dette stedet
Hvor er den beste utsikten
Jeg sender dere rapporten
Jeg kommer tilbake til dere i dag
Send den innen i morgen, takk
Kan alle se skjermen min
Jeg vil gjerne legge til noe
Det var alt fra min side
Kan dere forklare det en gang til
Hvordan sier man dette ordet
Hva er leksa
Snakk sakte, takk
Jeg føler meg ikke bra
Jeg har hatt feber siden i går
Jeg trenger noe mot hodepine
Skal jeg ta den sammen med mat
Ring en lege
Ring en ambulanse, takk
Noen er skadd
Hallo, hvem er det
Kan jeg snakke med lederen
Vent et øyeblikk, takk
Kan dere ringe meg tilbake
Jeg ringer deg senere
Takk for meldingen din
Vi sees der
Wifi fungerer ikke
Hva er passordet til wifi
Kan dere hjelpe meg med denne appen
Jeg er litt nervøs
Det synes jeg også
Jeg ser det annerledes
Hvordan var helgen din
Hyggelig å se deg igjen
La oss snakke sammen snart
Vil du være med
Takk for invitasjonen
Gjerne, men jeg har andre planer
Hva gjør du i morgen
La oss møtes klokken seks
Det er varmt i dag
Det kommer til å regne
Været er i endring
Ta av deg skoene, takk
Kan du skru på lyset
Jeg tar oppvasken
Jeg vasker ansiktet hver morgen
Jeg drar hjemmefra klokken åtte
Vanligvis lager jeg mat hjemme""",
'fil': """Masaya akong makita ka
Magandang gabi
Pakikumusta mo ako sa pamilya mo
Masaya akong narito
Bago ako rito
May dalawa akong kapatid na lalaki
Isang taon na akong nakatira rito
Maganda rito
Taga-rito ka ba
Madalas ka ba rito
Ano ang dahilan ng pagpunta mo rito
Good luck sa pagsusulit mo
Sana maging maayos ang lahat
Salamat sa paghihintay
Pasensya na sa abala
Nagkamali ako
Maaari po bang buksan ang bintana
Okay lang
Hindi ko pa alam
Pag-iisipan ko muna
Magandang umaga sa lahat
Salamat po sa pagdating
Ikinagagalak kong makilala po kayo
Saan ako makakahanap ng sapatos
May kulay asul ba nito
Naghahanap ako ng regalo
Magkano ito
Maaari ko bang isukat ito
May ibang kulay ba nito
Kukunin ko ang dalawang ito
May supot po ba kayo
Maaari po bang ibalot ito bilang regalo
Mesa para sa dalawa po
Maaari po ba kaming umupo sa tabi ng bintana
May reserbasyon kami
Gusto ko po ng sabaw
Maanghang ba ang pagkaing ito
Maaari po bang walang sibuyas
Allergic ako sa mani
May gatas ba ito
Hindi ako puwedeng kumain ng may itlog
Maaari ba kaming magbayad nang hiwalay
Kasama na ba ang serbisyo
Gaano kalayo iyon
Isang tiket po
Kailan aalis ang susunod na tren
Saang platform ito aalis
Ilang hintuan pa
Nasaan ang check-in counter
Hindi ko naabutan ang konektadong biyahe
Gusto kong mag-check in
Anong oras ang almusal
Masyadong maingay ang kuwarto
Maaari po bang humingi ng dagdag na tuwalya
Maaari bang kumuha ng litrato rito
Ano ang kasaysayan ng lugar na ito
Saan ang pinakamagandang tanawin
Ipapadala ko po sa inyo ang ulat
Babalikan ko po kayo ngayong araw
Pakipadala po ito bago bukas
Nakikita ba ng lahat ang screen ko
May gusto po akong idagdag
Iyon na po ang lahat mula sa akin
Maaari po bang ipaliwanag muli
Paano sinasabi ang salitang ito
Ano ang takdang-aralin
Pakibagalan po ang pananalita
Masama ang pakiramdam ko
May lagnat ako mula kahapon
Kailangan ko ng gamot sa sakit ng ulo
Iinumin ko ba ito kasabay ng pagkain
Tumawag kayo ng doktor
Pakitawag po ang ambulansya
May nasaktan
Hello, sino ito
Maaari ko bang makausap ang manager
Sandali lang po
Maaari po ba ninyo akong tawagan pabalik
Tatawagan kita mamaya
Salamat sa mensahe mo
Magkita tayo roon
Hindi gumagana ang Wi-Fi
Ano ang password ng Wi-Fi
Maaari po ba ninyo akong tulungan sa app na ito
Medyo kinakabahan ako
Ganoon din ang akala ko
Iba ang tingin ko rito
Kumusta ang weekend mo
Masaya akong makita ka ulit
Mag-usap tayo ulit sa lalong madaling panahon
Gusto mo bang sumama
Salamat sa imbitasyon
Gusto ko sana, pero may lakad ako
Ano ang gagawin mo bukas
Magkita tayo nang alas-seis
Mainit ngayon
Uulan na
Nagbabago ang panahon
Pakihubad ang sapatos mo
Maaari mo bang buksan ang ilaw
Ako ang maghuhugas ng pinggan
Naghihilamos ako tuwing umaga
Umaalis ako ng bahay nang alas-otso
Karaniwang nagluluto ako sa bahay""",
}
T = build(LANG)
