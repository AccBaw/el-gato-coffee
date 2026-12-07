import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../utils/mystery_capacity.dart';

class CartProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  CartProvider(this._prefs, {String? userId}) : _userId = userId;
  String? _userId;
  String get _storageKey => 'el_gato_cart_${_userId ?? "guest"}';

  List<Map<String, dynamic>> _readEntries(String key) {
    try {
      final decoded = jsonDecode(_prefs.getString(key) ?? '[]');
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (error) {
      debugPrint('Unable to read cart: $error');
    }
    return [];
  }

  void setUser(String? userId) {
    if (_userId == userId) return;
    final wasGuest = _userId == null;
    _userId = userId;
    if (wasGuest && userId != null) {
      final guest = _readEntries('el_gato_cart_guest');
      if (guest.isNotEmpty) {
        final merged = <String, Map<String, dynamic>>{};
        for (final entry in [..._readEntries(_storageKey), ...guest]) {
          final key = '${entry['product_id']}_${entry['grind']}';
          final previous = (merged[key]?['quantity'] as num?)?.toInt() ?? 0;
          merged[key] = {
            ...entry,
            'quantity': previous + ((entry['quantity'] as num?)?.toInt() ?? 1),
          };
        }
        _prefs.setString(_storageKey, jsonEncode(merged.values.toList()));
        _prefs.remove('el_gato_cart_guest');
      }
    }
    if (_isLoaded) {
      _restoreCart();
    } else {
      _items.clear();
      notifyListeners();
    }
  }

  final List<CartItem> _items = [];
  final Map<int, Product> _catalogue = {};
  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;
  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.fold<int>(0, (sum, item) => sum + item.quantity);
  int get uniqueItemCount => _items.length;
  double get subtotal =>
      _items.fold<double>(0, (sum, item) => sum + item.subtotal);
  double get total => subtotal;

  int quantityForProduct(Product product) => _items
      .where((item) => item.product.id == product.id)
      .fold<int>(0, (sum, item) => sum + item.quantity);

  bool canAddMysteryBoxes(int extra) {
    final box = _catalogue[Product.mysteryId];
    if (box == null) return false;
    final boxes = quantityForProduct(box) + extra;
    return boxes <= box.stock &&
        canFillMysteryBoxes(
          _catalogue.values
              .where((p) => !p.isMystery)
              .map((p) => p.stock - quantityForProduct(p)),
          boxes,
        );
  }

  void synchronizeProducts(List<Product> products) {
    _catalogue
      ..clear()
      ..addEntries(products.map((p) => MapEntry(p.id, p)));
    if (!_isLoaded) return;
    bool changed = false;
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      final latest = _catalogue[item.product.id];
      if (latest != null && !identical(latest, item.product)) {
        _items[i] = item.copyWith(product: latest);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  bool addToCart({
    required Product product,
    required String grind,
    required int quantity,
  }) {
    if (!_isLoaded || quantity <= 0) return false;
    final latest = _catalogue[product.id];
    if (latest == null ||
        quantityForProduct(latest) + quantity > latest.stock) {
      return false;
    }
    if (latest.isMystery && !canAddMysteryBoxes(quantity)) {
      return false;
    }
    if (latest.isMystery &&
        _items.any(
          (item) =>
              item.product.isMystery &&
              item.actualGrind == grind.split("|").first &&
              item.grind != grind,
        )) {
      return false;
    }
    final index = _items.indexWhere(
      (item) => item.product.id == latest.id && item.grind == grind,
    );
    if (index >= 0) {
      final existing = _items[index];
      _items[index] = existing.copyWith(
        product: latest,
        quantity: existing.quantity + quantity,
      );
    } else {
      _items.add(CartItem(product: latest, grind: grind, quantity: quantity));
    }
    notifyListeners();
    _saveCart();
    return true;
  }

  bool increaseQuantity(String key) {
    final index = _items.indexWhere((item) => item.key == key);
    if (index == -1) return false;
    final item = _items[index];
    final latest = _catalogue[item.product.id];
    if (latest == null ||
        quantityForProduct(latest) >= latest.stock ||
        (latest.isMystery && !canAddMysteryBoxes(1))) {
      return false;
    }
    _items[index] = item.copyWith(product: latest, quantity: item.quantity + 1);
    notifyListeners();
    _saveCart();
    return true;
  }

  void decreaseQuantity(String key) {
    final index = _items.indexWhere((item) => item.key == key);
    if (index == -1) return;
    final item = _items[index];
    if (item.quantity <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = item.copyWith(quantity: item.quantity - 1);
    }
    notifyListeners();
    _saveCart();
  }

  void removeItem(String key) {
    _items.removeWhere((item) => item.key == key);
    notifyListeners();
    _saveCart();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCart();
  }

  Future<void> loadCart(List<Product> products) async {
    synchronizeProducts(products);
    _restoreCart();
  }

  void _restoreCart() {
    _items.clear();
    for (final entry in _readEntries(_storageKey)) {
      final product = _catalogue[int.tryParse(entry['product_id'].toString())];
      if (product == null) continue;
      final quantity = (entry['quantity'] as num?)?.toInt() ?? 1;
      if (quantity <= 0) continue;
      _items.add(
        CartItem(
          product: product,
          grind: entry['grind']?.toString() ?? 'Whole beans',
          quantity: quantity,
        ),
      );
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _saveCart() async {
    final key = _storageKey;
    final encoded = jsonEncode(_items.map((item) => item.toJson()).toList());
    await _prefs.setString(key, encoded);
  }
}
