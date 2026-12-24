import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/notice_box.dart';
import '../../../data/repositories/open_food_facts_repository.dart';
import '../../nutrition/view/nutrition_page.dart';
import '../../nutrition/viewmodel/nutrition_viewmodel.dart';
import '../../bmi/viewmodel/bmi_viewmodel.dart';
import '../viewmodel/recommendation_viewmodel.dart';

class RecommendationPage extends StatelessWidget {
  const RecommendationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecommendationViewModel>();
    final bmi = context.watch<BmiViewModel>();
    final name = bmi.name.trim();
    final category = vm.category?.label;

    return Scaffold(
      appBar: AppBar(title: const Text('Rekomendasi')),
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
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFBFD6E7)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x180E4A6E),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x1A1F6FA8),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(vm.icon, color: AppColors.primary, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty
                                ? 'Rekomendasi untukmu'
                                : 'Untukmu, $name',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          if (category != null) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Kategori BMI $category',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xD9FFFFFF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vm.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(vm.message, style: AppText.body),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Rencana harianmu', style: AppText.heading),
          const SizedBox(height: 8),
          _DetailRecommendationCard(
            icon: Icons.directions_walk_outlined,
            iconColor: const Color(0xFF1976A8),
            title: vm.activityTitle,
            text: vm.activityText,
          ),
          const SizedBox(height: 8),
          _DetailRecommendationCard(
            icon: Icons.restaurant_outlined,
            iconColor: const Color(0xFF2E9E6B),
            title: vm.mealTitle,
            text: vm.mealText,
          ),
          const SizedBox(height: 8),
          _DetailRecommendationCard(
            icon: Icons.event_repeat_outlined,
            iconColor: const Color(0xFFD9822B),
            title: vm.habitTitle,
            text: vm.habitText,
          ),
          const SizedBox(height: 16),
          const Text('Saran makanan lokal', style: AppText.heading),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ChangeNotifierProvider(
                  create: (_) => NutritionViewModel(OpenFoodFactsRepository()),
                  child: const NutritionPage(),
                ),
              ),
            ),
            icon: const Icon(Icons.search),
            label: const Text('Cari info gizi makanan kemasan'),
          ),
          const SizedBox(height: 10),
          for (final tip in vm.tips) ...[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE1E8EE)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120F2D3D),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE0F1FD), Color(0xFFF0F7FD)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _foodIcon(tip.name),
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tip.name,
                          style: AppText.bodyBold.copyWith(fontSize: 16),
                        ),
                        Text(tip.description, style: AppText.body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          const DisclaimerBox(),
        ],
      ),
    );
  }
}

IconData _foodIcon(String name) {
  switch (name) {
    case 'Nasi':
      return Icons.rice_bowl_outlined;
    case 'Tempe':
    case 'Tahu':
    case 'Sayur warung':
      return Icons.eco_outlined;
    case 'Telur':
      return Icons.egg_outlined;
    case 'Ikan':
      return Icons.set_meal_outlined;
    case 'Ayam':
      return Icons.restaurant_outlined;
    case 'Pisang':
      return Icons.local_florist_outlined;
    default:
      return Icons.restaurant_menu;
  }
}

class _DetailRecommendationCard extends StatelessWidget {
  const _DetailRecommendationCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E8EE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F2D3D),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.bodyBold.copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Text(text, style: AppText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
