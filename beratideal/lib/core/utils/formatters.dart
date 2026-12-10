import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  /// 64.0 -> "64,0"
  static String kg(double v, {int digits = 1}) =>
      v.toStringAsFixed(digits).replaceAll('.', ',');

  /// Tanpa desimal jika bilangan bulat (mis. tinggi 165).
  static String compact(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : kg(v);

  static String date(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);
  static String shortDate(DateTime d) => DateFormat('d/M', 'id_ID').format(d);
  static String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Menerima "63,5" maupun "63.5".
  static double? parseDecimal(String? text) {
    if (text == null) return null;
    return double.tryParse(text.trim().replaceAll(',', '.'));
  }

  static final List<TextInputFormatter> decimalInput = [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
  ];
  static final List<TextInputFormatter> digitsInput = [
    FilteringTextInputFormatter.digitsOnly,
  ];
}
