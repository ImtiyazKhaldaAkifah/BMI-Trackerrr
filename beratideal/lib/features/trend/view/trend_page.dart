import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/weight_entry.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/info_row.dart';
import '../../../widgets/notice_box.dart';
import '../../bmi/viewmodel/bmi_viewmodel.dart';
import '../../bmi/view/log_weight_page.dart';
import '../viewmodel/trend_viewmodel.dart';

class TrendPage extends StatelessWidget {
  const TrendPage({super.key});

  Future<void> _editEntry(BuildContext context, WeightEntry entry) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LogWeightPage(entry: entry)),
    );
  }

  Future<void> _deleteEntry(BuildContext context, WeightEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Catatan tanggal ${Fmt.date(entry.date)} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<BmiViewModel>().deleteEntry(entry.id);
    } on PostgrestException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus catatan: ${error.message}')),
      );
    }
  }

  Future<void> _editTarget(BuildContext context, TrendViewModel vm) async {
    final result = await showDialog<_TargetResult>(
      context: context,
      builder: (_) => _TargetDialog(current: vm.targetKg),
    );
    if (result == null) return;
    await vm.setTarget(result.value);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TrendViewModel>();
    final chart = vm.buildChart();
    final history = vm.entries.reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tren Berat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE8F4FC), Color(0xFFF7FBFE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFBFD6E7)),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_graph, color: AppColors.primary, size: 24),
                    SizedBox(width: 10),
                    Text(
                      'Cara memakai Tren',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  '1. Catat berat pada waktu yang sama, idealnya pagi sebelum makan.\n'
                  '2. Tambahkan minimal 2 catatan agar grafik dapat membentuk tren.\n'
                  '3. Titik biru adalah berat aktual, garis hijau adalah tren, '
                  'dan garis oranye adalah target.',
                  style: AppText.body,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LogWeightPage()),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Catat berat sekarang'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Grafik berat', style: AppText.heading),
                const SizedBox(height: 12),
                if (chart == null)
                  const SizedBox(
                    height: 120,
                    child: Center(
                      child: Text(
                        'Belum ada data. Catat berat pertamamu.',
                        style: AppText.body,
                      ),
                    ),
                  )
                else
                  SizedBox(height: 230, child: _WeightChart(data: chart)),
                if (chart != null && !vm.hasEnoughData) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Catat berat minimal 2 kali agar garis tren terbentuk.',
                    style: AppText.body,
                  ),
                ],
                const SizedBox(height: 12),
                const Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    _LegendDot(color: AppColors.primary, label: 'Berat aktual'),
                    _LegendDot(color: AppColors.trend, label: 'Tren halus'),
                    _LegendDot(color: AppColors.target, label: 'Target'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Riwayat pemantauan berat',
                      style: AppText.heading,
                    ),
                    Text('${history.length} catatan', style: AppText.body),
                  ],
                ),
                const SizedBox(height: 8),
                if (history.isEmpty)
                  const Text(
                    'Belum ada catatan. Catat berat dari Beranda untuk melihat riwayat di sini.',
                    style: AppText.body,
                  )
                else
                  for (var i = 0; i < history.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(
                        Icons.monitor_weight_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        Fmt.date(history[i].date),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: history[i].note == null
                          ? null
                          : Text(
                              history[i].note!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                      onTap: () => _editEntry(context, history[i]),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${Fmt.kg(history[i].weightKg)} kg',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          IconButton(
                            tooltip: 'Hapus catatan',
                            onPressed: () => _deleteEntry(context, history[i]),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ringkasan', style: AppText.heading),
                const SizedBox(height: 4),
                InfoRow(
                  label: 'Tren mingguan:',
                  value: vm.rateLabel,
                  labelWidth: 120,
                ),
                InfoRow(
                  label: 'Target:',
                  value: vm.targetText,
                  labelWidth: 120,
                ),
                InfoRow(
                  label: 'Estimasi:',
                  value: vm.estimateText,
                  labelWidth: 120,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _editTarget(context, vm),
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(
                    vm.targetKg == null ? 'Atur target' : 'Ubah target',
                  ),
                ),
              ],
            ),
          ),
          for (final w in vm.warnings) ...[
            const SizedBox(height: 12),
            NoticeBox(message: w.message, warning: true),
          ],
          const SizedBox(height: 16),
          const DisclaimerBox(),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.data});
  final TrendChartData data;

  static const TextStyle _axis = TextStyle(
    fontSize: 12,
    color: AppColors.textMuted,
  );

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: data.maxX,
        minY: data.minY,
        maxY: data.maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: data.yInterval,
          getDrawingHorizontalLine: (v) =>
              const FlLine(color: AppColors.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              interval: data.yInterval,
              getTitlesWidget: (value, meta) =>
                  Text(value.toStringAsFixed(0), style: _axis),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: data.xInterval,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  Fmt.shortDate(data.start.add(Duration(days: value.round()))),
                  style: _axis,
                ),
              ),
            ),
          ),
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            if (data.target != null)
              HorizontalLine(
                y: data.target!,
                color: AppColors.target,
                strokeWidth: 2,
                dashArray: [6, 4],
              ),
          ],
        ),
        lineBarsData: [
          // Tren halus (EMA)
          LineChartBarData(
            spots: data.smooth.map((p) => FlSpot(p.x, p.y)).toList(),
            isCurved: true,
            preventCurveOverShooting: true,
            color: AppColors.trend,
            barWidth: 3,
            dotData: const FlDotData(show: false),
          ),
          // Berat aktual
          LineChartBarData(
            spots: data.actual.map((p) => FlSpot(p.x, p.y)).toList(),
            isCurved: false,
            color: AppColors.primary,
            barWidth: 2,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}

class _TargetResult {
  final double? value;
  const _TargetResult(this.value);
}

class _TargetDialog extends StatefulWidget {
  const _TargetDialog({required this.current});
  final double? current;

  @override
  State<_TargetDialog> createState() => _TargetDialogState();
}

class _TargetDialogState extends State<_TargetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ctl = TextEditingController(
    text: widget.current == null ? '' : Fmt.kg(widget.current!),
  );

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Target berat'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _ctl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: Fmt.decimalInput,
          decoration: const InputDecoration(
            labelText: 'Target',
            suffixText: 'kg',
          ),
          validator: (v) => Validators.range(
            v,
            min: 20,
            max: 300,
            label: 'Target',
            unit: 'kg',
          ),
        ),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            onPressed: () => Navigator.pop(context, const _TargetResult(null)),
            child: const Text('Hapus target'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(80, 40)),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(context, _TargetResult(Fmt.parseDecimal(_ctl.text)));
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
