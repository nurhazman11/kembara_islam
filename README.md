# Jejak Khalifah

Dalam atlas 2D ini, lapan peta kerajaan mengelilingi kompas. Mulakan perjalanan Rafi di Damsyik untuk membuka Baghdad. Enam bandar lain boleh diteroka pada bila-bila masa. Tekan kerajaan yang tersedia untuk terus membuka bandar 3D. Kamera bergerak mendekati model bandar semasa ketibaan.

![Pandangan keseluruhan atlas dalam orientasi melintang](docs/atlas-lebar.jpg)

| Semua peta | Putaran di Istanbul | Zum di Damsyik |
| --- | --- | --- |
| ![Pilihan lapan kerajaan](docs/atlas.jpg) | ![Pandangan sisi Istanbul](docs/istanbul.jpg) | ![Halaman Masjid Agung](docs/damsyik.jpg) |

## Jalankan dalam VS Code

1. Pasang Flutter dan sambungan **Flutter** untuk VS Code. Projek ini diuji menggunakan Flutter 3.50.3 dan Dart 3.14.3.
2. Klon repositori dan buka folder yang mengandungi `pubspec.yaml`.

```sh
git clone https://github.com/nurhazman11/kembara_islam.git
cd kembara_islam
flutter pub get
code .
```

3. Buka **Run and Debug**, pilih **Jejak Khalifah • Chrome** dan tekan **F5**. Untuk Android, pasang Android SDK, pilih telefon atau emulator dengan pecutan grafik, kemudian pilih **Jejak Khalifah • Peranti pilihan**.

Untuk menjalankan aplikasi dari terminal, gunakan `flutter run -d chrome` atau pilih ID peranti daripada `flutter devices` dan jalankan `flutter run -d ID_PERANTI`.

## Cara meneroka

| Tindakan | Kawalan |
| --- | --- |
| Zum atlas 2D | Cubit dengan dua jari, gunakan roda tetikus atau tekan + dan − |
| Alih atlas | Zum masuk, kemudian seret dengan satu jari atau tetikus |
| Lihat semua peta | Tekan ikon sasaran pada atlas |
| Buka bandar | Tekan bulatan atau nama kerajaan untuk terus ke peta 3D |
| Putar dan condongkan kamera | Seret dengan satu jari atau butang kiri tetikus |
| Zum | Cubit dengan dua jari, tatal roda tetikus atau tekan + dan − |
| Alih pandangan | Seret dengan dua jari atau butang kanan tetikus |
| Lihat sesuatu tempat dari dekat | Tekan nama tempat pada peta 3D |
| Kembali ke tengah | Tekan ikon sasaran |
| Tunjukkan atau sembunyikan nama tempat | Tekan ikon pin |
| Bandingkan dengan ilustrasi | Tekan **Peta asal** dan **Lihat 3D**. Pada skrin kecil di Damsyik, gunakan ikon peta atau kiub. |
| Pilih peta lain | Tekan anak panah kembali untuk melihat kesemua lapan peta |

## Bab 1 · Laluan Damsyik

Pilih **Umayyah** dan tekan **Mula**. Kamera mengikuti Rafi di sepanjang laluan emas. Apabila Rafi tiba, tugasan terbuka secara automatik. Selepas menyiapkannya, tekan butang **Ke CP** atau penanda emas seterusnya pada peta.

| Laluan emas | Rafi berjalan | Petunjuk perahu |
| --- | --- | --- |
| ![Empat hentian di Damsyik](docs/laluan.jpg) | ![Rafi menuju ke Masjid Agung](docs/rafi.jpg) | ![Petunjuk di jambatan](docs/petunjuk.jpg) |

| Hentian | Tugasan |
| --- | --- |
| CP 1 · Jambatan | Tekan atau seret dua cebisan mozek supaya sungai bersambung. |
| CP 2 · Gerai buku | Baca atau dengar nota pengenalan. Tekan **Jawab** dan pilih ibu kota Umayyah. |
| CP 3 · Bengkel mozek | Cari dan sentuh pokok, bangunan dan sungai pada mozek. |
| CP 4 · Masjid Agung | Jawab lima soalan. Dapatkan sekurang-kurangnya 3/5, tekan **Ambil cop Damsyik**, kemudian **Ke Baghdad**. |

Tekan **?** pada perahu, kebun dan menara untuk mendapatkan petunjuk. Tekan kotak petunjuk untuk kembali ke laluan. **Misi** memaparkan semua hentian. Penanda hijau membolehkan pemain mengulang tugasan tanpa mengubah kemajuan. Jika keluar sebelum selesai, tekan **Buka CP** untuk menyambung dalam sesi yang sama.

## Buku Rafi

| Nota bergambar | Misi mozek | Kuiz |
| --- | --- | --- |
| ![Buku Rafi](docs/nota.jpg) | ![Cari tiga corak](docs/mozek.jpg) | ![Semak jawapan](docs/kuiz.jpg) |

Pilih **Umayyah** pada atlas. Di Damsyik, tekan **Nota** untuk membuka buku. Tekan anak panah kembali untuk menyambung penerokaan bandar 3D.

- **Nota** memuatkan lima halaman bergambar tentang sejarah Umayyah di Damsyik, garis masa, tokoh, seni bina dan seni mozek. Leret ke kiri atau kanan, atau gunakan butang selak. Pilih **Mudah** untuk bacaan ringkas atau **Terperinci** untuk penjelasan lanjut.
- **Dengar** membaca halaman semasa menggunakan suara Bahasa Melayu pada peranti. Pasang atau aktifkan suara Melayu jika perlu. Sesetengah enjin suara memerlukan internet. Bacaan berhenti apabila halaman atau mod ditukar.
- **Latihan** membolehkan pemain mengulang kaji tanpa mengubah keputusan CP 4. Kuiz memberikan penjelasan dan pautan kembali ke nota.
- **Rujukan** menyenaraikan sumber The Metropolitan Museum of Art dan Kementerian Kebudayaan Perancis. Setiap halaman juga mempunyai pautan sumber sendiri. Internet diperlukan untuk melayari sumber luar.

Ilustrasi ialah rekaan untuk pembelajaran. Permainan menyimpan bilangan hentian yang selesai pada peranti atau pelayar jika storan tersedia. Halaman buku, jawapan dan tugasan separuh siap kekal sepanjang sesi sahaja.

## Peta dan laluan

| Kerajaan | Bandar | Persinggahan | Destinasi |
| --- | --- | --- | --- |
| Umayyah | Damsyik | Jambatan, Gerai Buku, Bengkel Mozek | Masjid Agung |
| Abbasiyah | Baghdad | Pasar Buku | Baitul Hikmah |
| Umayyah Andalusia | Córdoba | Taman Oren | Masjid Agung |
| Fatimiyah | Kaherah | Rumah Peta | Al-Azhar |
| Seljuk Agung | Isfahan | Taman Air | Masjid Jamek |
| Ayyubiyah | Kaherah | Teras Tinjau | Kubu Salahuddin |
| Mamluk | Kaherah | Pasar Tanglung | Bengkel Kaca |
| Uthmaniyah | Istanbul | Bengkel Jubin | Istana Topkapı |

Susun atur bandar dan tempat persinggahan ialah tafsiran kreatif untuk permainan. Tarikh pada tajuk merujuk kepada tempoh pemerintahan yang dipilih untuk setiap bab. Buku dan misi pembelajaran tersedia untuk Umayyah di Damsyik sahaja. Baghdad dibuka selepas mendapat cop Damsyik.

## Kod dan aset

- `lib/main.dart` mengawal kamera atlas, sentuhan dan peralihan zum.
- `lib/chart.dart` menentukan kedudukan lapan peta dan melukis kompas serta laluan. Latar laut dalam `assets/atlas/` berubah mengikut orientasi skrin.
- `lib/atlas.dart` menyimpan nama bandar, kerajaan dan tahun. Ilustrasi asal dalam `assets/maps/` mengikut turutan jadual.
- `lib/book/` mengandungi paparan buku, kandungan, soalan, sumber dan pengawal bacaan suara. `lib/umayyah_mission.dart` mengurus tiga cabaran mozek.
- `lib/explore.dart` menyelaras perjalanan dengan paparan Flutter. `lib/journey.dart` menyemak syarat setiap hentian dan menyimpan kemajuan.
- `scene_src/journey.js` menggerakkan Rafi dan kamera mengikut titik laluan yang sama dengan penanda emas.
- `scene_src/model.js` membina geometri bandar, laluan dan tempat persinggahan. `scene_src/atlas.js` mengurus kamera dan gerak isyarat dengan Three.js.
- Flutter memuatkan satu bandar pada satu masa melalui iframe pada web atau WebView pada Android. Paparan 3D memerlukan WebGL 2. Jika enjin 3D gagal dimuatkan, Damsyik menggunakan ilustrasi dan tugasan masih boleh dimainkan tanpa animasi berjalan. Di bandar lain, pilih **Peta asal** secara manual.
- Fail JavaScript siap bina disertakan dalam `assets/scene/`. Node.js hanya diperlukan jika mengubah sumber 3D. Lesen Three.js dan fon Noto disertakan dalam folder aset masing-masing.

Selepas mengubah sumber 3D, bina semula fail JavaScript dan mulakan semula aplikasi.

```sh
cd scene_src
npm ci
npm run build
cd ..
```

## Semakan dan binaan web

```sh
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

Hidangkan folder `build/web` melalui pelayan HTTP. Kekalkan nama aset asal supaya iframe boleh memuatkan `assets/assets/scene/index.html` dan `atlas.js` daripada domain yang sama. Untuk hos dalam subfolder, gunakan pilihan `--base-href` dengan laluan subfolder tersebut.
