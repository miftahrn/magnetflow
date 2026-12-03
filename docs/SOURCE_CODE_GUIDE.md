# Panduan Memahami Source Code MagnetFlow Lite

Panduan ini menjelaskan implementasi yang ada saat ini. Aplikasi tidak mengunduh berkas. API katalog dan API tempat benar-benar dipanggil dari kode, tetapi keberhasilan saat presentasi bergantung pada jaringan dan layanan. Tes yang ada memakai mock untuk permintaan HTTP; tes tersebut bukan bukti integrasi live selalu tersedia.

## 1. Arsitektur proyek

```text
main.dart
  ├─ Get.put(DatabaseService, NotificationService)
  ├─ Get.put(DownloadController, SettingsController)
  └─ MagnetFlowApp (mode tema + GetMaterialApp)
       └─ MainShell (tab + IndexedStack)
            ├─ Home / Downloads / Explore / Network Spots / Profile
            ├─ halaman detail dan riwayat (Get.to)
            └─ controller dan service
                 ├─ DownloadController → DatabaseService → SQLite
                 │                    └→ NotificationService → plugin lokal
                 ├─ SettingsController → SharedPreferences
                 ├─ ExplorePage → CatalogService → Internet Archive
                 │              └→ DigitalContent / DigitalContentDetails
                 └─ NetworkSpotsPage → NetworkSpotService
                                      ├→ Geolocator
                                      ├→ Overpass API
                                      └→ FlutterMap → tile OpenStreetMap
```

Halaman menangani tampilan dan input; controller mengelola state lintas halaman serta alur unduhan/pengaturan; service membungkus akses database, plugin, atau jaringan; model mendeskripsikan data dan konversinya.

Arsitektur tidak seragam sepenuhnya:

- Jelajah **tidak** mempunyai `ExploreController` atau repository. `ExplorePage` memiliki state lokal dan memanggil `CatalogService` secara langsung.
- Network Spots memakai state lokal di `NetworkSpotsPage`, lalu memanggil `NetworkSpotService`.
- Tidak ada kelas repository khusus; `DownloadController` memanggil `DatabaseService`.

## 2. File dan folder penting

| File/folder | Tanggung jawab | Kelas/fungsi penting | Penjelasan |
|---|---|---|---|
| `lib/main.dart` | Entry point dan pendaftaran dependency | `main()` | Menyiapkan binding Flutter, mendaftarkan service/controller, menjalankan aplikasi. |
| `lib/app.dart` | Widget aplikasi dan mode tema | `MagnetFlowApp` | Membuat `GetMaterialApp`; mode terang/gelap mengikuti `SettingsController`, sedangkan palet diatur per halaman. |
| `lib/controllers/download_controller.dart` | State dan antrean simulasi | `initialize`, `addDownload`, `pauseDownload`, `resumeDownload`, `updateProgress` | Menyimpan list reaktif, membatasi simulasi, menjalankan timer, dan meminta persistensi. |
| `lib/controllers/settings_controller.dart` | State pengaturan | `_loadPreferences`, `updateName`, `setDarkTheme`, `saveFeedback` | Memuat dan menyimpan preferensi lokal. |
| `lib/data/models/download_item.dart` | Data item simulasi | `DownloadItem`, `DownloadStatus`, `copyWith`, `toMap`, `fromMap` | Memodelkan status dan serialisasi SQLite. |
| `lib/data/models/digital_content.dart` | Data katalog | `DigitalContent`, `DigitalContentFile`, `DigitalContentDetails`, `fromArchiveSearch`, `sampleDigitalCatalog` | Memetakan hasil katalog dan menyediakan data contoh untuk fallback. |
| `lib/data/services/database_service.dart` | Penyimpanan SQLite | `database`, `getDownloads`, `saveDownload`, `deleteDownload`, `deleteCompleted` | Membuat tabel dan operasi baca/tulis/hapus. |
| `lib/data/services/catalog_service.dart` | HTTP Internet Archive | `fetchContents`, `fetchDetails`, `_getJson`, `_parseFile` | Meminta katalog/detail, memvalidasi respons, memetakan metadata. |
| `lib/data/services/network_spot_service.dart` | Lokasi dan pencarian tempat | `currentPosition`, `nearbySpots`, `_parseElements` | Memeriksa izin GPS, memanggil Overpass, menghitung jarak, mengurutkan hasil. |
| `lib/data/services/notification_service.dart` | Notifikasi lokal | `initialize`, `requestPermission`, `showComplete`, `showTest` | Membungkus plugin notifikasi lokal. |
| `lib/pages/main_shell.dart` | Navigasi utama | `_selectPage`, `build` | Membuat lima tab; halaman tab dibuat saat pertama dibuka dan ditahan di `IndexedStack`. |
| `lib/pages/home_page.dart` | Ringkasan dan aksi cepat | `HomePage`, `_addSampleDownload` | Menampilkan statistik, item terbaru, dan pintasan. |
| `lib/pages/downloads_page.dart` | Daftar dan pencarian simulasi | `DownloadsPage` | Menampilkan daftar dari controller serta meneruskan aksi. |
| `lib/pages/download_detail_page.dart` | Detail satu simulasi | `DownloadDetailPage` | Mencari item berdasarkan id dan menunjukkan status/metadata simulasi. |
| `lib/pages/history_page.dart` | Riwayat item terminal | `HistoryPage`, `_confirmClear` | Memfilter item selesai, dibatalkan, dan gagal. |
| `lib/pages/explore_page.dart` | UI pencarian katalog | `_loadContents`, `_visibleContents`, `_openContent` | Memanggil service, mengelola loading/filter lokal, dan memakai fallback sampel saat gagal. |
| `lib/pages/content_detail_page.dart` | Detail dan pemilihan file | `_loadDetails`, `_addToQueue` | Mengambil metadata live atau memakai metadata sampel; tombol membuat simulasi saja. |
| `lib/pages/network_spots_page.dart` | Peta dan daftar tempat | `_refresh`, `_loadSpots`, `_retryPlaces` | Mengelola state lokasi dan memanggil service tempat. |
| `lib/pages/profile_page.dart` | Profil dan preferensi | `_editName`, `_testNotification`, `_feedbackDialog` | Mengubah nama/tema, menguji notifikasi, menyimpan masukan lokal. |
| `lib/widgets/download_card.dart` | Kartu simulasi yang dapat dipakai ulang | `DownloadCard` | Menampilkan progress, status, speed simulasi, dan tombol aksi. |
| `lib/widgets/page_theme.dart` | Dasar tema lingkup halaman | `PageTheme` | Menerapkan skema warna untuk satu halaman; warna aksen dan permukaan ditentukan dari file halaman. |
| `lib/utils/formatters.dart` | Format data UI | `formatFileSize`, `formatSpeed`, `formatDateTime`, `formatRemaining` | Mengubah byte dan waktu menjadi teks. |
| `android/app/src/main/AndroidManifest.xml` | Izin Android | `INTERNET`, izin lokasi, `POST_NOTIFICATIONS` | Mendeklarasikan izin jaringan, lokasi, dan notifikasi. |
| `pubspec.yaml` | SDK dan dependensi | `dependencies`, `dev_dependencies` | Mencantumkan GetX, HTTP, SQLite, SharedPreferences, geolocator, map, dan notifikasi. |
| `test/` | Tes unit | tes service/model/controller | Menguji beberapa parsing dan logika dengan mock/fake, bukan perangkat/API live. |

## 3. Source code dan alur penting

### 3.1 `main()` dan dependency injection

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(DatabaseService(), permanent: true);
  Get.put(NotificationService(), permanent: true);
  Get.put(DownloadController(), permanent: true);
  Get.put(SettingsController(), permanent: true);
  runApp(const MagnetFlowApp());
}
```

- `WidgetsFlutterBinding.ensureInitialized()` menyiapkan binding sebelum akses plugin/asinkron.
- `Get.put` membuat instance dan mendaftarkannya di container GetX. `permanent: true` menandai dependency supaya tidak dibuang otomatis selama aplikasi berjalan.
- `DownloadController` mengambil database dan notifikasi lewat `Get.find` di constructor default. Kedua service sudah didaftarkan lebih dahulu.
- `runApp` memasang widget root.
- `DownloadController.onInit()` memulai `initialize()` dan inisialisasi notifikasi tanpa menunggu (`unawaited`); pemuatan database berjalan asinkron sementara UI mulai dibangun. `SettingsController.onInit()` juga memuat preferensi asinkron.

### 3.2 `MagnetFlowApp`, tema, dan navigasi

`MagnetFlowApp.build()` mencari `SettingsController`, lalu `Obx` membangun ulang `GetMaterialApp` ketika `settings.isDark.value` berubah. `app.dart` hanya menyediakan tema dasar Material 3 terang/gelap. Setiap file halaman membungkus kontennya dengan `PageTheme` dan memiliki `_accentColor` sendiri; ubah nilai tersebut di file halaman terkait untuk live coding tanpa mengubah palet halaman lain. Warna permukaan halaman juga dapat diatur melalui `lightSurfaceColor` dan `darkSurfaceColor` pada pemanggilan `PageTheme`. Pembungkus halaman menerapkan gaya dasar komponen Material agar tampilan konsisten sambil mempertahankan palet per halaman.

Tidak ada tabel route bernama terpisah yang terlihat dalam `app.dart`. Navigasi detail menggunakan pola:

```dart
Get.to(() => ContentDetailPage(content: content));
```

`Get.to` menambahkan halaman ke navigator GetX. Tab utama bukan route: `_selectPage` mengubah index dengan `setState` dan `IndexedStack`.

### 3.3 Model `DownloadItem`

`DownloadStatus` adalah enum: `queued`, `downloading`, `paused`, `completed`, `cancelled`, `failed`. `DownloadItem` menyimpan id, nama, deskripsi, ukuran, progres 0–1, status, speed, source, tanggal dibuat, dan tanggal selesai opsional.

- `copyWith()` membuat objek baru dengan field yang diubah. Progres dibatasi dengan `clamp(0, 1)`.
- `toMap()` menghasilkan map dengan nama kolom SQLite, misalnya `file_size` dan `created_at`.
- `fromMap()` memulihkan map database menjadi objek. Status tak dikenal diubah menjadi `failed`; beberapa field opsional memiliki nilai default.
- Model menyimpan metadata simulasi, bukan path atau isi file.

### 3.4 `DownloadController`: antrean dan aksi

Controller memakai `downloads = <DownloadItem>[].obs`; `Obx` yang membaca nilai tersebut dapat bereaksi ketika list berubah. `visibleDownloads`, `history`, jumlah status, total byte simulasi, dan speed dihitung dari list ini.

**`addDownload(...)`:** membuat id dari timestamp mikrodetik dan counter; memakai ukuran yang diberikan atau ukuran contoh acak 20–200 MiB; membuat status `queued`; menyimpan ke database; memasukkan item ke awal list; memanggil `_pumpQueue()`; lalu mengembalikan item. Jika penyimpanan awal gagal, error dicatat dan dilempar kembali.

**`_pumpQueue()`:** slot tersedia adalah `maxConcurrentDownloads - _activeIds.length` (maksimum dua). Item queued diurutkan menurut `createdAt` paling lama dan sebanyak slot kosong diteruskan ke `startSimulation`.

**`startSimulation(id)`:** mencegah timer duplikat/kelebihan slot, mencatat id aktif, mengubah state UI ke downloading, lalu membuat `Timer.periodic` satu detik. Status awal ini berada di memori; penyimpanan terjadi di tick progres berikutnya.

**`updateProgress(id)`:**

1. Mengambil item terkini; jika tidak ada/berstatus lain, timer dihentikan.
2. Menambah progres `0.025` per tick dan membatasi ke 1.
3. Menghitung speed contoh sebagai 2,5% ukuran item per detik—bukan speed jaringan.
4. Saat mencapai 1, mengubah status ke `completed` dan mengisi `completedAt`.
5. Menyimpan item pada setiap tick.
6. Saat selesai, menghentikan timer, mencoba notifikasi, lalu memompa antrean.
7. Jika simpan progres gagal, timer dihentikan, status di memori ditandai `failed`, snackbar ditampilkan, dan antrean dilanjutkan.

Dari nol sampai selesai butuh kira-kira 40 tick. Ukuran hanya memengaruhi speed simulasi/perkiraan sisa waktu, bukan jumlah tick progres.

**Pause/lanjut/batal/coba lagi:**

- `pauseDownload` membatalkan timer dan melepas slot, menyimpan status paused, lalu memberi slot ke antrean.
- `resumeDownload` mengubah status menjadi queued, menyimpan, lalu meminta antrean memulai lagi bila slot tersedia. Progres dipertahankan.
- `cancelDownload` membatalkan timer, mengubah status menjadi cancelled dan mengisi waktu selesai.
- `retryDownload` mengantrekan ulang, mereset progres/speed ke nol, dan menghapus `completedAt`.
- `removeDownload` menghapus record SQLite lalu item di list.
- `clearCompletedDownloads` menghapus status completed, cancelled, dan failed.

`onClose()` membatalkan timer. Pada startup `initialize()` memuat data; item tersimpan berstatus downloading diubah ke queued karena timer proses lama tidak bisa dipulihkan. Progres tersimpan tetap ada.

### 3.5 SQLite: `DatabaseService`

Nama database `magnetflow_lite.db`, versi skema 1. Saat pertama dibuat, `onCreate` membuat tabel `downloads` dengan `id` sebagai primary key. Kolom selain `completed_at` bersifat `NOT NULL`.

- `database` membuka database sekali lalu menyimpan objek `Database` di `_database`.
- `getDownloads()` memilih semua baris dengan `created_at DESC`, kemudian memetakan row melalui `DownloadItem.fromMap`.
- `saveDownload()` menggunakan `ConflictAlgorithm.replace`; id yang sudah ada diganti datanya.
- `deleteDownload()` menghapus berdasarkan id dengan `whereArgs`.
- `deleteCompleted()` menghapus status completed, cancelled, failed.

Tidak ada repository terpisah dan tidak ada operasi file download. Tabel hanya menyimpan deskripsi/status simulasi.

### 3.6 Jelajah: API, JSON, dan fallback

`ExplorePage` adalah `StatefulWidget` dengan state loading/error, kategori, query, hasil katalog, dan nomor versi request. `initState()` memulai `_loadContents()`. `_requestVersion` mencegah hasil request lama menggantikan hasil kategori terbaru; halaman juga memeriksa `mounted`.

Di `CatalogService`:

1. `fetchContents()` memanggil `_fetchCategory`; kategori null membuat beberapa request berjalan paralel dengan `Future.wait`, lalu hasil dideduplikasi berdasarkan id.
2. `_fetchCategory()` membentuk query Advanced Search, memanggil `_getJson`, memastikan `response.docs` berupa list, lalu mengubah map menjadi `DigitalContent`.
3. `_getJson()` melakukan GET dengan timeout 15 detik, melempar error untuk status selain 200, memanggil `jsonDecode`, dan memastikan hasil berupa map.
4. `DigitalContent.fromArchiveSearch()` memetakan identifier/title serta metadata opsional.
5. `fetchDetails()` meminta metadata dan daftar file secara paralel, menyaring file tertentu, membentuk URL referensi, mengurutkan file original lebih dulu, lalu membatasi tampilan sampai 30.
6. Bila `_loadContents()` menangkap error, `ExplorePage` menampilkan `sampleDigitalCatalog` sesuai kategori dan banner bahwa itu bukan hasil API.

Kategori generik `otherFiles` tidak punya query di `_fetchCategory`, jadi hasil live kategori itu kosong. Katalog meminta halaman pertama; pagination tidak diimplementasikan.

**URL berkas hanya referensi:** `CatalogService` membentuk URL, tetapi `ContentDetailPage` hanya menampilkannya. `_addToQueue()` mengirim nama/deskripsi/source/ukuran ke `addDownload`; tidak ada pemanggilan URL untuk mengunduh isi file.

**Gambar:** item live dapat memuat thumbnail lewat `Image.network`. Data contoh atau gambar gagal memakai fallback gradien dan ikon kategori.

### 3.7 Network Spots: izin, posisi, API, peta

`NetworkSpotsPage.initState()` memanggil `_refresh()`:

1. `currentPosition()` memeriksa apakah layanan lokasi aktif.
2. Memeriksa izin; jika denied, meminta izin. Jika masih ditolak atau ditolak permanen, melempar `LocationAccessException`.
3. `Geolocator.getCurrentPosition()` meminta posisi. Kegagalan dibungkus menjadi pesan yang bisa ditampilkan.
4. Halaman menyimpan posisi, lalu memanggil `_loadSpots(position)`.
5. `nearbySpots()` mengirim POST form ke endpoint Overpass Asia terlebih dahulu. Query mencari node/way/relation dengan kategori cafe, library, coworking_space, atau internet_cafe dalam radius 4.500 m dan membatasi output ke 30 elemen.
6. Jika endpoint gagal karena status HTTP, timeout, jaringan, atau JSON invalid, service mencoba endpoint cadangan berikutnya.
7. `_parseElements()` membaca koordinat (termasuk `center`), nama/kategori/tag Wi-Fi, menghitung jarak dengan `Geolocator.distanceBetween`, lalu mengurutkan hasil.
8. Halaman menampilkan marker posisi pengguna dan tempat di atas tile `https://tile.openstreetmap.org/{z}/{x}/{y}.png`, serta daftar nama/kategori/jarak.

Peta dan tempat memerlukan koneksi; pencarian tempat dapat gagal sementara peta tetap tampil jika tile tersedia. Nilai Wi-Fi hanya mengikuti tag OSM, bukan tes konektivitas aktual. AndroidManifest memuat izin coarse/fine location dan internet.

### 3.8 Notifikasi lokal

`DownloadController.onInit()` memulai `_initializeNotifications()`, yang memanggil `NotificationService.initialize()`. Service menginisialisasi `FlutterLocalNotificationsPlugin`.

- `requestPermission()` meminta izin Android melalui plugin.
- `showComplete(fileName)` memastikan plugin siap, lalu menampilkan notifikasi pada channel `downloads_complete`.
- `showTest()` memanggil `showComplete` dengan teks uji.
- `ProfilePage._testNotification()` meminta izin dahulu, lalu mengirim uji jika diizinkan.
- Saat simulasi selesai, controller mencoba `showComplete(item.name)`; jika gagal, UI menampilkan snackbar.

Manifest mendeklarasikan `POST_NOTIFICATIONS`. Keberhasilan aktual tergantung versi Android, izin pengguna, pengaturan aplikasi, dan pengujian perangkat. Tes unit tidak menjalankan plugin Android.

### 3.9 Profil dan SharedPreferences

`SettingsController` memiliki `displayName`, `isDark`, dan `feedbackEntries` sebagai nilai reaktif. `onInit()` memuat preferensi secara asinkron. Key yang dipakai: `display_name`, `dark_theme`, dan `feedback`.

- `updateName()` memangkas spasi, menolak nilai kosong, menyimpan lalu mengubah state.
- `setDarkTheme()` menyimpan boolean lalu mengubah Rx.
- `saveFeedback()` menyimpan entri timestamp ISO, nama, dan isi yang dipisahkan `|`, lalu menaruhnya di depan list.
- Jika simpan gagal, controller mencatat error, menampilkan snackbar, dan mengembalikan `false`.

Masukan tidak dikirim ke jaringan. `ProfilePage` memvalidasi nama dan masukan tidak kosong.

## 4. Alur eksekusi penting

### Flow 1 — Startup hingga Beranda

```text
main()
 → ensureInitialized
 → Get.put services/controllers
 → runApp(MagnetFlowApp)
 → Get.find(SettingsController)
 → GetMaterialApp(theme mengikuti Rx isDark, home: MainShell)
 → MainShell memilih index 0
 → IndexedStack menampilkan HomePage
 → HomePage mencari controller dan menggambar state saat ini
 → initialize() memuat SQLite secara asinkron
 → perubahan Rx membangun ulang Obx
```

`MainShell` menyiapkan HomePage di awal. Tab lain dibuat ketika dipilih pertama kali; widget yang sudah dibuat tetap berada di `IndexedStack`.

### Flow 2 — Memilih konten dan menambah simulasi

```text
ExplorePage._loadContents
 → CatalogService.fetchContents
 → HTTP/JSON → DigitalContent
 → pengguna membuka ContentDetailPage
 → fetchDetails (kecuali konten sampel)
 → pengguna memilih file (opsional)
 → _addToQueue
 → DownloadController.addDownload(name, description, source, fileSize)
 → DatabaseService.saveDownload
 → RxList.insert + _pumpQueue
```

File live hanya menyuplai metadata pilihan, bukan byte file. Untuk katalog contoh, detail berasal dari objek sampel dan tidak membuat request metadata.

### Flow 3 — Timer simulasi dan antrean

```text
addDownload → queued → persist
 → _pumpQueue: urutkan antrean, isi maksimal 2 slot
 → startSimulation: downloading + Timer.periodic(1 detik)
 → updateProgress: +0.025, hitung speed contoh, simpan
 → progress mencapai 1
 → completed + completedAt
 → stop timer, coba notifikasi, isi slot berikutnya
```

Jika tiga item dibuat berdekatan, dua berjalan dan sisanya queued. Antrean mengurutkan dari `createdAt` paling lama. Setiap tick menyimpan record ke database.

### Flow 4 — Jeda dan lanjut

```text
pauseDownload(id)
 → cancel Timer + keluarkan id dari _activeIds
 → set paused, speed 0 dan simpan
 → _pumpQueue mengisi slot yang kosong

resumeDownload(id)
 → set queued, speed 0 dan simpan
 → _pumpQueue
 → jika tersedia slot, startSimulation
 → progres sebelumnya diteruskan
```

Resume tidak memulai timer yang sama persis; item masuk kembali ke antrean, lalu mendapat timer baru saat slot tersedia. Jika aplikasi ditutup, timer tidak berlanjut di background.

### Flow 5 — Pemulihan database

```text
DownloadController.initialize
 → DatabaseService.getDownloads
 → SQLite query downloads
 → DownloadItem.fromMap
 → downloading lama diubah ke queued
 → item queued direstorasi disimpan
 → _pumpQueue
```

Status/progres simulasi dapat dipulihkan, tetapi item downloading saat proses ditutup akan antre lagi. Tidak ada file fisik yang direstorasi.

### Flow 6 — Request katalog

```text
ExplorePage → CatalogService.fetchContents
 → bentuk query Internet Archive
 → http.Client.get (timeout 15 detik)
 → cek status 200 + jsonDecode
 → validasi response.docs
 → DigitalContent.fromArchiveSearch
 → setState hasil → filter → render
```

Jika request error atau respons tidak sesuai format, halaman mengisi katalog sampel dan menampilkan banner. Untuk detail, dua GET metadata/file dijalankan paralel dengan `Future.wait`.

### Flow 7 — Notifikasi

```text
DownloadController.onInit → NotificationService.initialize
Profile: requestPermission → showTest
atau simulasi selesai → showComplete
```

Jika notifikasi selesai gagal, controller menampilkan snackbar. Keberhasilan notifikasi sistem perlu diuji pada perangkat/emulator dengan izin sesuai.

### Flow 8 — Lokasi dan Network Spots

```text
NetworkSpotsPage._refresh
 → cek layanan lokasi + cek/minta izin
 → Geolocator.getCurrentPosition
 → set posisi dan gambar peta
 → POST query Overpass ke endpoint Asia
 → jika gagal, coba endpoint cadangan berurutan
 → parse elements, jarak, nama, kategori, tag Wi-Fi
 → urutkan jarak dan tampilkan marker/list
```

Jika lokasi tidak tersedia, halaman berhenti sebelum meminta data tempat. Jika API tempat gagal, pesan error tersedia dan peta tetap ditampilkan setelah posisi didapat. Tile map tetap memerlukan internet.

### Flow 9 — Pembaruan reaktif GetX

- **`Get.put(x)`** mendaftarkan instance saat startup.
- **`Get.find<T>()`** mengambil dependency terdaftar.
- **`.obs`** membungkus nilai/list menjadi observable, misalnya `downloads`, `isDark`, `displayName`.
- **`Obx(() => ...)`** membaca nilai Rx dan membangun ulang subtree saat berubah.
- **`Get.to(() => Page())`** membuka halaman dengan GetX.
- Nilai Rx yang dibaca di luar `Obx` tidak dengan sendirinya menjadwalkan rebuild. Contoh yang benar ada di `MagnetFlowApp` dan halaman yang memakai `Obx`.
- State singkat satu halaman, seperti query/filter Explore, memakai `setState`; tidak semua state harus masuk GetX.

## 5. Konsep Dart dan Flutter yang dipakai

| Konsep | Penjelasan | Contoh proyek dan tujuan |
|---|---|---|
| Class dan object | Class adalah bentuk data/perilaku; object adalah instance. | `DownloadItem` adalah class; dibuat saat item simulasi ditambah. |
| Constructor/named parameter | Menginisialisasi object dengan argumen bernama. | `DownloadController({DatabaseService? database, ...})`; dependencies bisa diberikan eksplisit di tes. |
| `Future`, `async`, `await` | Operasi selesai nanti; `await` menunggu tanpa memblokir UI thread. | `CatalogService.fetchContents()` menunggu HTTP; `main()` bertipe `Future<void>`. |
| `try/catch` | Menangani error operasi. | `_loadContents()` menangkap kegagalan API lalu menampilkan sampel. |
| `List` dan `Map` | List menyimpan urutan nilai; map menyimpan key/nilai. | `downloads` adalah list item; `toMap()` menyusun kolom SQLite; JSON berupa map. |
| JSON | Format teks untuk pertukaran data. | `_getJson()` memakai `jsonDecode`, service memetakan map ke model. |
| Enum | Kumpulan nilai bernama yang dibatasi. | `DownloadStatus` mencegah status berupa teks bebas. |
| Null safety | Tipe nullable menunjukkan nilai mungkin tidak tersedia. | `DateTime? completedAt`, `String? thumbnailUrl`; UI memeriksa null. |
| Timer periodik | Callback berkala sampai dibatalkan. | `Timer.periodic` memperbarui simulasi tiap detik; `onClose` membatalkannya. |
| `StatefulWidget`/`setState` | State lokal widget dan permintaan rebuild. | Explore mengubah kategori/query/loading; Network Spots memperbarui posisi/hasil. |
| `StatelessWidget` | Widget menerima data tanpa menyimpan state mutable sendiri. | `DownloadCard` menerima item dan callback dari parent. |
| Lifecycle | Tempat menyiapkan dan membersihkan resource. | Explore menutup client/controller saat `dispose`; controller menutup timer di `onClose`. |
| Rx dan `Obx` | Observable GetX memberi notifikasi perubahan ke UI. | `downloads = <DownloadItem>[].obs` dipakai halaman daftar dalam `Obx`. |
| Dependency injection | Komponen mengambil dependency dari container. | `Get.put` di `main`, `Get.find` di halaman; database dapat diinjeksi pada tes. |
| HTTP GET/POST | Membaca resource / mengirim parameter request. | Catalog memakai GET; Network Spots mengirim query form melalui POST. |
| `Future.wait` | Menunggu beberapa Future secara paralel. | Detail Internet Archive memuat metadata dan file list bersamaan. |
| Extension/switch expression | Menambah helper atau memilih hasil berdasarkan nilai. | `DigitalContentCategoryLabel.label` mengubah enum menjadi label Indonesia. |

`Stream` tidak dipakai pada alur utama yang diperiksa. Aplikasi memakai `Timer` untuk progres, bukan stream unduhan.

## 6. Panduan debugging

| Gejala | Berkas/fungsi yang diperiksa | Kemungkinan penyebab dan langkah |
|---|---|---|
| Progres tidak bergerak | `download_controller.dart`, `updateProgress` | Pastikan status downloading dan timer tidak dihentikan. Periksa log gagal simpan. Timer hanya berjalan selama proses aplikasi aktif. |
| Jeda/lanjut tidak sesuai | `pauseDownload`, `resumeDownload`, `_pumpQueue`, `DownloadCard` | Item pause jadi `paused`; lanjut mengantrekannya lagi. Dua slot penuh berarti item resume menunggu. Progres tidak di-reset. |
| Item hilang setelah restart | `database_service.dart`, `download_item.dart`, `initialize` | Periksa error database. Item yang dihapus/riwayat dibersihkan memang tidak dipulihkan. |
| Item terlihat queued setelah restart | `DownloadController.initialize` | Disengaja: status downloading direstorasi ke queued karena timer proses lama tidak hidup lagi. |
| API Jelajah gagal | `catalog_service.dart`, `explore_page.dart` | Periksa koneksi, status HTTP, timeout 15 detik, format JSON. Seharusnya muncul banner dan data sampel. |
| Gambar katalog tidak muncul | `_CatalogImage`, `_ContentPoster` | Thumbnail adalah URL jaringan. Saat gagal/loading atau untuk sampel, UI memakai fallback ikon/gradien. |
| Notifikasi tidak tampak | `notification_service.dart`, `profile_page.dart`, Manifest | Periksa izin runtime, pengaturan notifikasi aplikasi/channel, dan uji perangkat. Unit test tidak memverifikasi panel sistem. |
| Lokasi ditolak/tidak ditemukan | `network_spot_service.dart`, `network_spots_page.dart`, Manifest | Aktifkan lokasi, beri izin coarse/fine, lalu coba lagi. Izin ditolak permanen perlu diubah di pengaturan sistem. |
| Koordinat ada, tempat kosong | `nearbySpots` | Bisa tidak ada objek OSM sekitar atau layanan gagal. Bedakan hasil kosong dari pesan error. |
| Tile peta tidak muncul | `NetworkSpotsPage` `TileLayer` | Tile OSM perlu internet. Marker posisi dapat muncul walau API tempat gagal. |
| Controller GetX tidak ditemukan | `main.dart`, lokasi `Get.put`/`Get.find` | Pastikan registrasi terjadi sebelum widget mencari dependency dan tipe yang diminta sama. |
| Navigasi detail gagal | Pemanggilan `Get.to`, `app.dart` | Pastikan aplikasi memakai `GetMaterialApp` dan callback mengembalikan widget yang benar. Tab utama bukan route bernama. |

## 7. Tes yang tersedia dan batas klaim

- `test/download_item_test.dart`: serialisasi model, pembatasan progres, status tak dikenal, formatter.
- `test/download_controller_test.dart`: fake database/notifikasi dan batas dua simulasi aktif.
- `test/catalog_service_test.dart`: permintaan katalog/detail dengan `MockClient`, parameter query, dan respons HTTP error.
- `test/digital_content_test.dart`: pemetaan metadata dan parsing contoh serial.
- `test/network_spot_service_test.dart`: POST Overpass tiruan, fallback endpoint, pemetaan hasil, dan error status.

Tes memberi bukti untuk logika yang diuji dengan data/fake tertentu. Tes tidak membuktikan Internet Archive/Overpass selalu online, permission prompt muncul di seluruh versi Android, notifikasi terlihat, lokasi GPS akurat, atau unduhan file nyata berfungsi. Untuk itu perlu tes integrasi pada jaringan dan perangkat.

AndroidManifest mendeklarasikan INTERNET, coarse/fine location, dan POST_NOTIFICATIONS. PDF modul praktikum asli tidak ditemukan di workspace, jadi pembagian modul pada panduan presentasi menggunakan mapping dari permintaan, bukan klaim isi silabus.
