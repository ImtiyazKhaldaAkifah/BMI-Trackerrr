/// Standar klasifikasi IMT yang didukung aplikasi.
enum BmiStandard {
  kemenkes,
  asiaPasifik;

  String get label {
    switch (this) {
      case BmiStandard.kemenkes:
        return 'Kemenkes RI';
      case BmiStandard.asiaPasifik:
        return 'Asia-Pasifik';
    }
  }

  /// Batas atas IMT normal (sesuai aturan bisnis).
  /// Kemenkes: 24.9 | Asia-Pasifik: 22.9
  double get normalUpperBmi {
    switch (this) {
      case BmiStandard.kemenkes:
        return 24.9;
      case BmiStandard.asiaPasifik:
        return 22.9;
    }
  }

  /// Batas bawah IMT normal (sama untuk kedua standar).
  double get normalLowerBmi => 18.5;

  /// Dipakai untuk menyimpan preferensi di Hive (box settings).
  static BmiStandard fromName(String? name) {
    return BmiStandard.values.firstWhere(
      (s) => s.name == name,
      orElse: () => BmiStandard.kemenkes,
    );
  }
}
