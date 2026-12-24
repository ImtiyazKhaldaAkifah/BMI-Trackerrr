import 'package:hive/hive.dart';

import '../models/weight_entry.dart';

class WeightRepository {
  WeightRepository(this._box);

  final Box<WeightEntry> _box;

  /// Semua catatan, diurutkan dari tanggal terlama ke terbaru.
  List<WeightEntry> getAll() {
    final list = _box.values.toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  /// Satu catatan per tanggal: catatan lama di tanggal yang sama diganti.
  Future<void> addOrReplace(WeightEntry entry) async {
    final duplicates = _box.values
        .where((e) => _sameDay(e.date, entry.date))
        .toList();
    for (final d in duplicates) {
      await _box.delete(d.key);
    }
    await _box.put(entry.id, entry);
  }

  Future<void> delete(String id) => _box.delete(id);

  Future<void> replaceAll(Iterable<WeightEntry> entries) async {
    await _box.clear();
    for (final entry in entries) {
      await _box.put(entry.id, entry);
    }
  }

  Future<void> clear() async {
    await _box.clear();
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
