"""Phrases batch 96 (wave 5, slice 554:592): sr sl nb fil. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 554, 592
CODES = ['sr', 'sl', 'nb', 'fil']
SCRIPT = {'sr': 'Cyrl', 'sl': 'Latn', 'nb': 'Latn', 'fil': 'Latn'}
LANG = {}
LANG['sr'] = """001 Молим те, подели датотеку са мном
002 Стави телефон на тихи режим
003 Веома се радујем због тебе
004 Нека ти нови дом донесе срећу
005 Иди корак по корак
006 Настави, циљ је скоро ту
007 Желим да те упознам са пријатељем
008 Шта радиш у слободно време
009 Изгледа да ће падати киша
010 Чекамо већ више од сат времена
011 Дај ми да размислим па ћу се јавити
012 Које су главне предности ове опције
013 Побринимо се да обе стране буду задовољне
014 У струку је мало претесан
015 Трудим се да ходам десет хиљада корака дневно
016 Могу ли да добијем ћебе и јастук
017 Можете ли да чувате мој пртљаг неколико сати
018 У тушу нема топле воде
019 Могу ли да продужим боравак за једну ноћ
020 Желим да изнајмим ауто на три дана
021 Имате ли мапу града
022 Јавићу вам се у вези с тим
023 Одмах ћу се побринути за то
024 Брзо учим и добро радим у тиму
025 Које вештине можете донети на ову позицију
026 Како изгледа типичан дан овде
027 Назваћу те за десет минута
028 Дај да те назовем са бољег места
029 Послаћу ти појединости након овог позива
030 Реци ми ако ти треба још нешто
031 Реци ми молим те шта ти одговара
032 Колега је у копији ове поруке
033 Јавићу ти се до сутра
034 Подигните руку ако имате питање
035 Тест је оцењен високо
036 Одспаваћу кратко
037 Идемо на пикник у парк
038 Имаш ли пуњач који могу да користим"""
LANG['sl'] = """001 Prosim, deli datoteko z mano
002 Daj telefon na tihi način
003 Zelo se veselim zate
004 Naj ti novi dom prinese srečo
005 Pojdi korak za korakom
006 Nadaljuj, cilj je že blizu
007 Želim te seznaniti s prijateljem
008 Kaj počneš v prostem času
009 Zdi se, da bo deževalo
010 Čakamo že več kot uro
011 Naj premislim, pa se oglasim
012 Katere so glavne prednosti te možnosti
013 Poskrbimo, da bosta obe strani zadovoljni
014 V pasu je malo pretesno
015 Trudim se hoditi deset tisoč korakov na dan
016 Lahko dobim odejo in blazino
017 Lahko hranite mojo prtljago nekaj ur
018 V prhi ni tople vode
019 Lahko podaljšam bivanje za eno noč
020 Želim najeti avto za tri dni
021 Imate zemljevid mesta
022 Glede tega se vam bom oglasil
023 Takoj poskrbim za to
024 Hitro se učim in dobro delam v ekipi
025 Katere veščine lahko prinesete na to mesto
026 Kako izgleda tipičen dan tukaj
027 Poklical te bom čez deset minut
028 Naj te pokličem z boljšega mesta
029 Podrobnosti ti pošljem po tem klicu
030 Povej, če potrebuješ še kaj
031 Povej prosim, kaj ti ustreza
032 Kolega je v kopiji tega sporočila
033 Oglasim se ti do jutri
034 Dvignite roko, če imate vprašanje
035 Test je ocenjen visoko
036 Čas je za kratek dremež
037 Gremo na piknik v park
038 Imaš polnilnik, ki ga lahko uporabim"""
LANG['nb'] = """001 Del filen med meg, takk
002 Sett telefonen på lydløs
003 Jeg er så glad på dine vegne
004 Måtte det nye hjemmet gi deg lykke
005 Ta det ett skritt av gangen
006 Fortsett, du er nesten framme
007 Jeg vil gjerne presentere deg for vennen min
008 Hva gjør du på fritiden
009 Det ser ut som det skal regne
010 Vi har ventet i over en time
011 La meg tenke på det, så kommer jeg tilbake
012 Hva er de viktigste fordelene
013 La oss sørge for at begge sider er fornøyde
014 Det sitter litt for stramt i livet
015 Jeg prøver å gå ti tusen skritt om dagen
016 Kunne jeg få et teppe og en pute
017 Kan dere oppbevare bagasjen min noen timer
018 Det er ikke varmt vann i dusjen
019 Kan jeg forlenge oppholdet med en natt
020 Jeg vil gjerne leie en bil i tre dager
021 Har dere et kart over byen
022 Jeg kommer tilbake til deg om det
023 Jeg tar meg av det med en gang
024 Jeg lærer raskt og jobber godt i team
025 Hvilke ferdigheter kan du bidra med til rollen
026 Hvordan ser en typisk dag ut her
027 Jeg ringer deg tilbake om ti minutter
028 La meg ringe deg fra et bedre sted
029 Jeg sender detaljene etter denne samtalen
030 Si fra hvis du trenger noe mer
031 Si gjerne hva som passer deg
032 Jeg har satt kollegaen min på kopi
033 Jeg kommer tilbake til deg innen i morgen
034 Rekk opp hånden hvis du har et spørsmål
035 Jeg fikk høy karakter på testen
036 Jeg tar en kort lur
037 La oss dra på piknik i parken
038 Har du en lader jeg kan bruke"""
LANG['fil'] = """001 Pakibahagi sa akin ang file
002 Gawing tahimik ang telepono mo
003 Tuwang-tuwa ako para sa iyo
004 Nawa ay magdala ng saya ang bago mong bahay
005 Gawin mo ito nang paisa-isang hakbang
006 Ituloy mo, malapit ka na
007 Gusto kitang ipakilala sa kaibigan ko
008 Ano ang ginagawa mo sa libreng oras
009 Mukhang uulan
010 Mahigit isang oras na kaming naghihintay
011 Pag-iisipan ko muna at babalikan kita
012 Ano ang mga pangunahing benepisyo nito
013 Tiyakin nating kuntento ang magkabilang panig
014 Medyo masikip ito sa baywang
015 Sinusubukan kong maglakad ng sampung libong hakbang araw-araw
016 Maaari ba akong humingi ng kumot at unan
017 Maaari bang itabi ninyo ang bagahe ko
018 Walang mainit na tubig sa shower
019 Maaari bang pahabain ng isang gabi
020 Gusto kong umupa ng kotse nang tatlong araw
021 May mapa ba kayo ng lungsod
022 Babalikan ko kayo tungkol diyan
023 Aasikasuhin ko ito kaagad
024 Mabilis akong matuto at magaling sa pangkat
025 Anong mga kasanayan ang maibibigay mo
026 Ano ang karaniwang araw dito
027 Tatawagan kita pabalik sa loob ng sampung minuto
028 Tatawagan kita mula sa mas magandang lugar
029 Ipapadala ko ang mga detalye pagkatapos ng tawag
030 Sabihin mo kung may kailangan ka pa
031 Pakisabi kung ano ang bagay sa iyo
032 Isinama ko ang kasamahan ko sa kopya
033 Babalikan kita bago bukas
034 Itaas ang kamay kung may tanong
035 Mataas ang nakuha kong marka sa pagsusulit
036 Sandali akong iidlip
037 Mag-piknik tayo sa parke
038 May charger ka bang magagamit ko"""
T = build(LANG, A, B)
