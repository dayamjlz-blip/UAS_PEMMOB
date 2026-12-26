# DapurKos: Katalog Resep Hemat

DapurKos adalah aplikasi Android berbasis Flutter untuk mahasiswa kos yang ingin mencari resep, menyimpan resep favorit, dan mencatat modifikasi resep sendiri. Aplikasi ini dibuat sebagai Proyek Akhir Pemrograman Mobile (Soal E: DapurKos).

## Anggota Kelompok dan Pembagian Tugas

| Nama | NIM | Pembagian Tugas |
|---|---|---|
| Muh Nurhidayah | 241011029 | Struktur awal proyek, autentikasi dan AuthGate, konfigurasi Firebase dan Security Rules, animasi Beranda, logo |
| Dimas Setiawan Suaib | 241011020 | Halaman utama aplikasi, desain Beranda dan Cari Resep, model data, cache offline, tampilan gambar |
| Muhammad Khaerul Hidayat Muchtar | 241011093 | Integrasi TheMealDB, sinkronisasi favorit, detail resep, Resep Buatanku, splash screen |

## Daftar Fitur

- Daftar dan login dengan email dan kata sandi, sesi tetap aktif
- Pencarian resep berdasarkan nama atau kategori dari TheMealDB
- Detail resep dengan gambar, checklist bahan, dan checklist langkah memasak
- Favorit yang tersimpan di SQLite dan disinkronkan ke Cloud Firestore per pengguna
- Catatan modifikasi pribadi (tambah, ubah, hapus) dengan pembaruan realtime
- Hasil pencarian terakhir dapat dibuka saat offline
- Resep Buatanku: simpan resep sendiri dan kirim sebagai usulan (simulasi)
- Mode gelap dan penyimpanan preferensi
- Notifikasi dengan Firebase Cloud Messaging
- Splash screen beranimasi

## Teknologi

Flutter, Dart, Provider, `http`, `sqflite`, `shared_preferences`, Firebase Authentication, Cloud Firestore, dan Firebase Cloud Messaging.

## Cara Menjalankan Aplikasi

Prasyarat: Flutter stable (Dart 3.13.3 atau lebih baru), Android SDK, serta HP atau emulator Android.

```bash
git clone https://github.com/dayamjlz-blip/UAS_PEMMOB.git
cd UAS_PEMMOB
flutter pub get
flutter run
```

Membuat berkas rilis:

```bash
flutter build apk --release
flutter build appbundle --release
```

## Cara Menjalankan Test

```bash
flutter analyze
flutter test
```

Unit test ada di `test/unit/`, widget test di `test/widget_test.dart`, dan fake di `test/helpers/`.

## Endpoint API

| Method | Endpoint | Kegunaan |
|---|---|---|
| GET | `https://www.themealdb.com/api/json/v1/1/search.php?s={nama}` | Mencari resep berdasarkan nama |
| GET | `https://www.themealdb.com/api/json/v1/1/filter.php?c={kategori}` | Daftar resep per kategori |
| GET | `https://www.themealdb.com/api/json/v1/1/lookup.php?i={id}` | Detail resep |
| POST | `https://jsonplaceholder.typicode.com/posts` | Simulasi pengiriman usulan resep |

## Struktur Data Firestore

```
users/{uid}
  uid, name, email, updated_at
  ├── favorites/{recipeId}
  │     id, user_id, name, category, ingredients, instructions,
  │     thumbnail, sync_status, updated_at
  ├── recipe_notes/{noteId}
  │     id, user_id, recipe_id, recipe_name, note_text, updated_at
  └── fcm_tokens/{tokenId}
        token, platform, updated_at
```

Security Rules (`firestore.rules`) hanya mengizinkan pengguna mengakses data miliknya sendiri berdasarkan `uid`.

## Struktur Data SQLite

Database `dapur_kos.db` versi 3.

| Tabel | Primary key | Kolom lain |
|---|---|---|
| `favorites` | `id`, `user_id` | name, category, ingredients, instructions, thumbnail, sync_status, updated_at |
| `search_cache` | `id` | query, category, name, area, ingredients, instructions, thumbnail, cached_at |
| `recipe_notes` | `id` | user_id, recipe_id, recipe_name, note_text, updated_at |

## Preferensi (`shared_preferences`)

| Key | Isi |
|---|---|
| `theme_mode` | Mode tampilan |
| `last_category` | Kategori terakhir |
| `last_search_query` | Kata kunci terakhir |
| `submitted_recipe_drafts` (ditambah `_{uid}`) | Resep buatan pengguna |
| `notification_history` | Riwayat notifikasi |

## Sumber dan Alat Bantu

- Data resep: [TheMealDB](https://www.themealdb.com/api.php)
- API simulasi: [JSONPlaceholder](https://jsonplaceholder.typicode.com)
- Sebagian kode dan dokumentasi dibantu AI (Claude) dan telah dipelajari oleh anggota kelompok.