import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/cart_item.dart';
import '../models/order.dart';

class OrderService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<String> placeOrder({
    required String customerName,
    required String phone,
    required String deliveryAddress,
    required String paymentMethod,
    required List<CartItem> items,
    required String requestId,
    String? rewardCode,
  }) async {
    if (_client.auth.currentUser == null) {
      throw Exception('Please log in before placing an order.');
    }

    if (items.isEmpty) {
      throw Exception('Your cart is empty.');
    }

    final cartData = items.map((item) {
      return {
        'product_id': item.product.id,
        'quantity': item.quantity,
        'grind': item.actualGrind,
        if (item.product.isMystery) 'roast_preference': item.roastPreference,
        if (item.product.isMystery)
          'prioritize_origins': item.prioritizeOrigins,
      };
    }).toList();

    final response = await _client.rpc(
      'place_order_perks',
      params: {
        'p_customer_name': customerName.trim(),
        'p_phone': phone.trim(),
        'p_delivery_address': deliveryAddress.trim(),
        'p_payment_method': paymentMethod,
        'p_items': cartData,
        'p_request_id': requestId,
        'p_reward_code': rewardCode,
      },
    );

    if (response is! String || response.isEmpty) {
      throw Exception('Unable to confirm the order. Please try again.');
    }

    return response;
  }

  Future<List<CoffeeOrder>> fetchOrders() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      return [];
    }

    final response = await _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return response.map((item) => CoffeeOrder.fromJson(item)).toList();
  }

  Future<CoffeeOrder> fetchOrderById(String orderId) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('Please log in.');
    }

    final response = await _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('id', orderId)
        .eq('user_id', user.id)
        .single();

    return CoffeeOrder.fromJson(response);
  }
}
