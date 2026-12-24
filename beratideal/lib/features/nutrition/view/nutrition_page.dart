import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/food_product.dart';
import '../viewmodel/nutrition_viewmodel.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  final _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search(NutritionViewModel vm) async {
    if (_queryController.text.trim().isEmpty) return;
    await vm.search(_queryController.text);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NutritionViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Info gizi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _queryController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(vm),
            decoration: InputDecoration(
              hintText: 'Contoh: susu, roti, mi instan',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Hapus pencarian',
                onPressed: _queryController.clear,
                icon: const Icon(Icons.clear),
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: vm.isLoading ? null : () => _search(vm),
            icon: vm.isLoading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: Text(vm.isLoading ? 'Mencari...' : 'Cari info gizi'),
          ),
          const SizedBox(height: 16),
          if (vm.error != null)
            _MessageCard(
              icon: Icons.cloud_off_outlined,
              message: vm.error!,
              color: AppColors.danger,
            )
          else if (vm.hasSearched && !vm.isLoading && vm.products.isEmpty)
            const _MessageCard(
              icon: Icons.search_off,
              message: 'Tidak ada produk yang ditemukan. Coba kata kunci lain.',
              color: AppColors.textMuted,
            )
          else if (!vm.hasSearched)
            const _MessageCard(
              icon: Icons.restaurant_menu,
              message:
                  'Cari nama produk makanan kemasan untuk melihat data '
                  'gizinya dari Open Food Facts.',
              color: AppColors.primary,
            ),
          for (final product in vm.products) ...[
            const SizedBox(height: 10),
            _ProductCard(product: product),
          ],
          const SizedBox(height: 16),
          const _AccuracyNotice(),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final FoodProduct product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(product.name, style: AppText.bodyBold.copyWith(fontSize: 16)),
          if (product.brand.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(product.brand, style: AppText.body),
          ],
          const SizedBox(height: 12),
          if (product.nutrients.isEmpty)
            const Text(
              'Data kandungan gizi belum tersedia untuk produk ini.',
              style: AppText.body,
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final nutrient in product.nutrients)
                  _NutrientChip(nutrient: nutrient),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            product.code.isEmpty
                ? 'Nilai kandungan per 100 g (jika tercantum).'
                : 'Kode produk: ${product.code} • nilai per 100 g.',
            style: AppText.body.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NutrientChip extends StatelessWidget {
  const _NutrientChip({required this.nutrient});

  final NutrientValue nutrient;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        '${nutrient.label}: ${nutrient.value.toStringAsFixed(1)} ${nutrient.unit}',
      ),
      visualDensity: VisualDensity.compact,
      backgroundColor: AppColors.appBar,
      side: BorderSide.none,
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: AppText.body)),
        ],
      ),
    );
  }
}

class _AccuracyNotice extends StatelessWidget {
  const _AccuracyNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warnBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Text(
        'Sumber: Open Food Facts. Datanya berasal dari kontribusi komunitas '
        'dan dapat tidak lengkap atau berbeda dari kemasan terbaru. '
        'Periksa label produk; informasi ini bukan saran medis.',
        style: TextStyle(color: AppColors.warnText, fontSize: 13, height: 1.4),
      ),
    );
  }
}
