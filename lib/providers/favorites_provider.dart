import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  FavoritesProvider(this._prefs, {String? userId}) : _userId = userId;
  String? _userId;
  String get _storageKey => 'el_gato_favorites_${_userId ?? "guest"}';

  void setUser(String? userId) {
    if (_userId == userId) return;
    final wasGuest = _userId == null;
    _userId = userId;
    if (wasGuest && userId != null) {
      final guest = _prefs.getStringList('el_gato_favorites_guest') ?? [];
      if (guest.isNotEmpty) {
        final merged = {...(_prefs.getStringList(_storageKey) ?? []), ...guest};
        _prefs.setStringList(_storageKey, merged.toList());
        _prefs.remove('el_gato_favorites_guest');
      }
    }
    loadFavorites();
  }

  final Set<String> _favoriteIds = {};

  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  int get count => _favoriteIds.length;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);

  bool isFavorite(Product product) {
    return _favoriteIds.contains(product.id.toString());
  }

  List<Product> getFavorites(List<Product> products) {
    return products.where(isFavorite).toList();
  }

  Future<void> loadFavorites() async {
    final savedIds = _prefs.getStringList(_storageKey) ?? [];

    _favoriteIds
      ..clear()
      ..addAll(savedIds);

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> toggleFavorite(Product product) async {
    final id = product.id.toString();

    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }

    notifyListeners();
    await _saveFavorites();
  }

  Future<void> removeFavorite(Product product) async {
    _favoriteIds.remove(product.id.toString());

    notifyListeners();
    await _saveFavorites();
  }

  Future<void> clearFavorites() async {
    _favoriteIds.clear();

    notifyListeners();
    await _saveFavorites();
  }

  Future<void> _saveFavorites() async {
    await _prefs.setStringList(_storageKey, _favoriteIds.toList());
  }
}
