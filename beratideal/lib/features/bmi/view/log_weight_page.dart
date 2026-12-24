import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/bmi_standard.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/weight_entry.dart';
import '../../../widgets/standard_selector.dart';
import '../viewmodel/bmi_viewmodel.dart';
import 'bmi_result_page.dart';

class LogWeightPage extends StatefulWidget {
  const LogWeightPage({this.entry, super.key});

  final WeightEntry? entry;

  @override
  State<LogWeightPage> createState() => _LogWeightPageState();
}

class _LogWeightPageState extends State<LogWeightPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dateCtl;
  late final TextEditingController _weight;
  late final TextEditingController _height;
  final _note = TextEditingController();

  late DateTime _date;
  late BmiStandard _standard;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final bmi = context.read<BmiViewModel>();
    _date = Fmt.dateOnly(widget.entry?.date ?? DateTime.now());
    _standard = bmi.standard;
    _dateCtl = TextEditingController(text: Fmt.date(_date));
    _weight = TextEditingController(
      text: Fmt.kg(widget.entry?.weightKg ?? bmi.currentWeight),
    );
    _height = TextEditingController(text: Fmt.compact(bmi.heightCm));
    _note.text = widget.entry?.note ?? '';
  }

  @override
  void dispose() {
    _dateCtl.dispose();
    _weight.dispose();
    _height.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _date = Fmt.dateOnly(picked);
        _dateCtl.text = Fmt.date(_date);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<BmiViewModel>();
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await vm.addEntry(
        date: _date,
        weightKg: Fmt.parseDecimal(_weight.text)!,
        heightCm: Fmt.parseDecimal(_height.text),
        standard: _standard,
        note: _note.text,
      );
      if (!mounted) return;
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const BmiResultPage()),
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
  }

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entry == null ? 'Catat Berat' : 'Ubah Catatan Berat',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _dateCtl,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _weight,
                keyboardType: decimal,
                inputFormatters: Fmt.decimalInput,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Berat',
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
              const SizedBox(height: 14),
              TextFormField(
                controller: _height,
                keyboardType: decimal,
                inputFormatters: Fmt.decimalInput,
                decoration: const InputDecoration(
                  labelText: 'Tinggi (ubah bila perlu)',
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
              const SizedBox(height: 14),
              const Text('Standar IMT', style: AppText.body),
              StandardSelector(
                value: _standard,
                onChanged: (s) => setState(() => _standard = s),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _note,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
