"""Phrases batch 123 (wave 6, slice 240:320): id ms vi ca hr sk. Index-checked; gender-neutral wording; blank = unsure."""
from w6 import build
A, B = 240, 320
CODES = ['id', 'ms', 'vi', 'ca', 'hr', 'sk']
SCRIPT = {'id': 'Latn', 'ms': 'Latn', 'vi': 'Latn', 'ca': 'Latn', 'hr': 'Latn', 'sk': 'Latn'}
LANG = {}
LANG['id'] = """001 Itu membuat saya senang
002 Saya sangat terkejut
003 Saya merasa agak kesepian
004 Saya sangat menantikannya
005 Saya merasa tenang dan santai
006 Saya merasa agak murung
007 Saya sangat bersemangat
008 Saya lebih suka teh daripada kopi
009 Kita harus bertemu segera
010 Kamu teman yang hebat
011 Saya merindukanmu
012 Saya sangat bersenang-senang
013 Teman-temanmu seperti apa
014 Saya akan memperkenalkanmu ke teman-teman saya
015 Mari tetap berhubungan
016 Terima kasih sudah menjadi temanku
017 Saya percaya padamu
018 Kita sudah saling kenal bertahun-tahun
019 Mari melakukan sesuatu yang seru bersama
020 Maukah kamu bergabung dengan kami
021 Apakah kamu luang hari Sabtu
022 Mari makan malam bersama
023 Saya senang sekali bisa datang
024 Terima kasih, tapi saya tidak bisa datang
025 Jam berapa saya harus datang
026 Bolehkah saya membawa sesuatu
027 Mampirlah untuk minum kopi
028 Kamu boleh bergabung
029 Saya akan senang hati datang
030 Maukah kamu makan siang bersamaku
031 Saya ingin mengundangmu
032 Jam berapa sekarang
033 Saya akan ada di sana saat siang
034 Saya luang setelah makan siang
035 Kamu mau apa malam ini
036 Sampai jumpa di jam biasa
037 Saya luang besok pagi
038 Mari bertemu minggu depan
039 Saya akan tiba sedikit lebih awal
040 Anginnya sangat kencang
041 Besok mungkin turun salju
042 Bawalah payung
043 Cuacanya hangat dan lembap
044 Langit cerah malam ini
045 Di luar sangat dingin
046 Langit mulai mendung
047 Hujan sudah berhenti
048 Rasanya seperti musim gugur
049 Hari ini agak sejuk
050 Saya perlu memasak makan malam
051 Bisakah kamu menutup pintu
052 Mari cuci piring
053 Tolong lap mejanya
054 Siapa yang memasak malam ini
055 Saya akan menyiram tanaman
056 Mari merapikan bersama
057 Bisakah kamu menyalakan pemanas
058 Saya biasanya bangun pagi
059 Saya mandi setiap pagi
060 Saya menyikat gigi dua kali sehari
061 Saya pergi kerja naik bus
062 Saya makan siang saat tengah hari
063 Saya jalan-jalan setelah makan malam
064 Saya membaca sebelum tidur
065 Saya merapikan meja setiap hari
066 Saya minum air sepanjang hari
067 Saya mematikan lampu pada malam hari
068 Saya biasanya tidur lebih awal
069 Saya sarapan setiap pagi
070 Lama sekali kita tidak bertemu
071 Bagaimana kabar keluargamu
072 Apakah kamu pernah ke daerah ini
073 Saya menghargai kata-kata baikmu
074 Terima kasih sudah meluangkan waktu
075 Saya berterima kasih atas dukungan Anda
076 Itu kesalahan saya
077 Terima kasih atas balasan cepat Anda
078 Saya menulis untuk menanyakan hal ini
079 Terlampir dokumennya
080 Saya siap kapan pun Anda nyaman"""
LANG['ms'] = """001 Itu menggembirakan saya
002 Saya amat terkejut
003 Saya berasa agak sunyi
004 Saya sangat menantikannya
005 Saya berasa tenang dan santai
006 Saya berasa agak sedih
007 Saya sangat teruja
008 Saya lebih suka teh daripada kopi
009 Kita patut berjumpa tidak lama lagi
010 Anda kawan yang hebat
011 Saya rindukan anda
012 Saya sangat seronok
013 Bagaimana kawan-kawan anda
014 Saya akan memperkenalkan anda kepada kawan saya
015 Mari terus berhubung
016 Terima kasih kerana menjadi kawan saya
017 Saya percayakan anda
018 Kita sudah kenal bertahun-tahun
019 Mari buat sesuatu yang seronok bersama
020 Mahukah anda menyertai kami
021 Adakah anda lapang pada hari Sabtu
022 Mari makan malam bersama
023 Saya sangat suka untuk datang
024 Terima kasih, tetapi saya tidak dapat hadir
025 Pukul berapa saya patut datang
026 Bolehkah saya bawa sesuatu
027 Singgahlah untuk minum kopi
028 Anda dialu-alukan untuk menyertai
029 Saya gembira untuk datang
030 Mahukah anda makan tengah hari dengan saya
031 Saya ingin menjemput anda
032 Pukul berapa sekarang
033 Saya akan tiba pada tengah hari
034 Saya lapang selepas makan tengah hari
035 Apa rancangan anda malam ini
036 Jumpa pada waktu biasa
037 Saya lapang esok pagi
038 Mari berjumpa minggu depan
039 Saya akan tiba sedikit awal
040 Angin sangat kuat
041 Esok mungkin turun salji
042 Bawa payung
043 Cuaca panas dan lembap
044 Langit cerah malam ini
045 Di luar sangat sejuk beku
046 Langit semakin mendung
047 Hujan sudah berhenti
048 Rasanya seperti musim luruh
049 Hari ini agak sejuk
050 Saya perlu memasak makan malam
051 Bolehkah anda tutup pintu
052 Mari basuh pinggan
053 Tolong lap meja
054 Siapa memasak malam ini
055 Saya akan menyiram tumbuhan
056 Mari kemas bersama
057 Bolehkah anda hidupkan pemanas
058 Saya biasanya bangun awal
059 Saya mandi setiap pagi
060 Saya memberus gigi dua kali sehari
061 Saya pergi kerja dengan bas
062 Saya makan pada pukul dua belas
063 Saya berjalan selepas makan malam
064 Saya membaca sebelum tidur
065 Saya mengemas meja setiap hari
066 Saya minum air sepanjang hari
067 Saya matikan lampu pada waktu malam
068 Saya biasanya tidur awal
069 Saya bersarapan setiap pagi
070 Lama kita tidak berjumpa
071 Bagaimana keluarga anda
072 Pernahkah anda ke kawasan ini
073 Saya menghargai kata-kata baik anda
074 Terima kasih kerana meluangkan masa
075 Saya berterima kasih atas sokongan anda
076 Itu kesilapan saya
077 Terima kasih atas jawapan pantas anda
078 Saya menulis untuk bertanya tentang ini
079 Dokumen dilampirkan
080 Saya sedia bila-bila masa yang sesuai"""
LANG['vi'] = """001 Điều đó làm tôi vui
002 Tôi rất ngạc nhiên
003 Tôi cảm thấy hơi cô đơn
004 Tôi rất mong chờ điều đó
005 Tôi thấy bình tĩnh và thư giãn
006 Tôi thấy hơi buồn
007 Tôi thực sự rất háo hức
008 Tôi thích trà hơn cà phê
009 Chúng ta nên gặp nhau sớm
010 Bạn là người bạn tuyệt vời
011 Tôi nhớ bạn
012 Tôi đã rất vui
013 Bạn bè của bạn thế nào
014 Tôi giới thiệu bạn với bạn bè
015 Hãy giữ liên lạc
016 Cảm ơn vì là bạn của tôi
017 Tôi tin bạn
018 Chúng ta quen nhau nhiều năm rồi
019 Hãy cùng làm điều gì vui
020 Bạn muốn tham gia cùng không
021 Thứ Bảy bạn rảnh không
022 Chúng ta cùng ăn tối nhé
023 Tôi rất muốn đến
024 Cảm ơn, nhưng tôi không đến được
025 Tôi nên đến lúc mấy giờ
026 Tôi mang theo thứ gì được không
027 Ghé qua uống cà phê nhé
028 Mời bạn tham gia cùng
029 Tôi sẵn lòng đến
030 Bạn ăn trưa với tôi nhé
031 Tôi muốn mời bạn
032 Bây giờ là mấy giờ
033 Tôi sẽ có mặt vào buổi trưa
034 Sau bữa trưa tôi rảnh
035 Tối nay bạn làm gì
036 Hẹn gặp vào giờ quen thuộc
037 Sáng mai tôi rảnh
038 Hẹn gặp tuần sau
039 Tôi sẽ đến sớm một chút
040 Gió rất lớn
041 Ngày mai có thể có tuyết
042 Hãy mang theo ô
043 Trời ấm và ẩm
044 Tối nay bầu trời quang đãng
045 Ngoài trời lạnh cóng
046 Trời đang nhiều mây
047 Mưa đã tạnh
048 Cảm giác như mùa thu
049 Hôm nay hơi se lạnh
050 Tôi cần nấu bữa tối
051 Bạn đóng cửa giúp tôi nhé
052 Cùng rửa bát nhé
053 Làm ơn lau bàn
054 Tối nay ai nấu ăn
055 Tôi sẽ tưới cây
056 Cùng dọn dẹp nhé
057 Bạn bật máy sưởi nhé
058 Tôi thường dậy sớm
059 Tôi tắm mỗi sáng
060 Tôi đánh răng hai lần mỗi ngày
061 Tôi đi làm bằng xe buýt
062 Tôi ăn trưa lúc mười hai giờ
063 Tôi đi dạo sau bữa tối
064 Tôi đọc sách trước khi ngủ
065 Tôi dọn bàn làm việc mỗi ngày
066 Tôi uống nước cả ngày
067 Tôi tắt đèn vào ban đêm
068 Tôi thường đi ngủ sớm
069 Tôi ăn sáng mỗi ngày
070 Lâu lắm rồi tôi chưa gặp bạn
071 Gia đình bạn thế nào
072 Bạn đã từng đến khu này chưa
073 Tôi trân trọng lời tốt của bạn
074 Cảm ơn vì đã dành thời gian
075 Cảm ơn sự giúp đỡ của bạn
076 Đó là lỗi của tôi
077 Cảm ơn bạn đã trả lời nhanh
078 Tôi viết để hỏi về việc này
079 Vui lòng xem tài liệu đính kèm
080 Tôi sẵn sàng khi bạn tiện"""
LANG['ca'] = """001 Això m'alegra
002 Això em sorprèn molt
003 Sento una mica de solitud
004 Tinc moltes ganes
005 Sento calma i relaxació
006 Sento una mica de tristesa
007 Sento molta emoció
008 Prefereixo el te al cafè
009 Hauríem de veure'ns aviat
010 La teva amistat és genial
011 Et trobo a faltar
012 Ho he passat molt bé
013 Com són els teus amics
014 Et presentaré els meus amics
015 Mantinguem el contacte
016 Gràcies per la teva amistat
017 Confio en tu
018 Ens coneixem des de fa anys
019 Fem alguna cosa divertida junts
020 Vols unir-te a nosaltres
021 Tens temps dissabte
022 Sopem junts
023 M'agradaria molt venir
024 Gràcies, però no puc venir
025 A quina hora he de venir
026 Puc portar alguna cosa
027 Vine a prendre un cafè
028 Uneix-te a nosaltres quan vulguis
029 Vindré amb molt de gust
030 Vols dinar amb mi
031 Voldria convidar-te
032 Quina hora és ara
033 Hi seré al migdia
034 Tinc temps després de dinar
035 Què fas aquesta nit
036 Ens veiem a l'hora de sempre
037 Demà al matí tinc temps
038 Quedem la setmana que ve
039 Arribaré una mica abans
040 Fa molt de vent
041 Demà pot nevar
042 Porta un paraigua
043 Fa calor i humitat
044 El cel està serè aquesta nit
045 Fora fa un fred glaçador
046 S'està ennuvolant
047 Ha parat de ploure
048 Sembla tardor
049 Avui fa una mica de fresca
050 He de cuinar el sopar
051 Pots tancar la porta
052 Rentem els plats
053 Eixuga la taula, si us plau
054 Qui cuina aquesta nit
055 Regaré les plantes
056 Ordenem junts
057 Pots encendre la calefacció
058 Normalment em llevo d'hora
059 Em dutxo cada matí
060 Em rento les dents dues vegades
061 Vaig a la feina en autobús
062 Dino al migdia
063 Passejo després de sopar
064 Llegeixo abans de dormir
065 Ordeno l'escriptori cada dia
066 Bec aigua tot el dia
067 Apago els llums a la nit
068 Normalment vaig a dormir d'hora
069 Esmorzo cada matí
070 Fa molt que no ens veiem
071 Com està la teva família
072 Ja coneixes aquesta zona
073 Agraeixo les teves paraules amables
074 Gràcies per dedicar-me temps
075 Agraeixo molt el seu suport
076 Va ser culpa meva
077 Gràcies per la seva resposta ràpida
078 Escric per consultar sobre això
079 Adjunto el document
080 Estic disponible quan us convingui"""
LANG['hr'] = """001 To me veseli
002 To me jako iznenađuje
003 Osjećam se pomalo usamljeno
004 Jedva čekam
005 Osjećam smirenost i opuštenost
006 Raspoloženje mi je malo loše
007 Osjećam veliko uzbuđenje
008 Više volim čaj nego kavu
009 Trebali bismo se uskoro vidjeti
010 Tvoje je prijateljstvo divno
011 Nedostaješ mi
012 Bilo je jako zabavno
013 Kakvi su tvoji prijatelji
014 Upoznat ću te sa svojim prijateljima
015 Ostanimo u kontaktu
016 Hvala na tvom prijateljstvu
017 Vjerujem ti
018 Poznajemo se godinama
019 Učinimo nešto zabavno zajedno
020 Želiš li nam se pridružiti
021 Imaš li vremena u subotu
022 Večerajmo zajedno
023 Rado ću doći
024 Hvala, ali ne mogu doći
025 U koliko sati trebam doći
026 Mogu li nešto donijeti
027 Navrati na kavu
028 Slobodno nam se pridruži
029 Doći ću s veseljem
030 Želiš li ručati sa mnom
031 Želim te pozvati
032 Koliko je sati
033 Bit ću tamo u podne
034 Nakon ručka imam vremena
035 Što radiš večeras
036 Vidimo se u uobičajeno vrijeme
037 Sutra ujutro imam vremena
038 Nađimo se sljedeći tjedan
039 Doći ću malo ranije
040 Jako puše vjetar
041 Sutra bi moglo sniježiti
042 Ponesi kišobran
043 Toplo je i vlažno
044 Večeras je nebo vedro
045 Vani je ledeno
046 Naoblačuje se
047 Kiša je prestala
048 Osjeća se jesen
049 Danas je malo svježe
050 Moram skuhati večeru
051 Možeš li zatvoriti vrata
052 Operimo suđe
053 Obriši stol, molim te
054 Tko kuha večeras
055 Zalit ću biljke
056 Pospremimo zajedno
057 Možeš li uključiti grijanje
058 Obično se budim rano
059 Tuširam se svako jutro
060 Perem zube dvaput dnevno
061 Na posao idem autobusom
062 Ručam u podne
063 Nakon večere šetam
064 Čitam prije spavanja
065 Svaki dan pospremam stol
066 Pijem vodu cijeli dan
067 Noću gasim svjetla
068 Obično rano liježem
069 Doručkujem svako jutro
070 Dugo se nismo vidjeli
071 Kako je tvoja obitelj
072 Poznaješ li već ovo područje
073 Cijenim tvoje ljubazne riječi
074 Hvala što ste odvojili vrijeme
075 Zahvaljujem na vašoj podršci
076 To je bila moja greška
077 Hvala na brzom odgovoru
078 Pišem radi upita o ovome
079 U privitku je dokument
080 Na raspolaganju sam kad vam odgovara"""
LANG['sk'] = """001 To ma teší
002 To ma veľmi prekvapuje
003 Cítim sa trochu osamelo
004 Veľmi sa na to teším
005 Cítim pokoj a uvoľnenie
006 Mám trochu zlú náladu
007 Cítim veľké nadšenie
008 Mám radšej čaj než kávu
009 Mali by sme sa čoskoro stretnúť
010 Tvoje priateľstvo je skvelé
011 Chýbaš mi
012 Bolo to veľmi zábavné
013 Akí sú tvoji priatelia
014 Predstavím ťa svojim priateľom
015 Zostaňme v kontakte
016 Ďakujem za tvoje priateľstvo
017 Verím ti
018 Poznáme sa už roky
019 Urobme spolu niečo zábavné
020 Chceš sa k nám pridať
021 V sobotu máš čas
022 Poďme spolu na večeru
023 Prísť by bolo skvelé
024 Ďakujem, ale nemôžem prísť
025 O koľkej mám prísť
026 Môžem niečo priniesť
027 Príď na kávu
028 Pokojne sa k nám pridaj
029 Prídem s radosťou
030 Dáš si so mnou obed
031 Chcem ťa pozvať
032 Koľko je teraz hodín
033 Budem tam napoludnie
034 Po obede mám čas
035 Čo robíš dnes večer
036 Uvidíme sa v obvyklom čase
037 Zajtra ráno mám čas
038 Stretnime sa budúci týždeň
039 Prídem trochu skôr
040 Veľmi fúka
041 Zajtra môže snežiť
042 Vezmi si dáždnik
043 Je teplo a vlhko
044 Dnes v noci je jasno
045 Vonku mrzne
046 Zaťahuje sa
047 Prestalo pršať
048 Cíti sa jeseň
049 Dnes je trochu chladno
050 Musím uvariť večeru
051 Zavrieš dvere
052 Umyme riad
053 Utri prosím stôl
054 Kto varí dnes večer
055 Polejem rastliny
056 Upracme spolu
057 Zapneš kúrenie
058 Zvyčajne vstávam skoro
059 Každé ráno sa sprchujem
060 Čistím si zuby dvakrát denne
061 Do práce chodím autobusom
062 Na poludnie obedujem
063 Po večeri chodím na prechádzku
064 Pred spaním čítam
065 Každý deň si upratujem stôl
066 Celý deň pijem vodu
067 V noci zhasínam svetlá
068 Zvyčajne chodím spať skoro
069 Každé ráno raňajkujem
070 Dlho sme sa nevideli
071 Ako sa má tvoja rodina
072 Poznáš už túto oblasť
073 Vážim si tvoje milé slová
074 Ďakujem, že ste si urobili čas
075 Ďakujem za vašu podporu
076 Bola to moja chyba
077 Ďakujem za rýchlu odpoveď
078 Píšem kvôli otázke k tomu
079 V prílohe nájdete dokument
080 Som k dispozícii, kedykoľvek vám to vyhovuje"""
T = build(LANG, A, B)
