import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/passport_stamp.dart';
import '../services/passport_service.dart';

class PassportProvider extends ChangeNotifier {
  final PassportService _service = PassportService();

  List<PassportStamp> _stamps = [];

  String? _userId;
  String? _error;

  bool _isLoading = false;
  bool _isLoaded = false;

  int _sessionVersion = 0;
  int _requestVersion = 0;

  static const int totalStamps = 10;

  List<PassportStamp> get stamps => List.unmodifiable(_stamps);

  bool get isLoading => _isLoading;

  bool get isLoaded => _isLoaded;

  bool get isAuthenticated => _userId != null;

  String? get error => _error;

  int get collectedCount => _stamps.length;

  int get remainingCount =>
      (totalStamps - collectedCount).clamp(0, totalStamps).toInt();

  bool get isComplete => collectedCount >= totalStamps;

  double get progress =>
      (collectedCount / totalStamps).clamp(0.0, 1.0).toDouble();

  int get totalPurchased {
    return _stamps.fold<int>(0, (sum, stamp) => sum + stamp.totalPurchased);
  }

  bool isCollected(int productId) {
    return _stamps.any((stamp) => stamp.productId == productId);
  }

  PassportStamp? getStamp(int productId) {
    for (final stamp in _stamps) {
      if (stamp.productId == productId) {
        return stamp;
      }
    }

    return null;
  }

  void setUser(String? userId) {
    if (_userId == userId) return;

    _sessionVersion++;
    _requestVersion++;

    _userId = userId;

    _stamps = [];
    _error = null;
    _isLoading = false;
    _isLoaded = userId == null;

    notifyListeners();

    if (userId != null) {
      loadStamps();
    }
  }

  Future<void> loadStamps() async {
    if (_userId == null) return;

    final session = _sessionVersion;
    final request = ++_requestVersion;

    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      final result = await _service.fetchStamps();

      if (session != _sessionVersion || request != _requestVersion) {
        return;
      }

      _stamps = result.where((stamp) => stamp.userId == _userId).toList();

      _isLoaded = true;
    } catch (error) {
      if (session != _sessionVersion || request != _requestVersion) {
        return;
      }

      if (error is PostgrestException) {
        _error = error.message;
      } else {
        _error =
            'Unable to load your passport. '
            'Please try again.';
      }
    } finally {
      if (session == _sessionVersion && request == _requestVersion) {
        _isLoading = false;

        notifyListeners();
      }
    }
  }
}
