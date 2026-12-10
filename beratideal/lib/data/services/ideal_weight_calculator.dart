import '../../core/constants/bmi_standard.dart';

/// Rentang berat badan normal (kg).
class WeightRange {
  final double minKg;
  final double maxKg;

  const WeightRange({required this.minKg, required this.maxKg});

  String get label =>
      '${IdealWeightCalculator.formatKg(minKg)} – ${IdealWeightCalculator.formatKg(maxKg)} kg';
}

enum WeightDifferenceType { below, within, above }

/// Selisih berat terhadap rentang normal.
class WeightDifference {
  final WeightDifferenceType type;

  /// Selisih absolut dalam kg (0 jika dalam rentang normal).
  final double kg;

  const WeightDifference({required this.type, required this.kg});

  /// Contoh: "kurang 3,2 kg", "lebih 5,0 kg", atau "dalam rentang normal".
  String get label {
    switch (type) {
      case WeightDifferenceType.below:
        return 'kurang ${IdealWeightCalculator.formatKg(kg)} kg';
      case WeightDifferenceType.above:
        return 'lebih ${IdealWeightCalculator.formatKg(kg)} kg';
      case WeightDifferenceType.within:
        return 'dalam rentang normal';
    }
  }
}

class IdealWeightCalculator {
  IdealWeightCalculator._();

  /// Batas bawah = 18.5 * (tinggi_m^2)
  static double lowerBound(double heightCm) {
    final h = heightCm / 100;
    return 18.5 * h * h;
  }

  /// Batas atas = batas_atas_normal * (tinggi_m^2)
  /// (24.9 untuk Kemenkes, 22.9 untuk Asia-Pasifik)
  static double upperBound(double heightCm, BmiStandard standard) {
    final h = heightCm / 100;
    return standard.normalUpperBmi * h * h;
  }

  static WeightRange normalRange({
    required double heightCm,
    required BmiStandard standard,
  }) {
    return WeightRange(
      minKg: lowerBound(heightCm),
      maxKg: upperBound(heightCm, standard),
    );
  }

  /// Selisih berat terhadap rentang normal.
  /// - Di bawah batas bawah  -> "kurang X kg"
  /// - Di atas batas atas    -> "lebih Y kg"
  static WeightDifference difference({
    required double weightKg,
    required double heightCm,
    required BmiStandard standard,
  }) {
    final range = normalRange(heightCm: heightCm, standard: standard);

    if (weightKg < range.minKg) {
      return WeightDifference(
        type: WeightDifferenceType.below,
        kg: range.minKg - weightKg,
      );
    }
    if (weightKg > range.maxKg) {
      return WeightDifference(
        type: WeightDifferenceType.above,
        kg: weightKg - range.maxKg,
      );
    }
    return const WeightDifference(type: WeightDifferenceType.within, kg: 0);
  }

  /// Format kg 1 desimal dengan koma (gaya Indonesia).
  static String formatKg(double value) =>
      value.toStringAsFixed(1).replaceAll('.', ',');
}
