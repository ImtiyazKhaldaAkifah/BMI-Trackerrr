# BeratIdeal

Aplikasi Flutter untuk membantu pengguna memantau Indeks Massa Tubuh (IMT),
riwayat berat badan, dan kebiasaan sehat.

## Fitur

- Login, daftar akun, profil, dan sinkronisasi data dengan Supabase.
- Catat, lihat, ubah, dan hapus riwayat berat badan.
- Tren berat badan dan rekomendasi kebiasaan sehat.
- Pencarian informasi gizi produk makanan kemasan melalui Open Food Facts.
- Pengingat lokal mingguan untuk mencatat berat badan.
- Ekspor riwayat berat badan ke CSV.

Informasi gizi Open Food Facts berasal dari kontribusi komunitas. Data dapat
tidak lengkap atau berbeda dari kemasan terbaru; periksa label produk.
Aplikasi ini bukan alat diagnosis medis.

## Menjalankan aplikasi

1. Pastikan Flutter SDK, Android Studio atau VS Code, dan perangkat Android
   (emulator atau ponsel) sudah tersedia.
2. Dari Supabase SQL Editor, jalankan [`supabase/schema.sql`](supabase/schema.sql).
3. Salin `supabase_config.example.json` menjadi `supabase_config.json` di
   folder proyek yang sama dengan `pubspec.yaml`.
4. Isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` menggunakan nilai dari
   dashboard Supabase. Jangan gunakan secret/service-role key.
5. Jalankan perintah berikut dari folder proyek:

   ```sh
   flutter pub get
   flutter run --dart-define-from-file=supabase_config.json
   ```

`supabase_config.json` diabaikan Git. Jangan unggah atau bagikan file tersebut.

## Build APK

```sh
flutter build apk --release --dart-define-from-file=supabase_config.json
```

APK akan dibuat di
`build/app/outputs/flutter-apk/app-release.apk`.

## Teknologi

- Flutter dan Dart
- Provider untuk state management
- Hive untuk penyimpanan lokal
- Supabase untuk autentikasi dan sinkronisasi cloud
- Open Food Facts sebagai API publik informasi produk

## Struktur proyek

```text
lib/
  core/
  data/
  features/
    auth/
    bmi/
    nutrition/
    recommendation/
    settings/
    trend/
  providers/
  widgets/
supabase/
test/
android/
```

## Pengembang

**Imtiyaz Khalda Akifah**
Mahasiswa Teknik Informatika, Universitas Darussalam Gontor
