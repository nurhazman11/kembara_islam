// References are attached to the pages that use them. Quiz feedback points
// back to the same page, so the reader can check the evidence.
const met = 'The Metropolitan Museum of Art';
const culture = 'Kementerian Kebudayaan Perancis';
const mosque = 'https://archeologie.culture.gouv.fr/mosquee-omeyyades/en/';
const sources = [
  (
    publisher: met,
    title: 'The Art of the Umayyad Period (661–750)',
    url: 'https://www.metmuseum.org/essays/the-art-of-the-umayyad-period-661-750',
  ),
  (
    publisher: met,
    title: 'The Art of the Abbasid Period (750–1258)',
    url: 'https://www.metmuseum.org/essays/the-art-of-the-abbasid-period-750-1258',
  ),
  (
    publisher: culture,
    title: 'The history of Umayyad caliphate',
    url: '${mosque}history-umayyad-caliphate',
  ),
  (
    publisher: culture,
    title: 'The Mosque of al-Walid I',
    url: '${mosque}mosque-al-walid-i',
  ),
  (
    publisher: culture,
    title: 'Precious marbles and gold-ground mosaics',
    url: '${mosque}precious-marbles-and-gold-ground-mosaics',
  ),
  (
    publisher: culture,
    title: 'Trees and architecture',
    url: '${mosque}trees-and-architecture',
  ),
  (
    publisher: met,
    title: 'Abd al Malik ibn Marwan',
    url: 'https://www.metmuseum.org/exhibitions/listings/2012/byzantium-and-islam/blog/characters/posts/abd-al-malik',
  ),
  (
    publisher: 'Encyclopedia.com',
    title: 'Umar ibn Abd al-Aziz',
    url: 'https://www.encyclopedia.com/history/news-wires-white-papers-and-books/umar-ibn-abd-al-aziz',
  ),
];

typedef Fact = (String, String);

class Lesson {
  const Lesson(
    this.topic,
    this.title,
    this.intro,
    this.facts,
    this.more,
    this.prompt,
    this.refs,
  );
  final String topic, title, intro, more, prompt;
  final List<Fact> facts;
  final List<int> refs;

  String narration(bool detailed) =>
      [
            title,
            intro,
            for (final (label, text) in facts) '$label. $text',
            if (detailed) more,
            prompt,
          ]
          .join('. ')
          .replaceAll('..', '.')
          .replaceAll('–', ' hingga ')
          .replaceAllMapped(RegExp(r'(\d) M\b'), (m) => '${m[1]} Masihi')
          .replaceAll('al-Walid I', 'al-Walid pertama');
}

const lessons = [
  Lesson(
    'Pengenalan',
    'Selamat datang ke Damsyik!',
    'Rafi membuka buku catatannya di sebuah kota di Syria. Di sinilah para khalifah Umayyah mentadbir kerajaan mereka.',
    [
      ('Pengasas', 'Muawiyah bin Abu Sufyan'),
      ('Ibu kota', 'Damsyik'),
      ('Tempoh pemerintahan', '661–750 M'),
    ],
    'Muawiyah pernah menjadi gabenor Syria. Apabila beliau menjadi khalifah, pusat pemerintahan berpindah dari Semenanjung Arab ke Syria. Bahasa Arab menjadi bahasa rasmi kerajaan Umayyah.',
    'Kalau kamu menulis alamat ibu kota pada poskad Rafi, nama kota mana yang kamu pilih?',
    [0, 2],
  ),
  Lesson(
    'Garis masa',
    'Dari 661 hingga 750 M',
    'Perhatikan bagaimana pusat pemerintahan berubah dari satu zaman ke zaman yang lain.',
    [
      ('661 M', 'Muawiyah mengasaskan pemerintahan Umayyah.'),
      (
        '705 M',
        'Khalifah al-Walid I mengarahkan pembinaan Masjid Agung Damsyik.',
      ),
      (
        '750 M',
        'Abbasiyah mengambil alih kuasa. Pemerintahan Umayyah di Damsyik berakhir.',
      ),
    ],
    'Ketegangan antara pemerintah dengan golongan tempatan di wilayah baharu menyumbang kepada kebangkitan Abbasiyah. Pusat kuasa beralih dari Syria ke Iraq. Baghdad diasaskan kemudian, pada 762 M.',
    'Peristiwa manakah yang berlaku dahulu, pembinaan masjid atau peralihan kuasa kepada Abbasiyah?',
    [0, 3, 1, 2],
  ),
  Lesson(
    'Tokoh dan gelaran',
    'Siapakah khalifah?',
    'Khalifah ialah gelaran pemimpin kerajaan ini. Setiap tokoh mempunyai sumbangan yang berbeza.',
    [
      (
        'Muawiyah bin Abu Sufyan',
        'Khalifah pengasas, 661–680 M. Beliau berpengalaman dalam pentadbiran wilayah Syria.',
      ),
      (
        'Abdul Malik bin Marwan',
        'Khalifah, 685–705 M. Beliau memperbaharui mata wang dan menaungi pembinaan Kubah Batu di Baitulmaqdis.',
      ),
      (
        'Al-Walid bin Abdul Malik',
        'Khalifah, 705–715 M. Beliau mengarahkan pembinaan Masjid Agung Damsyik.',
      ),
      (
        'Umar bin Abdul Aziz',
        'Khalifah, 717–720 M. Beliau mengusahakan layanan cukai yang lebih adil terhadap Muslim bukan Arab.',
      ),
    ],
    'Muawiyah memperkenalkan pewarisan kuasa dalam keluarga. Dalam projek binaan pula, khalifah bertindak sebagai penaung. Arkitek merancang ruang dan tukang mahir menghasilkan hiasan.',
    'Siapa yang mengarahkan pembinaan masjid, dan siapa yang menyusun kepingan mozek?',
    [0, 2, 3, 4, 6, 7],
  ),
  Lesson(
    'Keistimewaan',
    'Seni bina Masjid Agung',
    'Di halaman masjid, Rafi melihat deretan tiang yang bersambung dengan lengkungan batu.',
    [
      (
        'Ruang solat',
        'Dua tingkat deretan gerbang menyokong bumbung ruang solat.',
      ),
      (
        'Hiasan dinding',
        'Bahagian bawah dinding disaluti marmar. Bahagian atas dihiasi mozek kaca berkilau.',
      ),
    ],
    'Arkitek menggunakan semula sebahagian tembok dan pintu masuk yang sudah ada di tapak itu. Walaupun bangunan mengalami banyak perubahan, pelan asas abad kelapan masih dapat dikenal pasti.',
    'Cari bentuk gerbang pada ilustrasi. Apa yang disokong oleh gerbang di ruang solat?',
    [3, 4],
  ),
  Lesson(
    'Seni mozek',
    'Rahsia Mozek Emas',
    'Lihat gambar ini dari dekat. Banyak kepingan kecil membentuk satu pemandangan apabila dilihat dari jauh.',
    [
      (
        'Bahan',
        'Tukang menyusun kepingan kaca kecil, termasuk kepingan berwarna emas.',
      ),
      (
        'Corak',
        'Mozek masjid memaparkan pokok berbuah dan bangunan. Dalam misi Rafi, cari juga sungai biru.',
      ),
    ],
    'Ada pengkaji yang mengaitkan pemandangan pada Panel Barada dengan tebing sungai di Damsyik. Tiada keterangan bertulis pada mozek itu untuk mengesahkan tafsiran tersebut.',
    'Bolehkah kamu mencari pokok, bangunan dan sungai dalam mozek permainan ini?',
    [4, 5],
  ),
];

const questions = [
  (
    page: 0,
    text: 'Siapakah pengasas kerajaan Umayyah di Damsyik?',
    choices: [
      'Al-Walid bin Abdul Malik',
      'Muawiyah bin Abu Sufyan',
      'Abdul Malik bin Marwan',
    ],
    answer: 1,
    reason: 'Muawiyah mengasaskan kerajaan ini pada 661 M.',
  ),
  (
    page: 1,
    text: 'Apakah yang berlaku pada 750 M?',
    choices: [
      'Baghdad diasaskan',
      'Masjid Agung mula dibina',
      'Abbasiyah mengambil alih kuasa',
    ],
    answer: 2,
    reason: 'Pemerintahan Umayyah di Damsyik berakhir apabila Abbasiyah mengambil alih kuasa.',
  ),
  (
    page: 2,
    text: 'Siapa yang mengarahkan pembinaan Masjid Agung Damsyik?',
    choices: [
      'Al-Walid bin Abdul Malik',
      'Abdul Malik bin Marwan',
      'Muawiyah bin Abu Sufyan',
    ],
    answer: 0,
    reason: 'Al-Walid I memberi arahan itu pada 705 M. Tukang mahir pula menghasilkan hiasannya.',
  ),
  (
    page: 3,
    text: 'Apakah fungsi deretan gerbang di ruang solat?',
    choices: ['Mengalirkan air', 'Menyokong bumbung', 'Menyimpan buku'],
    answer: 1,
    reason: 'Dua tingkat deretan gerbang menyokong bumbung ruang solat.',
  ),
  (
    page: 4,
    text: 'Apakah bahan yang digunakan dalam mozek berkilau itu?',
    choices: ['Kepingan kaca', 'Daun kering', 'Kain tenun'],
    answer: 0,
    reason: 'Tukang menyusun kepingan kaca kecil menjadi gambar pokok dan bangunan.',
  ),
];

/// One session belongs to the atlas, so returning to the map preserves the book.
class BookProgress {
  int page = 0;
  bool detailed = false;
  int stage = 0;
  final found = <int>{};
  final tiles = [0, 2, 1];
  bool capitalCorrect = false;
  bool stamped = false;
  int question = 0;
  final answers = <int>[];
  int get score => [
    for (int i = 0; i < answers.length; i++)
      if (answers[i] == questions[i].answer) i,
  ].length;
  void replayQuiz() {
    answers.clear();
    question = 0;
  }

  void replayMission() {
    stage = 0;
    found.clear();
    tiles.setAll(0, [0, 2, 1]);
  }
}
