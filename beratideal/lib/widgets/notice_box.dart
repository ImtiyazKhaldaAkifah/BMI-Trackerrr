import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';

/// Kotak informasi (biru) atau peringatan (kuning).
class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, required this.message, this.warning = false});

  final String message;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warning ? AppColors.warnBg : AppColors.infoBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              warning ? Icons.warning_amber_rounded : Icons.info_outline,
              size: 16,
              color: warning ? AppColors.warnIcon : AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: warning ? AppColors.warnText : AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DisclaimerBox extends StatelessWidget {
  const DisclaimerBox({super.key});

  @override
  Widget build(BuildContext context) =>
      const NoticeBox(message: AppTexts.disclaimerShort);
}
