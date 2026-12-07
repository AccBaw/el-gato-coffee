import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/order.dart';
import '../models/perk.dart';
import '../theme/app_colors.dart';
import '../widgets/theme_toggle_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final CoffeeOrder? order;

  const OrderSuccessScreen({super.key, required this.orderId, this.order});

  String _money(int amount) {
    return '${NumberFormat('#,###', 'en_US').format(amount)} ₸';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final orderNumber = 'EG-${orderId.substring(0, 8).toUpperCase()}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order confirmed'),
        automaticallyImplyLeading: false,
        actions: const [ThemeToggleButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 24),

              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.honey.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.lavender,
                    size: 64,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Thank you for your order!',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Your next coffee adventure is on its way.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),

              const SizedBox(height: 28),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order number', style: theme.textTheme.bodySmall),

                      const SizedBox(height: 6),

                      SelectableText(
                        orderNumber,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Chip(
                        avatar: Icon(Icons.check_circle_outline, size: 18),
                        label: Text('Confirmed'),
                      ),

                      if (order != null) ...[
                        const Divider(height: 32),

                        _detail(context, 'Items', '${order!.itemCount}'),

                        _detail(context, 'Payment', order!.paymentMethod),
                        if (order!.discountAmount > 0)
                          _detail(
                            context,
                            'Discount',
                            '-${_money(order!.discountAmount)}',
                          ),
                        if (order!.rewardCode != null &&
                            order!.rewardCode != 'passport5')
                          _detail(
                            context,
                            RewardOffer.labelFor(order!.rewardCode!),
                            'Free',
                          ),

                        _detail(
                          context,
                          'Delivery',
                          order!.deliveryFee == 0
                              ? 'Free'
                              : _money(order!.deliveryFee),
                        ),

                        const Divider(height: 24),

                        _detail(
                          context,
                          'Total',
                          _money(order!.total),
                          emphasized: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              if (order != null) ...[
                const SizedBox(height: 16),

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
                                '${_money(order!.charityAmount)} '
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
              ],

              const SizedBox(height: 24),

              Text(
                'You can find your order details '
                'in your profile order history.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),

              const SizedBox(height: 8),

              Text(
                'This is a demonstration order. '
                'No payment has been collected.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),

              const SizedBox(height: 28),

              FilledButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.honey,
                  foregroundColor: AppColors.plum,
                  minimumSize: const Size(double.infinity, 54),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(
    BuildContext context,
    String label,
    String value, {
    bool emphasized = false,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: emphasized
                  ? theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    )
                  : theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
