import 'package:hive/hive.dart';

part 'weight_entry.g.dart';

@HiveType(typeId: 1)
class WeightEntry extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  double weightKg;

  /// Catatan opsional, mis. "Sehabis jalan pagi".
  @HiveField(3)
  String? note;

  WeightEntry({
    required this.id,
    required this.date,
    required this.weightKg,
    this.note,
  });

  factory WeightEntry.create({
    required DateTime date,
    required double weightKg,
    String? note,
  }) {
    final trimmed = note?.trim();
    return WeightEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      date: DateTime(date.year, date.month, date.day),
      weightKg: weightKg,
      note: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    );
  }
}
