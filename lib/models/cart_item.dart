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

  String get actualGrind => grind.split('|').first;
  String get roastPreference =>
      grind.split('|').length > 1 ? grind.split('|')[1] : 'Surprise me';
  bool get prioritizeOrigins =>
      grind.split('|').length > 2 && grind.split('|')[2] == 'true';
  String get optionsLabel => product.isMystery
      ? '$actualGrind · $roastPreference${prioritizeOrigins ? " · New origins preferred" : ""}'
      : grind;
  String get key => '${product.id}_$grind';
  double get subtotal => product.price.toDouble() * quantity;

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      grind: grind,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
    'product_id': product.id.toString(),
    'grind': grind,
    'quantity': quantity,
  };
}
