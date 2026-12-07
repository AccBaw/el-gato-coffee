import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/product.dart';
import '../../theme/app_layout.dart';
import '../../utils/freshness.dart';

class FreshnessInfo extends StatelessWidget {
  final Product product;
  const FreshnessInfo({super.key, required this.product});
  static const colors = [
    Color(0xFFBAA3D5),
    Color(0xFF83A88C),
    Color(0xFFFFC067),
    Color(0xFFEEA4A0),
  ];
  static const labels = ['0–6 days', '7–30 days', '31–60 days', '61+ days'];
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = product.roastDate;
    final days = roastAgeDays(date, DateTime.now());
    final stage = freshnessStage(days);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/images/perks/freshness.png',
                  width: AppLayout.perkIcon(context),
                  height: AppLayout.perkIcon(context),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Coffee freshness',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        stage?.label ?? 'Roast date not available',
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (days != null)
                        Text(
                          '$days ${days == 1 ? 'day' : 'days'}',
                          style: theme.textTheme.titleMedium,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (stage != null && date != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  for (var i = 0; i < colors.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Column(
                          children: [
                            Icon(
                              Icons.arrow_drop_down,
                              size: 22,
                              color: stage.index == i
                                  ? theme.colorScheme.onSurface
                                  : Colors.transparent,
                            ),
                            Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: colors[i],
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < colors.length; i++)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, color: colors[i], size: 9),
                        const SizedBox(width: 5),
                        Text(
                          '${FreshnessStage.values[i].label} · ${labels[i]}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${product.roastDateIsDemo ? 'Demo roast date' : 'Roasted'}: ${DateFormat('dd MMM yyyy').format(date)}',
              ),
            ] else
              const Text('No verified roast date recorded.'),
            const SizedBox(height: 6),
            Text(
              'Quality guide, not an expiration date.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
