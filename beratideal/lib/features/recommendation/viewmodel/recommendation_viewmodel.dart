import 'package:flutter/material.dart';

import '../../../data/services/bmi_calculator.dart';
import '../../../data/services/local_food_service.dart';
import '../../bmi/viewmodel/bmi_viewmodel.dart';

class RecommendationViewModel extends ChangeNotifier {
  RecommendationViewModel(this._bmi) {
    _bmi.addListener(notifyListeners);
  }

  final BmiViewModel _bmi;

  @override
  void dispose() {
    _bmi.removeListener(notifyListeners);
    super.dispose();
  }

  BmiCategory? get category => _bmi.hasProfile ? _bmi.result.category : null;

  NutritionGoal get goal {
    final c = category;
    return c == null ? NutritionGoal.maintain : LocalFoodService.goalFor(c);
  }

  bool get isObese {
    final c = category;
    return c == BmiCategory.obesitas ||
        c == BmiCategory.obesitasI ||
        c == BmiCategory.obesitasII;
  }

  IconData get icon {
    switch (goal) {
      case NutritionGoal.gain:
        return Icons.arrow_upward;
      case NutritionGoal.maintain:
        return Icons.arrow_forward;
      case NutritionGoal.lose:
        return Icons.arrow_downward;
    }
  }

  String get title {
    switch (goal) {
      case NutritionGoal.gain:
        return 'Naikkan berat badan bertahap';
      case NutritionGoal.maintain:
        return 'Pertahankan berat badan';
      case NutritionGoal.lose:
        return 'Turunkan berat badan bertahap';
    }
  }

  String get message {
    switch (goal) {
      case NutritionGoal.gain:
        return 'Berat badanmu berada di bawah rentang normal. Tambah asupan '
            'energi dan protein secara bertahap, makan teratur, dan tetap aktif. '
            'Targetkan kenaikan sekitar 0,25–0,5 kg per minggu.';
      case NutritionGoal.maintain:
        return 'Berat badanmu sudah berada dalam rentang normal. '
            'Pertahankan pola makan seimbang dan aktivitas rutin.';
      case NutritionGoal.lose:
        const base =
            'Berat badanmu berada di atas rentang normal. Kurangi porsi '
            'dan makanan berminyak atau manis secara bertahap, perbanyak sayur, '
            'dan tingkatkan aktivitas fisik. Targetkan penurunan sekitar '
            '0,25–0,5 kg per minggu.';
        return isObese
            ? '$base Disarankan berkonsultasi dengan tenaga kesehatan untuk rencana yang sesuai.'
            : base;
    }
  }

  List<FoodTip> get tips => LocalFoodService.tipsFor(goal);

  String get activityTitle {
    switch (goal) {
      case NutritionGoal.gain:
        return 'Aktivitas seimbang';
      case NutritionGoal.maintain:
        return 'Rutin bergerak';
      case NutritionGoal.lose:
        return 'Gerakan untuk turunkan berat';
    }
  }

  String get activityText {
    switch (goal) {
      case NutritionGoal.gain:
        return 'Mulai jalan kaki 20–30 menit/hari, 5 hari/minggu. '
            'Tambahkan latihan kekuatan sederhana 2–3 hari/minggu '
            'agar kenaikan berat lebih banyak berupa otot.';
      case NutritionGoal.maintain:
        return 'Targetkan aktivitas sedang minimal 150 menit/minggu, '
            'misalnya jalan cepat 30 menit sebanyak 5 hari/minggu. '
            'Kurangi duduk terlalu lama dengan bergerak tiap 1 jam.';
      case NutritionGoal.lose:
        return 'Mulai jalan cepat 30 menit/hari, 5 hari/minggu. '
            'Jika mulai, lakukan 10–15 menit lalu tingkatkan bertahap. '
            'Tambahkan latihan kekuatan 2 hari/minggu.';
    }
  }

  String get mealTitle {
    switch (goal) {
      case NutritionGoal.gain:
        return 'Makan untuk menaikkan energi';
      case NutritionGoal.maintain:
        return 'Pola makan seimbang';
      case NutritionGoal.lose:
        return 'Piring makan yang lebih ringan';
    }
  }

  String get mealText {
    switch (goal) {
      case NutritionGoal.gain:
        return 'Makan 3 kali utama dan 1–2 camilan bergizi. '
            'Isi piring dengan karbohidrat, protein, sayur, dan lemak sehat '
            'tanpa menambah gorengan berlebihan.';
      case NutritionGoal.maintain:
        return 'Gunakan piring seimbang: 1/2 sayur/buah, 1/4 protein, '
            'dan 1/4 karbohidrat. Makan teratur dan minum air cukup '
            'sesuai kebutuhan tubuh.';
      case NutritionGoal.lose:
        return 'Usahakan 1/2 piring berisi sayur, 1/4 protein, '
            'dan 1/4 karbohidrat. Kurangi minuman manis, gorengan, '
            'dan camilan malam, tetapi tetap makan cukup.';
    }
  }

  String get habitTitle => 'Target mingguan';

  String get habitText {
    switch (goal) {
      case NutritionGoal.gain:
        return 'Targetkan kenaikan sekitar 0,25–0,5 kg/minggu. '
            'Catat berat 1 kali/minggu pada hari dan waktu yang sama.';
      case NutritionGoal.maintain:
        return 'Pertahankan berat dalam rentang normal dan catat '
            'minimal 1 kali/minggu. Evaluasi pola makan serta '
            'aktivitas jika berat berubah terus.';
      case NutritionGoal.lose:
        return 'Targetkan penurunan sekitar 0,25–0,5 kg/minggu. '
            'Catat berat 1 kali/minggu dan evaluasi pola makan '
            'serta aktivitas, bukan hanya angka harian.';
    }
  }
}
