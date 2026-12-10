/// Nilai gender yang disimpan di UserProfile (String agar mudah di-Hive).
class Gender {
  Gender._();

  static const String male = 'L';
  static const String female = 'P';

  static const List<String> all = [male, female];

  static String label(String code) => code == male ? 'Laki-laki' : 'Perempuan';
}
