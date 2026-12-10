import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/bmi_standard.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/nav_provider.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/bmi_summary_card.dart';
import '../../../widgets/notice_box.dart';
import '../../trend/viewmodel/trend_viewmodel.dart';
import '../viewmodel/bmi_viewmodel.dart';

class BmiResultPage extends StatelessWidget {
  const BmiResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bmi = context.watch<BmiViewModel>();
    final trend = context.watch<TrendViewModel>();
    if (!bmi.hasProfile) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil IMT')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          BmiSummaryCard(bmi: bmi),
          for (final w in trend.warnings) ...[
            const SizedBox(height: 12),
            NoticeBox(message: w.message, warning: true),
          ],
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mengapa bisa berbeda antar standar?', style: AppText.heading),
                const SizedBox(height: 8),
                Text(
                  'Kemenkes RI menganggap IMT 18,5–${Fmt.kg(BmiStandard.kemenkes.normalUpperBmi)} '
                  'normal, sedangkan standar Asia-Pasifik menurunkan batas normal '
                  'menjadi 18,5–${Fmt.kg(BmiStandard.asiaPasifik.normalUpperBmi)} karena '
                  'risiko kesehatan pada populasi Asia cenderung meningkat pada '
                  'IMT lebih rendah.',
                  style: AppText.body,
                ),
                const SizedBox(height: 12),
                const Text('Berat yang sama menurut kedua standar:', style: AppText.bodyBold),
                const SizedBox(height: 4),
                for (final s in BmiStandard.values)
                  Text(
                    '• ${s.label}: ${bmi.resultFor(s).category.label}',
                    style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.textDark),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              context.read<NavProvider>().setIndex(2);
            },
            icon: const Icon(Icons.lightbulb_outline),
            label: const Text('Lihat Rekomendasi'),
          ),
          const SizedBox(height: 16),
          const DisclaimerBox(),
        ],
      ),
    );
  }
}
