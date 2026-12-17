import '../widgets/checkout/order_summary_widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../utils/currency_format.dart';
import '../widgets/checkout/cart_item_card.dart';
import '../widgets/common/empty_state.dart';
import 'auth_screen.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback onExplore;

  const CartScreen({super.key, required this.onExplore});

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
        ResponsiveSections(
          first: [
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
              '${cart.itemCount} ${cart.itemCount == 1 ? 'package' : 'packages'} · '
              '${cart.uniqueItemCount} ${cart.uniqueItemCount == 1 ? 'selection' : 'selections'}',
              style: theme.textTheme.bodySmall,
            ),

            const SizedBox(height: 16),

            for (final item in cart.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CartItemCard(item: item, cart: cart),
              ),

            const SizedBox(height: 12),
          ],
          second: [
            DeliveryProgressCard(remaining: remaining, progress: progress),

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

                    OrderPriceRow('Subtotal', formatKzt(subtotal)),

                    const SizedBox(height: 10),

                    OrderPriceRow(
                      'Delivery',
                      delivery == 0 ? 'Free' : formatKzt(delivery),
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
                        Expanded(
                          child: Text(
                            formatKzt(total),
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

                    CharityCard(
                      amount: charity,
                      message: 'Included in your purchase at no extra cost.',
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
        ),
      ],
    );
  }
}
