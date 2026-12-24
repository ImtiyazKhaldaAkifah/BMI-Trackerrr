class FoodProduct {
  const FoodProduct({
    required this.name,
    required this.brand,
    required this.code,
    required this.nutrients,
  });

  factory FoodProduct.fromJson(Map<String, dynamic> json) {
    final rawNutrients = json['nutriments'];
    final nutrients = rawNutrients is Map<String, dynamic>
        ? rawNutrients
        : <String, dynamic>{};
    final values = <NutrientValue>[];

    const nutrientFields = [
      ('Energi', 'energy-kcal_100g', 'kkal'),
      ('Lemak', 'fat_100g', 'g'),
      ('Lemak jenuh', 'saturated-fat_100g', 'g'),
      ('Karbohidrat', 'carbohydrates_100g', 'g'),
      ('Gula', 'sugars_100g', 'g'),
      ('Protein', 'proteins_100g', 'g'),
      ('Garam', 'salt_100g', 'g'),
    ];

    for (final (label, key, unit) in nutrientFields) {
      final value = _numberValue(nutrients[key]);
      if (value != null) {
        values.add(NutrientValue(label: label, value: value, unit: unit));
      }
    }

    final energyKj = _numberValue(nutrients['energy-kj_100g']);
    if (!values.any((nutrient) => nutrient.label == 'Energi') &&
        energyKj != null) {
      values.insert(
        0,
        NutrientValue(label: 'Energi', value: energyKj, unit: 'kJ'),
      );
    }

    return FoodProduct(
      name: (json['product_name'] as String?)?.trim() ?? '',
      brand: (json['brands'] as String?)?.trim() ?? '',
      code: (json['code'] as String?)?.trim() ?? '',
      nutrients: List.unmodifiable(values),
    );
  }

  final String name;
  final String brand;
  final String code;
  final List<NutrientValue> nutrients;

  static double? _numberValue(Object? value) {
    final number = value is num ? value.toDouble() : double.tryParse('$value');
    return number != null && number.isFinite && number >= 0 ? number : null;
  }
}

class NutrientValue {
  const NutrientValue({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final double value;
  final String unit;
}
