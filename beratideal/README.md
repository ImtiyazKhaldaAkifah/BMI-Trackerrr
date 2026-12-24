<<<<<<< HEAD
# BERATIDEAL
### Aplikasi Pemantauan Indeks Massa Tubuh dan Perkembangan Kesehatan

BeratIdeal merupakan aplikasi berbasis mobile yang dikembangkan menggunakan Flutter untuk membantu pengguna memahami Indeks Massa Tubuh (IMT), memperoleh informasi dan rekomendasi kesehatan, serta memantau perkembangan secara berkala.

---

## Tentang Proyek

BeratIdeal dirancang sebagai solusi digital yang menggabungkan pemantauan IMT dan penyajian informasi kesehatan dalam satu aplikasi.

Pengembangan aplikasi ini berfokus pada kemudahan penggunaan, tampilan antarmuka yang intuitif, serta pengelolaan fitur yang terstruktur agar pengguna dapat mengakses informasi dengan lebih mudah.

## Fitur dan Modul

| Modul | Deskripsi |
|---|---|
| Dashboard | Halaman utama untuk mengakses informasi aplikasi. |
| BMI / IMT | Modul pengelolaan informasi Indeks Massa Tubuh. |
| Rekomendasi | Modul penyajian rekomendasi terkait kesehatan. |
| Tren | Modul visualisasi perkembangan IMT. |
| Pengaturan | Modul pengelolaan preferensi aplikasi. |

## Teknologi yang Digunakan

- **Flutter** — Framework pengembangan aplikasi mobile.
- **Dart** — Bahasa pemrograman utama.
- **Provider** — Pengelolaan state aplikasi.
- **Material Design** — Komponen dan sistem desain antarmuka.
- **Flutter Localizations** — Dukungan lokalisasi aplikasi.

## Struktur Proyek

Proyek menggunakan pendekatan pemisahan fitur untuk menjaga kode tetap terorganisasi dan memudahkan pengembangan selanjutnya.

```text
beratideal/
│
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   └── theme/
│   │
│   ├── data/
│   │
│   ├── features/
│   │   ├── bmi/
│   │   │   ├── view/
│   │   │   └── viewmodel/
│   │   │
│   │   ├── recommendation/
│   │   │   └── view/
│   │   │
│   │   ├── settings/
│   │   │   └── view/
│   │   │
│   │   └── trend/
│   │       └── view/
│   │
│   ├── providers/
│   ├── widgets/
│   ├── app.dart
│   └── main.dart
│
├── test/
├── android/
├── ios/
├── pubspec.yaml
└── README.md
```

## Persyaratan Sistem

Sebelum menjalankan proyek, pastikan perangkat pengembangan telah memiliki:

- Flutter SDK
- Dart SDK
- Visual Studio Code atau Android Studio
- Android Emulator atau perangkat Android fisik

## Instalasi dan Menjalankan Proyek

**1. Clone repository**

```bash
git clone https://github.com/ImtiyazKhaldaAkifah/BMI-Trackerrr.git
```

**2. Masuk ke direktori proyek**

```bash
cd BMI-Trackerrr
```

**3. Instal seluruh dependensi**

```bash
flutter pub get
```

**4. Jalankan aplikasi**

```bash
flutter run
```

## Dokumentasi Tampilan

Bagian ini digunakan untuk menampilkan dokumentasi visual aplikasi, mulai dari halaman utama hingga modul-modul yang tersedia.

> Screenshot aplikasi akan ditambahkan seiring perkembangan implementasi.

## Status Pengembangan

BeratIdeal masih dalam tahap pengembangan. Penyempurnaan dilakukan secara bertahap dengan berfokus pada fungsionalitas, konsistensi antarmuka, pengalaman pengguna, dan pengujian aplikasi.

## Pengembang

**Imtiyaz Khalda Akifah**

Mahasiswa Teknik Informatika  
Universitas Darussalam Gontor

Bidang ketertarikan:
- Mobile Application Development
- UI/UX Design
- Digital Technology

GitHub: [ImtiyazKhaldaAkifah](https://github.com/ImtiyazKhaldaAkifah)

---

<div align="center">

**BERATIDEAL**

*Membangun pengalaman digital untuk pemantauan kesehatan yang lebih mudah.*

Dikembangkan dengan Flutter.

</div>
=======
# BeratIdeal

Aplikasi Flutter untuk memantau IMT, tren berat badan, dan kebiasaan sehat.

## Fitur

- Login/daftar, profil, dan sinkronisasi riwayat berat dengan Supabase.
- Info gizi produk makanan kemasan dari Open Food Facts.
- Pengingat lokal mingguan untuk mencatat berat; waktu dapat diatur di
  Pengaturan.
- Penyimpanan lokal per akun dan ekspor riwayat ke CSV.

Data gizi Open Food Facts berasal dari kontribusi komunitas; periksa label
kemasan untuk informasi terbaru dan akurat.

## Menjalankan aplikasi dengan Supabase

1. Jalankan `supabase/schema.sql` melalui Supabase SQL Editor.
2. Salin `supabase_config.example.json` menjadi `supabase_config.json` di
   folder yang sama dengan `pubspec.yaml`.
3. Isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` dari dashboard Supabase.
   Jangan gunakan atau commit secret/service-role key.
4. Jalankan:

   ```sh
   flutter run --dart-define-from-file=supabase_config.json
   ```

`supabase_config.json` diabaikan oleh Git. Jangan menghapus aturan tersebut.

## Build APK

```sh
flutter build apk --release --dart-define-from-file=supabase_config.json
```
>>>>>>> bd0c84b (Update aplikasi Beratideal)
