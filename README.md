# MagnetFlow Lite

Aplikasi Flutter praktikum berbahasa Indonesia untuk mempelajari widget,
navigasi, GetX, HTTP/JSON, SQLite, notifikasi, dan layanan lokasi.

> Semua item unduhan adalah simulasi. Aplikasi tidak mengambil file sungguhan.

## Menjalankan

```powershell
flutter pub get
flutter run
```

Jalankan pemeriksaan dan tes:

```powershell
flutter analyze
flutter test
```

## Fitur dan sumber data

- Beranda, antrean maksimal dua simulasi bersamaan, jeda/lanjut/batal/coba lagi,
  detail, pencarian, dan riwayat disimpan di SQLite.
- Profil, preferensi tema, serta masukan praktikum disimpan lokal melalui
  SharedPreferences.
- Tema gelap media manager menjadi pilihan awal; pengguna tetap dapat
  mengubahnya dari Profil. Palet visual memiliki nilai `_accentColor` di
  masing-masing file halaman, sehingga dapat dimodifikasi per halaman saat
  live coding.
- Jelajah menggunakan Internet Archive Advanced Search dan metadata berkas.
  Jika API tidak tersedia, katalog sampel berlabel jelas tetap dapat digunakan.
  Lisensi tiap item harus diperiksa pada sumbernya.
- Network Spots memakai lokasi perangkat, OpenStreetMap, dan Overpass API.
  Informasi Wi-Fi ditampilkan hanya bila tag internet tersedia pada data OSM;
  ketersediaan aktual tidak dijamin. Pencarian mencoba endpoint Overpass Asia
  lebih dahulu, lalu beberapa endpoint cadangan.
- Notifikasi lokal meminta izin Android saat pengguna mencoba mengirim notifikasi.

## Demonstrasi praktikum

1. Buka Jelajah, pilih kategori/item dari Internet Archive atau katalog sampel,
   lalu tambahkan ke antrean simulasi.
2. Amati progres di Unduhan, coba jeda dan lanjutkan, lalu buka detail.
3. Biarkan simulasi selesai untuk memicu notifikasi dan melihat hasil pada
   Riwayat.
4. Uji perubahan nama/tema dan simpan masukan pada Profil.
5. Berikan izin lokasi untuk melihat peta Network Spots.

Untuk live coding tema, ubah `_accentColor` pada file di `lib/pages/` yang
ingin didemonstrasikan. Nilai itu hanya memengaruhi halaman tersebut; warna
latar terang/gelap juga dapat diatur lewat `lightSurfaceColor` dan
`darkSurfaceColor` pada `PageTheme`.

Untuk Android, manifest memerlukan Internet, lokasi coarse/fine, dan notifikasi.
Peta dan API memerlukan koneksi internet. Tes unit tidak menguji plugin Android;
uji notifikasi, lokasi, dan peta pada perangkat diperlukan.
