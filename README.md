# ⚖️ BeratIdeal

<div align="center">

### Smart BMI Tracker & Personal Health Companion

</div>
Aplikasi pemantauan Indeks Massa Tubuh (IMT), pengelolaan berat badan, dan informasi kesehatan berbasis mobile.
Aplikasi pemantauan Indeks Massa Tubuh (IMT), pengelolaan berat badan, dan informasi kesehatan berbasis mobile untuk membantu pengguna memahami serta memantau kondisi tubuh secara lebih mudah.
</p>

---

## ✨ Overview

**BeratIdeal** adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu pengguna memantau kondisi tubuh melalui perhitungan Indeks Massa Tubuh (IMT), pencatatan berat badan, serta penyediaan informasi dan rekomendasi kesehatan.

Dikembangkan dengan pendekatan *user-centered design*, BeratIdeal menggabungkan teknologi mobile dan pengelolaan data untuk menghadirkan pengalaman pemantauan kesehatan yang praktis, informatif, dan mudah digunakan.

## 🚀 Key Features

| Feature | Description |
|---|---|
| 📊 BMI Tracker | Menghitung dan memantau Indeks Massa Tubuh (IMT). |
| ⚖️ Weight Monitoring | Mencatat dan memantau perubahan berat badan. |
| 📈 Progress Tracking | Menampilkan perkembangan berat badan dalam bentuk visualisasi. |
| 🥗 Nutrition Information | Menyediakan informasi terkait nutrisi dan makanan. |
| 💡 Health Recommendations | Memberikan rekomendasi berdasarkan informasi kondisi tubuh. |
| 👤 User Profile | Mengelola informasi dan profil pengguna. |
| 🔐 Authentication | Mendukung autentikasi dan pengelolaan akun pengguna. |
| 🔔 Notifications | Mendukung pengingat dan notifikasi aplikasi. |

## 🛠️ Tech Stack

Teknologi yang digunakan dalam pengembangan BeratIdeal:

- **Frontend:** Flutter & Dart
- **Backend / Database:** Supabase
- **API Integration:** Open Food Facts
- **Architecture:** Repository Pattern
- **Development Tools:** Visual Studio Code, Android Studio & Git

## 📱 Application Preview

> Screenshots aplikasi dapat ditambahkan di bagian ini.

<!-- Tambahkan screenshot aplikasi di sini -->

## 🏗️ Project Structure

```text
beratideal/
├── android/
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   ├── theme/
│   │   └── config/
│   ├── data/
│   │   ├── models/
│   │   ├── repositories/
│   │   └── services/
│   ├── features/
│   │   ├── auth/
│   │   ├── bmi/
│   │   ├── nutrition/
│   │   ├── recommendation/
│   │   ├── settings/
│   │   └── trend/
│   ├── widgets/
│   ├── app.dart
│   └── main.dart
├── supabase/
├── test/
├── pubspec.yaml
└── README.md
```

## ⚙️ Installation & Setup

Ikuti langkah berikut untuk menjalankan project secara lokal.

**1. Clone Repository**

```bash
git clone https://github.com/ImtiyazKhaldaAkifah/BMI-Trackerrr.git
```

**2. Masuk ke Direktori Project**

```bash
cd BMI-Trackerrr/beratideal
```

**3. Install Dependencies**

```bash
flutter pub get
```

**4. Configure Supabase**

Buat file konfigurasi `supabase_config.json` berdasarkan template `supabase_config.example.json`.

Isi konfigurasi dengan URL dan publishable key dari project Supabase milikmu.

Jangan unggah file konfigurasi lokal yang berisi kredensial atau secret ke repository publik.

**5. Run Application**

```bash
flutter run
```

## 📲 Download APK Android

GitHub tidak menjalankan APK langsung di browser. Workflow akan membuat APK
setelah perubahan di-push ke branch `main`.

1. Tambahkan repository Actions secrets `SUPABASE_URL` dan
   `SUPABASE_PUBLISHABLE_KEY` di **Settings → Secrets and variables → Actions**.
   Gunakan URL dan publishable key dari project Supabase; jangan gunakan
   service-role key.
2. Push perubahan ke `main`, lalu buka tab **Actions** dan pilih workflow
   **Build Android APK**.
3. Dari run yang berhasil, unduh artifact `beratideal-apk-main` dan ekstrak
   `app-release.apk` dari ZIP.

Untuk tautan unduhan yang menetap, buat dan push tag versi setelah workflow
berhasil, misalnya `v1.0.0`. APK akan dilampirkan otomatis pada **Releases**.
Di Android, unduh APK lalu izinkan instalasi dari browser atau file manager
jika diminta.

## 👩‍💻 Meet the Team

<div align="center">

**The People Behind BeratIdeal**

*Building healthier habits through technology.*

<br/>

| Team Member | Professional Role |
|:---:|:---|
| **Imtiyaz Khalda Akifah** | Co-Founder & Full-Stack Developer |
| **Najwa Thahira Suherman** | Co-Founder & Mobile App Developer |
| **Zharifah Zahra** | Co-Founder & UI/UX Designer |

<br/>

*Three minds, one mission — making health monitoring smarter and easier.*

</div>

## 🎯 Project Goals

BeratIdeal bertujuan untuk:

- Meningkatkan kesadaran pengguna terhadap kondisi dan perkembangan berat badan.
- Mempermudah pemantauan Indeks Massa Tubuh secara berkala.
- Menyediakan informasi kesehatan dan nutrisi dalam satu platform.
- Menghadirkan solusi digital yang praktis dan mudah diakses.

## 📌 Development Status

**Currently in Development**

Pengembangan BeratIdeal dilakukan secara bertahap dengan fokus pada peningkatan fungsionalitas, stabilitas aplikasi, pengalaman pengguna, dan integrasi layanan backend.

## 🤝 Contributions

Saran, masukan, dan ide pengembangan sangat terbuka untuk membantu meningkatkan kualitas aplikasi BeratIdeal.

## 📄 License

This project is developed for educational and development purposes.

---

<p align="center">
  <b>BeratIdeal</b><br/>
  Building healthier habits through technology. 💚
</p>
