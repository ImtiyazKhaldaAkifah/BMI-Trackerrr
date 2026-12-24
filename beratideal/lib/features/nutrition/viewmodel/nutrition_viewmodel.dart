import 'package:flutter/foundation.dart';

import '../../../data/models/food_product.dart';
import '../../../data/repositories/open_food_facts_repository.dart';

class NutritionViewModel extends ChangeNotifier {
  NutritionViewModel(this._repository);

  final OpenFoodFactsRepository _repository;

  List<FoodProduct> _products = const [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _error;

  List<FoodProduct> get products => _products;
  bool get isLoading => _isLoading;
  bool get hasSearched => _hasSearched;
  String? get error => _error;

  Future<void> search(String query) async {
    final term = query.trim();
    if (term.isEmpty || _isLoading) return;

    _isLoading = true;
    _hasSearched = true;
    _error = null;
    _products = const [];
    notifyListeners();

    try {
      _products = await _repository.search(term);
    } on FoodApiException catch (error) {
      _error = error.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
