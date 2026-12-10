import 'package:flutter/foundation.dart';

import '../../../core/constants/bmi_standard.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/models/weight_entry.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/weight_repository.dart';
import '../../../data/services/bmi_calculator.dart';
import '../../../data/services/ideal_weight_calculator.dart';

/// Sumber data utama: profil, riwayat berat, dan standar IMT aktif.
class BmiViewModel extends ChangeNotifier {
  BmiViewModel({
    required ProfileRepository profileRepo,
    required WeightRepository weightRepo,
    required SettingsRepository settingsRepo,
  })  : _profileRepo = profileRepo,
        _weightRepo = weightRepo,
        _settingsRepo = settingsRepo {
    _load();
  }

  final ProfileRepository _profileRepo;
  final WeightRepository _weightRepo;
  final SettingsRepository _settingsRepo;

  UserProfile? _profile;
  List<WeightEntry> _entries = [];
  BmiStandard _standard = BmiStandard.kemenkes;

  void _load() {
    _profile = _profileRepo.get();
    _entries = _weightRepo.getAll();
    _standard = _settingsRepo.standard;
  }

  // ---- state ----
  UserProfile? get profile => _profile;
  bool get hasProfile => _profile != null;
  List<WeightEntry> get entries => List.unmodifiable(_entries);
  BmiStandard get standard => _standard;
  String get name => _profile?.name ?? '';
  double get heightCm => _profile?.heightCm ?? 0;

  double get currentWeight => _entries.isNotEmpty
      ? _entries.last.weightKg
      : (_profile?.initialWeightKg ?? 0);

  DateTime? get currentDate =>
      _entries.isNotEmpty ? _entries.last.date : _profile?.createdAt;

  // ---- hasil perhitungan ----
  BmiResult get result => resultFor(_standard);

  BmiResult resultFor(BmiStandard s) => BmiCalculator.evaluate(
        weightKg: currentWeight,
        heightCm: heightCm,
        standard: s,
      );

  WeightRange get normalRange =>
      IdealWeightCalculator.normalRange(heightCm: heightCm, standard: _standard);

  WeightDifference get difference => IdealWeightCalculator.difference(
        weightKg: currentWeight,
        heightCm: heightCm,
        standard: _standard,
      );

  // ---- aksi ----
  Future<void> completeOnboarding({
    required String name,
    required String gender,
    required int age,
    required double heightCm,
    required double weightKg,
    required BmiStandard standard,
  }) async {
    final now = DateTime.now();
    await _profileRepo.save(UserProfile(
      name: name.trim(),
      gender: gender,
      age: age,
      heightCm: heightCm,
      initialWeightKg: weightKg,
      createdAt: now,
    ));
    await _settingsRepo.setStandard(standard);
    await _weightRepo.addOrReplace(WeightEntry.create(date: now, weightKg: weightKg));
    _load();
    notifyListeners();
  }

  Future<void> addEntry({
    required DateTime date,
    required double weightKg,
    double? heightCm,
    BmiStandard? standard,
    String? note,
  }) async {
    final p = _profile;
    if (p == null) return;
    if (heightCm != null && (heightCm - p.heightCm).abs() > 0.001) {
      await _profileRepo.save(p.copyWith(heightCm: heightCm));
    }
    if (standard != null && standard != _standard) {
      await _settingsRepo.setStandard(standard);
    }
    await _weightRepo.addOrReplace(
      WeightEntry.create(date: date, weightKg: weightKg, note: note),
    );
    _load();
    notifyListeners();
  }

  Future<void> setStandard(BmiStandard s) async {
    await _settingsRepo.setStandard(s);
    _standard = s;
    notifyListeners();
  }

  Future<void> resetAll() async {
    await _profileRepo.clear();
    await _weightRepo.clear();
    await _settingsRepo.clear();
    _load();
    notifyListeners();
  }
}
