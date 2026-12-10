import 'formatters.dart';

class Validators {
  Validators._();

  static String? requiredText(String? v, String message) =>
      (v == null || v.trim().isEmpty) ? message : null;

  static String? range(
    String? v, {
    required double min,
    required double max,
    required String label,
    String unit = '',
  }) {
    final n = Fmt.parseDecimal(v);
    if (n == null) return '$label wajib diisi';
    if (n < min || n > max) {
      return '$label harus ${Fmt.kg(min, digits: 0)}–${Fmt.kg(max, digits: 0)} $unit'
          .trim();
    }
    return null;
  }
}
