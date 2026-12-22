import 'istanbul.dart';

const damascusStops = [
  (site: 'Jambatan Barada', activity: 'Sambungkan sungai dalam mozek'),
  (site: 'Gerai buku', activity: 'Baca dan teka ibu kota'),
  (site: 'Bengkel mozek', activity: 'Cari tiga corak'),
  (site: 'Istana al-Khadra', activity: 'Padankan tokoh dengan sumbangan'),
  (site: 'Masjid Agung', activity: 'Kuiz akhir Umayyah'),
];

const cityStops = {
  1: [
    (site: 'Kota Bulat', activity: 'Kenal pasti pelan Baghdad'),
    (site: 'Istana Kubah Hijau', activity: 'Susun urusan di pusat kota'),
    (site: 'Pasar Buku', activity: 'Selesaikan teka-teki algebra'),
    (site: 'Baitul Hikmah', activity: 'Padankan tokoh dengan sumbangan'),
    (site: 'Al-Mustansiriyyah', activity: 'Bina garis masa Baghdad'),
  ],
  2: [
    (site: 'Jambatan Rom', activity: 'Cari asal usul pemerintahan'),
    (site: 'Masjid Agung', activity: 'Pulihkan gerbang dua tingkat'),
    (site: 'Perpustakaan', activity: 'Kelaskan manuskrip istana'),
    (site: 'Taman', activity: 'Kenali ilmuwan dan penaung'),
    (site: 'Madinat al-Zahra', activity: 'Susun sejarah Córdoba'),
  ],
  3: [
    (site: "Jeti Nil", activity: "Susun pesanan pengasas kota"),
    (site: "Al-Azhar", activity: "Agihkan bekalan ke masjid"),
    (site: "Dar al-Ilm", activity: "Uji cahaya dalam kebuk gelap"),
    (site: "Masjid al-Hakim", activity: "Padankan tokoh Kaherah"),
    (site: "Bab al-Futuh", activity: "Susun garis masa Fatimiyah"),
  ],
  4: [
    (site: "Bazar Isfahan", activity: "Jejaki pusat pemerintahan"),
    (site: "Menara Chihil Dukhtaran", activity: "Kenal pasti corak binaan"),
    (site: "Balai Cerap", activity: "Cari tengah hari suria"),
    (site: "Taman Air", activity: "Kenali penaung dan ilmuwan"),
    (site: "Masjid Jamek", activity: "Susun sejarah Seljuk Agung"),
  ],
  5: [
    (site: "Jeti Nil", activity: "Baca tiga pesanan dari Mesir"),
    (site: "Madrasah al-Salih", activity: "Cari bangunan yang betul"),
    (site: "Telaga Yusuf", activity: "Naikkan air ke dalam kubu"),
    (site: "Kubu Salahuddin", activity: "Kenali pembina dan pemerintah"),
    (site: "Menara Tinjau", activity: "Susun sejarah Ayyubiyah"),
  ],
  6: [
    (site: "Masjid Baybars", activity: "Jejaki kemenangan dan pembinaan"),
    (site: "Kompleks Qalawun", activity: "Bantu pengunjung mencari ruang"),
    (site: "Bengkel Kaca", activity: "Pulihkan corak lampu masjid"),
    (site: "Masjid Sultan Hasan", activity: "Padankan tokoh dengan jasa"),
    (site: "Kompleks Qaytbay", activity: "Lengkapkan garis masa Mamluk"),
  ],
  7: istanbulStops,
};

const profiles = {
  0: [
    (
      name: 'Muawiyah bin Abu Sufyan',
      field: 'Pentadbiran wilayah dan pemerintahan',
      work: 'Pernah mentadbir Syria sebagai gabenor. Pada 661 M beliau mengasaskan pemerintahan Umayyah dan menjadikan Damsyik ibu kota.',
      object: 'Damsyik menjadi pusat pemerintahan pada 661 M',
    ),
    (
      name: 'Abdul Malik bin Marwan',
      field: 'Kewangan dan pembaharuan mata wang',
      work: 'Memperkenalkan syiling dengan tulisan Arab. Beliau juga menaungi pembinaan Kubah Batu di Baitulmaqdis.',
      object: 'Dinar emas bertulisan Arab',
    ),
    (
      name: 'Al-Walid bin Abdul Malik',
      field: 'Pembangunan kota dan naungan seni bina',
      work: 'Pada 705 M beliau mengarahkan pembinaan Masjid Agung Damsyik. Para tukang menghiasinya dengan marmar dan mozek kaca.',
      object: 'Arahan membina Masjid Agung Damsyik',
    ),
    (
      name: 'Umar bin Abdul Aziz',
      field: 'Dasar percukaian dan keadilan sosial',
      work: 'Ketika memerintah dari 717 hingga 720 M, beliau berusaha menyamakan layanan cukai terhadap Muslim Arab dan bukan Arab.',
      object: 'Pembaharuan cukai untuk Muslim bukan Arab',
    ),
  ],
  1: [
    (
      name: 'Al-Mansur',
      field: 'Pentadbiran dan perancangan kota',
      work: 'Khalifah yang memilih tapak Baghdad di tebing Tigris pada 762. Kota baharu itu mempunyai empat pintu utama.',
      object: 'Pelan Kota Bulat',
    ),
    (
      name: 'Al-Khwarizmi',
      field: 'Matematik dan astronomi',
      work: 'Menulis karya tentang al-jabr dan menyusun jadual astronomi. Beliau menerangkan cara menggunakan algebra untuk menyelesaikan masalah harian.',
      object: 'Kitab tentang algebra',
    ),
    (
      name: 'Hunayn ibn Ishaq',
      field: 'Perubatan dan penterjemahan',
      work: 'Tabib yang menterjemahkan karya perubatan Yunani, termasuk karya Galen, ke bahasa Suryani dan Arab di Baghdad.',
      object: 'Terjemahan karya Galen',
    ),
    (
      name: 'Al-Mustansir Billah',
      field: 'Pemerintahan dan penaungan pendidikan',
      work: 'Khalifah yang memerintahkan pembinaan Madrasah al-Mustansiriyyah di Baghdad. Madrasah ini dibuka pada 1234.',
      object: 'Madrasah di tebing Tigris',
    ),
  ],
  2: [
    (
      name: 'Abd al-Rahman III',
      field: 'Pentadbiran dan pembangunan kota',
      work: 'Mengisytiharkan dirinya khalifah pada 929 dan membangunkan Madinat al-Zahra sebagai pusat pemerintahan di luar Córdoba.',
      object: 'Kota istana Madinat al-Zahra',
    ),
    (
      name: 'Al-Hakam II',
      field: 'Penaungan ilmu dan pengumpulan buku',
      work: 'Mengumpulkan manuskrip untuk perpustakaan istana. Baginda juga memperluas Masjid Agung Córdoba.',
      object: 'Koleksi manuskrip istana',
    ),
    (
      name: 'Al-Zahrawi',
      field: 'Perubatan dan pembedahan',
      work: 'Tabib dari kawasan Córdoba yang menghasilkan al-Tasrif. Karya itu menghuraikan ilmu perubatan dan menggambarkan alat pembedahan.',
      object: 'Ensiklopedia perubatan al-Tasrif',
    ),
    (
      name: 'Maslama al-Majriti',
      field: 'Astronomi dan matematik',
      work: 'Ahli astronomi di Córdoba yang menyemak jadual astronomi al-Khwarizmi. Karyanya menunjukkan bagaimana ilmu dari Baghdad dikembangkan di Andalusia.',
      object: 'Semakan jadual astronomi di Córdoba',
    ),
  ],
  3: [
    (
      name: "Jawhar al-Siqilli",
      field: "Ketenteraan dan perancangan bandar",
      work: "Panglima yang mengasaskan Kaherah pada 969 atas perintah Khalifah al-Muizz. Beliau juga memulakan pembinaan Masjid al-Azhar.",
      object: "Pengasas kota Kaherah",
    ),
    (
      name: "Ibn al-Haytham",
      field: "Optik dan matematik",
      work: "Mengkaji penglihatan dan perjalanan cahaya. Di Mesir, beliau menulis Kitab al-Manazir dan menyiasat bagaimana cahaya memasuki mata.",
      object: "Kitab al-Manazir",
    ),
    (
      name: "Al-Hakim bi-Amr Allah",
      field: "Pemerintahan dan penaungan ilmu",
      work: "Mengasaskan Dar al-Ilm di Kaherah pada 1005. Pusat pengajian ini mempunyai perpustakaan untuk membantu para pembaca dan sarjana.",
      object: "Penubuhan Dar al-Ilm",
    ),
    (
      name: "Badr al-Jamali",
      field: "Pentadbiran dan pertahanan kota",
      work: "Wazir yang mengukuhkan tembok Kaherah. Antara pintu yang dibinanya ialah Bab al-Futuh, dengan dua menara berbentuk bulat.",
      object: "Pertahanan Bab al-Futuh",
    ),
  ],
  4: [
    (
      name: "Malik Shah I",
      field: "Pemerintahan dan penaungan sains",
      work: "Sultan yang memerintah dari 1072 hingga 1092. Baginda menaungi ahli astronomi di Isfahan untuk memperbaik takwim.",
      object: "Penaung projek takwim diraja",
    ),
    (
      name: "Nizam al-Mulk",
      field: "Pentadbiran dan pendidikan",
      work: "Wazir yang menyokong rangkaian madrasah Nizamiyah. Beliau juga menaungi pembinaan kubah selatan Masjid Jamek Isfahan.",
      object: "Madrasah Nizamiyah",
    ),
    (
      name: "Umar Khayyam",
      field: "Astronomi dan matematik",
      work: "Mengkaji persamaan kubik dengan kaedah geometri. Bersama sekumpulan ahli astronomi beliau mengusahakan takwim suria Jalali.",
      object: "Pengiraan takwim Jalali",
    ),
    (
      name: "Taj al-Mulk",
      field: "Pentadbiran dan penaungan seni bina",
      work: "Pembesar Seljuk yang menaungi pembinaan kubah utara Masjid Jamek Isfahan pada 1088. Susunan bata membentuk corak geometri di dalam kubah.",
      object: "Kubah utara Masjid Jamek",
    ),
  ],
  5: [
    (
      name: "Salahuddin al-Ayyubi",
      field: "Strategi ketenteraan dan pemerintahan",
      work: "Mengasaskan pemerintahan Ayyubiyah di Mesir pada 1171 dan menawan semula Baitulmaqdis pada 1187.",
      object: "Penawanan semula Baitulmaqdis",
    ),
    (
      name: "Baha al-Din Qaraqush",
      field: "Penyeliaan kerja pembinaan",
      work: "Dipertanggungjawabkan oleh Salahuddin untuk menggali Telaga Yusuf pada batuan bukit bagi membekalkan air ke kubu.",
      object: "Projek menggali Telaga Yusuf",
    ),
    (
      name: "Al-Kamil",
      field: "Pentadbiran dan pembangunan kota",
      work: "Melengkapkan pembinaan kubu dan menjadikannya kediaman sultan serta pusat pemerintahan.",
      object: "Kubu menjadi kediaman sultan",
    ),
    (
      name: "Shajar al-Durr",
      field: "Kepimpinan politik dan naungan seni bina",
      work: "Memerintah Mesir seketika pada 1250 ketika peralihan kuasa kepada Mamluk. Beliau juga membina makam untuk Sultan al-Salih Ayyub.",
      object: "Pemerintahan singkat pada tahun peralihan",
    ),
  ],
  6: [
    (
      name: "Saif al-Din Qutuz",
      field: "Kepimpinan tentera",
      work: "Memimpin tentera Mamluk yang mengalahkan angkatan Mongol di Ain Jalut pada 1260.",
      object: "Panglima tertinggi di Ain Jalut",
    ),
    (
      name: "Al-Zahir Baybars",
      field: "Strategi pertahanan dan pentadbiran",
      work: "Berjuang di Ain Jalut sebelum menjadi sultan. Beliau mengarahkan pembinaan masjid besar di Kaherah pada 1266.",
      object: "Penaung masjid yang dimulakan pada 1266",
    ),
    (
      name: "Al-Mansur Qalawun",
      field: "Pentadbiran dan kebajikan awam",
      work: "Menaungi sebuah kompleks dengan hospital, madrasah dan makam. Hospitalnya memberi rawatan kepada orang ramai.",
      object: "Hospital dalam kompleks madrasah dan makam",
    ),
    (
      name: "Ibn Khaldun",
      field: "Sejarah, masyarakat dan kehakiman",
      work: "Pengarang al-Muqaddimah yang mengkaji bagaimana masyarakat dan kerajaan berubah. Beliau juga menjadi hakim mazhab Maliki di Kaherah.",
      object: "Kitab al-Muqaddimah",
    ),
  ],
  7: [
    (
      name: 'Süleyman I',
      field: 'Pemerintahan dan perundangan',
      work: 'Dikenali sebagai al-Qanuni kerana pembaharuan undang-undang. Seni khat dan seramik berkembang semasa pemerintahannya.',
      object: 'Himpunan undang-undang',
    ),
    (
      name: 'Mimar Sinan',
      field: 'Seni bina dan kejuruteraan',
      work: 'Ketua arkitek istana yang mereka bentuk kompleks Masjid Süleymaniye di Istanbul dan Masjid Selimiye di Edirne.',
      object: 'Pelan Masjid Süleymaniye',
    ),
    (
      name: 'Piri Reis',
      field: 'Pelayaran dan kartografi',
      work: 'Pelayar yang melukis peta dunia pada 1513. Karyanya Kitab-ı Bahriye mengandungi peta dan panduan pelayaran.',
      object: 'Peta dunia tahun 1513',
    ),
    (
      name: 'Sedefkâr Mehmed Ağa',
      field: 'Seni bina masjid',
      work: 'Arkitek Masjid Sultan Ahmed atau Masjid Biru di Istanbul. Empat menara mengapit ruang solat dan dua lagi mengapit halaman.',
      object: 'Pelan Masjid Biru',
    ),
  ],
};

final cityChapters = {
  1: [
    (
      era: '750–762 M',
      title: 'Empat pintu ke Baghdad',
      story: 'Kerajaan Abbasiyah bermula pada 750. Dua belas tahun kemudian, Khalifah al-Mansur memilih tapak di tebing Sungai Tigris untuk ibu kota baharu. Tembok bulatnya mempunyai empat pintu utama.',
      prompt: 'Bantu Rafi melengkapkan pelan kota.',
      hints: [
        'Sungai di sebelah kota',
        'Bilangan pintu utama',
        'Tahun pembinaan Baghdad bermula',
      ],
      options: ['Dua', '762', 'Guadalquivir', 'Empat', '750', 'Tigris'],
      order: [5, 3, 1],
      facts: [
        'Tigris menghubungkan Baghdad dengan kawasan lain melalui jalan air.',
        'Empat pintu utama membuka jalan ke arah yang berbeza.',
        '762 ialah permulaan pembinaan Baghdad. Kerajaan Abbasiyah sudah wujud sejak 750.',
      ],
    ),
    (
      era: 'Abad ke-8 M',
      title: 'Pesanan di tengah kota',
      story: 'Di pusat Kota Bulat, istana khalifah berkubah hijau berdiri bersebelahan masjid utama. Pedagang membawa barangan ke pasar dan para pembaca mencari salinan kitab.',
      prompt: 'Hantar setiap pesanan kepada penerima di tempat yang betul.',
      hints: [
        'Surat untuk khalifah',
        'Tikar untuk jemaah solat',
        'Kertas untuk penjual manuskrip',
      ],
      options: ['Pasar buku', 'Jeti', 'Istana', 'Masjid'],
      order: [2, 3, 0],
      facts: [
        'Istana ialah pusat pentadbiran khalifah.',
        'Masjid utama berhampiran istana menjadi tempat jemaah berkumpul.',
        'Perdagangan dan penyalinan buku membantu ilmu tersebar.',
      ],
    ),
    (
      era: 'Abad ke-9 M',
      title: 'Peti buku al-Khwarizmi',
      story: 'Al-Khwarizmi menerangkan cara mencari nilai yang belum diketahui. Peniaga buku tahu jumlah bukunya, tetapi sebahagian tersimpan di dalam peti. Setiap peti dalam satu soalan mengandungi bilangan buku yang sama.',
      prompt: 'Laraskan bilangan buku dalam satu peti sehingga kedua-dua belah seimbang.',
      hints: [
        '1 peti + 3 buku = 10 buku',
        '2 peti + 2 buku = 12 buku',
        '3 peti + 1 buku = 13 buku',
      ],
      options: ['4', '5', '7'],
      order: [2, 1, 0],
      facts: [
        '10 − 3 = 7. Ada tujuh buku dalam satu peti.',
        '12 − 2 = 10. Bahagi dua untuk mendapat lima buku setiap peti.',
        '13 − 1 = 12. Bahagi tiga untuk mendapat empat buku setiap peti.',
      ],
    ),
    peopleChapter(
      1,
      'Abad ke-8 hingga ke-13',
      'Jejak ilmu Baghdad',
      'Baitul Hikmah dikaitkan dengan kegiatan ilmiah di Baghdad. Di seluruh kota, para sarjana menterjemah karya lama dan menghasilkan kajian baharu. Kenali empat tokoh daripada beberapa generasi.',
    ),
    (
      era: '750–1258 M',
      title: 'Madrasah di tebing Tigris',
      story: 'Madrasah al-Mustansiriyyah dibuka pada 1234, berabad-abad selepas Kota Bulat dibina. Pada 1258, tentera Mongol menawan Baghdad dan menamatkan pemerintahan khalifah Abbasiyah di kota ini.',
      prompt: 'Padankan setiap tahun dengan peristiwa yang betul.',
      hints: ['750', '762', '1234', '1258'],
      options: [
        'Madrasah dibuka',
        'Abbasiyah mula memerintah',
        'Mongol menawan Baghdad',
        'Pembinaan Baghdad bermula',
      ],
      order: [1, 3, 0, 2],
      facts: [
        'Abbasiyah menggantikan Umayyah di pusat pemerintahan timur.',
        'Al-Mansur memilih tapak ibu kota baharu.',
        'Al-Mustansir Billah menaungi pembinaan madrasah ini.',
        'Pemerintahan Abbasiyah di Baghdad berakhir pada 1258.',
      ],
    ),
  ],
  2: [
    (
      era: '756 M',
      title: 'Menyeberangi Guadalquivir',
      story: 'Jambatan ini berasal dari zaman Rom dan dibaiki berkali-kali. Pada 756, Abd al-Rahman I mendirikan pemerintahan Umayyah yang bebas di al-Andalus dengan Córdoba sebagai ibu kota.',
      prompt: 'Pilih maklumat yang betul untuk catatan perjalanan.',
      hints: ['Asal jambatan', 'Pengasas pemerintahan bebas', 'Ibu kota'],
      options: [
        'Baghdad',
        'Abd al-Rahman I',
        'Zaman Rom',
        'Abd al-Rahman III',
        'Córdoba',
      ],
      order: [2, 1, 4],
      facts: [
        'Jambatan itu sudah wujud sebelum pemerintahan Umayyah.',
        'Abd al-Rahman I menjadi amir pada 756.',
        'Córdoba menjadi pusat pemerintahan dan ilmu di al-Andalus.',
      ],
    ),
    (
      era: 'Abad ke-8 hingga ke-10',
      title: 'Gerbang Masjid Agung',
      story: 'Gerbang bertingkat meninggikan ruang solat. Bata merah dan batu cerah membentuk jalur berselang-seli di atas tiang. Perhatikan dua tingkat gerbang pada model.',
      prompt: 'Tekan bahagian gerbang bawah untuk menukar warnanya. Ikut susunan gerbang atas.',
      hints: <String>[],
      options: <String>[],
      order: <int>[],
      facts: <String>[],
    ),
    (
      era: 'Abad ke-10 M',
      title: 'Pustaka al-Hakam II',
      story: 'Al-Hakam II menghimpunkan buku dari pelbagai tempat. Bayangkan Rafi sedang membantu menyusun manuskrip mengikut bidang. Astronomi mengkaji jasad langit, manakala pembedahan ialah cabang perubatan.',
      prompt: 'Pilih rak yang sesuai bagi setiap manuskrip.',
      hints: [
        'Jadual kedudukan planet',
        'Lukisan alat pembedahan',
        'Pelan gerbang dan tiang',
      ],
      options: ['Seni bina', 'Perubatan', 'Pelayaran', 'Astronomi'],
      order: [3, 1, 0],
      facts: [
        'Ahli astronomi menggunakan jadual untuk mengkaji gerakan planet.',
        'Al-Zahrawi menyertakan lukisan alat pembedahan dalam al-Tasrif.',
        'Pelan menerangkan cara bahagian bangunan disusun.',
      ],
    ),
    peopleChapter(
      2,
      'Abad ke-10 hingga awal abad ke-11',
      'Majlis ilmu di taman',
      'Khalifah mengumpulkan buku dan membangunkan kota. Para sarjana pula mengkaji perubatan dan bintang. Cari tokoh di sebalik setiap sumbangan.',
    ),
    (
      era: '756–1031 M',
      title: 'Dari amir kepada khalifah',
      story: 'Abd al-Rahman I memerintah sebagai amir mulai 756. Abd al-Rahman III mengisytiharkan dirinya khalifah pada 929 dan kemudian membina Madinat al-Zahra di luar Córdoba. Selepas perang saudara, khilafah berakhir pada 1031 dan wilayahnya berpecah menjadi kerajaan kecil yang disebut taifa.',
      prompt: 'Susun peristiwa daripada yang terawal hingga yang terakhir.',
      hints: ['756', '929', 'Selepas pengisytiharan khalifah', '1031'],
      options: [
        'Khilafah Córdoba berakhir',
        'Kota istana dibangunkan',
        'Pemerintahan amir bermula',
        'Abd al-Rahman III menjadi khalifah',
      ],
      order: [2, 3, 1, 0],
      facts: [
        'Pemerintahan Umayyah bebas bermula di Córdoba.',
        'Gelaran pemerintah berubah daripada amir kepada khalifah.',
        'Madinat al-Zahra menjadi pusat pentadbiran khilafah.',
        'Kerajaan Islam lain masih wujud di al-Andalus selepas 1031.',
      ],
    ),
  ],
  3: [
    (
      era: "909–969 M",
      title: "Utusan di tebing Nil",
      story: "Kerajaan Fatimiyah bermula di Afrika Utara pada 909. Pada 969, Khalifah al-Muizz mengutus Jawhar al-Siqilli ke Mesir. Jawhar mendirikan al-Qahirah, iaitu Kaherah, di utara Fustat.",
      prompt: "Lengkapkan tiga ruang dalam catatan utusan.",
      hints: [
        "Wilayah asal kerajaan",
        "Panglima yang mendirikan kota",
        "Nama kota baharu",
      ],
      options: [
        "Fustat",
        "Jawhar al-Siqilli",
        "Kaherah",
        "Afrika Utara",
        "Al-Muizz",
      ],
      order: [3, 1, 2],
      facts: [
        "Kerajaan ini sudah wujud enam dekad sebelum Kaherah diasaskan.",
        "Jawhar mengetuai angkatan yang memasuki Mesir.",
        "Kaherah dan Fustat bermula sebagai dua kota yang berlainan.",
      ],
    ),
    (
      era: "970 M",
      title: "Halaman ilmu al-Azhar",
      story: "Jawhar memulakan pembinaan al-Azhar pada 970. Di masjid ini, orang ramai bersolat dan berguru. Bayangkan Rafi membantu menyediakan ruang bacaan serta tempat menyalin buku.",
      prompt: "Pilih bekalan yang paling sesuai untuk setiap tugas.",
      hints: [
        "Membentangkan alas solat",
        "Menyediakan bahan untuk pena",
        "Menerangi naskhah selepas senja",
      ],
      options: ["Lampu minyak", "Tikar", "Batu tembok", "Dakwat"],
      order: [1, 3, 0],
      facts: [
        "Al-Azhar ialah masjid jemaah pertama di kota baharu ini.",
        "Teks yang disalin dengan tangan membantu menyebarkan ilmu.",
        "Masjid ini berkembang menjadi pusat pembelajaran.",
      ],
    ),
    (
      era: "Abad ke-11 M",
      title: "Eksperimen Ibn al-Haytham",
      story: "Bayangkan sebuah bilik gelap dengan satu lubang kecil. Cahaya bergerak lurus dari pelita melalui lubang ke skrin. Cahaya dari atas tiba di bawah, manakala cahaya dari bawah tiba di atas.",
      prompt: "Ikut sinar kuning melalui lubang. Tekan tempat cahaya akan jatuh pada skrin.",
      hints: ["Pelita di atas", "Pelita di bawah", "Pelita di tengah"],
      options: ["Atas", "Tengah", "Bawah"],
      order: [2, 0, 1],
      facts: [
        "Sinar dari atas melintasi lubang lalu sampai ke bawah.",
        "Sinar dari bawah pula menuju ke bahagian atas.",
        "Sinar yang sejajar dengan lubang terus ke tengah. Inilah prinsip imej terbalik.",
      ],
    ),
    peopleChapter(
      3,
      "Abad ke-10 hingga ke-11",
      "Siapa membina Kaherah?",
      "Al-Aziz memulakan pembinaan masjid ini pada 990. Anaknya, al-Hakim, menyempurnakannya pada 1013. Kenali juga panglima, saintis dan wazir yang membentuk kehidupan kota.",
    ),
    (
      era: "909–1171 M",
      title: "Jejak pada tembok kota",
      story: "Di antara dua menara Bab al-Futuh, Rafi menemui empat tarikh. Pintu ini dibina pada 1087. Pada 1171, Salahuddin menamatkan pemerintahan Fatimiyah di Mesir dan zaman Ayyubiyah bermula.",
      prompt: "Padankan setiap tahun dengan peristiwa yang berlaku.",
      hints: ["909", "969", "1087", "1171"],
      options: [
        "Bab al-Futuh dibina",
        "Fatimiyah berakhir",
        "Fatimiyah bermula",
        "Kaherah diasaskan",
      ],
      order: [2, 3, 0, 1],
      facts: [
        "Kerajaan diasaskan di Afrika Utara.",
        "Jawhar mengasaskan Kaherah.",
        "Badr al-Jamali mengukuhkan pintu utara kota.",
        "Kaherah terus berkembang di bawah pemerintahan Ayyubiyah.",
      ],
    ),
  ],
  4: [
    (
      era: "Sekitar 1040–1092 M",
      title: "Pesanan dari bazar",
      story: "Kemenangan Seljuk di Dandanqan pada 1040 mengukuhkan kuasa mereka di Khurasan. Isfahan berkembang sebagai pusat pemerintahan di bawah Malik Shah I. Pedagang di bazar membawa berita dari serata wilayah.",
      prompt: "Bantu Rafi melengkapkan catatan pedagang.",
      hints: [
        "Pertempuran penting pada 1040",
        "Pusat pemerintahan dalam peta ini",
        "Sultan yang memerintah pada 1072–1092",
      ],
      options: ["Isfahan", "Sanjar", "Malik Shah I", "Dandanqan", "Kaherah"],
      order: [3, 0, 2],
      facts: [
        "Kemenangan ini mengubah imbangan kuasa di Khurasan.",
        "Isfahan menjadi pusat pentadbiran dan seni bina.",
        "Malik Shah I juga menaungi kajian astronomi.",
      ],
    ),
    (
      era: "1107–1108 M",
      title: "Rahsia menara bata",
      story: "Menara Chihil Dukhtaran berbentuk silinder. Tukang menyusun bata dalam jalur bercorak. Inskripsi pada menara membantu ahli sejarah menentukan tarikh pembinaannya.",
      prompt: "Cari padanan untuk catatan tukang bina.",
      hints: [
        "Bentuk batang menara",
        "Bahan yang membentuk jalur hiasan",
        "Bukti bertulis bagi tarikh binaan",
      ],
      options: ["Bata", "Kayu", "Inskripsi", "Silinder", "Piramid"],
      order: [3, 0, 2],
      facts: [
        "Bentuk bulat menara dapat dilihat dari pelbagai arah.",
        "Kedudukan bata mengubah corak bayang pada dinding.",
        "Inskripsi mencatatkan tahun 501 Hijrah.",
      ],
    ),
    (
      era: "Sekitar 1079 M",
      title: "Bayang di balai cerap",
      story: "Umar Khayyam dan rakan-rakannya mengkaji pergerakan Matahari untuk menyusun takwim Jalali. Cuba cerapan mudah di Isfahan. Pada hari yang sama, bayang sebatang tiang paling pendek ketika tengah hari suria.",
      prompt: "Pilih bayang paling pendek bagi setiap hari cerapan. Ketiga-tiga tiang sama tinggi.",
      hints: ["Hari pertama", "Hari kedua", "Hari ketiga"],
      options: ["A", "B", "C"],
      order: [1, 2, 0],
      facts: [
        "Semakin tinggi kedudukan Matahari di langit, semakin pendek bayang tiang.",
        "Pada tengah hari suria, Matahari mencapai kedudukan tertinggi untuk hari itu.",
        "Pemerhatian berulang membantu ahli astronomi menjejaki perubahan musim.",
      ],
    ),
    peopleChapter(
      4,
      "Abad ke-11 M",
      "Majlis di taman",
      "Di sekitar kolam taman, Rafi membaca catatan tentang sultan, wazir dan ahli matematik. Bezakan tokoh yang menaungi projek dengan sarjana yang membuat pengiraan.",
    ),
    (
      era: "Sekitar 1040–1157 M",
      title: "Dua kubah, satu kota",
      story: "Masjid Jamek sudah wujud sebelum Seljuk. Nizam al-Mulk menaungi kubah selatan, manakala Taj al-Mulk menaungi kubah utara pada 1088. Perebutan kuasa selepas kematian Malik Shah pada 1092 melemahkan kesatuan empayar. Sanjar mangkat pada 1157.",
      prompt: "Padankan tahun dengan peristiwa untuk melengkapkan catatan.",
      hints: ["1040", "1088", "1092", "1157"],
      options: [
        "Sanjar mangkat",
        "Kubah utara dibina",
        "Kemenangan di Dandanqan",
        "Malik Shah mangkat",
      ],
      order: [2, 1, 3, 0],
      facts: [
        "Seljuk mengukuhkan kuasa di Khurasan.",
        "Taj al-Mulk menaungi kubah ini.",
        "Persaingan pewaris memecahkan kuasa pusat.",
        "Bab Seljuk Agung ini tamat di sini. Cabang Seljuk lain terus memerintah.",
      ],
    ),
  ],
  5: [
    (
      era: "1171–1187 M",
      title: "Tiga pesanan di jeti",
      story: "Sebuah perahu membawa berita dari Mesir. Pada 1171, Salahuddin menamatkan pemerintahan Fatimiyah. Lima tahun kemudian beliau memulakan pembinaan kubu di Bukit Muqattam. Pada 1187 beliau menawan semula Baitulmaqdis.",
      prompt: "Pilih tempat bagi setiap pesanan.",
      hints: [
        "Pusat pemerintahan baharu di Mesir",
        "Tapak tinggi untuk pertahanan",
        "Kota yang ditawan semula pada 1187",
      ],
      options: ["Baitulmaqdis", "Kaherah", "Bukit Muqattam"],
      order: [1, 2, 0],
      facts: [
        "Kaherah kekal sebagai pusat kuasa selepas 1171.",
        "Dari bukit, pengawal dapat melihat kawasan sekitar kota.",
        "Kemenangan ini berlaku selepas pertempuran Hattin.",
      ],
    ),
    (
      era: "Abad ke-13 M",
      title: "Ke mana mereka hendak pergi?",
      story: "Di Kaherah, Madrasah al-Salih menyediakan ruang belajar bagi empat mazhab fikah Sunni. Berdekatan pada peta ini, kubah kayu menaungi makam Imam al-Syafii. Di atas bukit pula terletak pusat pertahanan kota.",
      prompt: "Tunjukkan jalan kepada setiap pengunjung.",
      hints: [
        "Pelajar yang mahu mendalami fikah",
        "Pengawal yang bertugas di bukit",
        "Peziarah yang mencari kubah kayu",
      ],
      options: ["Kubu Salahuddin", "Makam Imam al-Syafii", "Madrasah al-Salih"],
      order: [2, 0, 1],
      facts: [
        "Sultan al-Salih Ayyub menaungi madrasah ini pada 1240-an.",
        "Tembok dan menara melindungi kawasan kubu.",
        "Bangunan makam yang berkubah ini berasal dari zaman Ayyubiyah.",
      ],
    ),
    (
      era: "Abad ke-12 M",
      title: "Dua roda, satu telaga",
      story: "Telaga Yusuf digali hampir 90 meter ke dalam batu. Lembu memutar dua roda penimba di aras berbeza. Air perlu singgah di takungan tengah sebelum sampai ke permukaan.",
      prompt:
          "Pilih roda yang boleh mencapai air. Kemudian salurkan air ke kolam.",
      hints: [
        "Air masih di dasar telaga.",
        "Air sudah di tengah telaga.",
        "Air sudah sampai di atas.",
      ],
      options: ["Atas", "Kolam", "Bawah"],
      order: [2, 0, 1],
      facts: [
        "Roda bawah membawa air ke takungan tengah.",
        "Roda atas membawa air ke permukaan.",
        "Bekalan air di dalam kubu penting ketika kota dikepung.",
      ],
    ),
    peopleChapter(
      5,
      "1171–1250 M",
      "Siapa di sebalik kubu?",
      "Seorang pengawal menyerahkan empat catatan kepada Rafi. Cari nama pemerintah dan penyelia projek yang sepadan dengan setiap catatan.",
    ),
    (
      era: "1171–1250 M di Mesir",
      title: "Pertukaran kuasa",
      story: "Dari menara ini Rafi melihat kubu yang terus digunakan selepas zaman Ayyubiyah. Pada 1250, pembunuhan Sultan Turanshah membuka jalan kepada pemerintahan Mamluk. Cabang Ayyubiyah lain masih berkuasa di luar Mesir.",
      prompt: "Susun peristiwa mengikut tahun pada batu penanda.",
      hints: ["1171", "1176", "1187", "1250"],
      options: [
        "Kubu mula dibina",
        "Peralihan kepada Mamluk",
        "Salahuddin memerintah Mesir sebagai pengasas Ayyubiyah",
        "Baitulmaqdis ditawan semula",
      ],
      order: [2, 0, 3, 1],
      facts: [
        "Pemerintahan Fatimiyah berakhir.",
        "Salahuddin memilih tapak tinggi di Muqattam.",
        "Salahuddin menguasai semula Baitulmaqdis.",
        "Bab Ayyubiyah di Mesir tamat di sini. Terokai Kaherah Mamluk seterusnya.",
      ],
    ),
  ],
  6: [
    (
      era: "1250–1266 M",
      title: "Dari medan ke halaman",
      story: "Mamluk mengambil alih Mesir pada 1250. Pada 1260 tentera pimpinan Qutuz menewaskan Mongol di Ain Jalut. Baybars turut bertempur di sana. Setelah menjadi sultan, beliau mengarahkan pembinaan masjid dengan halaman terbuka di Kaherah.",
      prompt: "Pilih jawapan untuk melengkapkan catatan Rafi.",
      hints: [
        "Tempat tentera Mongol ditewaskan",
        "Sultan yang memimpin tentera ketika itu",
        "Sultan yang mengasaskan masjid ini",
      ],
      options: ["Qutuz", "Ain Jalut", "Baybars"],
      order: [1, 0, 2],
      facts: [
        "Ain Jalut terletak di Palestin.",
        "Qutuz mengetuai tentera Mamluk pada 1260.",
        "Empat serambi mengelilingi halaman Masjid Baybars.",
      ],
    ),
    (
      era: "Abad ke-13 M",
      title: "Tiga pintu Qalawun",
      story: "Sebuah kompleks boleh berkhidmat untuk ramai orang. Sultan Qalawun menghimpunkan bimaristan, iaitu hospital, sebuah madrasah dan makam dalam satu kompleks.",
      prompt: "Pilih destinasi yang sesuai untuk setiap orang.",
      hints: [
        "Tabib yang hendak merawat pesakit",
        "Pelajar yang mencari guru",
        "Peziarah yang ingin menziarahi kubur sultan",
      ],
      options: ["Madrasah", "Makam", "Bimaristan"],
      order: [2, 0, 1],
      facts: [
        "Bimaristan menyediakan rawatan.",
        "Madrasah menjadi tempat pengajian.",
        "Makam berada dalam kompleks yang sama.",
      ],
    ),
    (
      era: "Abad ke-14 M",
      title: "Lampu kaca berenamel",
      story: "Tukang kaca zaman Mamluk menghias lampu masjid dengan enamel berwarna dan emas. Di bengkel Rafi, satu motif hilang daripada setiap jalur hiasan.",
      prompt: "Baca corak dari kiri ke kanan. Pilih motif yang mengisi ruang bertanda soal.",
      hints: [
        "Lengkapkan jalur pertama.",
        "Cari kumpulan tiga motif yang berulang.",
        "Perhatikan pasangan motif yang sama.",
      ],
      options: ["Bintang", "Bunga", "Berlian"],
      order: [1, 2, 0],
      facts: [
        "Bintang dan bunga berselang-seli.",
        "Urutan bunga, bintang dan berlian berulang.",
        "Dua berlian diikuti dua bintang. Corak ini direka untuk permainan.",
      ],
    ),
    peopleChapter(
      6,
      "Abad ke-13 dan ke-14 M",
      "Catatan di empat iwan",
      "Empat iwan, iaitu ruang besar yang terbuka ke halaman, mengelilingi halaman Masjid Sultan Hasan. Di setiap iwan Rafi menemui satu petunjuk tentang tokoh zaman Mamluk.",
    ),
    (
      era: "1250–1517 M",
      title: "Kubah di penghujung zaman",
      story: "Kubah batu Kompleks Qaytbay memadukan corak geometri dan tumbuhan. Kompleks ini dibina pada 1470-an. Beberapa dekad kemudian, tentera Uthmaniyyah menewaskan Mamluk dan menguasai Mesir pada 1517.",
      prompt: "Pilih peristiwa yang berlaku pada setiap tarikh.",
      hints: ["1250", "1260", "1472–1474", "1517"],
      options: [
        "Kemenangan di Ain Jalut",
        "Kompleks Qaytbay dibina",
        "Mesir dikuasai Uthmaniyyah",
        "Permulaan pemerintahan Mamluk di Mesir",
      ],
      order: [3, 0, 1, 2],
      facts: [
        "Mamluk mengambil alih kuasa daripada Ayyubiyah di Mesir.",
        "Kemenangan ini menyekat kemaraan Mongol.",
        "Kompleks ini juga menyediakan tempat orang ramai mendapatkan air.",
        "Kesultanan Mamluk berakhir. Warisan binaannya kekal di Kaherah.",
      ],
    ),
  ],
  7: chronicles,
};

({
  String era,
  String title,
  String story,
  String prompt,
  List<String> hints,
  List<String> options,
  List<int> order,
  List<String> facts,
})
peopleChapter(int city, String era, String title, String story) {
  final people = profiles[city]!;
  return (
    era: era,
    title: title,
    story: story,
    prompt:
        'Padankan sumbangan dengan tokoh. Buka Tokoh jika perlukan petunjuk.',
    hints: [for (final p in people) p.object],
    options: [
      for (final i in [2, 0, 3, 1]) people[i].name,
    ],
    order: [1, 3, 0, 2],
    facts: [for (final p in people) '${p.name} · ${p.field}. ${p.work}'],
  );
}

// The other four stops in Damascus use the interactive book.
final damascusPeople = peopleChapter(
  0,
  '661–750 M',
  'Empat catatan istana',
  'Rafi menemui empat catatan tentang khalifah Umayyah. Siapakah yang memilih ibu kota, memperbaharui mata wang, menaungi pembinaan masjid dan mengubah dasar cukai?',
);

class CityChallenge {
  CityChallenge(this.city, this.cp)
    : assert(city == 0 ? cp == 4 : cp >= 1 && cp <= cityStops[city]!.length);
  late final entry = city == 0 ? damascusPeople : cityChapters[city]![cp - 1];
  List<({String site, String activity})> get sites =>
      city == 0 ? damascusStops : cityStops[city]!;
  final int city, cp;
  final _turns = [3, 2, 1, 3];
  final _stones = [false, false, true, true, false, true, false];
  int _step = 0;
  int get step => _step;
  int turns(int tile) => _turns[tile];
  bool red(int tile) => _stones[tile];
  bool get experiment => (city >= 3 && city <= 6) && cp == 3;
  bool get mosaic => city == 7 && cp == 4;
  bool get arches => city == 2 && cp == 2;
  bool get algebra => city == 1 && cp == 3;
  int get total => arches
      ? _stones.length
      : mosaic
      ? 4
      : entry.order.length;
  int get correct => arches
      ? _stones.indexed.where((e) => e.$1.isEven == e.$2).length
      : mosaic
      ? _turns.where((t) => t % 4 == 0).length
      : step;
  bool get solved => correct == total;
  void flip(int i) {
    if (arches && !solved && i >= 0 && i < total) _stones[i] = !_stones[i];
  }

  void rotate(int tile) {
    if (mosaic && !solved && tile >= 0 && tile < 4) _turns[tile]++;
  }

  bool choose(int index) {
    if (mosaic || arches || solved || entry.order[step] != index) {
      return false;
    }
    _step++;
    return true;
  }
}
