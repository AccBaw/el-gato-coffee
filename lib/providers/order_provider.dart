import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../utils/order_request_errors.dart';
import '../utils/order_pricing.dart' as pricing;

class OrderProvider extends ChangeNotifier {
  final OrderService _service = OrderService();

  final Uuid _uuid = const Uuid();

  List<CoffeeOrder> _orders = [];

  CoffeeOrder? _latestOrder;

  String? _confirmedOrderId;
  String? _userId;

  String? _pendingRequestId;
  String? _pendingRequestSignature;

  bool _isLoading = false;
  bool _isPlacingOrder = false;
  bool _isLoaded = false;

  String? _error;
  String? _checkoutError;

  int _sessionVersion = 0;

  static const int standardDeliveryFee = pricing.standardDeliveryFee;
  static const int freeDeliveryThreshold = pricing.freeDeliveryThreshold;

  static const double charityRate = pricing.charityRate;

  List<CoffeeOrder> get orders => List.unmodifiable(_orders);

  CoffeeOrder? get latestOrder => _latestOrder;

  String? get confirmedOrderId => _confirmedOrderId;

  bool get isLoading => _isLoading;

  bool get isPlacingOrder => _isPlacingOrder;

  bool get isLoaded => _isLoaded;

  String? get error => _error;

  String? get checkoutError => _checkoutError;

  bool get isEmpty => _orders.isEmpty;

  int get orderCount => _orders.length;

  int get totalSpent {
    return _orders
        .where((order) => !order.isCancelled)
        .fold<int>(0, (sum, order) => sum + order.total);
  }

  int get totalCharity {
    return _orders
        .where((order) => !order.isCancelled)
        .fold<int>(0, (sum, order) => sum + order.charityAmount);
  }

  int calculateDelivery(num subtotal) => pricing.deliveryFeeFor(subtotal);
  int calculateTotal(num subtotal) => pricing.checkoutTotal(subtotal, null);
  int calculateCharity(num subtotal) => pricing.charityFor(subtotal);
  int remainingForFreeDelivery(num subtotal) =>
      pricing.remainingForFreeDelivery(subtotal);

  void setUser(String? userId) {
    if (_userId == userId) return;

    _sessionVersion++;

    _userId = userId;

    _orders = [];
    _latestOrder = null;
    _confirmedOrderId = null;

    _pendingRequestId = null;
    _pendingRequestSignature = null;

    _error = null;
    _checkoutError = null;

    _isLoading = false;
    _isPlacingOrder = false;
    _isLoaded = false;

    notifyListeners();

    if (userId != null) {
      loadOrders();
    }
  }

  Future<void> loadOrders() async {
    if (_userId == null || _isLoading) {
      return;
    }

    final version = _sessionVersion;

    _isLoading = true;
    _error = null;

    notifyListeners();

    try {
      final result = await _service.fetchOrders();

      if (version != _sessionVersion) return;

      final merged = <String, CoffeeOrder>{
        for (final order in _orders) order.id: order,
        for (final order in result) order.id: order,
      };

      _orders = merged.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _isLoaded = true;
    } catch (e) {
      if (version != _sessionVersion) return;

      _error = _formatError(e);
    } finally {
      if (version == _sessionVersion) {
        _isLoading = false;

        notifyListeners();
      }
    }
  }

  String _createRequestSignature({
    required String customerName,
    required String phone,
    required String deliveryAddress,
    required String paymentMethod,
    required List<CartItem> items,
    String? rewardCode,
  }) {
    final sortedItems = items.map((item) {
      return {
        'product_id': item.product.id,
        'grind': item.grind,
        'quantity': item.quantity,
      };
    }).toList();

    sortedItems.sort((a, b) {
      final productComparison = (a['product_id'] as int).compareTo(
        b['product_id'] as int,
      );

      if (productComparison != 0) {
        return productComparison;
      }

      return (a['grind'] as String).compareTo(b['grind'] as String);
    });

    return jsonEncode({
      'user_id': _userId,
      'customer_name': customerName.trim(),
      'phone': phone.trim(),
      'delivery_address': deliveryAddress.trim(),
      'payment_method': paymentMethod,
      'items': sortedItems,
      'reward_code': rewardCode,
    });
  }

  Future<String?> placeOrder({
    required String customerName,
    required String phone,
    required String deliveryAddress,
    required String paymentMethod,
    required List<CartItem> items,
    String? rewardCode,
  }) async {
    if (_isPlacingOrder) return null;

    if (_userId == null) {
      _checkoutError = 'Please log in before placing an order.';

      notifyListeners();

      return null;
    }

    if (items.isEmpty) {
      _checkoutError = 'Your cart is empty.';

      notifyListeners();

      return null;
    }

    final version = _sessionVersion;

    final submittedItems = List<CartItem>.of(items);

    final signature = _createRequestSignature(
      customerName: customerName,
      phone: phone,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      items: submittedItems,
      rewardCode: rewardCode,
    );

    if (_pendingRequestId != null && _pendingRequestSignature != signature) {
      _checkoutError =
          'A previous checkout has not been resolved. '
          'Restore the original order details and retry '
          'before submitting a different order.';

      notifyListeners();

      return null;
    }

    _pendingRequestId ??= _uuid.v4();
    _pendingRequestSignature = signature;

    final requestId = _pendingRequestId!;

    _isPlacingOrder = true;
    _checkoutError = null;
    _latestOrder = null;
    _confirmedOrderId = null;

    notifyListeners();

    try {
      final orderId = await _service.placeOrder(
        customerName: customerName,
        phone: phone,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        items: submittedItems,
        rewardCode: rewardCode,
        requestId: requestId,
      );

      if (version != _sessionVersion) return null;

      _confirmedOrderId = orderId;

      _pendingRequestId = null;
      _pendingRequestSignature = null;

      try {
        final order = await _service.fetchOrderById(orderId);

        if (version != _sessionVersion) return null;

        _latestOrder = order;

        _orders.removeWhere((existing) => existing.id == order.id);

        _orders.insert(0, order);
      } catch (_) {
        if (version != _sessionVersion) return null;

        _error =
            'Order confirmed. Refresh order history '
            'to retrieve its details.';
      }

      return orderId;
    } catch (e) {
      if (version != _sessionVersion) return null;

      if (e is PostgrestException && isRejectedOrderCode(e.code)) {
        _pendingRequestId = null;
        _pendingRequestSignature = null;
      }

      _checkoutError = _formatError(e);

      return null;
    } finally {
      if (version == _sessionVersion) {
        _isPlacingOrder = false;

        notifyListeners();
      }
    }
  }

  Future<CoffeeOrder> fetchOrderById(String orderId) {
    return _service.fetchOrderById(orderId);
  }

  String _formatError(Object error) {
    if (error is PostgrestException) {
      if (error.code == '23514') {
        return 'The order could not be accepted. Review your items and reward, then retry.';
      }
      if (error.code == 'P0001') return error.message;
      if (isRejectedOrderCode(error.code)) {
        return 'The order was rejected. Check your details and try again.';
      }
      return 'Unable to confirm the order. Retry with the same order details.';
    }

    if (error is AuthException) {
      return error.message;
    }

    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }

    return 'Unable to confirm the order. '
        'Check your connection and retry '
        'using the same order details.';
  }
}
