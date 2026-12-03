# Tanya Jawab Presentasi MagnetFlow Lite

Jawaban awal ditulis supaya bisa disampaikan singkat. Bagian **Kalau ditanya lanjut** memberi penjelasan teknis yang sesuai kode. Untuk klaim perangkat/API live, sampaikan bahwa implementasinya ada tetapi hasil aktual bergantung perangkat, izin, jaringan, dan layanan.

## 10 pertanyaan yang paling mungkin

1. **Kenapa memilih tema download manager?**  
   **Jawaban singkat:** “Karena status dan antrean unduhan cocok untuk latihan state, timer, penyimpanan, dan notifikasi.”  
   **Lanjutan:** “Tapi progresnya sekarang simulasi. Tema ini dipakai untuk memodelkan alur manager, bukan untuk mengambil file.”  
   **Berkas:** `lib/controllers/download_controller.dart`.

2. **Aplikasi ini benar-benar mengunduh file?**  
   **Jawaban singkat:** “Belum. Yang berjalan adalah simulasi progres dan antrean.”  
   **Lanjutan:** “URL dari Internet Archive hanya jadi referensi dan metadata. Tidak ada download engine atau penulisan isi file ke perangkat.”  
   **Berkas:** `lib/pages/content_detail_page.dart`, `lib/controllers/download_controller.dart`.

3. **Apa fitur utamanya?**  
   **Jawaban singkat:** “Mengelola antrean simulasi, menjelajah katalog, melihat riwayat, mengubah profil/tema, uji notifikasi, dan melihat tempat sekitar.”  
   **Lanjutan:** “Katalog dan tempat bergantung layanan eksternal; preferensi serta antrean disimpan lokal.”  
   **Berkas:** `lib/pages/main_shell.dart` dan service/controller terkait.

4. **Bagaimana progress bisa bergerak?**  
   **Jawaban singkat:** “Controller menjalankan timer satu detik dan menambah progres 2,5 persen tiap tick.”  
   **Lanjutan:** “Dari nol perlu sekitar 40 tick. Speed dihitung dari ukuran contoh, bukan hasil ukur transfer.”  
   **Berkas:** `lib/controllers/download_controller.dart`.

5. **Bagaimana aplikasi membatasi antrean?**  
   **Jawaban singkat:** “Maksimal dua simulasi aktif; sisanya menunggu.”  
   **Lanjutan:** “Controller menghitung slot dari jumlah id aktif, lalu memilih item queued berdasarkan waktu dibuat paling lama.”  
   **Berkas:** `lib/controllers/download_controller.dart`, `test/download_controller_test.dart`.

6. **API apa yang dipakai?**  
   **Jawaban singkat:** “Internet Archive untuk katalog/detail, Overpass untuk tempat sekitar, dan tile OpenStreetMap untuk peta.”  
   **Lanjutan:** “Tes HTTP menggunakan mock. Jadi aku bisa menjelaskan implementasinya, tetapi tidak mengklaim API selalu berhasil live.”  
   **Berkas:** `lib/data/services/catalog_service.dart`, `network_spot_service.dart`.

7. **SQLite dan SharedPreferences dipakai untuk apa?**  
   **Jawaban singkat:** “SQLite menyimpan item antrean simulasi; SharedPreferences menyimpan nama, tema, dan masukan.”  
   **Lanjutan:** “Tidak ada file konten yang disimpan.”  
   **Berkas:** `lib/data/services/database_service.dart`, `lib/controllers/settings_controller.dart`.

8. **Kenapa pakai GetX?**  
   **Jawaban singkat:** “Di proyek ini GetX dipakai untuk dependency injection, state reaktif, dan membuka halaman.”  
   **Lanjutan:** “Contohnya `Get.put` saat startup, `Get.find` di halaman, `.obs` dan `Obx` untuk state bersama, serta `Get.to` untuk detail.”  
   **Berkas:** `lib/main.dart`, `lib/app.dart`, `lib/controllers/download_controller.dart`.

9. **Kalau API Jelajah gagal, apa yang terjadi?**  
   **Jawaban singkat:** “Halaman menampilkan katalog contoh dan banner yang menyebut bahwa datanya bukan hasil API.”  
   **Lanjutan:** “Fallback ada di `ExplorePage._loadContents()`. Tes service memeriksa respons mock, bukan koneksi live.”  
   **Berkas:** `lib/pages/explore_page.dart`, `test/catalog_service_test.dart`.

10. **Apa kekurangan paling besar aplikasi ini?**  
    **Jawaban singkat:** “Belum mengunduh file sungguhan, dan fitur API/lokasi/notifikasi perlu koneksi, izin, serta uji perangkat.”  
    **Lanjutan:** “Pengembangan berikutnya bisa menambahkan download engine dan tes integrasi yang memeriksa file serta perilaku Android.”

## A. Pertanyaan umum aplikasi

### Kenapa memilih tema download manager?
**Jawaban singkat:** “Karena antrean, status, dan progress memberi contoh yang jelas untuk belajar state serta persistensi.”  
**Lanjutan:** “Namun aplikasi ini masih simulasi; tidak ada transfer file.”

### Apa fungsi utama MagnetFlow Lite?
**Jawaban singkat:** “Memperagakan pengelolaan item simulasi dan beberapa integrasi mobile seperti katalog API, penyimpanan, notifikasi, dan lokasi.”  
**Lanjutan:** “Katalog live datang dari Internet Archive jika tersedia; daftar unduhan bukan hasil file server.”

### Apa bedanya dengan download manager biasa?
**Jawaban singkat:** “Belum mengelola transfer file. Status dan progress dibuat lokal untuk demo.”  
**Lanjutan:** “Belum ada resume transfer byte, pemilihan folder, checksum, atau penulisan file.”

### Apakah semua data yang muncul berasal dari server?
**Jawaban singkat:** “Tidak. Katalog mencoba API, tapi bisa memakai sampel. Antrean dan profil disimpan lokal.”  
**Lanjutan:** “Jelajah memberi label `INTERNET ARCHIVE` atau `CONTOH`; Network Spots mengambil hasil Overpass bila request sukses.”

### Apakah konten Internet Archive selalu bebas digunakan?
**Jawaban singkat:** “Tidak otomatis. Status hak tiap item berbeda, jadi pengguna perlu memeriksa halaman sumber.”  
**Lanjutan:** “Detail menampilkan hak/lisensi bila API menyediakan field tersebut dan mengingatkan pengguna mengecek sumber.”

## B. Flutter dan widget

### Kenapa menggunakan Flutter?
**Jawaban singkat:** “Flutter memudahkan menyusun UI dari widget dan membuat aplikasi lintas platform dari satu basis kode.”  
**Lanjutan:** “Proyek ini memakai Material widget; izin dan konfigurasi yang dibahas di sini khusus Android.”

### Apa fungsi `Scaffold`?
**Jawaban singkat:** “`Scaffold` menyediakan kerangka halaman Material seperti body dan navigation bar.”  
**Lanjutan:** “Di `MainShell`, body berisi `IndexedStack` dan bagian bawahnya `NavigationBar`.”

### Apa bedanya `StatelessWidget` dan `StatefulWidget`?
**Jawaban singkat:** “Stateless tidak menyimpan state yang berubah di widget itu; Stateful punya objek State dan bisa rebuild dengan `setState`.”  
**Lanjutan:** “`DownloadCard` menerima data dari parent, sedangkan Explore menyimpan query/loading/kategori.”

### Kenapa memakai `ListView` atau `CustomScrollView`?
**Jawaban singkat:** “Supaya konten panjang bisa digulir.”  
**Lanjutan:** “Jelajah menggabungkan header, filter, konten unggulan, dan grid memakai sliver.”

### Bagaimana tampilan menyesuaikan layar?
**Jawaban singkat:** “Layout memakai widget fleksibel seperti `Expanded` dan grid dengan batas maksimum lebar kartu.”  
**Lanjutan:** “`SliverGridDelegateWithMaxCrossAxisExtent` menentukan lebar maksimum item; tidak ada library responsif khusus.”

### Apa fungsi `IndexedStack`?
**Jawaban singkat:** “Menampilkan satu halaman dari beberapa halaman sambil mempertahankan halaman yang sudah dibuat.”  
**Lanjutan:** “`MainShell` membuat halaman tab secara lazy; setelah dibuat, halaman disimpan dalam `_pages`.”

## C. State management dan GetX

### Kenapa menggunakan GetX?
**Jawaban singkat:** “GetX dipakai untuk state sederhana, dependency injection, dan navigasi.”  
**Lanjutan:** “Explore dan Network Spots tetap memakai state lokal Flutter; tidak semua state dipaksakan ke GetX.”

### Apa fungsi `GetxController`?
**Jawaban singkat:** “Tempat menyimpan state dan logika yang dipakai beberapa widget.”  
**Lanjutan:** “`DownloadController` mengelola antrean; `SettingsController` mengelola preferensi.”

### Apa itu `RxList`?
**Jawaban singkat:** “List yang perubahan datanya bisa diamati GetX.”  
**Lanjutan:** “`downloads` dibuat dengan `<DownloadItem>[].obs`; halaman daftar membacanya di dalam `Obx`.”

### Apa bedanya Rx dengan variabel biasa?
**Jawaban singkat:** “Rx memberi tahu observer saat nilainya berubah; variabel biasa tidak punya mekanisme reaktif otomatis.”  
**Lanjutan:** “Query di `ExplorePage` adalah state biasa dan UI diperbarui memakai `setState`.”

### Apa fungsi `Obx`?
**Jawaban singkat:** “Membangun ulang bagian UI yang membaca Rx ketika nilainya berubah.”  
**Lanjutan:** “Badge jumlah simulasi aktif di navigation bar mengamati `activeCount` dari list reaktif.”

### Apa fungsi `Get.put` dan `Get.find`?
**Jawaban singkat:** “`Get.put` mendaftarkan objek; `Get.find` mengambil objek yang sudah terdaftar.”  
**Lanjutan:** “`main()` mendaftarkan database/notifikasi lebih dulu, lalu controller mencarinya.”

### Bagaimana UI mengetahui progres berubah?
**Jawaban singkat:** “Controller mengganti item di `RxList`, dan halaman membacanya di dalam `Obx`.”  
**Lanjutan:** “`updateProgress` membuat item lewat `copyWith`, lalu `_replace` memasukkannya pada index yang sama.”

## D. Navigasi

### Bagaimana perpindahan halaman dilakukan?
**Jawaban singkat:** “Tab utama mengganti index `MainShell`; halaman detail dibuka dengan `Get.to`.”  
**Lanjutan:** “Tidak ada definisi named route di `app.dart`; halaman dikirim sebagai builder.”

### Kenapa pakai bottom navigation?
**Jawaban singkat:** “Lima bagian utama mudah dijangkau dari tab bawah.”  
**Lanjutan:** “Tujuannya Beranda, Unduhan, Jelajah, Lokasi, dan Profil.”

### Bagaimana GetX routing bekerja di sini?
**Jawaban singkat:** “`GetMaterialApp` menyediakan konteks GetX, lalu `Get.to` menambahkan widget halaman.”  
**Lanjutan:** “Navigasi tab tidak memakai route; itu dikelola `setState` dan `IndexedStack`.”

## E. API dan HTTP

### API katalog apa yang dipakai?
**Jawaban singkat:** “Internet Archive Advanced Search untuk pencarian, lalu metadata/file endpoints untuk detail.”  
**Lanjutan:** “Service membatasi request pencarian 15 detik, mengecek status 200, decode JSON, lalu validasi struktur.”  
**Berkas:** `lib/data/services/catalog_service.dart`.

### GET dan POST bedanya apa di aplikasi ini?
**Jawaban singkat:** “Katalog memakai GET untuk membaca data; Overpass menerima query lewat POST form.”  
**Lanjutan:** “Request Overpass membawa field `data` berisi query Overpass QL.”

### Apa fungsi JSON?
**Jawaban singkat:** “JSON adalah format respons yang dipakai layanan untuk mengirim objek/list data.”  
**Lanjutan:** “`jsonDecode` mengubah body menjadi struktur Dart, lalu model memetakan field yang diperlukan.”

### Apa itu `async`/`await`?
**Jawaban singkat:** “Cara menulis operasi asinkron agar urutan logikanya mudah diikuti tanpa memblokir UI.”  
**Lanjutan:** “HTTP, database, SharedPreferences, permission, dan posisi memakai `Future`.”

### Bagaimana aplikasi menangani API gagal?
**Jawaban singkat:** “Jelajah menampilkan sampel berlabel; Network Spots mencoba endpoint Overpass Asia dan endpoint cadangan, lalu menampilkan error bila semuanya gagal.”  
**Lanjutan:** “Tes service memakai MockClient, tidak melakukan koneksi live.”

### Data Jelajah dari server atau lokal?
**Jawaban singkat:** “Katalog utama dicoba dari Internet Archive; katalog lokal hanya fallback saat request gagal.”  
**Lanjutan:** “Banner dan label `CONTOH` membedakan hasil fallback.”

### Apakah gambar katalog juga dari API?
**Jawaban singkat:** “Untuk item live, URL thumbnail diarahkan ke endpoint gambar Internet Archive.”  
**Lanjutan:** “Kalau gagal dimuat atau item sampel, UI menampilkan gradien dan ikon kategori.”

## F. Database lokal

### Kenapa pakai SQLite?
**Jawaban singkat:** “Item simulasi punya beberapa field dan status yang perlu dibaca, diperbarui, serta dihapus.”  
**Lanjutan:** “Tabel `downloads` memakai id sebagai primary key; `saveDownload` memakai conflict replace.”

### Apa bedanya SQLite dan SharedPreferences?
**Jawaban singkat:** “SQLite menyimpan record terstruktur; SharedPreferences cocok untuk key-value sederhana.”  
**Lanjutan:** “Antrean di SQLite; nama, tema, dan daftar masukan di SharedPreferences.”

### Bagaimana data download disimpan?
**Jawaban singkat:** “Model `DownloadItem` dikonversi ke map lalu disimpan ke tabel `downloads`.”  
**Lanjutan:** “Yang disimpan adalah metadata simulasi: progress, status, source, dan waktu.”

### Apakah progres berlanjut ketika aplikasi ditutup?
**Jawaban singkat:** “Nilai progres terakhir tersimpan, tetapi timer tidak berjalan ketika proses berhenti.”  
**Lanjutan:** “Saat startup, status downloading dikembalikan menjadi queued.”

### Apa itu CRUD?
**Jawaban singkat:** “Create, Read, Update, Delete—operasi dasar untuk data.”  
**Lanjutan:** “Terlihat pada insert/replace, query, update lewat replace, dan delete di `DatabaseService`.”

## G. Notifikasi dan LBS

### Bagaimana notifikasi dibuat?
**Jawaban singkat:** “Plugin lokal diinisialisasi, lalu `show()` dipanggil saat simulasi selesai atau uji manual.”  
**Lanjutan:** “Profil meminta izin sebelum uji; keberhasilan perangkat belum bisa diklaim tanpa tes perangkat.”

### Kenapa perlu permission notifikasi/lokasi?
**Jawaban singkat:** “Android meminta izin pengguna untuk akses tertentu, khususnya notifikasi runtime dan lokasi.”  
**Lanjutan:** “Manifest mencantumkan permission, tetapi lokasi tetap dicek/diminta saat fitur digunakan.”

### Apa itu LBS?
**Jawaban singkat:** “Location-Based Service, fitur yang memakai lokasi pengguna.”  
**Lanjutan:** “Network Spots memakai posisi untuk query tempat sekitar.”

### Apa fungsi latitude dan longitude?
**Jawaban singkat:** “Pasangan koordinat untuk menunjukkan posisi di peta dan menjadi titik acuan pencarian.”  
**Lanjutan:** “Service menghitung jarak ke tiap hasil memakai `Geolocator.distanceBetween`.”

### Apa itu OpenStreetMap dan Overpass API?
**Jawaban singkat:** “OpenStreetMap menyediakan data peta; Overpass dipakai untuk mencari objek OSM sesuai query.”  
**Lanjutan:** “Tile peta dan data tempat adalah request berbeda. Peta bisa muncul saat pencarian tempat gagal jika tile tersedia.”

### Apakah Wi-Fi yang ditampilkan pasti tersedia?
**Jawaban singkat:** “Tidak. UI hanya menunjukkan tag Wi-Fi yang tercatat di OSM.”  
**Lanjutan:** “Aplikasi tidak menguji konektivitas Wi-Fi di lokasi.”

### Apa yang terjadi kalau Overpass tidak bisa diakses?
**Jawaban singkat:** “Service mencoba endpoint kedua, lalu UI menampilkan pesan bila keduanya gagal.”  
**Lanjutan:** “Koneksi tile peta terpisah; daftar tempat bisa gagal sementara peta terlihat.”

## H. Simulasi unduhan dan antrean

### Bagaimana progress dihitung?
**Jawaban singkat:** “Nilainya naik 0,025 setiap satu detik dan berhenti di 1.”  
**Lanjutan:** “Speed dihitung dari 2,5% ukuran contoh per detik, bukan bytes yang diterima.”

### Apa fungsi `Timer`?
**Jawaban singkat:** “Menjalankan update simulasi secara berkala.”  
**Lanjutan:** “Satu timer per id aktif; timer dibatalkan saat pause/cancel/complete atau controller ditutup.”

### Bagaimana pause dan resume bekerja?
**Jawaban singkat:** “Pause membatalkan timer dan menyimpan status; resume memasukkan item kembali ke antrean.”  
**Lanjutan:** “Progres dipertahankan. Jika dua slot penuh, item resume menunggu.”

### Apa yang terjadi ketika progres 100%?
**Jawaban singkat:** “Status menjadi completed, waktu selesai disimpan, timer dihentikan, notifikasi dicoba, lalu antrean berikutnya bisa berjalan.”  
**Lanjutan:** “Kalau database gagal menyimpan progress, simulasi bisa ditandai gagal.”

### Mengapa tidak menggunakan download engine sungguhan?
**Jawaban singkat:** “Cakupan saat ini fokus pada praktik UI, state, persistensi, dan integrasi.”  
**Lanjutan:** “Download nyata perlu mengelola lokasi file, bytes aktual, resume, retry, pembatalan, dan lifecycle background.”

### Apakah aplikasi mendukung download di background?
**Jawaban singkat:** “Tidak. Timer simulasi hanya berjalan selama proses aplikasi aktif.”  
**Lanjutan:** “Tidak ada service background atau work manager pada implementasi ini.”

## I. Arsitektur dan source code

### Kenapa ada folder services?
**Jawaban singkat:** “Untuk mengumpulkan akses ke sistem luar seperti database, HTTP, lokasi, dan notifikasi.”  
**Lanjutan:** “UI tidak membangun request katalog sendiri, tetapi halaman Jelajah memanggil service secara langsung.”

### Apa fungsi model?
**Jawaban singkat:** “Mewakili bentuk data supaya field dan konversinya teratur.”  
**Lanjutan:** “`DownloadItem` mendukung map SQLite; `DigitalContent` memetakan metadata pencarian.”

### Apa bedanya controller dan service?
**Jawaban singkat:** “Controller mengatur state/alur aplikasi; service menjalankan operasi teknis seperti query database atau HTTP.”  
**Lanjutan:** “Controller mengatur queue, `DatabaseService` melakukan insert. Tidak semua fitur punya controller.”

### Kenapa database tidak dipanggil langsung dari UI?
**Jawaban singkat:** “Supaya logika antrean tidak bercampur dengan detail query SQL.”  
**Lanjutan:** “UI memanggil controller, lalu controller memakai `DatabaseService`. Untuk Jelajah, halaman memanggil `CatalogService` langsung.”

### Apakah ada repository?
**Jawaban singkat:** “Tidak ada kelas repository khusus pada source saat ini.”  
**Lanjutan:** “`DownloadController` langsung bergantung pada `DatabaseService`; Jelajah memanggil `CatalogService` dari halaman.”

## J. Testing dan keterbatasan

### Bagaimana aplikasi diuji?
**Jawaban singkat:** “Ada tes unit untuk model, parsing katalog, service Network Spots dengan HTTP mock, dan batas antrean.”  
**Lanjutan:** “Tes mock menguji logika terhadap respons terkontrol; tidak menguji internet live, GPS perangkat, atau panel notifikasi.”

### Apakah Network Spots terbukti selalu bekerja?
**Jawaban singkat:** “Tidak bisa dijamin. Kodenya menangani izin, query, fallback, dan error, tetapi hasil live bergantung koneksi serta data OSM.”  
**Lanjutan:** “Tes yang ada memeriksa respons Overpass tiruan.”

### Tantangan terbesar apa?
**Jawaban singkat:** “Menjaga batas antara katalog nyata, sampel, dan progres simulasi supaya pengguna tidak mengira file benar-benar diunduh.”  
**Lanjutan:** “Karena itu UI menampilkan label sumber dan peringatan.”

### Apa rencana pengembangan selanjutnya?
**Jawaban singkat:** “Menambahkan mesin download sungguhan dan tes integrasi perangkat.”  
**Lanjutan:** “Perlu menentukan lokasi file, melacak bytes aktual, menangani retry jaringan, serta melanjutkan pekerjaan saat aplikasi tidak aktif.”

## 5 pertanyaan lanjutan yang lebih menantang

### 1. Bagaimana memastikan progress konsisten antara UI dan SQLite?
**Jawaban singkat:** “Setiap tick memanggil persistensi dan controller menampilkan error jika penyimpanan gagal.”  
**Lanjutan:** “UI diperbarui sebelum `await _persist(updated)`. Jika simpan gagal, controller membatalkan timer, menandai item failed di memori, dan menampilkan snackbar. Kegagalan simpan dapat membuat state UI dan database berbeda sementara.”

### 2. Apa yang terjadi pada antrean jika aplikasi ditutup saat ada dua timer aktif?
**Jawaban singkat:** “Timer tidak dipulihkan; item yang tercatat downloading dimuat sebagai queued.”  
**Lanjutan:** “`initialize()` mengganti status downloading dengan queued, lalu memompa antrean. Tidak ada worker background.”

### 3. Apakah `downloadUrl` yang tampil di detail dipakai oleh antrean?
**Jawaban singkat:** “Tidak. URL itu hanya referensi.”  
**Lanjutan:** “`_addToQueue()` mengirim nama, deskripsi, source, dan ukuran ke `addDownload`; tidak ada argumen URL atau request file.”

### 4. Apa kelemahan menggunakan `Timer.periodic` untuk progress?
**Jawaban singkat:** “Timer hanya meniru progress dan bergantung pada lifecycle proses.”  
**Lanjutan:** “Tick tidak merepresentasikan bytes nyata, timing dapat berubah saat app sibuk, dan tidak berjalan sebagai proses download background.”

### 5. Bagaimana membuktikan permission notifikasi dan GPS bekerja?
**Jawaban singkat:** “Tes unit saat ini belum membuktikan itu; perlu diuji pada emulator/perangkat Android.”  
**Lanjutan:** “Unit test mengganti service HTTP dengan `MockClient`; plugin platform dan dialog permission tidak diverifikasi oleh tes tersebut.”

## Pertanyaan yang mengungkap bagian belum lengkap

### “Kalau file sudah 100%, di folder mana hasilnya tersimpan?”
**Jawaban jujur:** “Tidak ada file yang tersimpan. 100% hanya status simulasi; SQLite menyimpan metadata antrean.”

### “Kalau API Internet Archive down, apa semua halaman Jelajah tetap memakai data live?”
**Jawaban jujur:** “Tidak. Halaman mengganti hasil dengan `sampleDigitalCatalog` dan banner menandai fallback. Detail item sampel tidak memanggil metadata API.”

### “Apakah kategori ‘File lain’ berisi hasil query server?”
**Jawaban jujur:** “Belum. `otherFiles` tidak punya query di `CatalogService`, jadi hasil live kategori itu kosong.”

### “Apakah Network Spots memastikan hotspot tersedia?”
**Jawaban jujur:** “Tidak. Aplikasi mencari tempat umum dan membaca tag Wi-Fi yang mungkin ada di OSM. Itu bukan verifikasi jaringan atau ketersediaan hotspot aktual.”

### “Apakah masukan praktikum dikirim ke dosen/server?”
**Jawaban jujur:** “Tidak. Masukan disimpan lokal melalui SharedPreferences.”

### “Apakah tab Explore dikelola controller GetX?”
**Jawaban jujur:** “Tidak. `ExplorePage` memakai `StatefulWidget` dan memanggil `CatalogService` langsung.”

### “Apakah aplikasi punya repository layer?”
**Jawaban jujur:** “Tidak ada repository khusus sekarang. Controller unduhan memanggil database service langsung.”

### “Apakah notifikasi selalu muncul?”
**Jawaban jujur:** “Belum bisa diklaim selalu muncul di semua perangkat. Kode meminta izin dan menangani error, tetapi pengujian perangkat dan pengaturan Android tetap berpengaruh.”

### “Apakah Network Spots memakai lokasi palsu?”
**Jawaban jujur:** “Implementasi meminta koordinat perangkat melalui geolocator. Tes service memberi posisi buatan untuk menguji query/hasil; tes itu tidak mengambil GPS nyata.”

### “Kalau proses aplikasi mati, apakah unduhan berjalan terus?”
**Jawaban jujur:** “Tidak. Ini timer di aplikasi, bukan service background. Setelah dibuka lagi, item yang tadi downloading diantrekan ulang.”

## Jawaban aman saat hasil demo berbeda

- **Katalog gagal:** “Koneksi ke Internet Archive sedang tidak berhasil, jadi aplikasi memakai sampel lokal. Label ini menunjukkan bahwa hasilnya bukan data API live.”
- **Overpass gagal:** “Posisi perangkat tersedia, tetapi layanan tempat tidak memberi hasil sekarang. Kodenya mencoba endpoint cadangan dan menampilkan pesan jika tetap gagal.”
- **Izin lokasi/notifikasi ditolak:** “Fitur ini bergantung pada keputusan izin Android. Saya bisa jelaskan alur implementasinya, tetapi tidak akan meminta aplikasi melewati pilihan pengguna.”
- **Notifikasi tidak terlihat:** “Pemanggilan plugin sudah dilakukan, tetapi perangkat dapat memblokir notifikasi lewat permission atau pengaturan channel. Tes ini perlu divalidasi pada perangkat.”
- **Progres simulasi belum selesai:** “Setiap tick menambah 2,5 persen, jadi dari nol perlu sekitar 40 detik. Saya bisa tunjukkan jeda/lanjut tanpa menunggu sampai selesai.”
