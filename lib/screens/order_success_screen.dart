import '../widgets/checkout/order_summary_widgets.dart';
import 'package:flutter/material.dart';
import '../theme/app_layout.dart';

import '../models/order.dart';
import '../models/perk.dart';
import '../theme/app_colors.dart';
import '../utils/currency_format.dart';
import '../widgets/common/theme_toggle_button.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final CoffeeOrder? order;

  const OrderSuccessScreen({super.key, required this.orderId, this.order});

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
          constraints: const BoxConstraints(maxWidth: AppLayout.detailWidth),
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

                        OrderPriceRow('Items', '${order!.itemCount}'),

                        OrderPriceRow('Payment', order!.paymentMethod),
                        if (order!.discountAmount > 0)
                          OrderPriceRow(
                            'Discount',
                            '-${formatKzt(order!.discountAmount)}',
                          ),
                        if (order!.rewardCode != null &&
                            order!.rewardCode != 'passport5')
                          OrderPriceRow(
                            RewardOffer.labelFor(order!.rewardCode!),
                            'Free',
                          ),

                        OrderPriceRow(
                          'Delivery',
                          order!.deliveryFee == 0
                              ? 'Free'
                              : formatKzt(order!.deliveryFee),
                        ),

                        const Divider(height: 24),

                        OrderPriceRow(
                          'Total',
                          formatKzt(order!.total),
                          emphasized: true,
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              if (order != null) ...[
                const SizedBox(height: 16),

                CharityCard(
                  amount: order!.charityAmount,
                  message:
                      'Allocated to our cat charity initiative at no extra cost.',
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
}
