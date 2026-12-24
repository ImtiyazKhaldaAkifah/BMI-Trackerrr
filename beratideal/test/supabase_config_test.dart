import 'package:flutter_test/flutter_test.dart';

import 'package:beratideal/core/config/supabase_config.dart';

void main() {
  test('Supabase configuration is required before app startup', () {
    expect(SupabaseConfig.isConfigured, isFalse);
  });
}
