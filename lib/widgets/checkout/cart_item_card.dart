import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../catalogue/catalogue_products.dart';
import '../catalogue/product_options.dart';
import '../../utils/currency_format.dart';

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final CartProvider cart;

  const CartItemCard({super.key, required this.item, required this.cart});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final latestProduct = context.read<ProductProvider>().getProductById(
      item.product.id,
    );

    final stock = latestProduct?.stock ?? item.product.stock;
    final availableStock = item.product.isMystery && stock > 10 ? 10 : stock;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => openProduct(context, latestProduct ?? item.product),
              child: Container(
                width: 90,
                height: 132,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(
                  item.product.imageFront,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.product.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove item',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          cart.removeItem(item.key);
                        },
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                      ),
                    ],
                  ),

                  Text(
                    '${item.optionsLabel} · ${item.product.weight} g',
                    style: theme.textTheme.bodySmall,
                  ),

                  const SizedBox(height: 5),

                  Text(
                    item.product.formattedPrice,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: 10),

                  QuantitySelector(
                    quantity: item.quantity,
                    onDecrease: () => cart.decreaseQuantity(item.key),
                    onIncrease:
                        cart.quantityForProduct(item.product) <
                                availableStock &&
                            (!item.product.isMystery ||
                                cart.canAddMysteryBoxes(1))
                        ? () => cart.increaseQuantity(item.key)
                        : null,
                  ),

                  if (cart.quantityForProduct(item.product) >
                      availableStock) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Only $availableStock available',
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  Text(
                    formatKzt(item.subtotal),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
