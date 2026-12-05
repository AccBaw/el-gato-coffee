class OrderItem {
  final String id;
  final String orderId;
  final int productId;
  final String productName;
  final String grind;
  final int quantity;
  final int unitPrice;

  const OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.grind,
    required this.quantity,
    required this.unitPrice,
  });

  int get subtotal => unitPrice * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      productId: (json['product_id'] as num).toInt(),
      productName: json['product_name'] as String,
      grind: json['grind'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unit_price'] as num).toInt(),
    );
  }
}
