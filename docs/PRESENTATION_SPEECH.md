# Naskah Presentasi MagnetFlow Lite

> Catatan: naskah ini mengikuti kode proyek saat ini. Semua progres unduhan adalah simulasi; aplikasi tidak menyimpan berkas hasil unduhan. Katalog dan detail konten mengambil data Internet Archive saat koneksi tersedia, sedangkan daftar contoh dipakai sebagai fallback. Pengujian langsung pada perangkat untuk notifikasi, lokasi, dan layanan eksternal tetap perlu dilakukan.

## A. Pembukaan

**Yang bisa saya ucapkan:**

“Halo, aku [nama], dari [kelas/kelompok]. Di kesempatan ini aku mau menunjukkan MagnetFlow Lite, aplikasi Flutter bertema pengelola unduhan. Aku memilih tema ini karena status, antrean, progres, dan riwayat unduhan memberi contoh yang enak dipakai untuk belajar tampilan, pengelolaan state, penyimpanan lokal, API, notifikasi, dan lokasi. Tapi perlu dicatat dari awal: aplikasi ini belum mengunduh file sungguhan. Yang disimulasikan adalah antrean dan progresnya.”

## B. Gambaran aplikasi

MagnetFlow Lite punya lima tujuan navigasi di bagian bawah:

- **Beranda**: ringkasan status dan pintasan untuk menambah simulasi atau membuka Jelajah.
- **Unduhan**: daftar simulasi, pencarian, progres, serta aksi jeda, lanjut, batal, coba lagi, dan detail.
- **Jelajah**: pencarian katalog konten Internet Archive; jika permintaan gagal, aplikasi menampilkan katalog contoh yang diberi label.
- **Lokasi / Network Spots**: meminta lokasi perangkat, menampilkan peta OpenStreetMap, lalu mencari tempat umum di sekitarnya lewat Overpass API.
- **Profil**: nama tampilan, tema, uji notifikasi, riwayat, dan masukan yang disimpan di perangkat.

Dari Jelajah, pengguna membuka detail konten, memilih salah satu berkas bila daftar tersedia, lalu menambahkannya ke antrean **simulasi**. URL berkas Internet Archive hanya ditampilkan sebagai referensi. Tidak ada pemanggilan downloader, penyimpanan file, atau penyalinan isi respons berkas ke perangkat.

“Jadi data katalog bisa berasal dari layanan Internet Archive, dan data Network Spots berasal dari layanan lokasi serta Overpass. Sebaliknya, progres, kecepatan, dan ukuran pada antrean adalah data simulasi aplikasi. Kalau katalog/API tidak bisa diakses, Jelajah memakai data contoh lokal; untuk Network Spots, kegagalan layanan ditampilkan sebagai pesan dan peta tetap bisa tampil selama tile peta dapat diakses.”

## C. Penjelasan delapan modul

Nama modul di bawah mengikuti pemetaan yang diberikan untuk tugas. PDF modul asli tidak ditemukan di proyek, jadi judulnya tidak diklaim sebagai istilah resmi dari silabus.

### Modul 1 — Pengenalan Flutter dan persiapan proyek

**Konsep:** struktur proyek Flutter, `pubspec.yaml`, entry point `main()`, inisialisasi plugin dan dependency.  
**Implementasi:** `main()` memastikan binding Flutter siap, mendaftarkan database, notifikasi, controller unduhan, dan controller pengaturan, lalu menjalankan `MagnetFlowApp`.  
**Berkas:** `lib/main.dart`, `lib/app.dart`, `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`.

**Naskah:** “Aplikasi dimulai dari `main()`. Sebelum UI dijalankan, binding Flutter disiapkan lalu beberapa service dan controller dimasukkan ke GetX supaya bisa dipakai lintas halaman. Setelah itu `runApp` menjalankan `MagnetFlowApp`. Dependensi seperti GetX, SQLite, HTTP, SharedPreferences, geolocator, peta, dan notifikasi tercatat di `pubspec.yaml`.”

**Demo:** tunjukkan aplikasi yang sudah terbuka, lalu bila diminta buka `main.dart` dan `pubspec.yaml`. Jelaskan bahwa AndroidManifest mencantumkan izin internet, lokasi, dan notifikasi.

### Modul 2 — Widget dan layout

**Konsep:** komposisi widget, layout, daftar/grid yang dapat digulir, formulir, tema, widget stateful/stateless.  
**Implementasi:** halaman tersusun dari widget Material; `MainShell` memakai `Scaffold`, `SafeArea`, `IndexedStack`, dan `NavigationBar`. Jelajah menggunakan `CustomScrollView`, sliver, dan `SliverGrid` dengan batas lebar maksimum kartu.  
**Berkas:** `lib/pages/main_shell.dart`, `lib/pages/home_page.dart`, `lib/pages/explore_page.dart`, `lib/pages/network_spots_page.dart`, `lib/widgets/download_card.dart`, `lib/app.dart`.

**Naskah:** “Tampilan dibangun dari widget kecil yang disusun sesuai kebutuhan halaman. Untuk daftar katalog aku memakai scroll view dan grid, sedangkan kartu unduhan dipisah menjadi widget tersendiri supaya tampilannya bisa dipakai di beberapa halaman. Tema terang dan gelap disediakan di `app.dart`; pilihan aktifnya mengikuti state pengaturan.”

**Demo:** tunjukkan Beranda dan Jelajah, scroll katalog, pilih kategori, lalu tunjukkan kartu dan progress bar. Jika ukuran layar berbeda, tunjukkan bahwa grid memakai batas maksimal lebar per item, bukan jumlah kolom tetap.

### Modul 3 — State dan pengelolaan data

**Konsep:** state lokal halaman, state bersama, pembaruan UI ketika data berubah.  
**Implementasi:** `DownloadController` menyimpan unduhan sebagai `RxList`; `SettingsController` menyimpan nama, tema, dan umpan balik sebagai nilai reaktif. `ExplorePage` dan `NetworkSpotsPage` memakai state lokal `StatefulWidget`, bukan controller GetX khusus.  
**Berkas:** `lib/controllers/download_controller.dart`, `lib/controllers/settings_controller.dart`, `lib/pages/explore_page.dart`, `lib/pages/network_spots_page.dart`.

**Naskah:** “Data yang perlu dipakai beberapa halaman, seperti antrean unduhan dan tema, disimpan di controller. Perubahan nilai Rx dapat memicu bagian UI di dalam `Obx` untuk dibangun ulang. Untuk state sementara yang hanya dipakai satu halaman, misalnya kategori yang dipilih atau status loading katalog, aku memakai `setState`.”

**Demo:** tambahkan satu simulasi dari Beranda/Jelajah, lalu buka Unduhan dan tunjukkan bahwa item yang sama muncul. Ubah tema dari Profil dan tunjukkan perubahan tema aplikasi.

### Modul 4 — Navigasi

**Konsep:** navigasi tab utama dan halaman detail, menjaga halaman tab tetap terpasang.  
**Implementasi:** lima tab utama dipilih lewat `NavigationBar` dan `setState`; halaman dibuat saat pertama dibuka lalu dipertahankan dalam `IndexedStack`. Halaman detail/riwayat dibuka dengan `Get.to(() => ...)`. Tidak ada daftar named routes terpisah di aplikasi.  
**Berkas:** `lib/pages/main_shell.dart`, `lib/pages/home_page.dart`, `lib/pages/explore_page.dart`, `lib/pages/content_detail_page.dart`, `lib/pages/download_detail_page.dart`, `lib/pages/history_page.dart`.

**Naskah:** “Navigasi utama adalah tab Beranda, Unduhan, Jelajah, Lokasi, dan Profil. `IndexedStack` menampilkan tab terpilih sambil mempertahankan halaman tab yang sudah dibuat. Untuk detail konten, detail simulasi, dan riwayat, kode memakai `Get.to`.”

**Demo:** pindah dari Beranda ke Jelajah melalui tab, buka satu detail konten, lalu kembali. Buka Riwayat dari ikon riwayat jika ada item terminal.

### Modul 5 — HTTP, API, asinkron, dan JSON

**Konsep:** GET/POST, `Future`, `async`/`await`, decoding JSON, validasi respons, penanganan kegagalan.  
**Implementasi:** `CatalogService` menggunakan HTTP GET ke Internet Archive untuk pencarian dan dua permintaan metadata/daftar file. `NetworkSpotService` menggunakan lokasi perangkat lalu POST query ke endpoint Overpass Asia, dengan beberapa endpoint cadangan. Tile peta OpenStreetMap juga diminta melalui jaringan. Ini integrasi eksternal di kode; keberhasilan live bergantung pada internet/layanan/perangkat.  
**Berkas:** `lib/data/services/catalog_service.dart`, `lib/data/models/digital_content.dart`, `lib/data/services/network_spot_service.dart`, `lib/pages/explore_page.dart`, `lib/pages/content_detail_page.dart`, `lib/pages/network_spots_page.dart`.

**Naskah:** “Jelajah meminta data katalog ke Internet Archive, mengubah JSON menjadi objek `DigitalContent`, lalu halaman menampilkan hasilnya. Permintaan dibatasi waktu 15 detik. Kalau gagal, UI menampilkan data contoh dan memberi tahu bahwa itu bukan data API. Network Spots memakai POST ke endpoint Overpass Asia dan mencoba endpoint cadangan berurutan jika gagal. Tes unit memakai respons tiruan, jadi tes itu menguji parsing dan alur fallback, bukan membuktikan server selalu tersedia.”

**Demo:** buka Jelajah dan tunjukkan label sumber. Jika data live gagal, tunjukkan banner katalog contoh. Buka Network Spots hanya jika lokasi dan koneksi tersedia; jangan menjanjikan hasil tertentu.

### Modul 6 — Penyimpanan lokal dan persistensi

**Konsep:** SQLite untuk record terstruktur dan SharedPreferences untuk preferensi sederhana.  
**Implementasi:** tabel `downloads` menyimpan field tiap simulasi. Nama pengguna, preferensi tema, dan daftar umpan balik disimpan menggunakan SharedPreferences.  
**Berkas:** `lib/data/services/database_service.dart`, `lib/data/models/download_item.dart`, `lib/controllers/download_controller.dart`, `lib/controllers/settings_controller.dart`, `lib/pages/profile_page.dart`.

**Naskah:** “Untuk antrean yang punya beberapa field dan status, aku memakai SQLite. Model `DownloadItem` mengubah objek menjadi map untuk disimpan dan membuat objek lagi saat dibaca. Untuk preferensi kecil seperti nama dan tema, aku memakai SharedPreferences. Masukan juga disimpan lokal, bukan dikirim ke server.”

**Demo:** tambahkan simulasi, buka ulang halaman atau restart aplikasi bila waktunya memungkinkan, lalu tunjukkan item yang dimuat kembali. Tegaskan bahwa yang dipulihkan adalah metadata/progres simulasi, bukan file.

### Modul 7 — Notifikasi dan Location-Based Services

**Konsep:** izin runtime, layanan lokasi, koordinat latitude/longitude, notifikasi lokal, dan data peta.  
**Implementasi:** notifikasi lokal dipanggil saat simulasi selesai; halaman Profil menyediakan uji notifikasi dan meminta izin Android. Network Spots memeriksa layanan lokasi dan izin, meminta posisi saat diperlukan, lalu mencari kafe/perpustakaan/co-working/internet cafe dalam radius query 4.500 meter. Peta memakai tile OpenStreetMap.  
**Berkas:** `lib/data/services/notification_service.dart`, `lib/data/services/network_spot_service.dart`, `lib/pages/profile_page.dart`, `lib/pages/network_spots_page.dart`, `android/app/src/main/AndroidManifest.xml`.

**Naskah:** “Notifikasi menggunakan plugin lokal. Pengguna bisa menguji dari Profil, dan penyelesaian simulasi juga mencoba mengirim notifikasi. Lokasi berasal dari plugin geolocator, sedangkan data tempat dicari ke Overpass berdasarkan koordinat. Hasilnya bisa kosong atau gagal kalau izin, GPS, koneksi, atau layanannya bermasalah. Aku tidak mengklaim notifikasi dan lokasi sudah teruji di semua perangkat.”

**Demo:** jika perangkat dan izin siap, uji notifikasi dari Profil. Setelah itu buka Lokasi, izinkan akses saat diminta, dan tunjukkan koordinat/peta. Jika izin atau internet tidak tersedia, tunjukkan pesan error UI dan jelaskan fallback-nya.

### Modul 8 — GetX, dependency injection, navigasi, dan antrean

**Konsep:** `GetxController`, Rx, `Obx`, `Get.put`, `Get.find`, `Get.to`, serta aturan antrean.  
**Implementasi:** controller/service didaftarkan di `main()`. Halaman mencari instance dengan `Get.find`. `DownloadController` membatasi dua simulasi aktif. Antrean mengambil item `queued` tertua lebih dulu. Satu `Timer.periodic` per item menambah progres 0,025 setiap detik, jadi simulasi dari nol membutuhkan sekitar 40 tick jika tidak dijeda dan tidak ada kegagalan penyimpanan.  
**Berkas:** `lib/main.dart`, `lib/controllers/download_controller.dart`, `lib/app.dart`, `lib/pages/main_shell.dart`, `test/download_controller_test.dart`.

**Naskah:** “GetX dipakai untuk dependency injection, state reaktif, dan membuka halaman. Logika antrean ada di `DownloadController`, bukan di widget. Progres naik dengan timer; karena itu angka speed dan progres hanya simulasi, tidak mengukur transfer jaringan. Tes controller yang ada memastikan jumlah simulasi aktif tidak melewati dua.”

**Demo:** tambahkan tiga item, tunjukkan maksimal dua yang berjalan dan satu menunggu. Jeda salah satu item, lanjutkan lagi, lalu buka detail untuk menunjukkan status dan progres.

## D. Urutan demonstrasi aplikasi

1. **Beranda** — “Ini ringkasan jumlah simulasi aktif, selesai, atau gagal. Tombol ‘Simulasi contoh’ menambahkan item lokal; tombol Jelajah membawa kita ke katalog.”
2. **Jelajah** — “Di sini katalog dicoba dari Internet Archive. Label sumber membedakan hasil API dan data contoh. Pencarian dan filter kategori bekerja pada item yang sedang ditampilkan.”
3. **Detail konten** — “Detail API dan daftar file dimuat bila konten live. Saya bisa memilih file referensi, tapi tombol hanya memasukkannya sebagai simulasi.”
4. **Antrean** — “Di Unduhan progres bergerak karena timer lokal. Maksimal dua item berjalan bersamaan; item lain menunggu.”
5. **Jeda/lanjut/detail** — “Jeda menghentikan timer item dan menyimpan status. Lanjut mengantrekannya kembali. Detail menampilkan metadata simulasi.”
6. **Riwayat** — “Item selesai, dibatalkan, dan gagal masuk ke riwayat. Item yang dihapus dari sini juga dihapus dari database.”
7. **Profil** — “Nama dan tema disimpan lokal. Umpan balik juga lokal, bukan dikirim ke server. Uji notifikasi meminta izin sebelum mengirim notifikasi uji.”
8. **Network Spots** — “Jika izin lokasi sudah diberikan, aplikasi menampilkan posisi dan mencoba mencari tempat sekitar. Wi-Fi hanya dilaporkan jika ada tag di OpenStreetMap; itu bukan jaminan Wi-Fi benar-benar tersedia.”

**Jika API atau internet gagal:** “Untuk Jelajah, UI memang menyediakan fallback katalog sampel dan menandainya dengan jelas. Untuk Network Spots, pencarian mencoba endpoint Overpass cadangan lalu menampilkan pesan kalau tetap gagal; peta membutuhkan koneksi ke tile OpenStreetMap. Karena progres unduhan tidak memakai file atau koneksi API, demo antrean tetap bisa dilanjutkan secara lokal.”

## E. Penutup

“Dari proyek ini aku belajar menyusun widget dan navigasi, memisahkan state ke controller, menyimpan data lokal, membaca JSON dari API, dan menangani izin lokasi serta notifikasi. Saat ini MagnetFlow Lite bisa mengelola simulasi unduhan dan menampilkan katalog serta tempat sekitar jika layanan tersedia. Batas utamanya, file tidak benar-benar diunduh, dan fitur yang bergantung pada perangkat/jaringan perlu diuji pada kondisi masing-masing. Ke depannya aku bisa menambahkan download engine sungguhan, pengelolaan file, dan pengujian integrasi perangkat. Terima kasih, kalau ada yang ingin ditanyakan boleh.”

## F. Versi singkat (target 3–5 menit)

“Halo, aku [nama], dari [kelas/kelompok]. Ini MagnetFlow Lite, aplikasi Flutter bertema pengelola unduhan yang kubuat untuk mempraktikkan beberapa konsep mobile. Aku memilih tema ini karena antrean, status, progres, dan riwayat cocok untuk menunjukkan bagaimana UI merespons perubahan data.

Di bagian bawah ada lima tab: Beranda, Unduhan, Jelajah, Lokasi, dan Profil. Beranda memberi ringkasan simulasi. Di Jelajah, aplikasi mencoba mengambil katalog dari Internet Archive, menampilkan detail, dan memberi pilihan file. Kalau API tidak bisa diakses, ada katalog contoh yang diberi label. Bagian pentingnya: tombol tambah di detail tidak mengunduh file; tombol itu hanya membuat entri simulasi.

Simulasi dikelola `DownloadController`. Setiap item memakai timer yang menambah progres 2,5 persen per detik, dan maksimal dua simulasi berjalan bersamaan. Kalau ada item ketiga, item itu menunggu antrean. Pengguna bisa menjeda, melanjutkan, membatalkan, mencoba lagi, mencari item, dan melihat riwayat. Data item disimpan di SQLite agar metadata simulasi dapat dimuat lagi setelah aplikasi dibuka. Saat aplikasi dimulai ulang, timer tidak dilanjutkan di background; item yang sebelumnya berjalan kembali ke antrean.

Untuk penyimpanan lain, nama tampilan, tema, dan masukan disimpan memakai SharedPreferences. Masukan tidak dikirim ke server. Dari sisi integrasi perangkat, aplikasi mencoba mengirim notifikasi lokal saat simulasi selesai dan menyediakan tombol uji notifikasi di Profil. Network Spots meminta izin lokasi, menggunakan koordinat perangkat untuk mencari kafe, perpustakaan, dan tempat sejenis lewat Overpass, lalu menampilkan peta OpenStreetMap. Hasil API dan lokasi bergantung pada izin, koneksi, serta ketersediaan layanan. Informasi Wi-Fi hanya mengikuti tag di OpenStreetMap, bukan jaminan hotspot tersedia.

Secara teknis, tampilan disusun dari widget Flutter. State bersama memakai GetX: `Get.put` mendaftarkan dependency, `Get.find` mengambilnya, dan `Rx` bersama `Obx` memperbarui tampilan. State lokal seperti filter Jelajah tetap memakai `setState`. Tes unit yang tersedia mencakup model, parsing katalog, respons Overpass tiruan, serta batas antrean.

Saat demo, aku akan menambahkan satu simulasi, menunjukkan progress dan tombol jeda/lanjut, lalu membuka Profil untuk menjelaskan preferensi lokal. Kalau layanan mendukung dan izin sudah siap, aku juga bisa menunjukkan katalog live atau peta. Kalau tidak, aku jelaskan fallback yang tersedia, bukan menganggap fitur eksternal selalu berhasil.

Batas utama aplikasi adalah belum ada pengunduhan file sungguhan, dan uji perangkat untuk izin, lokasi, serta notifikasi tetap diperlukan. Jadi ini prototipe praktikum, bukan download manager produksi. Terima kasih, aku siap menjawab pertanyaan.”

**Jika waktu sangat terbatas:** prioritaskan demo satu item simulasi, jelaskan bahwa itu bukan unduhan nyata, lalu sebutkan singkat integrasi API, SQLite, dan lokasi.
