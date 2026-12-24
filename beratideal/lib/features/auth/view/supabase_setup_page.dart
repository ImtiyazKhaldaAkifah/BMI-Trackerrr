import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class SupabaseSetupPage extends StatelessWidget {
  const SupabaseSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lock_outline, size: 44),
                    const SizedBox(height: 20),
                    Text(
                      'Hubungkan Supabase',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Buat file supabase_config.json di folder yang sama '
                      'dengan pubspec.yaml, isi Project URL dan Publishable '
                      'Key, lalu jalankan aplikasi dengan:',
                    ),
                    const SizedBox(height: 12),
                    const SelectableText(
                      'flutter run --dart-define-from-file=supabase_config.json',
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gunakan Publishable Key, bukan secret/service_role key. '
                      'File konfigurasi lokal ini tidak boleh di-commit.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
