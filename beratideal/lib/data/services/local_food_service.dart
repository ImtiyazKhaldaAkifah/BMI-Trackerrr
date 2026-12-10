import 'bmi_calculator.dart';

enum NutritionGoal { gain, maintain, lose }

class FoodTip {
  final String name;
  final String description;
  const FoodTip(this.name, this.description);
}

class _Food {
  final String name;
  final String gain;
  final String maintain;
  final String lose;
  const _Food(this.name, this.gain, this.maintain, this.lose);

  FoodTip tip(NutritionGoal g) {
    switch (g) {
      case NutritionGoal.gain:
        return FoodTip(name, gain);
      case NutritionGoal.maintain:
        return FoodTip(name, maintain);
      case NutritionGoal.lose:
        return FoodTip(name, lose);
    }
  }
}

class LocalFoodService {
  LocalFoodService._();

  static NutritionGoal goalFor(BmiCategory category) {
    switch (category) {
      case BmiCategory.kurus:
        return NutritionGoal.gain;
      case BmiCategory.normal:
        return NutritionGoal.maintain;
      case BmiCategory.overweight:
      case BmiCategory.obesitas:
      case BmiCategory.obesitasI:
      case BmiCategory.obesitasII:
        return NutritionGoal.lose;
    }
  }

  static const List<_Food> _foods = [
    _Food(
      'Nasi',
      'Tambah porsi sedikit demi sedikit di tiap makan utama.',
      'Porsi sedang sesuai rasa kenyang.',
      'Kurangi porsi sedikit dan imbangi dengan lebih banyak sayur.',
    ),
    _Food(
      'Tempe',
      'Protein nabati; olah ditumis atau digoreng secukupnya untuk tambah energi.',
      'Sumber protein nabati yang bagus untuk rutin.',
      'Pilih dikukus, dipanggang, atau ditumis dengan sedikit minyak.',
    ),
    _Food(
      'Tahu',
      'Tambahkan sebagai lauk ekstra di sela makan utama.',
      'Variasikan dengan tempe agar tidak bosan.',
      'Pilih tahu rebus atau kukus, kurangi yang digoreng.',
    ),
    _Food(
      'Telur',
      '1–2 butir per hari bisa jadi tambahan protein dan energi.',
      '1 butir per hari umumnya cukup.',
      'Pilih direbus atau didadar tipis dengan sedikit minyak.',
    ),
    _Food(
      'Ikan',
      'Pilih ikan berlemak seperti kembung atau tongkol.',
      'Sering sebagai pengganti lauk berlemak.',
      'Pilih dipepes, dibakar, atau direbus (pindang).',
    ),
    _Food(
      'Ayam',
      'Tambahkan potongan ayam sebagai lauk protein.',
      'Variasikan cara masak dan lauk lainnya.',
      'Pilih bagian dada tanpa kulit, direbus atau dipanggang.',
    ),
    _Food(
      'Sayur warung',
      'Tetap sertakan sayur agar asupan gizi seimbang.',
      'Usahakan ada sayur di tiap waktu makan.',
      'Perbanyak sayur; usahakan separuh piring berisi sayur.',
    ),
    _Food(
      'Pisang',
      'Camilan padat energi, 1–2 buah di antara waktu makan.',
      '1 buah sebagai camilan sehat.',
      'Cukup 1 buah sebagai pengganti camilan manis atau gorengan.',
    ),
  ];

  static List<FoodTip> tipsFor(NutritionGoal goal) =>
      _foods.map((f) => f.tip(goal)).toList();
}
