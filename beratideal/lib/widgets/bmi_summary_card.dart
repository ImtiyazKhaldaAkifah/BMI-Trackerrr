import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../data/services/ideal_weight_calculator.dart';
import '../features/bmi/viewmodel/bmi_viewmodel.dart';
import 'app_card.dart';
import 'bmi_badge.dart';
import 'info_row.dart';

/// Kartu IMT: angka, kategori, standar aktif, rentang normal, dan selisih.
class BmiSummaryCard extends StatelessWidget {
  const BmiSummaryCard({super.key, required this.bmi, this.onTap});

  final BmiViewModel bmi;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final result = bmi.result;
    final range = bmi.normalRange;
    final diff = bmi.difference;
    final diffText = diff.type == WeightDifferenceType.within
        ? 'berat badan berada dalam rentang normal'
        : diff.label;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Indeks Massa Tubuh (IMT)', style: AppText.heading),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: result.bmi),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, bmi, _) => Text(
                  bmi.toStringAsFixed(1).replaceAll('.', ','),
                  style: TextStyle(
                    fontSize: 46,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: BmiBadge.foreground(result.category),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              BmiBadge(result.category),
            ],
          ),
          const SizedBox(height: 8),
          InfoRow(label: 'Standar aktif:', value: bmi.standard.label),
          InfoRow(
            label: 'Rentang normal:',
            value: '${Fmt.kg(range.minKg)} – ${Fmt.kg(range.maxKg)} kg',
          ),
          InfoRow(label: 'Selisih:', value: diffText),
        ],
      ),
    );
  }
}
