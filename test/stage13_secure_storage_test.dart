import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:el_gato_coffee/config/supabase_config.dart';
import 'package:el_gato_coffee/services/secure_auth_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test('secure session round trip and removal', () async {
    final storage = SecureSessionStorage();
    await storage.initialize();
    expect(await storage.hasAccessToken(), isFalse);
    await storage.persistSession('fake-test-session');
    expect(await SecureSessionStorage().accessToken(), 'fake-test-session');
    await storage.removePersistedSession();
    expect(await storage.hasAccessToken(), isFalse);
  });

  test(
    'old plain session removed without deleting ordinary preferences',
    () async {
      final ref = Uri.parse(SupabaseConfig.url).host.split('.').first;
      final legacyKey = 'sb-$ref-auth-token';
      SharedPreferences.setMockInitialValues({
        legacyKey: 'old-test-session',
        'keep_preference': true,
      });
      await SecureSessionStorage().initialize();
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.containsKey(legacyKey), isFalse);
      expect(preferences.getBool('keep_preference'), isTrue);
    },
  );

  test('PKCE verifier can be stored and removed', () async {
    final storage = SecurePkceStorage();
    await storage.setItem(key: 'test-verifier', value: 'fake-code');
    expect(await storage.getItem(key: 'test-verifier'), 'fake-code');
    await storage.removeItem(key: 'test-verifier');
    expect(await storage.getItem(key: 'test-verifier'), isNull);
  });
}
