class HiveBoxes {
  HiveBoxes._();
  static const String profile = 'profile_box';
  static const String weights = 'weights_box';
  static const String settings = 'settings_box';
}

class SettingsKeys {
  SettingsKeys._();
  static const String standard = 'standard';
  static const String targetKg = 'target_kg';
  static const String reminderOn = 'reminder_on';
  static const String reminderHour = 'reminder_hour';
  static const String reminderMinute = 'reminder_minute';
}

class AppTexts {
  AppTexts._();
  static const String appName = 'BeratIdeal';
  static const String tagline = 'Pantau berat badan dengan tenang';
  static const String safeRate = 'laju aman 0,25–0,50 kg/minggu';

  static const String disclaimerShort =
      'Informasi di aplikasi ini bersifat edukatif dan bukan diagnosis medis. '
      'Untuk saran yang sesuai kondisimu, konsultasikan dengan tenaga kesehatan.';

  static const String disclaimerLong =
      'BeratIdeal adalah alat edukasi untuk memahami IMT, rentang berat normal, '
      'dan tren berat badanmu. Hasilnya bukan diagnosis medis dan tidak '
      'menggantikan pemeriksaan atau saran dokter, ahli gizi, atau tenaga '
      'kesehatan lainnya.\n\n'
      'IMT tidak membedakan massa otot dan lemak, serta tidak memperhitungkan '
      'kondisi khusus seperti kehamilan, usia lanjut, atau penyakit tertentu. '
      'Jika kamu memiliki kondisi kesehatan, sedang hamil, atau berat badanmu '
      'berubah drastis, konsultasikan dengan tenaga kesehatan.\n\n'
      'Profil dan riwayat berat disimpan pada akun Supabase-mu dan dicache '
      'secara lokal di perangkat. Jangan masukkan informasi yang tidak '
      'diperlukan untuk pemantauan berat badan.';
}
