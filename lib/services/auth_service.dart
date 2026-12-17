import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': name.trim()},
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  String get _recoveryRedirect {
    if (!kIsWeb) return 'com.example.elgatocoffee://auth/reset';
    final base = Uri.base;
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: base.path.isEmpty ? '/' : base.path,
    ).toString();
  }

  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: _recoveryRedirect,
    );
  }

  Future<UserResponse> updateProfile({
    required String name,
    String? birthday,
  }) async {
    return await _client.auth.updateUser(
      UserAttributes(data: {'full_name': name.trim(), 'birthday': birthday}),
    );
  }

  Future<UserResponse> updatePassword(String password) async {
    return await _client.auth.updateUser(UserAttributes(password: password));
  }
}
