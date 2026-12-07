import 'package:flutter/material.dart';
import '../theme/app_layout.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../models/perk.dart';
import '../models/product.dart';
import '../providers/order_provider.dart';
import '../providers/passport_provider.dart';
import '../providers/perks_provider.dart';
import '../services/perks_service.dart';
import '../theme/app_colors.dart';
import '../utils/currency_format.dart';
import '../widgets/checkout/order_summary_widgets.dart';
import '../widgets/common/theme_toggle_button.dart';

class OrderDetailsScreen extends StatelessWidget {
  final CoffeeOrder order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order details'),
        actions: const [ThemeToggleButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.detailWidth),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.orderNumber,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormat(
                          'dd MMMM yyyy · HH:mm',
                        ).format(order.createdAt),
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      OrderStatusBadge(order.status),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const OrderSectionTitle(
                'Your coffee',
                Icons.shopping_bag_outlined,
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (int i = 0; i < order.items.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.lavender.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.coffee_rounded,
                                color: AppColors.lavender,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.items[i].productName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.items[i].optionsLabel,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${order.items[i].quantity} × '
                                    '${formatKzt(order.items[i].unitPrice)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              formatKzt(order.items[i].subtotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        if (i < order.items.length - 1)
                          const Divider(height: 28),
                      ],
                    ],
                  ),
                ),
              ),

              if (const [
                'Confirmed',
                'Preparing',
                'Shipped',
              ].contains(order.status)) ...[
                const SizedBox(height: 16),
                if (order.items.any((i) => i.productId == Product.mysteryId))
                  const Text(
                    'Mystery Box stamps unlock after receipt, so your surprise stays secret.',
                  ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () async {
                    final orders = context.read<OrderProvider>();
                    final passport = context.read<PassportProvider>();
                    final perks = context.read<PerksProvider>();
                    try {
                      await PerksService().confirmReceived(order.id);
                      await Future.wait([
                        orders.loadOrders(),
                        passport.loadStamps(),
                        perks.refresh(),
                      ]);
                      if (context.mounted) Navigator.of(context).pop();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(e.toString())));
                      }
                    }
                  },
                  child: const Text('Confirm received (demo)'),
                ),
              ],
              const SizedBox(height: 24),

              const OrderSectionTitle(
                'Delivery information',
                Icons.local_shipping_outlined,
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _informationRow(
                        context,
                        Icons.person_outline,
                        'Customer',
                        order.customerName,
                      ),
                      const Divider(height: 28),
                      _informationRow(
                        context,
                        Icons.phone_outlined,
                        'Phone number',
                        order.phone,
                      ),
                      const Divider(height: 28),
                      _informationRow(
                        context,
                        Icons.location_on_outlined,
                        'Delivery address',
                        order.deliveryAddress,
                      ),
                      const Divider(height: 28),
                      _informationRow(
                        context,
                        Icons.payments_outlined,
                        'Payment method',
                        order.paymentMethod,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const OrderSectionTitle(
                'Payment summary',
                Icons.receipt_long_outlined,
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      OrderPriceRow('Subtotal', formatKzt(order.subtotal)),
                      if (order.discountAmount > 0)
                        OrderPriceRow(
                          'Discount',
                          '-${formatKzt(order.discountAmount)}',
                        ),
                      if (order.rewardCode != null &&
                          order.rewardCode != 'passport5')
                        OrderPriceRow(
                          RewardOffer.labelFor(order.rewardCode!),
                          'Free',
                        ),
                      OrderPriceRow(
                        'Delivery',
                        order.deliveryFee == 0
                            ? 'Free'
                            : formatKzt(order.deliveryFee),
                      ),
                      const Divider(height: 24),
                      OrderPriceRow(
                        'Total',
                        formatKzt(order.total),
                        emphasized: true,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              if (!order.isCancelled)
                CharityCard(
                  amount: order.charityAmount,
                  message:
                      'Allocated to our cat charity initiative at no extra cost.',
                ),

              const SizedBox(height: 20),

              Text(
                'Demonstration order. No real payment '
                'or delivery has taken place.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _informationRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.lavender),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }
}
