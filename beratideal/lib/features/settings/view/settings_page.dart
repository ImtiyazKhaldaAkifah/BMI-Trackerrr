import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/nav_provider.dart';
import '../../../widgets/standard_selector.dart';
import '../viewmodel/settings_viewmodel.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _downloadChannel = MethodChannel(
    'com.example.beratideal/downloads',
  );

  Future<void> _pickTime(BuildContext context, SettingsViewModel vm) async {
    final t = await showTimePicker(
      context: context,
      initialTime: vm.reminderTime,
    );
    if (t != null) await vm.setReminderTime(t);
  }

  Future<void> _exportCsv(BuildContext context, SettingsViewModel vm) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!vm.hasEntries) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Belum ada riwayat berat untuk diekspor')),
      );
      return;
    }

    final now = DateTime.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}'
        '${now.millisecond.toString().padLeft(3, '0')}';
    final fileName = 'riwayat_berat_${Fmt.isoDate(now)}_$time';

    try {
      await _downloadChannel.invokeMethod<String>('saveCsvToDownloads', {
        'name': '$fileName.csv',
        'csv': vm.buildCsv(),
      });
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('$fileName.csv tersimpan di folder Download')),
      );
    } on PlatformException catch (error) {
      if (!context.mounted) return;
      final message = error.code == 'storage_permission_denied'
          ? 'Izin penyimpanan diperlukan untuk mengekspor CSV ke Download.'
          : 'Gagal mengekspor CSV: ${error.message ?? error.code}';
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on MissingPluginException {
      if (!context.mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Fitur ekspor belum tersedia di platform ini.'),
        ),
      );
    }
  }

  void _showText(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(body, style: const TextStyle(height: 1.5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, SettingsViewModel vm) async {
    final nav = context.read<NavProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Profil, riwayat berat, dan target akan dihapus permanen dari perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      nav.setIndex(0);
      await vm.resetAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SettingsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x120F2D3D),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Standar IMT default',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                StandardSelector(value: vm.standard, onChanged: vm.setStandard),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Tile(
            icon: Icons.straighten,
            title: 'Format pengukuran',
            subtitle: 'Berat: kilogram (kg) • Tinggi: sentimeter (cm)',
            onTap: () => _showText(
              context,
              'Format pengukuran',
              'BeratIdeal menggunakan satuan metrik:\n\n'
                  '• Berat badan: kilogram (kg)\n'
                  '• Tinggi badan: sentimeter (cm)\n\n'
                  'Semua nilai berat, tinggi, dan perhitungan IMT '
                  'menggunakan format ini secara konsisten.',
            ),
          ),
          _Tile(
            icon: Icons.alarm,
            title: 'Pengingat catat berat',
            subtitle: vm.reminderLabel,
            onTap: vm.reminderOn ? () => _pickTime(context, vm) : null,
            trailing: Switch(value: vm.reminderOn, onChanged: vm.setReminderOn),
          ),
          _Tile(
            icon: Icons.download,
            title: 'Ekspor riwayat (CSV)',
            subtitle: 'Simpan file langsung ke folder Download',
            onTap: () => _exportCsv(context, vm),
          ),
          _Tile(
            icon: Icons.shield_outlined,
            title: 'Disclaimer kesehatan',
            subtitle: 'Baca batasan informasi di aplikasi',
            onTap: () => _showText(
              context,
              'Disclaimer kesehatan',
              AppTexts.disclaimerLong,
            ),
          ),
          _Tile(
            icon: Icons.info_outline,
            title: 'Tentang aplikasi',
            subtitle: 'BeratIdeal versi 1.0.0',
            onTap: () => _showText(
              context,
              'Tentang BeratIdeal',
              'BeratIdeal versi 1.0.0\n\nAplikasi offline untuk memantau IMT, '
                  'rentang berat normal, dan tren berat badan. Dibuat sebagai '
                  'alat edukasi, bukan alat diagnosis medis.',
            ),
          ),
          const SizedBox(height: 4),
          _Tile(
            icon: Icons.delete_outline,
            title: 'Hapus semua data',
            subtitle: 'Profil, riwayat, dan target dihapus permanen',
            color: AppColors.danger,
            onTap: () => _confirmReset(context, vm),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textDark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F2D3D),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 5,
            ),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color == null ? AppColors.appBar : AppColors.dangerBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color ?? AppColors.primary),
            ),
            title: Text(title, style: TextStyle(fontSize: 16, color: c)),
            subtitle: Text(
              subtitle,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            trailing: trailing,
          ),
        ),
      ),
    );
  }
}
