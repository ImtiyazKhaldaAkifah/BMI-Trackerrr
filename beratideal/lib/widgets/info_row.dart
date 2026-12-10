import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Baris "Label:  **nilai**".
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.labelWidth = 118,
  });

  final String label;
  final String value;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: labelWidth, child: Text(label, style: AppText.body)),
          Expanded(child: Text(value, style: AppText.bodyBold)),
        ],
      ),
    );
  }
}
