import 'package:flutter_test/flutter_test.dart';
import 'package:el_gato_coffee/config/supabase_config.dart';

void main() {
  test('Supabase configuration is valid', () {
    final uri = Uri.parse(SupabaseConfig.url);

    expect(uri.scheme, 'https');
    expect(uri.host.endsWith('.supabase.co'), isTrue);
    expect(SupabaseConfig.publishableKey, isNotEmpty);
    expect(
      SupabaseConfig.productsEndpoint,
      '${SupabaseConfig.url}/rest/v1/products',
    );
  });
}
