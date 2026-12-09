"""Phrases batch 30 (wave 3): id ms vi ca hr sk. One translation per line in the order of phrases25_data; gender-neutral wording; blank line = unsure."""
from w3 import build
CODES = ['id', 'ms', 'vi', 'ca', 'hr', 'sk']
SCRIPT = {c: 'Latn' for c in CODES}
LANG = {
'id': """Senang bertemu denganmu
Semoga malammu menyenangkan
Sampaikan salamku untuk keluargamu
Saya senang berada di sini
Saya baru di sini
Saya punya dua saudara laki-laki
Saya sudah tinggal di sini setahun
Di sini nyaman
Apakah kamu orang sini
Apakah kamu sering ke sini
Apa yang membawamu ke sini
Semoga sukses ujiannya
Semoga semuanya lancar
Terima kasih sudah menunggu
Maaf mengganggu
Saya membuat kesalahan
Bisakah Anda membuka jendela
Tidak apa-apa
Saya belum tahu
Biar saya pikirkan dulu
Selamat pagi semuanya
Terima kasih sudah datang
Senang berkenalan dengan Anda
Di mana saya bisa menemukan sepatu
Apakah ada yang warna biru
Saya sedang mencari hadiah
Berapa harga ini
Bolehkah saya mencoba ini
Apakah ada warna lain
Saya ambil dua ini
Apakah ada kantong
Bisakah dibungkus sebagai hadiah
Meja untuk dua orang, tolong
Bolehkah kami duduk dekat jendela
Kami sudah memesan tempat
Saya mau sup
Apakah hidangan ini pedas
Bisakah tanpa bawang
Saya alergi kacang
Apakah mengandung susu
Saya tidak boleh makan apa pun yang berisi telur
Bisakah kami membayar terpisah
Apakah biaya layanan sudah termasuk
Seberapa jauh itu
Satu tiket, tolong
Kapan kereta berikutnya berangkat
Berangkat dari peron berapa
Berapa pemberhentian lagi
Di mana konter check-in
Saya ketinggalan penerbangan lanjutan
Saya ingin check-in
Jam berapa sarapan
Kamarnya terlalu bising
Bolehkah saya minta handuk tambahan
Bolehkah kami berfoto di sini
Bagaimana sejarah tempat ini
Di mana pemandangan terbaik
Saya akan mengirim laporannya kepada Anda
Saya akan menghubungi Anda hari ini
Tolong kirim sebelum besok
Apakah semua bisa melihat layar saya
Saya ingin menambahkan sesuatu
Itu saja dari saya
Bisakah Anda menjelaskan lagi
Bagaimana cara mengatakan kata ini
Apa pekerjaan rumahnya
Tolong bicara pelan-pelan
Saya merasa tidak enak badan
Saya demam sejak kemarin
Saya butuh obat sakit kepala
Apakah diminum bersama makanan
Tolong panggil dokter
Tolong panggil ambulans
Ada orang yang terluka
Halo, ini siapa
Bolehkah saya bicara dengan manajer
Mohon tunggu sebentar
Bisakah Anda menelepon saya kembali
Nanti saya telepon
Terima kasih atas pesanmu
Sampai ketemu di sana
Wi-Fi tidak berfungsi
Apa kata sandi Wi-Fi-nya
Bisakah Anda membantu saya dengan aplikasi ini
Saya agak gugup
Saya juga berpikir begitu
Saya melihatnya berbeda
Bagaimana akhir pekanmu
Senang bertemu lagi
Ayo mengobrol lagi segera
Mau ikut
Terima kasih atas undangannya
Saya ingin, tapi saya ada acara
Besok kamu ngapain
Ayo bertemu jam enam
Hari ini panas
Sebentar lagi hujan
Cuacanya berubah
Tolong lepas sepatumu
Bisakah kamu menyalakan lampu
Saya yang mencuci piring
Saya mencuci muka setiap pagi
Saya berangkat dari rumah jam delapan
Biasanya saya memasak di rumah""",
'ms': """Seronok bertemu awak
Semoga malam anda menyenangkan
Kirim salam kepada keluarga awak
Saya gembira berada di sini
Saya baru di sini
Saya ada dua saudara lelaki
Saya sudah tinggal di sini setahun
Di sini selesa
Adakah awak orang sini
Adakah awak sering datang ke sini
Apa yang membawa awak ke sini
Semoga berjaya dalam peperiksaan
Semoga semuanya berjalan lancar
Terima kasih kerana menunggu
Maaf mengganggu
Saya telah melakukan kesilapan
Boleh tolong buka tingkap
Tidak mengapa
Saya belum tahu
Biar saya fikirkan dahulu
Selamat pagi semua
Terima kasih kerana datang
Gembira berkenalan dengan anda
Di mana saya boleh jumpa kasut
Adakah ada yang berwarna biru
Saya sedang mencari hadiah
Berapa harga ini
Boleh saya cuba ini
Adakah ada warna lain
Saya ambil dua ini
Adakah ada beg plastik
Boleh tolong bungkuskan sebagai hadiah
Meja untuk dua orang, tolong
Boleh kami duduk dekat tingkap
Kami sudah menempah tempat
Saya mahu sup
Adakah hidangan ini pedas
Boleh tanpa bawang
Saya alah kepada kacang
Adakah ini mengandungi susu
Saya tidak boleh makan apa-apa yang ada telur
Boleh kami bayar berasingan
Adakah caj perkhidmatan sudah termasuk
Berapa jauh tempat itu
Satu tiket, tolong
Bilakah tren seterusnya bertolak
Bertolak dari platform mana
Berapa banyak perhentian lagi
Di mana kaunter daftar masuk
Saya terlepas penerbangan sambungan
Saya mahu mendaftar masuk
Pukul berapa sarapan
Bilik ini terlalu bising
Boleh saya minta tuala tambahan
Boleh kami bergambar di sini
Apakah sejarah tempat ini
Di mana pemandangan paling indah
Saya akan hantar laporan kepada anda
Saya akan hubungi anda hari ini
Sila hantar sebelum esok
Adakah semua orang nampak skrin saya
Saya ingin menambah sesuatu
Itu sahaja daripada saya
Boleh tolong terangkan sekali lagi
Bagaimana hendak sebut perkataan ini
Apakah kerja rumahnya
Sila cakap perlahan-lahan
Saya rasa tidak sihat
Saya demam sejak semalam
Saya perlukan ubat sakit kepala
Adakah perlu diambil bersama makanan
Tolong panggil doktor
Tolong panggil ambulans
Ada orang cedera
Helo, siapa ini
Boleh saya bercakap dengan pengurus
Sila tunggu sebentar
Boleh tolong telefon saya semula
Nanti saya telefon awak
Terima kasih atas mesej awak
Jumpa di sana
Wi-Fi tidak berfungsi
Apakah kata laluan Wi-Fi
Boleh tolong saya dengan aplikasi ini
Saya agak gementar
Saya pun fikir begitu
Saya nampak dengan cara lain
Bagaimana hujung minggu awak
Seronok jumpa awak lagi
Jom bersembang lagi nanti
Nak ikut tak
Terima kasih atas jemputan
Saya mahu, tetapi saya ada urusan
Awak buat apa esok
Jom jumpa pukul enam
Hari ini panas
Sekejap lagi hujan
Cuaca sedang berubah
Tolong tanggalkan kasut
Boleh tolong pasang lampu
Saya yang basuh pinggan
Saya basuh muka setiap pagi
Saya keluar rumah pukul lapan
Biasanya saya masak di rumah""",
'vi': """Rất vui được gặp bạn
Chúc bạn buổi tối vui vẻ
Cho tôi gửi lời hỏi thăm gia đình bạn
Tôi rất vui khi ở đây
Tôi mới đến đây
Tôi có hai người anh em trai
Tôi sống ở đây được một năm
Ở đây thật dễ chịu
Bạn là người ở đây à
Bạn có hay đến đây không
Điều gì đưa bạn đến đây
Chúc bạn thi tốt
Hy vọng mọi việc suôn sẻ
Cảm ơn đã chờ
Xin lỗi đã làm phiền
Tôi đã nhầm
Bạn có thể mở cửa sổ giúp tôi không
Không sao đâu
Tôi chưa biết
Để tôi suy nghĩ thêm
Chào buổi sáng mọi người
Cảm ơn đã đến
Rất hân hạnh được gặp bạn
Tôi có thể tìm giày ở đâu
Cái này có màu xanh không
Tôi đang tìm một món quà
Cái này giá bao nhiêu
Tôi thử cái này được không
Có màu khác không
Tôi lấy hai cái này
Bạn có túi không
Bạn gói giúp làm quà được không
Cho một bàn hai người
Chúng tôi ngồi cạnh cửa sổ được không
Chúng tôi đã đặt bàn
Cho tôi món súp
Món này có cay không
Cho tôi món này không hành được không
Tôi bị dị ứng các loại hạt
Món này có sữa không
Tôi không ăn được món có trứng
Chúng tôi trả riêng được không
Đã gồm phí phục vụ chưa
Chỗ đó xa không
Cho tôi một vé
Chuyến tàu tiếp theo khi nào khởi hành
Tàu khởi hành từ sân ga nào
Có bao nhiêu trạm
Quầy làm thủ tục ở đâu
Tôi lỡ chuyến bay nối chuyến
Tôi muốn nhận phòng
Bữa sáng lúc mấy giờ
Phòng quá ồn
Cho tôi thêm một cái khăn tắm được không
Chúng tôi chụp ảnh ở đây được không
Nơi này có lịch sử thế nào
Chỗ nào ngắm cảnh đẹp nhất
Tôi sẽ gửi báo cáo cho bạn
Hôm nay tôi sẽ trả lời bạn
Vui lòng gửi trước ngày mai
Mọi người thấy màn hình của tôi không
Tôi muốn bổ sung một điều
Phần của tôi đến đây là hết
Bạn giải thích lại được không
Từ này nói thế nào
Bài tập về nhà là gì
Vui lòng nói chậm thôi
Tôi thấy không khỏe
Tôi bị sốt từ hôm qua
Tôi cần thuốc đau đầu
Tôi có nên uống cùng bữa ăn không
Hãy gọi bác sĩ
Hãy gọi xe cấp cứu
Có người bị thương
A lô, ai đấy
Tôi nói chuyện với quản lý được không
Vui lòng chờ một lát
Bạn gọi lại cho tôi được không
Lát nữa tôi gọi bạn
Cảm ơn tin nhắn của bạn
Hẹn gặp ở đó
Wi-Fi không hoạt động
Mật khẩu Wi-Fi là gì
Bạn giúp tôi dùng ứng dụng này được không
Tôi hơi hồi hộp
Tôi cũng nghĩ vậy
Tôi nhìn nhận khác
Cuối tuần của bạn thế nào
Rất vui được gặp lại bạn
Sớm trò chuyện nhé
Bạn muốn đi cùng không
Cảm ơn lời mời
Tôi muốn đi nhưng tôi có việc
Ngày mai bạn làm gì
Gặp nhau lúc sáu giờ nhé
Hôm nay trời nóng
Trời sắp mưa
Thời tiết đang thay đổi
Làm ơn cởi giày ra
Bạn bật đèn giúp được không
Tôi sẽ rửa bát
Sáng nào tôi cũng rửa mặt
Tôi ra khỏi nhà lúc tám giờ
Tôi thường nấu ăn ở nhà""",
'ca': """M'alegra de veure't
Que passis una bona vetllada
Dona records a la teva família
M'alegra ser aquí
Acabo d'arribar aquí
Tinc dos germans
Visc aquí des de fa un any
Aquí s'està bé
Ets d'aquí
Véns sovint per aquí
Què et porta per aquí
Molta sort amb l'examen
Espero que tot vagi bé
Gràcies per esperar
Perdoneu la molèstia
He comès un error
Podríeu obrir la finestra
No passa res
Encara no ho sé
Deixa'm pensar-hi
Bon dia a tothom
Gràcies per venir
És un plaer conèixer-vos
On puc trobar sabates
El teniu en blau
Busco un regal
Quant costa això
Puc provar-m'ho
El teniu en un altre color
Em quedo aquests dos
Teniu una bossa
Ho podeu embolicar per a regal
Una taula per a dos, si us plau
Podem seure vora la finestra
Tenim una reserva
Voldria la sopa
Aquest plat és picant
El puc tenir sense ceba
Tinc al·lèrgia als fruits secs
Conté llet
No puc menjar res amb ous
Podem pagar per separat
El servei està inclòs
A quina distància és
Un bitllet, si us plau
Quan surt el proper tren
De quina andana surt
Quantes parades hi ha
On és el taulell de facturació
He perdut la connexió
Voldria fer el registre d'entrada
A quina hora és l'esmorzar
L'habitació és massa sorollosa
Puc tenir una tovallola més
Podem fer una foto aquí
Quina és la història d'aquest lloc
On hi ha la millor vista
Us enviaré l'informe
Us respondré avui
Envieu-ho abans de demà, si us plau
Tothom veu la meva pantalla
Voldria afegir una cosa
Per part meva, això és tot
Ho podeu explicar una altra vegada
Com es diu aquesta paraula
Quins són els deures
Parleu a poc a poc, si us plau
No em trobo bé
Tinc febre des d'ahir
Necessito alguna cosa per al mal de cap
L'he de prendre amb menjar
Truqueu a un metge
Truqueu una ambulància, si us plau
Algú està ferit
Hola, qui és
Puc parlar amb el responsable
Espereu un moment, si us plau
Em podeu tornar a trucar
Et truco més tard
Gràcies pel teu missatge
Ens veiem allà
El wifi no funciona
Quina és la contrasenya del wifi
Em podeu ajudar amb aquesta aplicació
Tinc una mica de nervis
Jo també ho penso
Jo ho veig diferent
Com ha anat el cap de setmana
És bo tornar-te a veure
Posem-nos al dia aviat
Vols venir
Gràcies per la invitació
M'agradaria, però tinc feina
Què fas demà
Quedem a les sis
Avui fa calor
Anirà a ploure
El temps està canviant
Treu-te les sabates, si us plau
Pots encendre el llum
Rentaré els plats jo
Em rento la cara cada matí
Surto de casa a les vuit
Normalment cuino a casa""",
'hr': """Lijepo te je vidjeti
Ugodnu večer
Pozdravi svoju obitelj
Drago mi je što sam ovdje
Ovdje sam odnedavno
Imam dva brata
Ovdje živim godinu dana
Ovdje je lijepo
Jesi li odavde
Dolaziš li često ovamo
Što te dovodi ovamo
Sretno na ispitu
Nadam se da će sve proći dobro
Hvala što ste pričekali
Oprostite na smetnji
To je moja pogreška
Možete li otvoriti prozor
U redu je
Još ne znam
Pusti me da razmislim
Dobro jutro svima
Hvala što ste došli
Drago mi je što smo se upoznali
Gdje mogu naći cipele
Imate li ovo u plavoj boji
Tražim poklon
Koliko ovo košta
Mogu li ovo probati
Imate li drugu boju
Uzimam ova dva
Imate li vrećicu
Možete li to zamotati kao poklon
Stol za dvoje, molim
Možemo li sjesti kraj prozora
Imamo rezervaciju
Molim juhu
Je li ovo jelo ljuto
Može li bez luka
Imam alergiju na orašaste plodove
Sadrži li mlijeko
Ne smijem jesti ništa s jajima
Možemo li platiti odvojeno
Je li usluga uključena
Koliko je daleko
Jednu kartu, molim
Kada polazi sljedeći vlak
S kojeg perona polazi
Koliko je stanica
Gdje je šalter za prijavu
Propao mi je spoj
Želim se prijaviti
U koliko sati je doručak
Soba je preglasna
Mogu li dobiti još jedan ručnik
Smijemo li ovdje fotografirati
Kakva je povijest ovog mjesta
Gdje je najljepši pogled
Poslat ću vam izvješće
Javit ću vam se danas
Pošaljite to do sutra, molim
Vide li svi moj zaslon
Želim nešto dodati
S moje strane to je sve
Možete li to objasniti ponovno
Kako se kaže ova riječ
Što je za zadaću
Govorite sporo, molim
Ne osjećam se dobro
Imam temperaturu od jučer
Trebam nešto za glavobolju
Trebam li to uzeti uz hranu
Pozovite liječnika
Pozovite hitnu pomoć, molim
Netko je ozlijeđen
Halo, tko je
Mogu li razgovarati s voditeljem
Pričekajte trenutak, molim
Možete li me nazvati natrag
Nazvat ću te kasnije
Hvala na poruci
Vidimo se tamo
Wi-Fi ne radi
Koja je lozinka za Wi-Fi
Možete li mi pomoći s ovom aplikacijom
Malo me hvata trema
I ja tako mislim
Ja to vidim drukčije
Kako je prošao vikend
Lijepo te je opet vidjeti
Čujmo se uskoro
Želiš li doći
Hvala na pozivu
Rado bih, ali imam obveze
Što radiš sutra
Nađimo se u šest
Danas je vruće
Past će kiša
Vrijeme se mijenja
Izuj cipele, molim te
Možeš li upaliti svjetlo
Ja ću oprati suđe
Svako jutro perem lice
Iz kuće odlazim u osam
Obično kuham kod kuće""",
'sk': """Je dobré ťa vidieť
Príjemný večer
Pozdravuj odo mňa rodinu
Teší ma, že som tu
Som tu prvýkrát
Mám dvoch bratov
Bývam tu už rok
Je tu príjemne
Si odtiaľto
Chodíš sem často
Čo ťa sem privádza
Veľa šťastia pri skúške
Dúfam, že všetko dopadne dobre
Ďakujem za čakanie
Ospravedlňujem sa za rušenie
Stala sa mi chyba
Mohli by ste otvoriť okno
To je v poriadku
Ešte neviem
Nechaj ma o tom premýšľať
Dobré ráno všetkým
Ďakujem, že ste prišli
Teší ma
Kde nájdem topánky
Máte toto v modrej
Hľadám darček
Koľko to stojí
Môžem si to vyskúšať
Máte to v inej farbe
Zoberiem si tieto dva
Máte tašku
Môžete to zabaliť ako darček
Stôl pre dvoch, prosím
Môžeme sedieť pri okne
Máme rezerváciu
Poprosím polievku
Je toto jedlo ostré
Môže byť bez cibule
Mám alergiu na orechy
Obsahuje to mlieko
Nesmiem nič s vajcami
Môžeme platiť osobitne
Je obsluha v cene
Ako je to ďaleko
Jeden lístok, prosím
Kedy odchádza ďalší vlak
Z ktorého nástupišťa odchádza
Koľko je to zastávok
Kde je odbavenie
Nadväzujúci spoj mi ušiel
Chcem sa ubytovať
O koľkej je raňajky
Izba je príliš hlučná
Môžem dostať ešte uterák
Môžeme tu fotiť
Aká je história tohto miesta
Kde je najlepší výhľad
Pošlem vám správu
Dnes sa vám ozvem
Pošlite to, prosím, do zajtra
Vidia všetci moju obrazovku
Chcem ešte niečo dodať
Z mojej strany je to všetko
Môžete to vysvetliť znova
Ako sa hovorí toto slovo
Čo je za domácu úlohu
Hovorte pomaly, prosím
Necítim sa dobre
Mám horúčku od včera
Potrebujem niečo na bolesť hlavy
Mám to užívať s jedlom
Zavolajte lekára
Zavolajte záchranku, prosím
Niekto je zranený
Haló, kto volá
Môžem hovoriť s vedúcim
Chvíľu počkajte, prosím
Môžete mi zavolať späť
Zavolám ti neskôr
Ďakujem za správu
Uvidíme sa tam
Wi-Fi nefunguje
Aké je heslo na Wi-Fi
Môžete mi pomôcť s touto aplikáciou
Mám trochu trému
Aj ja si to myslím
Ja to vidím inak
Aký bol tvoj víkend
Je dobré ťa zase vidieť
Čoskoro sa porozprávame
Chceš ísť s nami
Ďakujem za pozvanie
S radosťou, ale mám iné plány
Čo robíš zajtra
Stretnime sa o šiestej
Dnes je horúco
Bude pršať
Počasie sa mení
Vyzuj si topánky, prosím
Môžeš rozsvietiť svetlo
Ja umyjem riad
Každé ráno si umývam tvár
Z domu odchádzam o ôsmej
Zvyčajne varím doma""",
}
T = build(LANG)
