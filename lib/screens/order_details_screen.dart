import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/order.dart';
import '../models/perk.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../providers/passport_provider.dart';
import '../providers/perks_provider.dart';
import '../services/perks_service.dart';
import '../theme/app_colors.dart';
import '../widgets/theme_toggle_button.dart';

class OrderDetailsScreen extends StatelessWidget {
  final CoffeeOrder order;

  const OrderDetailsScreen({super.key, required this.order});

  String _money(num amount) {
    return '${NumberFormat('#,###', 'en_US').format(amount)} ₸';
  }

  Color _statusColor() {
    switch (order.status) {
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      case 'Preparing':
        return Colors.orange;
      case 'Shipped':
        return Colors.blue;
      default:
        return AppColors.lavender;
    }
  }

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
          constraints: const BoxConstraints(maxWidth: 650),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor().withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          order.status,
                          style: TextStyle(
                            color: _statusColor(),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _sectionTitle(
                context,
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
                                    '${_money(order.items[i].unitPrice)}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _money(order.items[i].subtotal),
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

              if (!order.isDelivered &&
                  !order.isCancelled &&
                  order.items.any((i) => i.productId == 10001)) ...[
                const Text(
                  'Mystery Box stamps unlock after receipt, so your surprise stays secret.',
                ),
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

              _sectionTitle(
                context,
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

              _sectionTitle(
                context,
                'Payment summary',
                Icons.receipt_long_outlined,
              ),

              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _priceRow('Subtotal', _money(order.subtotal)),
                      if (order.discountAmount > 0)
                        _priceRow(
                          'Discount',
                          '-${_money(order.discountAmount)}',
                        ),
                      if (order.rewardCode != null &&
                          order.rewardCode != 'passport5')
                        _priceRow(
                          RewardOffer.labelFor(order.rewardCode!),
                          'Free',
                        ),
                      _priceRow(
                        'Delivery',
                        order.deliveryFee == 0
                            ? 'Free'
                            : _money(order.deliveryFee),
                      ),
                      const Divider(height: 24),
                      _priceRow('Total', _money(order.total), emphasized: true),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              if (!order.isCancelled)
                Card(
                  color: AppColors.lavender.withValues(alpha: 0.15),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.lavender,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Coffee with a cause',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${_money(order.charityAmount)} '
                                'allocated to our cat charity '
                                'initiative.',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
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

  Widget _sectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.lavender),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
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

  Widget _priceRow(String label, String value, {bool emphasized = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: emphasized ? 18 : 14,
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: emphasized ? 22 : 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
