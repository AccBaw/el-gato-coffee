import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../utils/catalogue_filter.dart';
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

  List<Product> get filteredProducts =>
      filterCatalogue(_products, _selectedRoast, _searchQuery);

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
    if (_selectedRoast == roast) return;
    _selectedRoast = roast;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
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
