"""Phrases batch 60 (wave 5, slice 154:234): id ms vi ca hr sk. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 154, 234
CODES = ['id', 'ms', 'vi', 'ca', 'hr', 'sk']
SCRIPT = {c: 'Latn' for c in CODES}
LANG = {}
LANG['id'] = """001 Di mana pemeriksaan keamanan
002 Penerbangan saya dibatalkan
003 Saya ketinggalan penerbangan lanjutan
004 Jam berapa kita mendarat
005 Bolehkah kami minta handuk bersih
006 Jam berapa sarapan disajikan
007 Di mana lift
008 Apakah apartemen ini berperabot
009 Bisakah saya menjadwalkan kunjungan
010 Berapa lama masa sewanya
011 Kapan saya bisa pindah
012 Wastafelnya bocor
013 Pemanasnya perlu diperbaiki
014 Lingkungannya sangat ramah keluarga
015 Semuanya dalam jarak jalan kaki
016 Apakah jauh dari sini
017 Ada di sebelah kananmu
018 Ambil pintu keluar kedua
019 Kereta mana yang ke pusat kota
020 Isi penuh, tolong
021 Di mana saya bisa parkir di sini
022 Kami terjebak macet
023 Ban saya bocor
024 Mobil saya mogok
025 Nyalakan lampu depan
026 Periksa kaca spion sebelum belok
027 Apakah parkir di sini gratis
028 Ikuti petunjuk GPS
029 Ayo lewat jalan tol
030 Ada pekerjaan jalan di depan
031 Saya tidak tahu di mana saya berada
032 Menurut sudut pandang saya
033 Kalau kamu tanya saya
034 Kamu benar sekali
035 Itu tidak benar
036 Mari sepakat untuk berbeda pendapat
037 Tergantung situasinya
038 Saya sangat setuju
039 Itu layak dipertimbangkan
040 Apakah boleh memotret di sini
041 Pemandangan ini menakjubkan
042 Di mana saya bisa membeli suvenir
043 Apakah ada pemandu audio
044 Paspor saya hilang
045 Dompet saya dicuri
046 Telah terjadi kecelakaan
047 Di mana pintu darurat
048 Tolong panggil pemadam kebakaran
049 Saya butuh bantuan segera
050 Ponsel saya dicuri
051 Tolong kosongkan gedung
052 Tolong jaga jarak aman
053 Tenggorokan saya sakit
054 Gigi saya sakit
055 Tolong tarik napas dalam-dalam
056 Minumlah banyak air
057 Di mana apotek terdekat
058 Tenggat waktu saya ketat
059 Biar saya periksa jadwal
060 Kita bicara lagi nanti
061 Bisakah kamu menangani tugas ini
062 Kerja yang bagus untuk proyeknya
063 Mari bagi tugasnya
064 Kita lebih cepat dari jadwal
065 Mari periksa ulang detailnya
066 Apa kelebihan terbesarmu
067 Bagaimana kamu menghadapi tekanan
068 Kapan kamu bisa mulai
069 Terima kasih atas kesempatannya
070 Ceritakan tentang CV-mu
071 Apa tujuan kariermu
072 Apa pencapaian terbesarmu
073 Saya sangat memperhatikan detail
074 Saya suka memecahkan masalah rumit
075 Mari mulai
076 Mari tinjau agenda hari ini
077 Mikrofonmu dimatikan
078 Apakah ada yang punya pertanyaan
079 Apakah semua mendengar saya dengan jelas
080 Mari tetap pada topik"""
LANG['ms'] = """001 Di mana pemeriksaan keselamatan
002 Penerbangan saya dibatalkan
003 Saya terlepas penerbangan sambungan
004 Pukul berapa kita mendarat
005 Boleh kami minta tuala bersih
006 Pukul berapa sarapan dihidangkan
007 Di mana lif
008 Adakah pangsapuri ini berperabot
009 Bolehkah saya menjadualkan lawatan
010 Berapa lama tempoh sewa
011 Bilakah saya boleh berpindah
012 Singki bocor
013 Pemanas perlu dibaiki
014 Kawasan ini sangat mesra keluarga
015 Semuanya dalam jarak berjalan kaki
016 Adakah ia jauh dari sini
017 Ia di sebelah kanan anda
018 Ambil jalan keluar kedua
019 Kereta api mana ke pusat bandar
020 Isi penuh, tolong
021 Di mana saya boleh meletak kereta di sini
022 Kami terperangkap dalam kesesakan
023 Tayar saya pancit
024 Kereta saya rosak
025 Hidupkan lampu depan
026 Semak cermin sebelum membelok
027 Adakah tempat letak kereta di sini percuma
028 Ikut arahan GPS
029 Mari guna lebuh raya
030 Ada kerja jalan di hadapan
031 Saya tidak tahu di mana saya berada
032 Dari sudut pandangan saya
033 Kalau anda tanya saya
034 Anda memang betul
035 Itu tidak benar
036 Mari bersetuju untuk tidak sependapat
037 Bergantung pada keadaan
038 Saya sangat bersetuju
039 Itu patut dipertimbangkan
040 Adakah boleh mengambil gambar di sini
041 Pemandangan ini menakjubkan
042 Di mana saya boleh membeli cenderamata
043 Adakah panduan audio tersedia
044 Pasport saya hilang
045 Dompet saya dicuri
046 Telah berlaku kemalangan
047 Di mana pintu keluar kecemasan
048 Tolong panggil bomba
049 Saya perlukan bantuan segera
050 Telefon saya dicuri
051 Sila kosongkan bangunan
052 Sila jaga jarak yang selamat
053 Tekak saya sakit
054 Gigi saya sakit
055 Sila tarik nafas dalam-dalam
056 Minumlah banyak air
057 Di mana farmasi terdekat
058 Tarikh akhir saya suntuk
059 Biar saya semak jadual
060 Kita bercakap nanti
061 Bolehkah anda uruskan tugasan ini
062 Kerja yang bagus untuk projek itu
063 Mari bahagikan tugasan
064 Kita mendahului jadual
065 Mari semak butirannya sekali lagi
066 Apakah kekuatan terbesar anda
067 Bagaimana anda menangani tekanan
068 Bilakah anda boleh mula
069 Terima kasih atas peluang ini
070 Ceritakan tentang resume anda
071 Apakah matlamat kerjaya anda
072 Apakah pencapaian terbesar anda
073 Saya sangat teliti dengan butiran
074 Saya suka menyelesaikan masalah rumit
075 Mari mulakan
076 Mari semak agenda hari ini
077 Mikrofon anda dibisukan
078 Adakah sesiapa ada soalan
079 Adakah semua orang dapat mendengar saya dengan jelas
080 Mari kekal pada topik"""
LANG['vi'] = """001 Cổng kiểm tra an ninh ở đâu
002 Chuyến bay của tôi bị hủy
003 Tôi lỡ chuyến bay nối chuyến
004 Mấy giờ chúng ta hạ cánh
005 Cho chúng tôi xin khăn sạch được không
006 Mấy giờ phục vụ bữa sáng
007 Thang máy ở đâu
008 Căn hộ có sẵn nội thất không
009 Tôi có thể hẹn xem nhà không
010 Hợp đồng thuê kéo dài bao lâu
011 Khi nào tôi có thể chuyển vào
012 Bồn rửa bị rò rỉ
013 Hệ thống sưởi cần sửa
014 Khu phố rất phù hợp với gia đình
015 Mọi thứ đều trong tầm đi bộ
016 Chỗ đó có xa không
017 Ở bên phải bạn
018 Đi theo lối ra thứ hai
019 Tàu nào đi vào trung tâm
020 Làm ơn đổ đầy bình
021 Tôi có thể đỗ xe ở đâu
022 Chúng tôi bị kẹt xe
023 Lốp xe của tôi bị xẹp
024 Xe của tôi bị hỏng
025 Bật đèn pha lên
026 Kiểm tra gương trước khi rẽ
027 Đỗ xe ở đây có miễn phí không
028 Làm theo chỉ dẫn của GPS
029 Chúng ta đi đường cao tốc nhé
030 Phía trước có công trình sửa đường
031 Tôi không biết mình đang ở đâu
032 Theo quan điểm của tôi
033 Nếu bạn hỏi tôi
034 Bạn hoàn toàn đúng
035 Điều đó không đúng
036 Hãy cứ để mỗi người một ý kiến
037 Tùy vào tình huống
038 Tôi hoàn toàn đồng ý
039 Điều đó đáng cân nhắc
040 Ở đây có được chụp ảnh không
041 Khung cảnh này đẹp đến nghẹt thở
042 Tôi có thể mua quà lưu niệm ở đâu
043 Có hướng dẫn âm thanh không
044 Tôi làm mất hộ chiếu
045 Ví của tôi bị trộm
046 Đã xảy ra tai nạn
047 Lối thoát hiểm ở đâu
048 Làm ơn gọi cứu hỏa
049 Tôi cần được giúp đỡ gấp
050 Điện thoại của tôi bị trộm
051 Xin hãy sơ tán khỏi tòa nhà
052 Xin hãy giữ khoảng cách an toàn
053 Tôi bị đau họng
054 Tôi bị đau răng
055 Làm ơn hít thở sâu
056 Hãy uống nhiều nước
057 Hiệu thuốc gần nhất ở đâu
058 Hạn chót của tôi rất gấp
059 Để tôi xem lịch
060 Lát nữa mình nói chuyện tiếp
061 Bạn xử lý được việc này không
062 Làm dự án rất tốt
063 Hãy chia việc ra nhé
064 Chúng ta đang vượt tiến độ
065 Hãy kiểm tra lại chi tiết
066 Điểm mạnh lớn nhất của bạn là gì
067 Bạn xử lý áp lực thế nào
068 Khi nào bạn có thể bắt đầu
069 Cảm ơn vì cơ hội này
070 Hãy kể về hồ sơ của bạn
071 Mục tiêu nghề nghiệp của bạn là gì
072 Thành tích lớn nhất của bạn là gì
073 Tôi rất chú ý đến chi tiết
074 Tôi thích giải quyết vấn đề phức tạp
075 Bắt đầu nào
076 Hãy xem qua chương trình họp hôm nay
077 Micro của bạn đang tắt tiếng
078 Có ai có câu hỏi không
079 Mọi người nghe rõ tôi không
080 Hãy bám sát chủ đề"""
LANG['ca'] = """001 On és el control de seguretat
002 El meu vol ha estat cancel·lat
003 Se m'ha escapat el vol de connexió
004 A quina hora aterrem
005 Podríem tenir tovalloles netes
006 A quina hora se serveix l'esmorzar
007 On és l'ascensor
008 L'apartament està moblat
009 Puc concertar una visita
010 Quant dura el contracte de lloguer
011 Quan em puc mudar
012 La pica goteja
013 La calefacció s'ha de reparar
014 El barri és molt familiar
015 Tot és a distància a peu
016 És lluny d'aquí
017 És a la teva dreta
018 Pren la segona sortida
019 Quin tren va al centre
020 Ple, si us plau
021 On puc aparcar aquí
022 Estem atrapats en el trànsit
023 Tinc una roda punxada
024 El meu cotxe s'ha espatllat
025 Encén els fars
026 Revisa els miralls abans de girar
027 L'aparcament és gratuït aquí
028 Segueix les indicacions del GPS
029 Anem per l'autopista
030 Hi ha obres a la carretera més endavant
031 No sé on sóc
032 Des del meu punt de vista
033 Si em preguntes
034 Tens tota la raó
035 Això no és veritat
036 Quedem-nos cadascú amb la nostra opinió
037 Depèn de la situació
038 Hi estic totalment d'acord
039 Val la pena considerar-ho
040 Es pot fotografiar aquí
041 Aquestes vistes treuen l'alè
042 On puc comprar records
043 Hi ha audioguies
044 He perdut el passaport
045 M'han robat la cartera
046 Hi ha hagut un accident
047 On és la sortida d'emergència
048 Truqueu als bombers, si us plau
049 Necessito ajuda urgent
050 M'han robat el telèfon
051 Si us plau, evacueu l'edifici
052 Si us plau, mantingueu una distància segura
053 Em fa mal la gola
054 Em fa mal una dent
055 Respira profundament, si us plau
056 Beu molta aigua
057 On és la farmàcia més propera
058 Tinc un termini molt ajustat
059 Deixa'm mirar l'agenda
060 Parlem més tard
061 Pots encarregar-te d'aquesta tasca
062 Bona feina en el projecte
063 Repartim les tasques
064 Anem per davant del calendari
065 Tornem a revisar els detalls
066 Quins són els teus punts forts
067 Com gestiones la pressió
068 Quan pots començar
069 Gràcies per l'oportunitat
070 Explica'm el teu currículum
071 Quins són els teus objectius professionals
072 Quin és el teu èxit més gran
073 Em fixo molt en els detalls
074 M'agrada resoldre problemes complexos
075 Comencem
076 Revisem l'ordre del dia d'avui
077 Tens el micròfon silenciat
078 Algú té preguntes
079 Tothom m'escolta bé
080 Mantinguem-nos en el tema"""
LANG['hr'] = """001 Gdje je sigurnosna provjera
002 Moj let je otkazan
003 Povezani let mi je pobjegao
004 U koliko sati slijećemo
005 Možemo li dobiti čiste ručnike
006 U koliko sati se služi doručak
007 Gdje je lift
008 Je li stan namješten
009 Mogu li dogovoriti razgled
010 Koliko traje ugovor o najmu
011 Kada se mogu useliti
012 Sudoper curi
013 Grijanje treba popraviti
014 Kvart je vrlo obiteljski
015 Sve je na pješačkoj udaljenosti
016 Je li daleko odavde
017 To je s tvoje desne strane
018 Uzmi drugi izlaz
019 Koji vlak ide u centar
020 Napuni do vrha, molim
021 Gdje ovdje mogu parkirati
022 Zapeli smo u prometu
023 Probušila mi se guma
024 Moj auto se pokvario
025 Upali svjetla
026 Provjeri retrovizore prije skretanja
027 Je li parkiranje ovdje besplatno
028 Slijedi upute navigacije
029 Idemo autocestom
030 Ispred su radovi na cesti
031 Ne znam gdje sam
032 S moje točke gledišta
033 Ako mene pitaš
034 Potpuno si u pravu
035 To nije istina
036 Ostanimo svatko pri svome
037 Ovisi o situaciji
038 Potpuno se slažem
039 Vrijedi razmisliti o tome
040 Smije li se ovdje fotografirati
041 Ovaj pogled oduzima dah
042 Gdje mogu kupiti suvenire
043 Postoje li audiovodiči
044 Moja putovnica je izgubljena
045 Ukrali su mi novčanik
046 Dogodila se nesreća
047 Gdje je izlaz za nuždu
048 Molim vas, nazovite vatrogasce
049 Trebam hitnu pomoć
050 Ukrali su mi telefon
051 Molimo evakuirajte zgradu
052 Molimo držite sigurnu udaljenost
053 Boli me grlo
054 Boli me zub
055 Molim te, duboko udahni
056 Pij puno vode
057 Gdje je najbliža ljekarna
058 Imam napet rok
059 Provjerit ću svoj raspored
060 Čujemo se kasnije
061 Možeš li preuzeti ovaj zadatak
062 Odličan posao na projektu
063 Podijelimo zadatke
064 Ispred smo rasporeda
065 Provjerimo još jednom detalje
066 Koje su tvoje najveće prednosti
067 Kako se nosiš s pritiskom
068 Kada možeš početi
069 Hvala na prilici
070 Ispričaj mi o svom životopisu
071 Koji su tvoji karijerni ciljevi
072 Koje je tvoje najveće postignuće
073 Pazim na detalje
074 Volim rješavati složene probleme
075 Počnimo
076 Pogledajmo današnji dnevni red
077 Tvoj mikrofon je isključen
078 Ima li netko pitanja
079 Čuju li me svi dobro
080 Ostanimo na temi"""
LANG['sk'] = """001 Kde je bezpečnostná kontrola
002 Môj let bol zrušený
003 Nadväzujúci let mi ušiel
004 O koľkej pristávame
005 Mohli by sme dostať čisté uteráky
006 O koľkej sa podáva raňajky
007 Kde je výťah
008 Je byt zariadený
009 Môžem si dohodnúť obhliadku
010 Ako dlho trvá nájomná zmluva
011 Kedy sa môžem nasťahovať
012 Drez tečie
013 Kúrenie treba opraviť
014 Štvrť je veľmi vhodná pre rodiny
015 Všetko je v pešej vzdialenosti
016 Je to odtiaľto ďaleko
017 Je to po tvojej pravej strane
018 Vyjdi druhým výjazdom
019 Ktorý vlak ide do centra
020 Plnú nádrž, prosím
021 Kde tu môžem zaparkovať
022 Uviazli sme v kolóne
023 Mám prázdnu pneumatiku
024 Moje auto sa pokazilo
025 Zapni svetlá
026 Skontroluj zrkadlá pred odbočením
027 Je tu parkovanie zadarmo
028 Riaď sa navigáciou
029 Poďme po diaľnici
030 Vpredu sú cestné práce
031 Neviem, kde som
032 Z môjho pohľadu
033 Ak sa pýtaš mňa
034 Máš úplnú pravdu
035 To nie je pravda
036 Nechajme každého pri svojom názore
037 Záleží od situácie
038 Úplne súhlasím
039 Stojí to za zváženie
040 Je tu dovolené fotografovať
041 Tento výhľad berie dych
042 Kde môžem kúpiť suveníry
043 Sú k dispozícii audiosprievodcovia
044 Môj pas sa stratil
045 Ukradli mi peňaženku
046 Stala sa nehoda
047 Kde je núdzový východ
048 Zavolajte prosím hasičov
049 Naliehavo potrebujem pomoc
050 Ukradli mi telefón
051 Prosím, opustite budovu
052 Prosím, udržiavajte bezpečný odstup
053 Bolí ma hrdlo
054 Bolí ma zub
055 Prosím, zhlboka sa nadýchni
056 Pi veľa vody
057 Kde je najbližšia lekáreň
058 Mám napätý termín
059 Pozriem sa do kalendára
060 Ozveme sa neskôr
061 Zvládneš túto úlohu
062 Skvelá práca na projekte
063 Rozdeľme si úlohy
064 Sme pred plánom
065 Skontrolujme detaily ešte raz
066 Aké sú tvoje najväčšie prednosti
067 Ako zvládaš tlak
068 Kedy môžeš začať
069 Ďakujem za príležitosť
070 Povedz mi o svojom životopise
071 Aké sú tvoje kariérne ciele
072 Aký je tvoj najväčší úspech
073 Dávam veľký pozor na detaily
074 Riešenie zložitých problémov ma baví
075 Začnime
076 Prejdime si dnešný program
077 Máš vypnutý mikrofón
078 Má niekto otázky
079 Počujú ma všetci dobre
080 Zostaňme pri téme"""
T = build(LANG, A, B)
