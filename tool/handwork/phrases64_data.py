"""Phrases batch 64 (wave 5, slice 234:314): pl tr uk cs sv. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 234, 314
CODES = ['pl', 'tr', 'uk', 'cs', 'sv']
SCRIPT = {'pl': 'Latn', 'tr': 'Latn', 'uk': 'Cyrl', 'cs': 'Latn', 'sv': 'Latn'}
LANG = {}
LANG['pl'] = """001 Czy możesz wyjaśnić ten punkt
002 Jakie są nasze kolejne kroki
003 Przydzielmy zadania do wykonania
004 Chwileczkę, proszę
005 Czy mogę zostawić wiadomość
006 Przepraszam, rozmowa się urywa
007 Ledwo cię słyszę
008 Przepraszam, połączenie zostało przerwane
009 Dziękuję za telefon
010 Twój telefon mnie ominął
011 W załączniku znajdziesz plik
012 Dziękuję za szybką odpowiedź
013 Przepraszam za późną odpowiedź
014 Krótkie przypomnienie
015 Dziękuję za kontakt
016 Proszę zapoznaj się z dokumentem poniżej
017 Jaki jest twój kierunek studiów
018 Kiedy jest termin oddania zadania
019 Czy mogę skorzystać z twoich notatek
020 Egzamin zdany
021 Jak to się wymawia
022 W tym roku kończę studia
023 Jakie kursy masz
024 Gdzie jest sala wykładowa
025 Czy masz rodzeństwo
026
027 Bardzo za tobą tęsknię
028 Moi rodzice mieszkają w pobliżu
029 Rodzina zawsze jest na pierwszym miejscu
030 Dziś nie mam siły
031 Co za ulga
032 To było duże zaskoczenie
033 To mnie bardzo cieszy
034 Czy mogę pożyczyć twój długopis
035 Zaplanujmy z wyprzedzeniem
036 Polecam zacząć wcześniej
037 Zachowajmy prostotę
038 Zaczynamy
039 Jak możemy to naprawić
040 Ten przedmiot dotarł uszkodzony
041 To nie działa prawidłowo
042 Proszę sprawdzić status mojego zamówienia
043 Doceniam waszą cierpliwość
044 Spokojnego snu
045 Czy regularnie ćwiczysz
046 Co rano chodzę pobiegać
047 Jaki jest twój ulubiony sport
048 Jaki był końcowy wynik
049 Strasznie bolą mnie mięśnie
050 Pamiętaj o rozciąganiu po ćwiczeniach
051 Pij dużo wody podczas treningu
052 Bardzo interesuję się fotografią
053 Uwielbiam słuchać podcastów
054 Ten film był wart obejrzenia
055 Lubię czytać książki historyczne
056 Czy lubisz zajęcia na świeżym powietrzu
057 Ogrodnictwo pomaga mi się zrelaksować
058 Lubię rozwiązywać łamigłówki
059 Jakie jest twoje ulubione hobby
060 Ten film dokumentalny był bardzo pouczający
061 Podlej proszę rośliny
062 Klucze zostały w środku
063 Uporządkujmy szafę
064 Co jest dziś na kolację
065 Drobno posiekaj cebulę
066 Wyłącz kuchenkę
067 Bateria w moim telefonie padła
068 Połączenie z wi-fi zniknęło
069 Spróbuj uruchomić ponownie
070 Aplikacja wymaga aktualizacji
071 Moja pamięć jest prawie pełna
072 Kliknij przycisk pobierania
073 Ekran jest zbyt jasny
074 Dostałem powiadomienie
075 Zaloguj się na swoje konto
076 Pamiętaj o wylogowaniu
077 Użyj silnego hasła
078 Wszystkiego najlepszego dla was obojga
079 Życzę ci wszystkiego najlepszego
080 Gratulacje z okazji ukończenia studiów"""
LANG['tr'] = """001 Bu noktayı açıklar mısın
002 Bir sonraki adımlarımız neler
003 Yapılacak işleri dağıtalım
004 Bir dakika lütfen
005 Mesaj bırakabilir miyim
006 Üzgünüm, sesin kesiliyor
007 Seni zar zor duyuyorum
008 Üzgünüm, bağlantımız koptu
009 Aradığın için teşekkürler
010 Daha önceki aramanı kaçırdım
011 Dosya ekte
012 Hızlı yanıtın için teşekkürler
013 Geç yanıt verdiğim için özür dilerim
014 Kısa bir hatırlatma
015 Ulaştığın için teşekkürler
016 Lütfen aşağıdaki belgeyi incele
017 Hangi bölümü okuyorsun
018 Ödev ne zaman teslim
019 Notlarını ödünç alabilir miyim
020 Sınavı geçtim
021 Bu nasıl telaffuz edilir
022 Bu yıl mezun oluyorum
023 Hangi dersleri alıyorsun
024 Amfi nerede
025 Kardeşin var mı
026 Tek çocuğum
027 Seni çok özledim
028 Annem ve babam yakında yaşıyor
029 Aile her zaman önce gelir
030 Bugün hâlim yok
031 Ne büyük rahatlama
032 Gerçekten şaşırdım
033 Bu beni çok mutlu ediyor
034 Kalemini ödünç alabilir miyim
035 Önceden plan yapalım
036 Erken başlamanı öneririm
037 Basit tutalım
038 Başlayalım mı
039 Bunu nasıl düzeltebiliriz
040 Bu ürün hasarlı geldi
041 Bu düzgün çalışmıyor
042 Lütfen siparişimin durumuna bakın
043 Sabrınız için teşekkür ederim
044 İyi uykular
045 Düzenli spor yapıyor musun
046 Her sabah koşuya çıkarım
047 En sevdiğin spor ne
048 Final skoru neydi
049 Kaslarım çok ağrıyor
050 Egzersizden sonra esnemeyi unutma
051 Antrenman sırasında bol su iç
052 Fotoğrafçılığa çok meraklıyım
053 Podcast dinlemeyi çok severim
054 O film izlemeye değerdi
055 Tarih kitapları okumaktan hoşlanırım
056 Açık hava etkinliklerini sever misin
057 Bahçıvanlık rahatlamama yardım ediyor
058 Bulmaca çözmeyi severim
059 En sevdiğin hobi ne
060 O belgesel çok bilgilendiriciydi
061 Çiçekleri sular mısın
062 Anahtarlarımı içeride unuttum
063 Dolabı düzenleyelim
064 Bu akşam yemekte ne var
065 Soğanı ince doğra
066 Ocağı kapat
067 Telefonumun şarjı bitti
068 Wi-fi bağlantım koptu
069 Yeniden başlatmayı denedin mi
070 Uygulamanın güncellenmesi gerekiyor
071 Depolama alanım neredeyse dolu
072 İndir düğmesine tıkla
073 Ekran çok parlak
074 Bir bildirim aldım
075 Hesabına giriş yap
076 Çıkış yapmayı unutma
077 Güçlü bir parola kullan
078 İkinize de en iyi dileklerimle
079 Sana her şeyin en iyisini dilerim
080 Mezuniyetin kutlu olsun"""
LANG['uk'] = """001 Чи можеш пояснити цей момент
002 Які наші наступні кроки
003 Розподілімо завдання
004 Хвилинку, будь ласка
005 Чи можна залишити повідомлення
006 Вибачте, вас погано чути
007 Я ледве тебе чую
008 Вибач, нас роз'єднали
009 Дякую за дзвінок
010 Мені не вдалося відповісти на твій дзвінок
011 Файл додано до листа
012 Дякую за швидку відповідь
013 Вибач за пізню відповідь
014 Невелике нагадування
015 Дякую, що звернулися
016 Будь ласка, ознайомтеся з документом нижче
017 Яка в тебе спеціальність
018 Коли термін здачі завдання
019 Можна взяти твої конспекти
020 Іспит складено
021 Як це вимовляється
022 Цього року я закінчую навчання
023 Які курси ти проходиш
024 Де лекційна аудиторія
025 Чи є в тебе брати або сестри
026
027 Я дуже за тобою сумую
028 Мої батьки живуть поблизу
029 Сім'я завжди на першому місці
030 Сьогодні я без сил
031 Яке величезне полегшення
032 Це була справжня несподіванка
033 Це мене дуже тішить
034 Можна взяти твою ручку
035 Плануймо заздалегідь
036 Раджу почати раніше
037 Не ускладнюймо
038 Починаємо
039 Як нам це виправити
040 Товар прибув пошкодженим
041 Це працює неправильно
042 Будь ласка, перевірте статус мого замовлення
043 Дякую за терпіння
044 Спокійного сну
045 Ти регулярно займаєшся спортом
046 Я бігаю щоранку
047 Який твій улюблений вид спорту
048 Який був підсумковий рахунок
049 У мене дуже болять м'язи
050 Не забудь розтягнутися після тренування
051 Пий воду під час тренування
052 Я дуже захоплююся фотографією
053 Я люблю слухати подкасти
054 Цей фільм вартий перегляду
055 Мені подобається читати книги з історії
056 Чи любиш ти заняття на свіжому повітрі
057 Садівництво допомагає мені розслабитися
058 Мені подобається розгадувати головоломки
059 Яке твоє улюблене хобі
060 Цей документальний фільм був дуже пізнавальним
061 Полий, будь ласка, квіти
062 Ключі залишилися всередині
063 Давай розберемо шафу
064 Що на вечерю сьогодні
065 Дрібно наріж цибулю
066 Вимкни плиту
067 Мій телефон розрядився
068 Зникло з'єднання з вайфаєм
069 Спробуй перезавантажити
070 Застосунку потрібне оновлення
071 Пам'ять майже заповнена
072 Натисни кнопку завантаження
073 Екран занадто яскравий
074 Надійшло сповіщення
075 Увійди у свій обліковий запис
076 Не забудь вийти з акаунта
077 Використовуй надійний пароль
078 Найкращі побажання вам обом
079 Бажаю тобі всього найкращого
080 Вітаю із закінченням навчання"""
LANG['cs'] = """001 Můžeš tento bod objasnit
002 Jaké jsou naše další kroky
003 Rozdělme si úkoly k vyřízení
004 Chviličku, prosím
005 Mohu nechat vzkaz
006 Promiň, hovor se přerušuje
007 Sotva tě slyším
008 Promiň, byli jsme odpojeni
009 Děkuji za zavolání
010 Tvůj hovor mi unikl
011 V příloze najdeš soubor
012 Děkuji za rychlou odpověď
013 Promiň za pozdní odpověď
014 Jen krátké připomenutí
015 Děkuji za zprávu
016 Prosím, prostuduj dokument níže
017 Jaký obor studuješ
018 Kdy je termín odevzdání úkolu
019 Mohu si půjčit tvé poznámky
020 Zkouška je splněna
021 Jak se to vyslovuje
022 Letos končím studium
023 Jaké kurzy máš
024 Kde je přednáškový sál
025 Máš sourozence
026
027 Moc se mi po tobě stýská
028 Moji rodiče bydlí poblíž
029 Rodina je vždy na prvním místě
030 Dnes nemám sílu
031 Jaká úleva
032 Bylo to opravdové překvapení
033 Moc mě to těší
034 Mohu si půjčit tvou tužku
035 Plánujme předem
036 Doporučuji začít brzy
037 Nekomplikujme to
038 Začneme
039 Jak to můžeme opravit
040 Tato položka dorazila poškozená
041 Tohle nefunguje správně
042 Prosím, zkontrolujte stav mé objednávky
043 Oceňuji vaši trpělivost
044 Klidný spánek
045 Cvičíš pravidelně
046 Každé ráno běhám
047 Jaký je tvůj oblíbený sport
048 Jaké bylo konečné skóre
049 Hodně mě bolí svaly
050 Nezapomeň se po cvičení protáhnout
051 Při tréninku hodně pij
052 Fotografie mě opravdu baví
053 Poslech podcastů mě baví
054 Ten film stál za zhlédnutí
055 Čtení knih o historii mě baví
056 Baví tě aktivity venku
057 Zahradničení mi pomáhá relaxovat
058 Luštění hádanek mě baví
059 Jaký je tvůj oblíbený koníček
060 Ten dokument byl velmi poučný
061 Zalij prosím rostliny
062 Klíče zůstaly uvnitř
063 Uklidíme skříň
064 Co bude dnes k večeři
065 Jemně nakrájej cibuli
066 Vypni sporák
067 Můj telefon má vybitou baterii
068 Ztratil jsem připojení k wi-fi
069 Zkoušel jsi restart
070 Aplikace potřebuje aktualizaci
071 Moje úložiště je skoro plné
072 Klikni na tlačítko stáhnout
073 Obrazovka je příliš světlá
074 Přišlo oznámení
075 Přihlas se ke svému účtu
076 Nezapomeň se odhlásit
077 Použij silné heslo
078 Nejlepší přání vám oběma
079 Přeji ti vše nejlepší
080 Gratuluji k ukončení studia"""
LANG['sv'] = """001 Kan du förtydliga den punkten
002 Vilka är våra nästa steg
003 Låt oss fördela uppgifterna
004 Ett ögonblick, tack
005 Kan jag lämna ett meddelande
006 Ursäkta, du hörs dåligt
007 Jag hör dig knappt
008 Ursäkta, vi blev avbrutna
009 Tack för att du ringde
010 Jag missade ditt samtal tidigare
011 Filen finns bifogad
012 Tack för ditt snabba svar
013 Ursäkta det sena svaret
014 Bara en kort påminnelse
015 Tack för att du hörde av dig
016 Läs igenom dokumentet nedan
017 Vad studerar du
018 När ska uppgiften lämnas in
019 Kan jag låna dina anteckningar
020 Jag klarade tentan
021 Hur uttalar man det här
022 Jag tar examen i år
023 Vilka kurser läser du
024 Var ligger föreläsningssalen
025 Har du syskon
026 Jag är enda barnet
027 Jag saknar dig verkligen
028 Mina föräldrar bor i närheten
029 Familjen kommer alltid först
030 Jag är helt slut i dag
031 Vilken enorm lättnad
032 Jag blev verkligen förvånad
033 Det gör mig väldigt glad
034 Får jag låna din penna
035 Låt oss planera i förväg
036 Jag rekommenderar att börja tidigt
037 Låt oss hålla det enkelt
038 Ska vi börja
039 Hur kan vi lösa det här
040 Varan kom skadad
041 Det här fungerar inte som det ska
042 Kontrollera status på min beställning
043 Jag uppskattar ert tålamod
044 Sov gott
045 Tränar du regelbundet
046 Jag joggar varje morgon
047 Vilken är din favoritsport
048 Vad blev slutresultatet
049 Mina muskler är riktigt ömma
050 Kom ihåg att stretcha efter träningen
051 Drick ordentligt under träningen
052 Jag är verkligen intresserad av fotografi
053 Jag älskar att lyssna på poddar
054 Den filmen var värd att se
055 Jag tycker om att läsa historieböcker
056 Gillar du friluftsaktiviteter
057 Trädgårdsarbete hjälper mig att slappna av
058 Jag gillar att lösa pussel
059 Vad är din favorithobby
060 Dokumentären var mycket lärorik
061 Kan du vattna växterna
062 Jag glömde nycklarna inne
063 Låt oss städa garderoben
064 Vad blir det till middag i kväll
065 Hacka löken fint
066 Stäng av spisen
067 Batteriet i min telefon är slut
068 Jag har tappat wifi-anslutningen
069 Har du provat att starta om
070 Appen behöver en uppdatering
071 Mitt lagringsutrymme är nästan fullt
072 Klicka på nedladdningsknappen
073 Skärmen är för ljus
074 Jag fick en avisering
075 Logga in på ditt konto
076 Kom ihåg att logga ut
077 Använd ett starkt lösenord
078 Allt gott till er båda
079 Jag önskar dig allt gott
080 Grattis till examen"""
T = build(LANG, A, B)
