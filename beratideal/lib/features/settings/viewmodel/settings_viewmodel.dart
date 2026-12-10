import 'package:flutter/material.dart';

import '../../../core/constants/bmi_standard.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../bmi/viewmodel/bmi_viewmodel.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required BmiViewModel bmi,
    required SettingsRepository settings,
  }) : _bmi = bmi,
       _settings = settings {
    _readPrefs();
    _bmi.addListener(_onBmiChanged);
  }

  final BmiViewModel _bmi;
  final SettingsRepository _settings;

  bool _reminderOn = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 19, minute: 0);

  void _readPrefs() {
    _reminderOn = _settings.reminderOn;
    _reminderTime = TimeOfDay(
      hour: _settings.reminderHour,
      minute: _settings.reminderMinute,
    );
  }

  void _onBmiChanged() {
    _readPrefs();
    notifyListeners();
  }

  @override
  void dispose() {
    _bmi.removeListener(_onBmiChanged);
    super.dispose();
  }

  BmiStandard get standard => _bmi.standard;
  Future<void> setStandard(BmiStandard s) => _bmi.setStandard(s);

  bool get reminderOn => _reminderOn;
  TimeOfDay get reminderTime => _reminderTime;

  String get reminderLabel {
    final h = _reminderTime.hour.toString().padLeft(2, '0');
    final m = _reminderTime.minute.toString().padLeft(2, '0');
    return 'Waktu: $h:$m • disimpan sebagai preferensi';
  }

  bool get hasEntries => _bmi.entries.isNotEmpty;

  Future<void> setReminderOn(bool v) async {
    await _settings.setReminderOn(v);
    _reminderOn = v;
    notifyListeners();
  }

  Future<void> setReminderTime(TimeOfDay t) async {
    await _settings.setReminderTime(t.hour, t.minute);
    _reminderTime = t;
    notifyListeners();
  }

  /// CSV: tanggal,berat_kg,catatan
  String buildCsv() {
    final b = StringBuffer('tanggal,berat_kg,catatan\n');
    for (final e in _bmi.entries) {
      final note = (e.note ?? '').replaceAll('"', '""');
      b.writeln(
        '${Fmt.isoDate(e.date)},${e.weightKg.toStringAsFixed(1)},"$note"',
      );
    }
    return b.toString();
  }

  Future<void> resetAll() => _bmi.resetAll();
}
