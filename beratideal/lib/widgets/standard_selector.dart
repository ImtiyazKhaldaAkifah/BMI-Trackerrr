import 'package:flutter/material.dart';

import '../core/constants/bmi_standard.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';

/// Pilihan standar IMT (Kemenkes / Asia-Pasifik) berbentuk radio.
class StandardSelector extends StatelessWidget {
  const StandardSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final BmiStandard value;
  final ValueChanged<BmiStandard> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final s in BmiStandard.values) ...[
          Container(
            decoration: BoxDecoration(
              color: s == value ? AppColors.appBar : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: s == value ? AppColors.primary : AppColors.border,
                width: s == value ? 1.5 : 1,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onChanged(s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        s == value
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: s == value
                            ? AppColors.primary
                            : AppColors.textMuted,
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.label,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            'Normal 18,5–${Fmt.kg(s.normalUpperBmi)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (s != BmiStandard.values.last) const SizedBox(height: 8),
        ],
      ],
    );
  }
}
