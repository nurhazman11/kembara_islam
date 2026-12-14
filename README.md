# Jejak Khalifah

Atlas permainan sejarah Islam dalam Flutter untuk Android dan web. Versi pertama ini membolehkan pemain memilih satu daripada lapan peta, memutar bandar 3D dan meneroka tiga tempat di setiap bandar. Semua peta kelihatan pada skrin pertama.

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
| Buka bandar | Tekan mana-mana peta untuk zum masuk secara automatik |
| Putar dan condongkan kamera | Seret dengan satu jari atau butang kiri tetikus |
| Zum | Cubit dengan dua jari, tatal roda tetikus atau tekan + dan − |
| Alih pandangan | Seret dengan dua jari atau butang kanan tetikus |
| Lihat sesuatu tempat dari dekat | Tekan nama tempat pada peta 3D |
| Kembali ke tengah | Tekan ikon sasaran |
| Tunjukkan atau sembunyikan nama tempat | Tekan ikon pin |
| Bandingkan dengan ilustrasi | Tekan **Peta asal** dan **Lihat 3D** |
| Pilih peta lain | Tekan anak panah kembali |

## Peta dan laluan

| Kerajaan | Bandar | Persinggahan | Destinasi |
| --- | --- | --- | --- |
| Umayyah | Damsyik | Bengkel Mozek | Masjid Agung |
| Abbasiyah | Baghdad | Pasar Buku | Baitul Hikmah |
| Umayyah Andalusia | Córdoba | Taman Oren | Masjid Agung |
| Fatimiyah | Kaherah | Rumah Peta | Al-Azhar |
| Seljuk Agung | Isfahan | Taman Air | Masjid Jamek |
| Ayyubiyah | Kaherah | Teras Tinjau | Kubu Salahuddin |
| Mamluk | Kaherah | Pasar Tanglung | Bengkel Kaca |
| Uthmaniyah | Istanbul | Bengkel Jubin | Istana Topkapı |

Susun atur bandar dan tempat persinggahan ialah tafsiran kreatif untuk permainan. Tarikh pada tajuk merujuk kepada tempoh pemerintahan yang dipilih untuk setiap bab. Kawalan watak dan misi pembelajaran belum termasuk dalam versi peta ini.

## Kod dan aset

- `lib/main.dart` mengawal susun atur lapan peta dan peralihan zum.
- `lib/atlas.dart` menyimpan nama bandar, kerajaan dan tahun. Ilustrasi asal dalam `assets/maps/` mengikut turutan jadual.
- `lib/explore.dart` mengurus kawalan kamera dan paparan ilustrasi yang boleh dizum.
- `scene_src/model.js` membina geometri bandar, laluan dan tempat persinggahan. `scene_src/atlas.js` mengurus kamera dan gerak isyarat dengan Three.js.
- Flutter memuatkan satu bandar pada satu masa melalui iframe pada web atau WebView pada Android. Paparan 3D memerlukan WebGL 2. Jika enjin 3D gagal dimuatkan, aplikasi beralih ke ilustrasi asal.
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
