import 'product.dart';

class CartItem {
  final Product product;
  final String grind;
  final int quantity;

  const CartItem({
    required this.product,
    required this.grind,
    required this.quantity,
  });

  String get key => '${product.id}_$grind';

  double get subtotal => product.price.toDouble() * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      grind: grind,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': product.id.toString(),
      'grind': grind,
      'quantity': quantity,
    };
  }
}
