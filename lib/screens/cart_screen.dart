import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../providers/order_provider.dart';

import '../theme/app_colors.dart';
import '../widgets/empty_state.dart';

import 'auth_screen.dart';
import 'checkout_screen.dart';
import 'product_details_screen.dart';
import 'mystery_box_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback onExplore;

  const CartScreen({super.key, required this.onExplore});

  String _formatPrice(num price) {
    final formatted = price.round().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ' ',
    );

    return '$formatted ₸';
  }

  Future<void> _openCheckout(BuildContext context) async {
    final auth = context.read<AuthProvider>();

    if (!auth.isAuthenticated) {
      auth.clearMessages();

      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
    }

    if (!context.mounted) return;

    if (!context.read<AuthProvider>().isAuthenticated) {
      return;
    }

    if (context.read<CartProvider>().isEmpty) {
      return;
    }

    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));

    if (!context.mounted) return;

    await context.read<ProductProvider>().loadProducts();
  }

  Future<void> _clearCart(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear your cart?'),
          content: const Text(
            'All coffee items will be removed from your cart.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Clear cart'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      context.read<CartProvider>().clearCart();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final products = context.watch<ProductProvider>();
    final orders = context.watch<OrderProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    if (!cart.isLoaded) {
      if (products.error != null) {
        return EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Unable to restore your cart',
          description: 'Check your internet connection.',
          buttonText: 'Try again',
          onPressed: () {
            products.loadProducts();
          },
        );
      }

      return const Center(child: CircularProgressIndicator());
    }

    if (cart.isEmpty) {
      return EmptyState(
        icon: Icons.shopping_bag_outlined,
        title: 'Your coffee bag is empty',
        description: 'Find your next favorite coffee in our catalogue.',
        buttonText: 'Find your coffee',
        onPressed: onExplore,
      );
    }

    final subtotal = cart.subtotal;

    final delivery = orders.calculateDelivery(subtotal);

    final total = orders.calculateTotal(subtotal);

    final charity = orders.calculateCharity(subtotal);

    final remaining = orders.remainingForFreeDelivery(subtotal);

    final progress = (subtotal / OrderProvider.freeDeliveryThreshold)
        .clamp(0.0, 1.0)
        .toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your coffee bag',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            TextButton(
              onPressed: () => _clearCart(context),
              child: const Text('Clear all'),
            ),
          ],
        ),

        const SizedBox(height: 4),

        Text(
          '${cart.itemCount} bags · '
          '${cart.uniqueItemCount} selections',
          style: theme.textTheme.bodySmall,
        ),

        const SizedBox(height: 16),

        for (final item in cart.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _cartItem(context, item, cart),
          ),

        const SizedBox(height: 12),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_shipping_outlined,
                      color: AppColors.lavender,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        remaining == 0
                            ? 'Free delivery unlocked!'
                            : '${_formatPrice(remaining)} '
                                  'until free delivery',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: AppColors.lavender,
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order summary',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 18),

                _summaryRow('Subtotal', _formatPrice(subtotal)),

                const SizedBox(height: 10),

                _summaryRow(
                  'Delivery',
                  delivery == 0 ? 'Free' : _formatPrice(delivery),
                ),

                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        _formatPrice(total),
                        textAlign: TextAlign.right,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.lavender,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${_formatPrice(charity)} allocated '
                          'to our cat charity initiative '
                          'at no extra cost.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: orders.isPlacingOrder
                        ? null
                        : () => _openCheckout(context),
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text(
                      auth.isAuthenticated
                          ? 'Proceed to checkout'
                          : 'Log in to checkout',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.honey,
                      foregroundColor: AppColors.plum,
                      minimumSize: const Size(double.infinity, 52),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onExplore,
                    child: const Text('Continue shopping'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _cartItem(BuildContext context, CartItem item, CartProvider cart) {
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
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => item.product.isMystery
                        ? const MysteryBoxScreen()
                        : ProductDetailsScreen(
                            product: latestProduct ?? item.product,
                          ),
                  ),
                );
              },
              child: Container(
                width: 82,
                height: 120,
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

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _quantityButton(context, Icons.remove_rounded, () {
                        cart.decreaseQuantity(item.key);
                      }),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${item.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),

                      _quantityButton(
                        context,
                        Icons.add_rounded,
                        cart.quantityForProduct(item.product) < availableStock
                            ? () {
                                cart.increaseQuantity(item.key);
                              }
                            : null,
                      ),
                    ],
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
                    _formatPrice(item.subtotal),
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

  Widget _quantityButton(
    BuildContext context,
    IconData icon,
    VoidCallback? onPressed,
  ) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 38,
      height: 38,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: theme.scaffoldBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: Icon(icon, size: 19),
      ),
    );
  }
}
