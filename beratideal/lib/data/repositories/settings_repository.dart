import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/bmi_standard.dart';

class SettingsRepository {
  SettingsRepository(this._box);

  final Box<dynamic> _box;

  BmiStandard get standard =>
      BmiStandard.fromName(_box.get(SettingsKeys.standard) as String?);
  Future<void> setStandard(BmiStandard s) =>
      _box.put(SettingsKeys.standard, s.name);

  double? get targetKg => (_box.get(SettingsKeys.targetKg) as num?)?.toDouble();
  Future<void> setTargetKg(double? v) => v == null
      ? _box.delete(SettingsKeys.targetKg)
      : _box.put(SettingsKeys.targetKg, v);

  bool get reminderOn =>
      _box.get(SettingsKeys.reminderOn, defaultValue: false) as bool;
  Future<void> setReminderOn(bool v) => _box.put(SettingsKeys.reminderOn, v);

  int get reminderHour =>
      _box.get(SettingsKeys.reminderHour, defaultValue: 19) as int;
  int get reminderMinute =>
      _box.get(SettingsKeys.reminderMinute, defaultValue: 0) as int;
  Future<void> setReminderTime(int hour, int minute) async {
    await _box.put(SettingsKeys.reminderHour, hour);
    await _box.put(SettingsKeys.reminderMinute, minute);
  }

  Future<void> clear() async {
    await _box.clear();
  }
}
