import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  String _selectedRoast = 'All';
  String _searchQuery = '';

  List<Product> get products => List.unmodifiable(_products);

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedRoast => _selectedRoast;
  String get searchQuery => _searchQuery;

  List<Product> get featuredProducts {
    return _products
        .where((product) => product.isFeatured && !product.isMystery)
        .toList();
  }

  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    return _products.where((product) {
      final matchesRoast =
          _selectedRoast == 'All' || product.roast == _selectedRoast;

      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.country.toLowerCase().contains(query) ||
          product.region.toLowerCase().contains(query) ||
          product.tastingNotes.any(
            (note) => note.toLowerCase().contains(query),
          );

      return !product.isMystery && matchesRoast && matchesSearch;
    }).toList();
  }

  Future<void> loadProducts() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _service.fetchProducts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setRoast(String roast) {
    _selectedRoast = roast;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _selectedRoast = 'All';
    _searchQuery = '';
    notifyListeners();
  }

  Product? getProductById(int id) {
    for (final product in _products) {
      if (product.id == id) {
        return product;
      }
    }

    return null;
  }
}
