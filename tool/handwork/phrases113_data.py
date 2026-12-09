"""Phrases batch 113 (wave 6, slice 160:240): pl tr uk cs sv. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 160, 240
CODES = ['pl', 'tr', 'uk', 'cs', 'sv']
SCRIPT = {'pl': 'Latn', 'tr': 'Latn', 'uk': 'Cyrl', 'cs': 'Latn', 'sv': 'Latn'}
LANG = {}
LANG['pl'] = """001 Jak nazywa się ten budynek
002 Czy mogę tu robić zdjęcia
003 Czy warto iść na wycieczkę z przewodnikiem
004 Gdzie jest najlepszy punkt widokowy
005 Ile lat ma to miejsce
006 Czy jest otwarte w niedziele
007 Czy zostały bilety
008 Z czego znane jest to miejsce
009 Czy jest audioprzewodnik
010 Ile trwa wycieczka
011 Czy to dobre miejsce na zdjęcia
012 Przekażę dalej ten e-mail
013 Potrzebuję na to więcej czasu
014 Gdzie jest sala konferencyjna
015 Wyślę to do wieczora
016 Jestem teraz na spotkaniu
017 Pracuję nad tym teraz
018 Nie mam przy sobie zeszytu
019 Kiedy jest następna lekcja
020 Czy mogę wyjść do toalety
021 Moja praca nie jest skończona
022 Czy można sprawdzić moją odpowiedź
023 Czy można prosić o przykład
024 Potrzebuję pomocy w tym
025 Czy można powtórzyć pytanie
026 Czy można to powtórzyć
027 Co to znaczy
028 Czy można to przeliterować
029 Wciąż się uczę
030 Czy można to dla mnie zapisać
031 Czy można powtórzyć wolniej
032 Jak się tu mówi dziękuję
033 Bardzo boli mnie plecy
034 Boli, kiedy się ruszam
035 Kicham od rana
036 Czuję duże zmęczenie
037 Cieknie mi z nosa
038 Muszę się położyć
039 Boli mnie brzuch
040 Czy to jest bezpieczne dla dzieci
041 Ile tabletek mam brać
042 Czy muszę brać to z jedzeniem
043 Czy macie witaminy
044 Czy można coś polecić
045 Czy macie coś na ból
046 Czy macie krople do oczu
047 Potrzebuję teraz pomocy
048 Proszę wezwać policję
049 Zginął mi portfel
050 Komuś tu zrobiło się słabo
051 Natychmiast potrzebuję lekarza
052 Czy mogę rozmawiać z osobą odpowiedzialną
053 Dzwonię w sprawie rezerwacji
054 Proszę zostać na linii
055 Czy można oddzwonić później
056 Kto dzwoni
057 Proszę do mnie oddzwonić
058 Zadzwonię do ciebie wieczorem
059 Napiszę do ciebie później
060 Czy doszła moja wiadomość
061 Napisz do mnie, jak dotrzesz
062 Wyślę ci zdjęcie
063 Odpisz, gdy będzie okazja
064 Sprawdź pocztę
065 Daj znać, kiedy będziesz w domu
066 Napiszę do ciebie dziś wieczorem
067 Wyślij mi adres
068 Dam ci znać wiadomością
069 Mój telefon ma słabą baterię
070 Ekran się zawiesił
071 Jak zresetować hasło
072 Dźwięk nie działa
073 Czy można zrestartować komputer
074 Nie mogę otworzyć pliku
075 Proszę zaktualizować oprogramowanie
076 Połączenie jest bardzo wolne
077 Jak to włączyć
078 Jak połączyć się z drukarką
079 Dziś czuję się świetnie
080 Nie mam już siły"""
LANG['tr'] = """001 O bina ne denir
002 Burada fotoğraf çekebilir miyim
003 Rehberli tur buna değer mi
004 En iyi manzara noktası nerede
005 Burası kaç yıllık
006 Pazar günleri açık mı
007 Bilet kaldı mı
008 Burası neyle ünlü
009 Sesli rehber var mı
010 Tur ne kadar sürüyor
011 Burası fotoğraf için iyi bir yer mi
012 E-postayı ileteyim
013 Bunun için daha fazla zamana ihtiyacım var
014 Toplantı odası nerede
015 Akşama kadar göndereceğim
016 Şu anda toplantıdayım
017 Şu anda üzerinde çalışıyorum
018 Defterimi unuttum
019 Bir sonraki ders ne zaman
020 Tuvalete gidebilir miyim
021 İşimi bitirmedim
022 Cevabımı kontrol edebilir misiniz
023 Bir örnek verebilir misiniz
024 Bu konuda yardıma ihtiyacım var
025 Soruyu tekrar eder misiniz
026 Bunu tekrar söyler misiniz
027 Bu ne demek
028 Bunu hecelemeniz mümkün mü
029 Hâlâ öğreniyorum
030 Bunu benim için yazar mısınız
031 Bunu daha yavaş tekrar eder misiniz
032 Burada teşekkür nasıl denir
033 Sırtım çok ağrıyor
034 Hareket edince acıyor
035 Bütün gün hapşırıyorum
036 Çok yorgun hissediyorum
037 Burnum akıyor
038 Uzanmam gerekiyor
039 Karnım ağrıyor
040 Bu çocuklar için güvenli mi
041 Kaç tablet almalıyım
042 Yemekle birlikte almam gerekiyor mu
043 Vitaminiz var mı
044 Bir şey önerebilir misiniz
045 Ağrı için bir şeyiniz var mı
046 Göz damlanız var mı
047 Şimdi yardıma ihtiyacım var
048 Lütfen polisi arayın
049 Cüzdanımı kaybettim
050 Burada biri bayıldı
051 Hemen bir doktora ihtiyacım var
052 Yetkili biriyle konuşabilir miyim
053 Rezervasyonumla ilgili arıyorum
054 Lütfen hatta kalın
055 Beni daha sonra arayabilir misiniz
056 Kim arıyor lütfen
057 Lütfen beni geri arayın
058 Seni akşam arayacağım
059 Sana sonra mesaj atacağım
060 Mesajım sana ulaştı mı
061 Vardığında bana mesaj at
062 Sana bir fotoğraf göndereceğim
063 Müsait olunca cevap ver
064 E-postana bak
065 Eve varınca haber ver
066 Bu akşam sana yazacağım
067 Bana adresi gönder
068 Sana mesajla haber vereceğim
069 Telefonumun şarjı az
070 Ekran dondu
071 Şifreyi nasıl sıfırlarım
072 Ses çalışmıyor
073 Bilgisayarı yeniden başlatır mısınız
074 Dosyayı açamıyorum
075 Lütfen yazılımı güncelleyin
076 Bağlantı çok yavaş
077 Bunu nasıl açarım
078 Yazıcıya nasıl bağlanırım
079 Bugün kendimi harika hissediyorum
080 Hiç enerjim kalmadı"""
LANG['uk'] = """001 Як називається та будівля
002 Чи можна тут фотографувати
003 Чи варто йти на екскурсію з гідом
004 Де найкращий оглядовий майданчик
005 Скільки років цьому місцю
006 Чи відкрито в неділю
007 Чи залишилися квитки
008 Чим відоме це місце
009 Чи є аудіогід
010 Скільки триває екскурсія
011 Чи гарне це місце для фото
012 Я перешлю цей лист
013 Мені потрібно більше часу на це
014 Де зала для нарад
015 Я надішлю це до вечора
016 Я зараз на нараді
017 Я зараз працюю над цим
018 Мій зошит залишився вдома
019 Коли наступний урок
020 Можна вийти до туалету
021 Моя робота не завершена
022 Чи можна перевірити мою відповідь
023 Чи можна навести приклад
024 Мені потрібна допомога з цим
025 Повторіть запитання, будь ласка
026 Повторіть ще раз
027 Що це означає
028 Чи можна сказати це по літерах
029 Я ще вчуся
030 Чи можна написати це для мене
031 Повторіть повільніше
032 Як тут сказати дякую
033 У мене дуже болить спина
034 Мені боляче, коли я рухаюся
035 Я чхаю цілий день
036 Я відчуваю велику втому
037 У мене нежить
038 Мені потрібно прилягти
039 У мене болить живіт
040 Чи це безпечно для дітей
041 Скільки таблеток потрібно приймати
042 Чи потрібно приймати це під час їжі
043 Чи є у вас вітаміни
044 Чи можна щось порадити
045 Чи є щось від болю
046 Чи є очні краплі
047 Мені зараз потрібна допомога
048 Викличте поліцію, будь ласка
049 Мій гаманець загубився
050 Тут комусь стало погано
051 Мені терміново потрібен лікар
052 Чи можна поговорити з керівником
053 Я телефоную щодо бронювання
054 Не кладіть слухавку, будь ласка
055 Чи можна передзвонити мені пізніше
056 Хто телефонує
057 Передзвоніть мені, будь ласка
058 Я зателефоную тобі ввечері
059 Я напишу тобі пізніше
060 Моє повідомлення дійшло
061 Напиши мені, коли приїдеш
062 Я надішлю тобі фото
063 Відповідай, коли зможеш
064 Перевір пошту
065 Дай знати, коли будеш удома
066 Я напишу тобі ввечері
067 Надішли мені адресу
068 Я повідомлю тобі в повідомленні
069 Батарея телефону майже сіла
070 Екран завис
071 Як скинути пароль
072 Звук не працює
073 Чи можна перезавантажити комп'ютер
074 Я не можу відкрити файл
075 Оновіть програму, будь ласка
076 З'єднання дуже повільне
077 Як це ввімкнути
078 Як підключитися до принтера
079 Сьогодні я почуваюся чудово
080 У мене зовсім немає сил"""
LANG['cs'] = """001 Jak se jmenuje ta budova
002 Mohu tady fotit
003 Vyplatí se prohlídka s průvodcem
004 Kde je nejlepší vyhlídka
005 Jak je toto místo staré
006 Je otevřeno v neděli
007 Zbývají ještě vstupenky
008 Čím je toto místo slavné
009 Je k dispozici audioprůvodce
010 Jak dlouho trvá prohlídka
011 Je to dobré místo na focení
012 Přepošlu ten e-mail
013 Potřebuji na to více času
014 Kde je zasedací místnost
015 Pošlu to do večera
016 Právě jsem na schůzce
017 Právě na tom pracuji
018 Nemám s sebou sešit
019 Kdy je další hodina
020 Mohu jít na toaletu
021 Moje práce ještě není hotová
022 Můžete zkontrolovat mou odpověď
023 Můžete uvést příklad
024 Potřebuji s tím pomoc
025 Můžete zopakovat otázku
026 Můžete to říct znovu
027 Co to znamená
028 Můžete to hláskovat
029 Stále se učím
030 Můžete mi to napsat
031 Můžete to zopakovat pomaleji
032 Jak se tu řekne děkuji
033 Hodně mě bolí záda
034 Bolí to, když se hýbu
035 Kýchám už celý den
036 Cítím velkou únavu
037 Teče mi z nosu
038 Potřebuji si lehnout
039 Bolí mě břicho
040 Je to bezpečné pro děti
041 Kolik tablet mám brát
042 Musím to brát s jídlem
043 Máte vitamíny
044 Můžete něco doporučit
045 Máte něco proti bolesti
046 Máte oční kapky
047 Potřebuji teď pomoc
048 Zavolejte prosím policii
049 Ztratila se mi peněženka
050 Někomu se tady udělalo špatně
051 Okamžitě potřebuji lékaře
052 Mohu mluvit s odpovědnou osobou
053 Volám kvůli své rezervaci
054 Zůstaňte prosím na lince
055 Můžete mi zavolat později
056 Kdo volá
057 Zavolejte mi prosím zpět
058 Zavolám ti večer
059 Napíšu ti později
060 Dorazila ti moje zpráva
061 Napiš mi, až dorazíš
062 Pošlu ti fotku
063 Odpověz, až budeš moci
064 Zkontroluj si e-mail
065 Dej vědět, až budeš doma
066 Napíšu ti dnes večer
067 Pošli mi adresu
068 Dám ti vědět zprávou
069 Můj telefon má slabou baterii
070 Obrazovka je zamrzlá
071 Jak obnovím heslo
072 Zvuk nefunguje
073 Můžete restartovat počítač
074 Nemohu otevřít soubor
075 Aktualizujte prosím software
076 Připojení je velmi pomalé
077 Jak to zapnu
078 Jak se připojím k tiskárně
079 Dnes se cítím skvěle
080 Nemám už žádnou sílu"""
LANG['sv'] = """001 Vad heter den där byggnaden
002 Får jag ta bilder här
003 Är den guidade turen värd det
004 Var är den bästa utsiktspunkten
005 Hur gammalt är det här stället
006 Är det öppet på söndagar
007 Finns det biljetter kvar
008 Vad är det här stället känt för
009 Finns det en ljudguide
010 Hur lång är turen
011 Är det ett bra ställe för foton
012 Låt mig vidarebefordra mejlet
013 Jag behöver mer tid för det här
014 Var är mötesrummet
015 Jag skickar det före kvällen
016 Jag är på möte just nu
017 Jag arbetar med det nu
018 Jag glömde mitt anteckningsblock
019 När är nästa lektion
020 Får jag gå på toaletten
021 Jag blev inte klar med mitt arbete
022 Kan du kolla mitt svar
023 Kan du ge ett exempel
024 Jag behöver lite hjälp med det här
025 Kan du upprepa frågan
026 Kan du säga det igen
027 Vad betyder det
028 Kan du stava det åt mig
029 Jag lär mig fortfarande
030 Kan du skriva det åt mig
031 Kan du upprepa det långsammare
032 Hur säger man tack här
033 Jag har mycket ont i ryggen
034 Det gör ont när jag rör mig
035 Jag har nyst hela dagen
036 Jag känner mig mycket trött
037 Jag har rinnande näsa
038 Jag behöver lägga mig ner
039 Jag har ont i magen
040 Är det här säkert för barn
041 Hur många tabletter ska jag ta
042 Måste jag ta det med mat
043 Har ni vitaminer
044 Kan ni rekommendera något
045 Har ni något mot smärta
046 Har ni ögondroppar
047 Jag behöver hjälp nu
048 Ring polisen, tack
049 Jag har tappat bort min plånbok
050 Någon har svimmat här
051 Jag behöver en läkare omedelbart
052 Kan jag få prata med ansvarig
053 Jag ringer angående min bokning
054 Vänta kvar på linjen
055 Kan ni ringa mig senare
056 Vem ringer
057 Ring upp mig, tack
058 Jag ringer dig i kväll
059 Jag skriver till dig senare
060 Fick du mitt meddelande
061 Skriv till mig när du kommer fram
062 Jag skickar ett foto till dig
063 Svara när du kan
064 Kolla din e-post
065 Hör av dig när du är hemma
066 Jag skriver till dig i kväll
067 Skicka adressen till mig
068 Jag hör av mig med ett meddelande
069 Min telefon har lite batteri
070 Skärmen har hängt sig
071 Hur återställer jag lösenordet
072 Ljudet fungerar inte
073 Kan ni starta om datorn
074 Jag kan inte öppna filen
075 Uppdatera programvaran, tack
076 Anslutningen är mycket långsam
077 Hur slår jag på det här
078 Hur ansluter jag till skrivaren
079 Jag mår fantastiskt i dag
080 Jag har ingen ork kvar"""
T = build(LANG, A, B)
