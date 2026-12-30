# DapurKos: Katalog Resep Hemat

DapurKos adalah aplikasi Android berbasis Flutter untuk mahasiswa kos yang ingin mencari resep hemat, menyimpan resep favorit, dan mencatat modifikasi resep sendiri. Aplikasi ini dibuat sebagai Proyek Akhir Pemrograman Mobile (Soal E: DapurKos).

## Anggota Kelompok dan Pembagian Tugas

| Nama | NIM | Pembagian Tugas |
| :--- | :--- | :--- |
| Muh Nurhidayah | 241011029 | Struktur awal proyek, autentikasi dan AuthGate, konfigurasi Firebase dan Security Rules, animasi Beranda, logo |
| Dimas Setiawan Suaib | 241011020 | Halaman utama aplikasi, desain Beranda dan Cari Resep, model data, cache offline, tampilan gambar |
| Muhammad Khaerul Hidayat Muchtar | 241011093 | Integrasi layanan API, sinkronisasi favorit, detail resep, Resep Buatanku, splash screen |

## Daftar Fitur

- Daftar dan login dengan email dan kata sandi, sesi tetap aktif
- Pencarian dan filter resep lokal Indonesia (`kosIndonesianRecipes`) berdasarkan nama, bahan, atau kategori
- Detail resep dengan gambar, estimasi harga, checklist bahan, dan checklist langkah memasak
- Favorit yang tersimpan di SQLite dan disinkronkan ke Cloud Firestore per pengguna
- Catatan modifikasi pribadi (tambah, ubah, hapus) dengan pembaruan realtime
- Cache katalog/hasil pencarian lokal di SQLite (maks. 30 resep) agar tetap dapat dibuka saat offline
- Resep Buatanku: simpan resep sendiri dan kirim sebagai usulan (simulasi POST)
- Mode gelap dan penyimpanan preferensi
- Notifikasi dengan Firebase Cloud Messaging (FCM)
- Splash screen beranimasi

## Teknologi

Flutter, Dart, Provider, `http`, `sqflite`, `path`, `shared_preferences`, `cached_network_image`, `flutter_cache_manager`, Firebase Authentication, Cloud Firestore, dan Firebase Cloud Messaging.

## Cara Menjalankan Aplikasi

Prasyarat: Flutter stable (Dart `^3.13.3` atau lebih baru), Android SDK, serta HP atau emulator Android.

```bash
git clone [https://github.com/dayamjlz-blip/UAS_PEMMOB.git](https://github.com/dayamjlz-blip/UAS_PEMMOB.git)
cd UAS_PEMMOB
flutter pub get
flutterfire configure
flutter run
```

> **Catatan keamanan:** Berkas kredensial signing (`android/key.properties`, `*.jks`, `*.keystore`) serta berkas konfigurasi Firebase lokal (`lib/firebase_options.dart`, `android/app/google-services.json`) dikecualikan dari repositori menggunakan `.gitignore`. Jalankan `flutterfire configure` menggunakan proyek Firebase masing-masing sebelum menjalankan aplikasi.

Membuat berkas rilis:

```bash
flutter build apk --release
flutter build appbundle --release
```

## Cara Menjalankan Test

```bash
flutter analyze
flutter test -r expanded
```

Unit test berada di `test/unit/` (model, `ApiService`, dan `RecipeProvider`), widget test di `test/widget_test.dart`, dan fake database di `test/helpers/`.

## Endpoint API

| Method | Endpoint | Kegunaan |
| :--- | :--- | :--- |
| POST | `https://jsonplaceholder.typicode.com/posts` | Simulasi pengiriman usulan resep pada fitur Resep Buatanku |
| GET | `https://www.themealdb.com/api/json/v1/1/search.php?s={nama}` | Layanan API *legacy* (diuji melalui `MockClient` pada unit test) |
| GET | `https://www.themealdb.com/api/json/v1/1/filter.php?c={kategori}` | Layanan API *legacy* di `ApiService` |
| GET | `https://www.themealdb.com/api/json/v1/1/lookup.php?i={id}` | Layanan API *legacy* di `ApiService` |

*(Pencarian dan filter resep utama pada aplikasi final menggunakan data lokal `kosIndonesianRecipes` yang di-cache ke SQLite.)*

## Struktur Data Firestore

```text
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

Security Rules (`firestore.rules`) hanya mengizinkan pengguna terautentikasi mengakses data miliknya sendiri (`request.auth != null && request.auth.uid == uid`), dan menolak seluruh jalur lain di luar daftar tersebut.

## Struktur Data SQLite

Database `dapur_kos.db` versi 4.

| Tabel | Primary key | Kolom lain |
| :--- | :--- | :--- |
| `favorites` | `id`, `user_id` | `name`, `category`, `ingredients`, `instructions`, `thumbnail`, `estimated_price`, `sync_status`, `updated_at` |
| `search_cache` | `id` | `query`, `category`, `name`, `area`, `ingredients`, `instructions`, `thumbnail`, `estimated_price`, `cached_at` |
| `recipe_notes` | `id` | `user_id`, `recipe_id`, `recipe_name`, `note_text`, `updated_at` |

## Preferensi (`shared_preferences`)

| Key | Isi |
| :--- | :--- |
| `theme_mode` | Mode tampilan (terang/gelap) |
| `last_category` | Kategori terakhir |
| `last_search_query` | Kata kunci pencarian terakhir |
| `submitted_recipe_drafts` (ditambah `_{uid}`) | Draf resep buatan pengguna |
| `notification_history` | Riwayat notifikasi FCM |

## Sumber dan Alat Bantu

- API simulasi: [JSONPlaceholder](https://jsonplaceholder.typicode.com)
- Referensi struktur API resep: [TheMealDB](https://www.themealdb.com/api.php)
- Sebagian kode dan dokumentasi dibantu AI (Claude dan Gemini) dan telah dipelajari oleh anggota kelompok.