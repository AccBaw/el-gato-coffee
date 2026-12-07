import 'order_item.dart';

class CoffeeOrder {
  final String id;
  final String userId;
  final String customerName;
  final String phone;
  final String deliveryAddress;
  final String paymentMethod;
  final int subtotal;
  final int discountAmount;
  final String? rewardCode;
  final int deliveryFee;
  final int total;
  final int charityAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderItem> items;

  const CoffeeOrder({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.subtotal,
    this.discountAmount = 0,
    this.rewardCode,
    required this.deliveryFee,
    required this.total,
    required this.charityAmount,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  String get orderNumber {
    return 'EG-${id.substring(0, 8).toUpperCase()}';
  }

  int get itemCount {
    return items.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  bool get hasFreeDelivery => deliveryFee == 0;

  bool get isDelivered => status == 'Delivered';

  bool get isCancelled => status == 'Cancelled';

  factory CoffeeOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['order_items'] as List<dynamic>? ?? [];

    return CoffeeOrder(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      customerName: json['customer_name'] as String,
      phone: json['phone'] as String,
      deliveryAddress: json['delivery_address'] as String,
      paymentMethod: json['payment_method'] as String,
      subtotal: (json['subtotal'] as num).toInt(),
      discountAmount: (json['discount_amount'] as num?)?.toInt() ?? 0,
      rewardCode: json['reward_code'] as String?,
      deliveryFee: (json['delivery_fee'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      charityAmount: (json['charity_amount'] as num).toInt(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      items: List.unmodifiable(
        rawItems.map(
          (item) => OrderItem.fromJson(Map<String, dynamic>.from(item as Map)),
        ),
      ),
    );
  }
}
