import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/food_product.dart';

class OpenFoodFactsRepository {
  OpenFoodFactsRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static const _retryableStatusCodes = {502, 503, 504};

  Future<List<FoodProduct>> search(String query) async {
    final uri = Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
      'search_terms': query,
      'search_simple': '1',
      'action': 'process',
      'json': '1',
      'page_size': '20',
      'fields': 'product_name,brands,code,nutriments,nutrition_data_per',
      'lc': 'id',
      'cc': 'id',
    });

    late final http.Response response;
    try {
      response = await _getWithRetry(uri);
    } on TimeoutException {
      throw const FoodApiException(
        'Pencarian melewati batas waktu. Periksa koneksi lalu coba lagi.',
      );
    } on SocketException {
      throw const FoodApiException(
        'Tidak ada koneksi internet. Periksa jaringan lalu coba lagi.',
      );
    } on http.ClientException {
      throw const FoodApiException(
        'Tidak dapat terhubung ke layanan info gizi. Coba lagi nanti.',
      );
    }

    if (response.statusCode != 200) {
      throw FoodApiException(
        'Layanan info gizi sedang tidak tersedia '
        '(kode ${response.statusCode}). Coba lagi nanti.',
      );
    }

    late final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FoodApiException(
        'Layanan info gizi mengirim data yang tidak dapat dibaca.',
      );
    }

    if (decoded is! Map<String, dynamic> || decoded['products'] is! List) {
      throw const FoodApiException(
        'Format data dari layanan info gizi tidak sesuai.',
      );
    }

    return (decoded['products'] as List)
        .whereType<Map<String, dynamic>>()
        .map(FoodProduct.fromJson)
        .where((product) => product.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<http.Response> _getWithRetry(Uri uri) async {
    for (var attempt = 0; ; attempt++) {
      final response = await _client
          .get(
            uri,
            headers: const {
              'User-Agent': 'BeratIdeal/1.0 (mobile app)',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (!_retryableStatusCodes.contains(response.statusCode) || attempt >= 2) {
        return response;
      }

      await Future<void>.delayed(Duration(milliseconds: 500 * (attempt + 1)));
    }
  }

  void dispose() => _client.close();
}

class FoodApiException implements Exception {
  const FoodApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
