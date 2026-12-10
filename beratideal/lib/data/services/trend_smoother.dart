/// Estimasi lama menuju target dalam rentang minggu.
class TargetEstimate {
  final int minWeeks;
  final int maxWeeks;
  const TargetEstimate(this.minWeeks, this.maxWeeks);

  String get label => '$minWeeks–$maxWeeks minggu';
}

class TrendSmoother {
  TrendSmoother._();

  static const double defaultAlpha = 0.2;

  /// Rata-rata laju aman perubahan berat (kg/minggu): (0,25 + 0,5) / 2.
  static const double averageSafeRate = 0.375;

  /// EMA: S_t = alpha * W_t + (1 - alpha) * S_(t-1), dengan S_0 = W_0.
  static List<double> ema(List<double> weights, {double alpha = defaultAlpha}) {
    if (weights.isEmpty) return const [];
    final result = <double>[weights.first];
    for (var i = 1; i < weights.length; i++) {
      result.add(alpha * weights[i] + (1 - alpha) * result[i - 1]);
    }
    return result;
  }

  /// Laju perubahan per minggu (kg/minggu); negatif = turun.
  /// Membandingkan titik terakhir dengan titik >= 7 hari sebelumnya
  /// (atau titik pertama jika datanya belum selama itu).
  /// Mengembalikan null jika rentang data kurang dari [minDays] hari.
  static double? weeklyRate({
    required List<DateTime> dates,
    required List<double> values,
    int minDays = 3,
  }) {
    final n = values.length;
    if (n < 2 || dates.length != n) return null;
    final last = n - 1;
    var ref = 0;
    for (var i = last - 1; i >= 0; i--) {
      if (dates[last].difference(dates[i]).inDays >= 7) {
        ref = i;
        break;
      }
    }
    final days = dates[last].difference(dates[ref]).inHours / 24.0;
    if (days < minDays) return null;
    return (values[last] - values[ref]) / days * 7;
  }

  /// Estimasi = |target - berat_saat_ini| / 0,375, ditampilkan sebagai rentang.
  /// Null jika selisih praktis nol (target sudah tercapai).
  static TargetEstimate? estimateWeeks({
    required double current,
    required double target,
  }) {
    final diff = (target - current).abs();
    if (diff < 0.05) return null;
    final weeks = diff / averageSafeRate;
    var lo = weeks.floor();
    if (lo < 1) lo = 1;
    var hi = weeks.ceil();
    if (hi <= lo) hi = lo + 1;
    return TargetEstimate(lo, hi);
  }
}
