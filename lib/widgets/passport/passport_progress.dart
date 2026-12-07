import 'package:flutter/material.dart';
import 'passport_palette.dart';
import 'package:provider/provider.dart';
import '../../providers/perks_provider.dart';

class PassportProgress extends StatelessWidget {
  final int collectedCount, totalStamps, totalPurchased;
  final bool isAuthenticated, isLoaded;
  const PassportProgress({
    super.key,
    required this.collectedCount,
    required this.totalStamps,
    required this.totalPurchased,
    this.isAuthenticated = false,
    this.isLoaded = false,
  });
  @override
  Widget build(BuildContext context) {
    final p = PassportPalette.of(context);
    final perks = context.watch<PerksProvider>();
    const codes = ['badge', 'passport5', 'passport_drip', 'passport_merch'];
    final progress = totalStamps == 0
        ? 0.0
        : (collectedCount / totalStamps).clamp(0.0, 1.0).toDouble();
    final known = !isAuthenticated || isLoaded;
    const milestones = [1, 3, 5, 10];
    const rewards = [
      'First Brew badge',
      '5% coffee discount',
      'Free drip coffee box',
      'Exclusive EL GATO merchandise',
    ];
    const icons = [
      Icons.verified_outlined,
      Icons.local_offer_outlined,
      Icons.coffee_outlined,
      Icons.card_giftcard,
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your coffee journey',
            style: TextStyle(
              color: p.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                known ? '$collectedCount / $totalStamps' : 'Updating…',
                style: TextStyle(
                  color: p.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                known
                    ? '${(progress * 100).round()}% explored'
                    : 'Checking collection',
                style: TextStyle(color: p.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: known ? progress : null,
            minHeight: 8,
            color: p.ink,
            backgroundColor: p.border.withValues(alpha: .35),
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final n in milestones)
                Expanded(
                  child: Column(
                    children: [
                      Icon(
                        known && collectedCount >= n
                            ? Icons.check_circle
                            : Icons.lock_outline,
                        color: p.ink,
                        size: 20,
                      ),
                      Text(
                        '$n stamps',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Passport rewards',
            style: TextStyle(
              color: p.ink,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          for (var i = 0; i < milestones.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Icon(icons[i], color: p.ink, size: 25),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rewards[i],
                          style: TextStyle(
                            color: p.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          !known
                              ? 'Checking eligibility'
                              : collectedCount >= milestones[i]
                              ? (i == 0
                                    ? 'Unlocked'
                                    : (perks.redeemed.contains(codes[i])
                                          ? 'Redeemed'
                                          : perks.loading || perks.error != null
                                          ? 'Checking reward status'
                                          : 'Available at checkout'))
                              : 'Collect ${milestones[i] - collectedCount} more stamp${milestones[i] - collectedCount == 1 ? '' : 's'}',
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    known && collectedCount >= milestones[i]
                        ? Icons.check_circle_outline
                        : Icons.lock_outline,
                    color: p.ink,
                    size: 19,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Text(
            known
                ? '$totalPurchased bags purchased · $collectedCount coffee varieties discovered'
                : 'Collection totals unavailable',
            style: TextStyle(color: p.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
