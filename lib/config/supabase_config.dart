class SupabaseConfig {
  SupabaseConfig._();

  static const String url = 'https://ksnxzeriosvzofzdvehu.supabase.co';

  static const String publishableKey =
      'sb_publishable_wzbd6Yy_i7laMUdQmG6QnA_sT8QTB8d';

  static const String productsEndpoint = '$url/rest/v1/products';

  static Map<String, String> get headers => {
    'apikey': publishableKey,
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
