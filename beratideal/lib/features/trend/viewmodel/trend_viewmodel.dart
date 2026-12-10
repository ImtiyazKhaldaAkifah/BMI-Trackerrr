import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/weight_entry.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/services/safety_validator.dart';
import '../../../data/services/trend_smoother.dart';
import '../../bmi/viewmodel/bmi_viewmodel.dart';

class ChartPoint {
  final double x;
  final double y;
  const ChartPoint(this.x, this.y);
}

class TrendChartData {
  final List<ChartPoint> actual;
  final List<ChartPoint> smooth;
  final DateTime start;
  final double maxX;
  final double xInterval;
  final double minY;
  final double maxY;
  final double yInterval;
  final double? target;

  const TrendChartData({
    required this.actual,
    required this.smooth,
    required this.start,
    required this.maxX,
    required this.xInterval,
    required this.minY,
    required this.maxY,
    required this.yInterval,
    required this.target,
  });
}

class TrendViewModel extends ChangeNotifier {
  TrendViewModel({
    required BmiViewModel bmi,
    required SettingsRepository settings,
  }) : _bmi = bmi,
       _settings = settings,
       _target = settings.targetKg {
    _bmi.addListener(_onBmiChanged);
  }

  final BmiViewModel _bmi;
  final SettingsRepository _settings;
  double? _target;

  void _onBmiChanged() {
    _target = _settings.targetKg;
    notifyListeners();
  }

  @override
  void dispose() {
    _bmi.removeListener(_onBmiChanged);
    super.dispose();
  }

  // ---- target ----
  double? get targetKg => _target;

  Future<void> setTarget(double? value) async {
    await _settings.setTargetKg(value);
    _target = value;
    notifyListeners();
  }

  // ---- data ----
  List<WeightEntry> get entries => _bmi.entries;

  List<DateTime> get _dates => _bmi.entries.map((e) => e.date).toList();
  List<double> get _weights => _bmi.entries.map((e) => e.weightKg).toList();
  List<double> get smoothed => TrendSmoother.ema(_weights);

  bool get hasEnoughData => _bmi.entries.length >= 2;

  /// Laju tren (dari EMA), kg/minggu.
  double? get weeklyRate =>
      TrendSmoother.weeklyRate(dates: _dates, values: smoothed);

  /// Laju perubahan berat aktual, dipakai untuk peringatan keamanan.
  double? get actualWeeklyChange =>
      TrendSmoother.weeklyRate(dates: _dates, values: _weights);

  String get rateLabel {
    final r = weeklyRate;
    if (r == null) return 'Belum cukup data';
    if (r.abs() < 0.05) return 'Stabil';
    return '${r < 0 ? 'Turun' : 'Naik'} ${Fmt.kg(r.abs(), digits: 2)} kg/minggu';
  }

  // ---- target & estimasi ----
  TargetEstimate? get estimate {
    final t = _target;
    if (t == null || !_bmi.hasProfile) return null;
    return TrendSmoother.estimateWeeks(current: _bmi.currentWeight, target: t);
  }

  String get targetText =>
      _target == null ? 'Belum diatur' : '${Fmt.kg(_target!)} kg';

  String get estimateText {
    if (_target == null) return 'Atur target untuk melihat estimasi';
    final e = estimate;
    if (e == null) return 'Target tercapai';
    return '${e.label} (${AppTexts.safeRate})';
  }

  /// Ringkasan satu baris untuk Beranda.
  String get targetSummary {
    if (_target == null) return 'Target: belum diatur';
    final e = estimate;
    if (e == null) return 'Target: ${Fmt.kg(_target!)} kg • tercapai';
    return 'Target: ${Fmt.kg(_target!)} kg • ${e.label} (${AppTexts.safeRate})';
  }

  // ---- peringatan ----
  List<SafetyWarning> get warnings {
    if (!_bmi.hasProfile) return const [];
    final list = SafetyValidator.evaluate(
      bmi: _bmi.result.bmi,
      heightCm: _bmi.heightCm,
      standard: _bmi.standard,
      weeklyChangeKg: actualWeeklyChange,
      targetKg: _target,
    );
    final e = estimate;
    if (e != null && e.maxWeeks <= 2) {
      list.add(
        const SafetyWarning(
          'Estimasi waktu menuju targetmu kurang dari 2 minggu. Selisih sekecil '
          'ini bisa dipengaruhi fluktuasi cairan tubuh, jadi pantau tren '
          'beberapa minggu sebelum menyimpulkan.',
          severity: SafetySeverity.info,
        ),
      );
    }
    return list;
  }

  // ---- grafik ----
  TrendChartData? buildChart() {
    final all = _bmi.entries;
    if (all.isEmpty) return null;
    final sm = smoothed;
    final startIdx = all.length > 60 ? all.length - 60 : 0;
    final start = all[startIdx].date;

    final actual = <ChartPoint>[];
    final smooth = <ChartPoint>[];
    for (var i = startIdx; i < all.length; i++) {
      final x = all[i].date.difference(start).inHours / 24.0;
      actual.add(ChartPoint(x, all[i].weightKg));
      smooth.add(ChartPoint(x, sm[i]));
    }

    var maxX = actual.last.x;
    if (maxX < 1) maxX = 1;
    var xInt = (maxX / 3).ceilToDouble();
    if (xInt < 1) xInt = 1;

    final ys = <double>[
      ...actual.map((p) => p.y),
      ...smooth.map((p) => p.y),
      if (_target != null) _target!,
    ];
    final lo = ys.reduce((a, b) => a < b ? a : b);
    final hi = ys.reduce((a, b) => a > b ? a : b);
    final minY = (lo - 0.5).floorToDouble();
    var maxY = (hi + 0.5).ceilToDouble();
    var yInt = ((maxY - minY) / 4).ceilToDouble();
    if (yInt < 1) yInt = 1;
    maxY = minY + yInt * 4;

    return TrendChartData(
      actual: actual,
      smooth: smooth,
      start: start,
      maxX: maxX,
      xInterval: xInt,
      minY: minY,
      maxY: maxY,
      yInterval: yInt,
      target: _target,
    );
  }
}
