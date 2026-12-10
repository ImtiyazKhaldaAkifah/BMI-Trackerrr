import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/services/bmi_calculator.dart';

class BmiBadge extends StatelessWidget {
  const BmiBadge(this.category, {super.key});

  final BmiCategory category;

  static Color foreground(BmiCategory c) {
    switch (c) {
      case BmiCategory.normal:
        return AppColors.good;
      case BmiCategory.kurus:
        return AppColors.primary;
      case BmiCategory.overweight:
        return const Color(0xFF9A5B00);
      case BmiCategory.obesitas:
      case BmiCategory.obesitasI:
      case BmiCategory.obesitasII:
        return AppColors.danger;
    }
  }

  static Color background(BmiCategory c) {
    switch (c) {
      case BmiCategory.normal:
        return AppColors.goodBg;
      case BmiCategory.kurus:
        return AppColors.lowBg;
      case BmiCategory.overweight:
        return AppColors.warnBg;
      case BmiCategory.obesitas:
      case BmiCategory.obesitasI:
      case BmiCategory.obesitasII:
        return AppColors.dangerBg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: background(category),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: foreground(category),
        ),
      ),
    );
  }
}
