import '../../core/constants/bmi_standard.dart';

/// Kategori IMT gabungan untuk kedua standar.
enum BmiCategory {
  kurus,
  normal,
  overweight,

  /// Hanya dipakai pada standar Kemenkes (>= 30.0).
  obesitas,

  /// Hanya dipakai pada standar Asia-Pasifik (25.0 - 29.9).
  obesitasI,

  /// Hanya dipakai pada standar Asia-Pasifik (>= 30.0).
  obesitasII;

  String get label {
    switch (this) {
      case BmiCategory.kurus:
        return 'Kurus';
      case BmiCategory.normal:
        return 'Normal';
      case BmiCategory.overweight:
        return 'Overweight';
      case BmiCategory.obesitas:
        return 'Obesitas';
      case BmiCategory.obesitasI:
        return 'Obesitas I';
      case BmiCategory.obesitasII:
        return 'Obesitas II';
    }
  }
}

class BmiResult {
  final double bmi;
  final BmiCategory category;
  final BmiStandard standard;

  const BmiResult({
    required this.bmi,
    required this.category,
    required this.standard,
  });

  /// IMT dengan 1 angka desimal, format Indonesia (koma).
  String get bmiLabel => bmi.toStringAsFixed(1).replaceAll('.', ',');
}

class BmiCalculator {
  BmiCalculator._();

  /// IMT = berat (kg) / tinggi (m)^2
  static double calculate({
    required double weightKg,
    required double heightCm,
  }) {
    assert(weightKg > 0, 'Berat harus > 0');
    assert(heightCm > 0, 'Tinggi harus > 0');
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  /// Klasifikasi IMT berdasarkan standar yang dipilih.
  ///
  /// Nilai dibulatkan 1 desimal terlebih dahulu agar konsisten dengan
  /// rentang yang ditampilkan (mis. 18.5-24.9) dan tidak ada "celah"
  /// seperti 24.95.
  ///
  /// Kemenkes    : <18.5 Kurus | 18.5-24.9 Normal | 25.0-29.9 Overweight | >=30.0 Obesitas
  /// Asia-Pasifik: <18.5 Kurus | 18.5-22.9 Normal | 23.0-24.9 Overweight
  ///               | 25.0-29.9 Obesitas I | >=30.0 Obesitas II
  static BmiCategory classify(double bmi, BmiStandard standard) {
    final value = double.parse(bmi.toStringAsFixed(1));

    if (value < 18.5) return BmiCategory.kurus;

    switch (standard) {
      case BmiStandard.kemenkes:
        if (value < 25.0) return BmiCategory.normal;
        if (value < 30.0) return BmiCategory.overweight;
        return BmiCategory.obesitas;

      case BmiStandard.asiaPasifik:
        if (value < 23.0) return BmiCategory.normal;
        if (value < 25.0) return BmiCategory.overweight;
        if (value < 30.0) return BmiCategory.obesitasI;
        return BmiCategory.obesitasII;
    }
  }

  /// Hitung IMT sekaligus kategorinya.
  static BmiResult evaluate({
    required double weightKg,
    required double heightCm,
    required BmiStandard standard,
  }) {
    final bmi = calculate(weightKg: weightKg, heightCm: heightCm);
    return BmiResult(
      bmi: bmi,
      category: classify(bmi, standard),
      standard: standard,
    );
  }
}
