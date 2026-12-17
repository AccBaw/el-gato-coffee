import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Supabase persists serialized sessions here, not passwords.
class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static final String _legacyKey =
      'sb-${Uri.parse(SupabaseConfig.url).host.split('.').first}-auth-token';
  static final String _sessionKey = 'el_gato.secure.$_legacyKey';

  @override
  Future<void> initialize() async {
    // Deliberately require one new login rather than retaining plaintext tokens.
    final preferences = await SharedPreferences.getInstance();
    for (final key in [
      _legacyKey,
      'SUPABASE_PERSIST_SESSION_KEY',
      'supabase.auth.token-code-verifier',
      '$_legacyKey-code-verifier',
    ]) {
      if (preferences.containsKey(key) && !await preferences.remove(key)) {
        throw StateError('Could not remove the previous session storage.');
      }
    }
  }

  @override
  Future<String?> accessToken() => _storage.read(key: _sessionKey);

  @override
  Future<bool> hasAccessToken() async => (await accessToken()) != null;

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _sessionKey, value: persistSessionString);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _sessionKey);
}

/// PKCE verifiers used for email recovery are also stored securely.
class SecurePkceStorage extends GotrueAsyncStorage {
  final _storage = const FlutterSecureStorage();
  String _key(String key) => 'el_gato.pkce.$key';

  @override
  Future<String?> getItem({required String key}) =>
      _storage.read(key: _key(key));

  @override
  Future<void> setItem({required String key, required String value}) =>
      _storage.write(key: _key(key), value: value);

  @override
  Future<void> removeItem({required String key}) =>
      _storage.delete(key: _key(key));
}
