"""Phrases batch 92 (wave 5, slice 554:592): pl tr uk cs sv. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 554, 592
CODES = ['pl', 'tr', 'uk', 'cs', 'sv']
SCRIPT = {'pl': 'Latn', 'tr': 'Latn', 'uk': 'Cyrl', 'cs': 'Latn', 'sv': 'Latn'}
LANG = {}
LANG['pl'] = """001 Proszę, udostępnij mi plik
002 Wycisz telefon
003 Cieszę się twoim szczęściem
004 Niech nowy dom przyniesie ci szczęście
005 Rób to krok po kroku
006 Trzymaj się, jesteś już blisko
007 Chcę przedstawić ci mojego przyjaciela
008 Co robisz w wolnym czasie
009 Wygląda na to, że będzie padać
010 Czekamy już ponad godzinę
011 Pozwól mi to przemyśleć, odezwę się
012 Jakie są główne zalety tej opcji
013 Zadbajmy, by obie strony były zadowolone
014 W pasie jest trochę za ciasne
015 Staram się robić dziesięć tysięcy kroków dziennie
016 Czy mogę prosić o koc i poduszkę
017 Czy możecie przechować mój bagaż przez kilka godzin
018 W prysznicu nie ma ciepłej wody
019 Czy mogę przedłużyć pobyt o jedną noc
020 Chcę wynająć samochód na trzy dni
021 Czy macie mapę miasta
022 Wrócę do Pana w tej sprawie
023 Zajmę się tym od razu
024 Szybko się uczę, dobrze pracuję w zespole
025 Jakie umiejętności Pan wnosi
026 Jak wygląda tu typowy dzień
027 Oddzwonię za dziesięć minut
028 Zadzwonię z lepszego miejsca
029 Wyślę ci szczegóły w wiadomości po tej rozmowie
030 Daj znać, jeśli czegoś jeszcze potrzebujesz
031 Powiedz proszę, co ci odpowiada
032 Kolega jest w kopii tej wiadomości
033 Odezwę się do jutra
034 Proszę podnieść rękę, jeśli ma Pan pytanie
035 Test oceniono wysoko
036 Zdrzemnę się chwilę
037 Pójdźmy na piknik do parku
038 Czy masz ładowarkę, którą mogę pożyczyć"""
LANG['tr'] = """001 Lütfen dosyayı benimle paylaş
002 Telefonunu sessize al
003 Senin adına çok mutlu oldum
004 Yeni evin sana mutluluk getirsin
005 Her seferinde tek bir adım at
006 Devam et, neredeyse geldin
007 Seni arkadaşımla tanıştırmak istiyorum
008 Boş zamanlarında ne yaparsın
009 Yağmur yağacak gibi görünüyor
010 Bir saatten fazladır bekliyoruz
011 Düşüneyim, sonra sana döneyim
012 Bu seçeneğin ana faydaları ne
013 İki tarafın da memnun olduğundan emin olalım
014 Belde biraz fazla dar
015 Günde on bin adım atmaya çalışırım
016 Bir battaniye ve yastık alabilir miyim
017 Bagajımı birkaç saat muhafaza edebilir misiniz
018 Duşta sıcak su yok
019 Konaklamamı bir gece uzatabilir miyim
020 Üç günlüğüne araba kiralamak istiyorum
021 Şehrin haritası var mı
022 Bu konuda size döneceğim
023 Hemen ilgileneceğim
024 Çabuk öğrenirim ve ekiple iyi çalışırım
025 Bu role hangi becerileri katabilirsiniz
026 Burada tipik bir gün nasıl geçer
027 On dakika sonra seni geri arayacağım
028 Seni daha iyi bir yerden arayayım
029 Bu aramadan sonra ayrıntıları mesajla göndereceğim
030 Başka bir şeye ihtiyacın olursa söyle
031 Lütfen sana neyin uygun olduğunu söyle
032 Bu e-postada meslektaşımı kopyaya ekledim
033 Yarına kadar sana döneceğim
034 Sorusu olan lütfen elini kaldırsın
035 Sınavdan yüksek not aldım
036 Kısa bir şekerleme yapacağım
037 Parkta piknik yapalım
038 Ödünç alabileceğim bir şarj aletin var mı"""
LANG['uk'] = """001 Будь ласка, поділися зі мною файлом
002 Постав телефон на беззвучний режим
003 Мені так приємно за тебе
004 Нехай твій новий дім принесе тобі щастя
005 Роби все крок за кроком
006 Продовжуй, ти майже біля мети
007 Я хочу познайомити тебе зі своїм другом
008 Чим ти займаєшся у вільний час
009 Схоже, буде дощ
010 Ми чекаємо вже понад годину
011 Дай мені подумати, і я відповім
012 Які головні переваги цього варіанту
013 Переконаймося, що обидві сторони задоволені
014 У талії трохи затісно
015 Намагаюся щодня проходити десять тисяч кроків
016 Чи можна мені ковдру і подушку
017 Чи можете зберегти мій багаж на кілька годин
018 У душі немає гарячої води
019 Чи можна продовжити проживання на одну ніч
020 Я хочу взяти авто напрокат на три дні
021 У вас є мапа міста
022 Я повернуся до вас із цього питання
023 Я одразу цим займуся
024 Я швидко вчуся й добре працюю в команді
025 Які навички ви можете принести на цю посаду
026 Як виглядає звичайний день тут
027 Я передзвоню тобі за десять хвилин
028 Дозволь зателефонувати тобі з кращого місця
029 Я надішлю тобі подробиці повідомленням після цієї розмови
030 Скажи, якщо тобі потрібно ще щось
031 Скажи, будь ласка, що тобі підходить
032 Колегу додано в копію цього листа
033 Я відповім тобі до завтра
034 Підніміть руку, якщо маєте запитання
035 За тест виставлено високу оцінку
036 Я трохи подрімаю
037 Влаштуймо пікнік у парку
038 У тебе є зарядка, яку я можу позичити"""
LANG['cs'] = """001 Prosím, sdílej se mnou soubor
002 Dej telefon do tichého režimu
003 Moc mě to pro tebe těší
004 Ať ti nový domov přinese štěstí
005 Jdi krok za krokem
006 Pokračuj, už jsi skoro tam
007 Chci ti představit svého přítele
008 Co děláš ve volném čase
009 Vypadá to, že bude pršet
010 Čekáme už přes hodinu
011 Nech mě o tom přemýšlet, ozvu se
012 Jaké jsou hlavní výhody této možnosti
013 Postarejme se, aby byly obě strany spokojené
014 V pase je to trochu těsné
015 Snažím se ujít deset tisíc kroků denně
016 Mohu dostat deku a polštář
017 Můžete uschovat moje zavazadla na pár hodin
018 Ve sprše není teplá voda
019 Mohu prodloužit pobyt o jednu noc
020 Chci auto k pronájmu na tři dny
021 Máte mapu města
022 K tomu se vám ozvu
023 Hned se o to postarám
024 Rychle se učím a dobře pracuji v týmu
025 Jaké dovednosti můžete do této role přinést
026 Jak vypadá tady typický den
027 Zavolám ti zpátky za deset minut
028 Zavolám ti z lepšího místa
029 Podrobnosti ti pošlu v zprávě po tomto hovoru
030 Dej vědět, kdyby bylo třeba něco dalšího
031 Řekni prosím, co ti vyhovuje
032 Kolega je v kopii tohoto e-mailu
033 Ozvu se ti do zítřka
034 Zvedněte ruku, pokud máte otázku
035 Z testu mám vysokou známku
036 Chvilku si zdřímnu
037 Pojďme na piknik do parku
038 Máš nabíječku, kterou si mohu půjčit"""
LANG['sv'] = """001 Dela filen med mig, tack
002 Sätt telefonen på ljudlöst
003 Jag är så glad för din skull
004 Må ditt nya hem ge dig lycka
005 Ta det ett steg i taget
006 Fortsätt, du är nästan framme
007 Jag vill att du träffar min vän
008 Vad gör du på fritiden
009 Det ser ut som att det ska regna
010 Vi har väntat i över en timme
011 Låt mig tänka på det så återkommer jag
012 Vilka är de främsta fördelarna med detta alternativ
013 Låt oss se till att båda sidor är nöjda
014 Det sitter lite för tight i midjan
015 Jag försöker gå tiotusen steg om dagen
016 Kan jag få en filt och en kudde
017 Kan ni förvara mitt bagage några timmar
018 Det finns inget varmvatten i duschen
019 Kan jag förlänga min vistelse med en natt
020 Jag vill hyra en bil i tre dagar
021 Har ni en karta över staden
022 Jag återkommer till dig om det
023 Jag tar hand om det direkt
024 Jag lär mig snabbt och jobbar bra i team
025 Vilka färdigheter kan du bidra med till rollen
026 Hur ser en vanlig dag ut här
027 Jag ringer upp dig om tio minuter
028 Låt mig ringa dig från ett bättre ställe
029 Jag skickar dig detaljerna i ett meddelande efter det här samtalet
030 Säg till om du behöver något mer
031 Säg gärna vad som passar dig
032 Jag har satt min kollega på kopia
033 Jag återkommer till dig senast i morgon
034 Räck upp handen om du har en fråga
035 Jag fick högt betyg på provet
036 Jag tar en snabb tupplur
037 Låt oss åka på picknick i parken
038 Har du en laddare som jag kan få låna"""
T = build(LANG, A, B)
