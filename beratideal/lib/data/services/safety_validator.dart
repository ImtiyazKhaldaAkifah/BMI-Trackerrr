import '../../core/constants/bmi_standard.dart';
import 'ideal_weight_calculator.dart';

enum SafetySeverity { info, warning }

class SafetyWarning {
  final String message;
  final SafetySeverity severity;
  const SafetyWarning(this.message, {this.severity = SafetySeverity.warning});
}

class SafetyValidator {
  SafetyValidator._();

  static const double maxWeeklyChangeKg = 1.0;
  static const double minBmi = 15;
  static const double maxBmi = 40;

  static List<SafetyWarning> evaluate({
    required double bmi,
    required double heightCm,
    required BmiStandard standard,
    double? weeklyChangeKg,
    double? targetKg,
  }) {
    final warnings = <SafetyWarning>[];

    if (weeklyChangeKg != null && weeklyChangeKg.abs() > maxWeeklyChangeKg) {
      warnings.add(SafetyWarning(
        'Berat badanmu berubah sekitar ${IdealWeightCalculator.formatKg(weeklyChangeKg.abs())} kg per minggu, '
        'lebih cepat dari batas aman 1 kg per minggu. Perubahan secepat ini '
        'sebaiknya dikonsultasikan dengan tenaga kesehatan.',
      ));
    }

    if (bmi < minBmi) {
      warnings.add(const SafetyWarning(
        'IMT kamu sangat rendah (di bawah 15). Sebaiknya segera '
        'konsultasikan dengan tenaga kesehatan.',
      ));
    } else if (bmi > maxBmi) {
      warnings.add(const SafetyWarning(
        'IMT kamu sangat tinggi (di atas 40). Sebaiknya segera '
        'konsultasikan dengan tenaga kesehatan.',
      ));
    }

    if (targetKg != null) {
      final range =
          IdealWeightCalculator.normalRange(heightCm: heightCm, standard: standard);
      if (targetKg < range.minKg || targetKg > range.maxKg) {
        warnings.add(SafetyWarning(
          'Targetmu (${IdealWeightCalculator.formatKg(targetKg)} kg) berada di luar rentang '
          'berat normal (${range.label}). Pertimbangkan target yang masih '
          'dalam rentang normal.',
        ));
      }
    }

    return warnings;
  }
}
