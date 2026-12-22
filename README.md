# LocalNote — Local Storage (05)

Aplikasi Flutter untuk tugas **05. Local Storage** pada mata kuliah Pemrograman Mobile. Aplikasi berjalan sepenuhnya offline: catatan disimpan di SQLite, sedangkan preferensi pengguna disimpan di SharedPreferences.

## Fitur

- **SQLite (`sqflite`)** — database `localnote.db` berisi tabel `catatan` dengan kolom `id`, `judul`, `isi`, `kategori`, `dibuat`, dan `diperbarui`.
- **CRUD catatan** — tambah, baca daftar, cari, filter kategori, edit, dan hapus dengan dialog konfirmasi.
- **SharedPreferences** — nama panggilan, tema gelap, dan opsi pratinjau isi catatan. Perubahan tema langsung diterapkan oleh GetX.
- **Tetap tersedia tanpa internet** — data dan preferensi bertahan setelah aplikasi ditutup lalu dibuka kembali.
- **Antarmuka responsif** — keadaan kosong, hasil pencarian kosong, validasi formulir, snackbar, dan penanganan error lokal.

## Arsitektur

```text
lib/
├── main.dart
├── controllers/
│   ├── catatan_controller.dart
│   └── preferensi_controller.dart
├── models/catatan.dart
├── pages/
│   ├── home_page.dart
│   ├── catatan_form_page.dart
│   └── pengaturan_page.dart
├── services/
│   ├── local_note_database.dart
│   └── preference_service.dart
├── theme/app_theme.dart
├── utils/format_catatan.dart
└── widgets/catatan_card.dart
```

## Menjalankan

Target lokal yang didukung untuk penyimpanan SQLite adalah Android (dan iOS pada source yang sama).

```bash
flutter pub get
flutter run -d emulator-5554
```

## Pengujian

```bash
flutter analyze
flutter test
```

Pengujian mencakup serialisasi model, CRUD SQLite nyata dengan `sqflite_common_ffi`, persistensi setelah database ditutup dan dibuka kembali, SharedPreferences, validasi formulir, penambahan catatan, serta perubahan tema gelap.
