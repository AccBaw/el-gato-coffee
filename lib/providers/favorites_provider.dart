import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'el_gato_favorites';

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
    final prefs = await SharedPreferences.getInstance();

    final savedIds = prefs.getStringList(_storageKey) ?? [];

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
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(_storageKey, _favoriteIds.toList());
  }
}
