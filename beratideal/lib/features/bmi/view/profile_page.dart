import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/gender.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/user_profile.dart';
import '../viewmodel/bmi_viewmodel.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final bmi = context.watch<BmiViewModel>();
    final profile = bmi.profile;

    if (profile == null) {
      return const Scaffold(
        body: Center(child: Text('Profil belum tersedia.')),
      );
    }

    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    final initial = profile.name.trim().isEmpty
        ? '?'
        : profile.name.trim()[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil saya')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.appBar,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(profile.name, style: AppText.heading),
                  const SizedBox(height: 4),
                  Text(email, style: AppText.body),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.person_outline,
                  label: 'Jenis kelamin',
                  value: Gender.label(profile.gender),
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.cake_outlined,
                  label: 'Usia',
                  value: '${profile.age} tahun',
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.height,
                  label: 'Tinggi badan',
                  value: '${Fmt.compact(profile.heightCm)} cm',
                ),
                const Divider(height: 1),
                _ProfileRow(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Berat terakhir',
                  value: '${Fmt.kg(bmi.currentWeight)} kg',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const EditProfilePage()),
            ),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Ubah profil'),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: AppText.body),
      trailing: Text(value, style: AppText.bodyBold),
    );
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final UserProfile _profile;
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _height;
  late String _gender;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _profile = context.read<BmiViewModel>().profile!;
    _name = TextEditingController(text: _profile.name);
    _age = TextEditingController(text: _profile.age.toString());
    _height = TextEditingController(text: Fmt.kg(_profile.heightCm));
    _gender = _profile.gender;
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<BmiViewModel>().updateProfile(
        name: _name.text,
        gender: _gender,
        age: int.parse(_age.text),
        heightCm: Fmt.parseDecimal(_height.text)!,
      );
      if (mounted) Navigator.pop(context);
    } on HiveError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan profil: ${error.message}')),
        );
      }
    } on PostgrestException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menyimpan profil ke Supabase: ${error.message}',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah profil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama'),
                  validator: (value) =>
                      Validators.requiredText(value, 'Nama wajib diisi'),
                ),
                const SizedBox(height: 14),
                const Text('Jenis kelamin', style: AppText.bodyBold),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  showSelectedIcon: false,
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
                  onSelectionChanged: (values) =>
                      setState(() => _gender = values.first),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _age,
                  keyboardType: TextInputType.number,
                  inputFormatters: Fmt.digitsInput,
                  decoration: const InputDecoration(
                    labelText: 'Usia',
                    suffixText: 'tahun',
                  ),
                  validator: (value) => Validators.range(
                    value,
                    min: 5,
                    max: 120,
                    label: 'Usia',
                    unit: 'tahun',
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _height,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: Fmt.decimalInput,
                  decoration: const InputDecoration(
                    labelText: 'Tinggi badan',
                    suffixText: 'cm',
                  ),
                  validator: (value) => Validators.range(
                    value,
                    min: 100,
                    max: 250,
                    label: 'Tinggi',
                    unit: 'cm',
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
