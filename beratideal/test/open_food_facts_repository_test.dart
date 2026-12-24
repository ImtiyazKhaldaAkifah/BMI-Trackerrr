import 'dart:convert';

import 'package:beratideal/data/repositories/open_food_facts_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('search maps product data and requests only when submitted', () async {
    final repository = OpenFoodFactsRepository(
      client: MockClient((request) async {
        expect(request.url.queryParameters['search_terms'], 'susu');
        expect(request.url.queryParameters['page_size'], '20');
        expect(request.headers['User-Agent'], contains('BeratIdeal'));
        return http.Response(
          jsonEncode({
            'products': [
              {
                'product_name': 'Susu UHT',
                'brands': 'Contoh',
                'code': '123',
                'nutriments': {
                  'energy-kcal_100g': 60,
                  'fat_100g': 3.2,
                  'proteins_100g': 3,
                },
              },
              {'product_name': ''},
            ],
          }),
          200,
        );
      }),
    );
    addTearDown(repository.dispose);

    final products = await repository.search('susu');

    expect(products, hasLength(1));
    expect(products.single.name, 'Susu UHT');
    expect(products.single.brand, 'Contoh');
    expect(products.single.nutrients, hasLength(3));
    expect(products.single.nutrients.first.label, 'Energi');
    expect(products.single.nutrients.first.value, 60);
  });

  test('search retries temporary service errors', () async {
    var attempts = 0;
    final repository = OpenFoodFactsRepository(
      client: MockClient((_) async {
        attempts++;
        if (attempts == 1) {
          return http.Response('temporarily unavailable', 503);
        }
        return http.Response(
          jsonEncode({
            'products': [
              {'product_name': 'Susu UHT'},
            ],
          }),
          200,
        );
      }),
    );
    addTearDown(repository.dispose);

    final products = await repository.search('susu');

    expect(attempts, 2);
    expect(products.single.name, 'Susu UHT');
  });

  test('search reports API failures explicitly', () async {
    final repository = OpenFoodFactsRepository(
      client: MockClient((_) async => http.Response('unavailable', 503)),
    );
    addTearDown(repository.dispose);

    await expectLater(
      repository.search('roti'),
      throwsA(isA<FoodApiException>()),
    );
  });
}
