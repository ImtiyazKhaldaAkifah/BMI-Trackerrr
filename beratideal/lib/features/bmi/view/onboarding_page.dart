import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/bmi_standard.dart';
import '../../../core/constants/gender.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_logo.dart';
import '../../../widgets/notice_box.dart';
import '../../../widgets/standard_selector.dart';
import '../viewmodel/bmi_viewmodel.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();

  String _gender = Gender.female;
  BmiStandard _standard = BmiStandard.kemenkes;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<BmiViewModel>();
    setState(() => _saving = true);
    try {
      await vm.completeOnboarding(
        name: _name.text,
        gender: _gender,
        age: int.parse(_age.text.trim()),
        heightCm: Fmt.parseDecimal(_height.text)!,
        weightKg: Fmt.parseDecimal(_weight.text)!,
        standard: _standard,
      );
    } on PostgrestException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data ke Supabase: ${error.message}'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    // Setelah profil tersimpan, AppRoot otomatis pindah ke Beranda.
  }

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE0EFFA), Color(0xFFF4F9FC)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFC9DDEB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          AppLogo(size: 52),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BrandTitle(fontSize: 26),
                                Text(
                                  AppTexts.tagline,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Selamat datang!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Isi data singkat untuk mendapatkan rekomendasi '
                        'yang sesuai dengan kondisimu.',
                        style: AppText.body,
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Data disimpan di akun dan dicache di perangkat',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _FormSection(
                  title: 'Tentang kamu',
                  icon: Icons.person_outline,
                  children: [
                    TextFormField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(labelText: 'Nama'),
                      validator: (v) =>
                          Validators.requiredText(v, 'Nama wajib diisi'),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Jenis kelamin',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      expandedInsets: EdgeInsets.zero,
                      segments: [
                        ButtonSegment(
                          value: Gender.male,
                          label: Text(Gender.label(Gender.male)),
                        ),
                        ButtonSegment(
                          value: Gender.female,
                          label: Text(Gender.label(Gender.female)),
                        ),
                      ],
                      selected: {_gender},
                      onSelectionChanged: (s) =>
                          setState(() => _gender = s.first),
                      style: SegmentedButton.styleFrom(
                        backgroundColor: Colors.white,
                        selectedBackgroundColor: AppColors.lowBg,
                        selectedForegroundColor: AppColors.textDark,
                        foregroundColor: AppColors.textDark,
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _FormSection(
                  title: 'Data pengukuran',
                  icon: Icons.monitor_weight_outlined,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _age,
                            keyboardType: TextInputType.number,
                            inputFormatters: Fmt.digitsInput,
                            decoration: const InputDecoration(
                              labelText: 'Usia',
                              suffixText: 'tahun',
                            ),
                            validator: (v) => Validators.range(
                              v,
                              min: 5,
                              max: 120,
                              label: 'Usia',
                              unit: 'tahun',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _height,
                            keyboardType: decimal,
                            inputFormatters: Fmt.decimalInput,
                            decoration: const InputDecoration(
                              labelText: 'Tinggi',
                              suffixText: 'cm',
                            ),
                            validator: (v) => Validators.range(
                              v,
                              min: 100,
                              max: 250,
                              label: 'Tinggi',
                              unit: 'cm',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _weight,
                      keyboardType: decimal,
                      inputFormatters: Fmt.decimalInput,
                      decoration: const InputDecoration(
                        labelText: 'Berat awal',
                        suffixText: 'kg',
                      ),
                      validator: (v) => Validators.range(
                        v,
                        min: 20,
                        max: 300,
                        label: 'Berat',
                        unit: 'kg',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _FormSection(
                  title: 'Standar IMT',
                  icon: Icons.tune,
                  children: [
                    StandardSelector(
                      value: _standard,
                      onChanged: (s) => setState(() => _standard = s),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Mulai'),
                ),
                const SizedBox(height: 12),
                const DisclaimerBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F2D3D),
            blurRadius: 9,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.appBar,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
