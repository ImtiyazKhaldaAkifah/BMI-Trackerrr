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
