const istanbulStops = [
  (site: 'Bazar', activity: 'Kenal pasti pengasas kerajaan'),
  (site: 'Hagia Sophia', activity: 'Susun kisah sebuah bangunan'),
  (site: 'Istana Topkapı', activity: 'Padankan tokoh dengan sumbangan'),
  (site: 'Masjid Biru', activity: 'Putar empat jubin İznik'),
  (site: 'Pelabuhan', activity: 'Bina garis masa akhir kerajaan'),
];

const chronicles = [
  (
    era: 'Sekitar 1299 M',
    title: 'Dari Anatolia ke sebuah empayar',
    story: 'Seorang pedagang menyimpan tiga catatan tentang asal usul kerajaan. Osman I memimpin sebuah wilayah kecil di barat laut Anatolia. Sekitar 1299 sering digunakan sebagai tahun permulaan dinastinya. Nama Uthmaniyyah berasal daripada nama Osman.',
    prompt: 'Lengkapkan catatan pedagang.',
    hints: [
      'Siapakah pengasasnya?',
      'Di manakah kerajaan ini bermula?',
      'Sekitar tahun berapakah dinasti ini bermula?',
    ],
    options: ['1453', 'Osman I', 'Anatolia', '1299', 'Mehmed II', 'Istanbul'],
    order: [1, 2, 3],
    facts: [
      'Osman I mengasaskan dinasti Uthmaniyyah.',
      'Pusat awalnya di Anatolia, jauh sebelum Istanbul menjadi ibu kota.',
      'Sekitar 1299 ialah tarikh tradisional penubuhannya.',
    ],
  ),
  (
    era: '1453 M',
    title: 'Satu bangunan, dua zaman',
    story: 'Hagia Sophia sudah berdiri sebagai gereja Byzantine ketika Sultan Mehmed II menawan Konstantinopel pada 1453. Baginda menjadikannya masjid. Pemerintah selepasnya menambah menara dan memperkukuh bangunan itu.',
    prompt: 'Pilih peristiwa mengikut urutan, bermula dengan yang paling awal.',
    hints: [
      'Sebelum penaklukan',
      'Ketika kota bertukar tangan',
      'Selepas penaklukan',
    ],
    options: [
      'Hagia Sophia dijadikan masjid',
      'Mehmed II menawan Konstantinopel',
      'Hagia Sophia digunakan sebagai gereja',
    ],
    order: [2, 1, 0],
    facts: [
      'Hagia Sophia berasal daripada zaman Byzantine.',
      'Pada 1453, kota ini jatuh ke tangan Uthmaniyyah.',
      'Fungsi bangunan berubah dan ciri seni bina baharu ditambah beransur-ansur.',
    ],
  ),
  (
    era: '1520–1566 M',
    title: 'Zaman kegemilangan',
    story: 'Sultan Süleyman I memerintah dari Istana Topkapı. Baginda dikenali sebagai al-Qanuni kerana pembaharuan undang-undang. Ketika itu, seni khat, seramik dan seni bina berkembang. Mimar Sinan, ketua arkitek istana, mereka bentuk kompleks Masjid Süleymaniye.',
    prompt: 'Bantu penjaga istana melabelkan tiga bahan pameran.',
    hints: [
      'Himpunan undang-undang yang diperbaharui',
      'Pelan Masjid Süleymaniye',
      'Manuskrip dengan tulisan indah',
    ],
    options: ['Mimar Sinan', 'Seni khat', 'Süleyman I'],
    order: [2, 0, 1],
    facts: [
      'Gelaran al-Qanuni berkaitan dengan usaha Süleyman menyusun undang-undang.',
      'Sinan membina kompleks Süleymaniye di Istanbul pada abad ke-16.',
      'Seni khat ialah seni menulis dengan indah.',
    ],
  ),
  (
    era: 'Awal abad ke-17',
    title: 'Rahsia warna biru',
    story: 'Masjid Sultan Ahmed mempunyai enam menara. Gelaran Masjid Biru berasal daripada ribuan jubin İznik di bahagian dalamnya. Perhatikan bagaimana motif bunga berulang apabila empat jubin bercantum.',
    prompt: 'Tekan jubin untuk memutarnya. Satukan empat suku bulatan emas di tengah.',
    hints: <String>[],
    options: <String>[],
    order: <int>[],
    facts: <String>[],
  ),
  (
    era: '1918–1924 M',
    title: 'Berakhirnya kesultanan',
    story: 'Gerakan kemerdekaan di Balkan dan peperangan menyebabkan kerajaan kehilangan wilayah. Kekalahan dalam Perang Dunia Pertama melemahkan lagi kuasa istana. Gerakan kebangsaan berpusat di Ankara dan parlimen di sana memansuhkan kesultanan. Jawatan khalifah kekal seketika.',
    prompt:
        'Padankan berita dengan tahunnya. Mulakan dengan berita paling awal.',
    hints: ['1918', '1 November 1922', '29 Oktober 1923', '3 Mac 1924'],
    options: [
      'Republik Turki diisytiharkan',
      'Khilafah dimansuhkan',
      'Uthmaniyyah kalah dalam Perang Dunia Pertama',
      'Kesultanan dimansuhkan',
    ],
    order: [2, 3, 0, 1],
    facts: [
      'Kekalahan pada 1918 mempercepat krisis politik. Kesultanan masih wujud ketika itu.',
      'Parlimen di Ankara memansuhkan kesultanan pada 1922. Inilah akhir kerajaan Uthmaniyyah.',
      'Republik Turki diisytiharkan pada 1923.',
      'Jawatan khalifah dimansuhkan pada 1924, dua tahun selepas berakhirnya kesultanan.',
    ],
  ),
];

class IstanbulChallenge {
  IstanbulChallenge(this.cp) : assert(cp >= 1 && cp <= istanbulStops.length);
  final int cp;
  final _turns = [3, 2, 1, 3];
  int _step = 0;
  int get step => _step;
  int turns(int tile) => _turns[tile];
  bool get mosaic => cp == 4;
  int get total => mosaic ? 4 : chronicles[cp - 1].order.length;
  int get correct => mosaic ? _turns.where((t) => t % 4 == 0).length : step;
  bool get solved => correct == total;

  void rotate(int tile) {
    if (mosaic && !solved && tile >= 0 && tile < 4) _turns[tile]++;
  }

  bool choose(int index) {
    if (mosaic || solved || chronicles[cp - 1].order[step] != index) {
      return false;
    }
    _step++;
    return true;
  }
}
