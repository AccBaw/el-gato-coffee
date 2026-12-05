import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();

  StreamSubscription<AuthState>? _subscription;

  User? _user;
  bool _isLoading = false;
  String? _error;
  String? _message;
  bool _passwordRecovery = false;

  AuthProvider() {
    _user = _service.currentUser;

    _subscription = _service.authStateChanges.listen(
      (state) {
        _user = state.session?.user;

        if (state.event == AuthChangeEvent.passwordRecovery) {
          _passwordRecovery = true;
        }

        if (state.event == AuthChangeEvent.signedOut) {
          _passwordRecovery = false;
        }

        notifyListeners();
      },
      onError: (Object error) {
        _error = _formatError(error);
        notifyListeners();
      },
    );
  }

  User? get user => _user;

  bool get isAuthenticated => _user != null;

  bool get isLoading => _isLoading;

  bool get passwordRecovery => _passwordRecovery;

  String? get error => _error;

  String? get message => _message;

  String? get userId => _user?.id;

  String get email => _user?.email ?? '';

  String get fullName {
    final name = _user?.userMetadata?['full_name']?.toString();

    if (name == null || name.trim().isEmpty) {
      return 'Coffee Explorer';
    }

    return name;
  }

  String? get birthday => _user?.userMetadata?['birthday']?.toString();

  void _startLoading() {
    _isLoading = true;
    _error = null;
    _message = null;
    notifyListeners();
  }

  void _finishLoading() {
    _isLoading = false;
    notifyListeners();
  }

  void clearMessages() {
    _error = null;
    _message = null;
    notifyListeners();
  }

  String _formatError(Object error) {
    if (error is AuthException) {
      final message = error.message.toLowerCase();

      if (message.contains('invalid login credentials')) {
        return 'Incorrect email or password.';
      }

      if (message.contains('already registered')) {
        return 'An account with this email already exists.';
      }

      if (message.contains('email not confirmed')) {
        return 'Please confirm your email address.';
      }

      if (message.contains('password')) {
        return error.message;
      }

      if (message.contains('rate limit')) {
        return 'Too many attempts. Please try again later.';
      }

      return error.message;
    }

    return 'Something went wrong. Please try again.';
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _startLoading();

    try {
      final response = await _service.signUp(
        name: name,
        email: email,
        password: password,
      );

      _user = response.session?.user;

      _message = response.session != null
          ? 'Welcome to EL GATO Coffee!'
          : 'Please check your email to confirm your account.';

      return true;
    } catch (error) {
      _error = _formatError(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  Future<bool> signIn({required String email, required String password}) async {
    _startLoading();

    try {
      final response = await _service.signIn(email: email, password: password);

      _user = response.session?.user;
      _message = 'Welcome back!';

      return _user != null;
    } catch (error) {
      _error = _formatError(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  Future<bool> signOut() async {
    _startLoading();

    try {
      await _service.signOut();

      _user = null;
      _passwordRecovery = false;
      _message = 'You have been signed out.';

      return true;
    } catch (error) {
      _error = _formatError(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  Future<bool> resetPassword(String email) async {
    _startLoading();

    try {
      await _service.resetPassword(email);

      _message =
          'If an account exists, a password reset email '
          'will be sent to you.';

      return true;
    } catch (error) {
      _error = _formatError(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  Future<bool> updateProfile({required String name, String? birthday}) async {
    _startLoading();

    try {
      final response = await _service.updateProfile(
        name: name,
        birthday: birthday,
      );

      _user = response.user;
      _message = 'Profile updated successfully.';

      return true;
    } catch (error) {
      _error = _formatError(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  Future<bool> updatePassword(String password) async {
    _startLoading();

    try {
      await _service.updatePassword(password);

      _passwordRecovery = false;
      _message = 'Password updated successfully.';

      return true;
    } catch (error) {
      _error = _formatError(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
