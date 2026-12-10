import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/nav_provider.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_logo.dart';
import '../../../widgets/bmi_summary_card.dart';
import '../../../widgets/metric_tile.dart';
import '../../../widgets/notice_box.dart';
import '../../trend/viewmodel/trend_viewmodel.dart';
import '../viewmodel/bmi_viewmodel.dart';
import 'bmi_result_page.dart';
import 'log_weight_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bmi = context.watch<BmiViewModel>();
    final trend = context.watch<TrendViewModel>();
    if (!bmi.hasProfile) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            AppLogo(size: 32),
            SizedBox(width: 10),
            BrandTitle(fontSize: 22),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _FadeSlideIn(
            duration: const Duration(milliseconds: 500),
            child: Text(
              'Halo, ${bmi.name}',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const _FadeSlideIn(
            duration: Duration(milliseconds: 600),
            child: Text(
              'Pantau berat badanmu dengan tenang dan bertahap.',
              style: AppText.body,
            ),
          ),
          const SizedBox(height: 16),
          _FadeSlideIn(
            duration: const Duration(milliseconds: 650),
            offset: 22,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: MetricTile(
                      label: 'Tinggi',
                      value: '${Fmt.compact(bmi.heightCm)} cm',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MetricTile(
                      label: 'Berat terakhir',
                      value: '${Fmt.kg(bmi.currentWeight)} kg',
                      caption: bmi.currentDate == null
                          ? null
                          : Fmt.date(bmi.currentDate!),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _FadeSlideIn(
            duration: const Duration(milliseconds: 750),
            offset: 26,
            child: BmiSummaryCard(
              bmi: bmi,
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const BmiResultPage())),
            ),
          ),
          const SizedBox(height: 12),
          _FadeSlideIn(
            duration: const Duration(milliseconds: 850),
            offset: 28,
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ringkasan tren', style: AppText.heading),
                  const SizedBox(height: 8),
                  Text(
                    'Tren mingguan: ${trend.rateLabel}',
                    style: AppText.body,
                  ),
                  const SizedBox(height: 4),
                  Text(trend.targetSummary, style: AppText.body),
                ],
              ),
            ),
          ),
          for (final w in trend.warnings) ...[
            const SizedBox(height: 12),
            NoticeBox(message: w.message, warning: true),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const LogWeightPage())),
            icon: const Icon(Icons.add),
            label: const Text('Catat Berat'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.read<NavProvider>().setIndex(2),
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

class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({
    required this.child,
    required this.duration,
    this.offset = 16,
  });

  final Widget child;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, offset * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
