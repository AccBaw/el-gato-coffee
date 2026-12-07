import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import '../../theme/order_status_colors.dart';
import '../../utils/currency_format.dart';

class OrderSectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const OrderSectionTitle(this.title, this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.lavender, size: 30),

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
}

class OrderPriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const OrderPriceRow(
    this.label,
    this.value, {
    super.key,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
                fontSize: emphasized ? 18 : 14,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: emphasized ? 22 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CharityCard extends StatelessWidget {
  final num? amount;
  final String message;
  const CharityCard({super.key, this.amount, required this.message});
  @override
  Widget build(BuildContext context) => Card(
    color: AppColors.lavender.withValues(alpha: .15),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Image.asset(
            'assets/images/perks/cat_charity.png',
            width: AppLayout.perkIcon(context),
            height: AppLayout.perkIcon(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (amount != null) ...[
                  Text(
                    '${formatKzt(amount!)} for our cat charity',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                ],
                Text(message),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class DeliveryProgressCard extends StatelessWidget {
  final num remaining;
  final double progress;
  const DeliveryProgressCard({
    super.key,
    required this.remaining,
    required this.progress,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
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
                      : '${formatKzt(remaining)} until free delivery',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: AppColors.lavender,
            ),
          ),
        ],
      ),
    ),
  );
}

class OrderStatusBadge extends StatelessWidget {
  final String status;
  const OrderStatusBadge(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final color = orderStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
