import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  static const String _storageKey = 'el_gato_cart';

  final List<CartItem> _items = [];

  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  int get itemCount {
    return _items.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  int get uniqueItemCount => _items.length;

  double get subtotal {
    return _items.fold<double>(0, (sum, item) => sum + item.subtotal);
  }

  double get total => subtotal;

  int quantityForProduct(Product product) {
    return _items
        .where((item) => item.product.id.toString() == product.id.toString())
        .fold<int>(0, (sum, item) => sum + item.quantity);
  }

  bool addToCart({
    required Product product,
    required String grind,
    required int quantity,
  }) {
    if (quantity <= 0) return false;

    final currentQuantity = quantityForProduct(product);

    if (currentQuantity + quantity > product.stock) {
      return false;
    }

    final index = _items.indexWhere(
      (item) =>
          item.product.id.toString() == product.id.toString() &&
          item.grind == grind,
    );

    if (index >= 0) {
      final existing = _items[index];

      _items[index] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      _items.add(CartItem(product: product, grind: grind, quantity: quantity));
    }

    notifyListeners();
    _saveCart();

    return true;
  }

  bool increaseQuantity(String key) {
    final index = _items.indexWhere((item) => item.key == key);

    if (index == -1) return false;

    final item = _items[index];

    if (quantityForProduct(item.product) >= item.product.stock) {
      return false;
    }

    _items[index] = item.copyWith(quantity: item.quantity + 1);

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
    final prefs = await SharedPreferences.getInstance();

    final savedCart = prefs.getString(_storageKey);

    _items.clear();

    if (savedCart != null) {
      try {
        final decoded = jsonDecode(savedCart);

        if (decoded is List) {
          for (final entry in decoded) {
            if (entry is! Map) continue;

            final productId = entry['product_id'].toString();

            final matches = products.where(
              (product) => product.id.toString() == productId,
            );

            if (matches.isEmpty) continue;

            final product = matches.first;

            final savedQuantity = (entry['quantity'] as num?)?.toInt() ?? 1;

            final available = product.stock - quantityForProduct(product);

            if (available <= 0 || savedQuantity <= 0) {
              continue;
            }

            final quantity = savedQuantity > available
                ? available
                : savedQuantity;

            _items.add(
              CartItem(
                product: product,
                grind: entry['grind']?.toString() ?? 'Whole beans',
                quantity: quantity.toInt(),
              ),
            );
          }
        }
      } catch (error) {
        debugPrint('Unable to restore cart: $error');
      }
    }

    _isLoaded = true;

    notifyListeners();
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(_items.map((item) => item.toJson()).toList());

    await prefs.setString(_storageKey, encoded);
  }
}
