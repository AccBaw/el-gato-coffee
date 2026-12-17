import 'package:flutter/material.dart';
import '../theme/app_layout.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/perk.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/passport_provider.dart';
import '../providers/perks_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/common/theme_toggle_button.dart';
import '../widgets/perks/refill_details_dialog.dart';
import 'auth_screen.dart';

class PerksScreen extends StatelessWidget {
  const PerksScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final perks = context.watch<PerksProvider>();
    final catalogue = context.watch<ProductProvider>();
    final passport = context.watch<PassportProvider>();
    Future<void> run(
      Future<void> Function() action, {
      bool order = false,
    }) async {
      final orders = context.read<OrderProvider>();
      try {
        await action();
        if (order) {
          await Future.wait([
            orders.loadOrders(),
            passport.loadStamps(),
            catalogue.loadProducts(),
            perks.refresh(),
          ]);
        }
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Updated successfully')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rewards & refill'),
        actions: const [ThemeToggleButton()],
      ),
      body: !auth.isAuthenticated
          ? Center(
              child: FilledButton(
                onPressed: () {
                  auth.clearMessages();
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
                },
                child: const Text('Log in to manage perks'),
              ),
            )
          : RefreshIndicator(
              onRefresh: perks.refresh,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.splitWidth,
                  ),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(18),
                    children: [
                      if (perks.loading || perks.busy)
                        const LinearProgressIndicator(),
                      if (perks.error != null)
                        TextButton(
                          onPressed: perks.refresh,
                          child: const Text('Unable to load perks · Retry'),
                        ),
                      ResponsiveSections(
                        first: [
                          Text(
                            'Your rewards',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          for (final r in RewardOffer.offers)
                            Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    if (r.code == 'birthday_drip')
                                      Image.asset(
                                        'assets/images/perks/birthday.png',
                                        width: AppLayout.perkIcon(context),
                                        height: AppLayout.perkIcon(context),
                                      )
                                    else
                                      Icon(
                                        r.code == 'passport5'
                                            ? Icons.local_offer_outlined
                                            : r.code == 'passport_drip'
                                            ? Icons.coffee_outlined
                                            : Icons.card_giftcard,
                                        size: 42,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.label,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(switch (r.code) {
                                            'passport5' =>
                                              'Collect 3 Passport stamps',
                                            'passport_drip' =>
                                              'Collect 5 Passport stamps',
                                            'passport_merch' =>
                                              'Collect 10 Passport stamps',
                                            _ =>
                                              'Once per year during your birthday month',
                                          }),
                                          const SizedBox(height: 6),
                                          Text(
                                            perks.loading || perks.error != null
                                                ? 'Checking eligibility'
                                                : perks.redeemed.contains(
                                                    r.code,
                                                  )
                                                ? (r.code == 'birthday_drip'
                                                      ? 'Redeemed this year'
                                                      : 'Redeemed')
                                                : perks.available.any(
                                                    (a) => a.code == r.code,
                                                  )
                                                ? 'Available at checkout'
                                                : r.code == 'birthday_drip'
                                                ? (DateTime.tryParse(
                                                            auth.birthday ?? '',
                                                          ) ==
                                                          null
                                                      ? 'Set your birthday in Profile'
                                                      : 'Available during ${DateFormat('MMMM').format(DateTime.parse(auth.birthday!))}')
                                                : 'Locked',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Theme.of(
                                                    context,
                                                  ).colorScheme.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 24),
                        ],
                        second: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/images/perks/auto_refill.png',
                                width: AppLayout.perkIcon(context),
                                height: AppLayout.perkIcon(context),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Automatic refill',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Create a refill from a coffee product page. Each subscription uses its own saved delivery and payment details.',
                          ),
                          const SizedBox(height: 16),
                          if (perks.refills.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('No subscriptions yet'),
                            ),
                          for (final r in perks.refills)
                            Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      catalogue
                                              .getProductById(r.productId)
                                              ?.name ??
                                          'Coffee #${r.productId}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${r.quantity} bag(s) · ${r.grind} · Every ${r.intervalWeeks} weeks',
                                    ),
                                    const SizedBox(height: 8),
                                    const Divider(height: 24),
                                    Text(
                                      'Status: ${r.status}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: r.status == 'active'
                                            ? Theme.of(
                                                context,
                                              ).colorScheme.primary
                                            : Theme.of(
                                                context,
                                              ).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    if (r.status != 'cancelled')
                                      Text(
                                        'Next delivery: ${DateFormat('dd MMM yyyy').format(r.nextDelivery)}',
                                      ),
                                    const Divider(height: 24),
                                    if (r.details != null) ...[
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Delivery: ${r.details!.address}',
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.credit_card,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              'Payment: ${r.details!.paymentMethod}',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ] else if (r.status != 'cancelled')
                                      const Text(
                                        'Add delivery and payment details before simulation.',
                                      ),
                                    const Divider(height: 28),
                                    if (r.status != 'cancelled')
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          OutlinedButton(
                                            onPressed: perks.busy
                                                ? null
                                                : () async {
                                                    final details =
                                                        await showRefillDetailsDialog(
                                                          context,
                                                          name: auth.fullName,
                                                          initial: r.details,
                                                        );
                                                    if (details != null &&
                                                        context.mounted) {
                                                      await run(
                                                        () =>
                                                            perks.updateDetails(
                                                              r.id,
                                                              details,
                                                            ),
                                                      );
                                                    }
                                                  },
                                            child: Text(
                                              r.details == null
                                                  ? 'Add details'
                                                  : 'Edit details',
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: perks.busy
                                                ? null
                                                : () => run(
                                                    () => perks.setStatus(
                                                      r.id,
                                                      r.status == 'active'
                                                          ? 'paused'
                                                          : 'active',
                                                    ),
                                                  ),
                                            child: Text(
                                              r.status == 'active'
                                                  ? 'Pause'
                                                  : 'Resume',
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: perks.busy
                                                ? null
                                                : () async {
                                                    final yes = await showDialog<bool>(
                                                      context: context,
                                                      builder: (ctx) => AlertDialog(
                                                        title: const Text(
                                                          'Cancel refill?',
                                                        ),
                                                        actions: [
                                                          TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                  ctx,
                                                                  false,
                                                                ),
                                                            child: const Text(
                                                              'Keep',
                                                            ),
                                                          ),
                                                          TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                  ctx,
                                                                  true,
                                                                ),
                                                            child: const Text(
                                                              'Cancel refill',
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                    if (yes == true &&
                                                        context.mounted) {
                                                      await run(
                                                        () => perks.setStatus(
                                                          r.id,
                                                          'cancelled',
                                                        ),
                                                      );
                                                    }
                                                  },
                                            style: TextButton.styleFrom(
                                              foregroundColor: Theme.of(
                                                context,
                                              ).colorScheme.error,
                                            ),
                                            child: const Text('Cancel'),
                                          ),
                                        ],
                                      ),
                                    if (r.status == 'active') ...[
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: OutlinedButton(
                                          onPressed:
                                              perks.busy || r.details == null
                                              ? null
                                              : () async {
                                                  final yes = await showDialog<bool>(
                                                    context: context,
                                                    builder: (ctx) => AlertDialog(
                                                      title: const Text(
                                                        'Simulate next delivery?',
                                                      ),
                                                      content: const Text(
                                                        'Creates a demo order at the current price and deducts stock. No real payment.',
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                ctx,
                                                                false,
                                                              ),
                                                          child: const Text(
                                                            'Back',
                                                          ),
                                                        ),
                                                        FilledButton(
                                                          onPressed: () =>
                                                              Navigator.pop(
                                                                ctx,
                                                                true,
                                                              ),
                                                          child: const Text(
                                                            'Simulate',
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                  if (yes == true &&
                                                      context.mounted) {
                                                    await run(
                                                      () =>
                                                          perks.simulate(r.id),
                                                      order: true,
                                                    );
                                                  }
                                                },
                                          child: const Text(
                                            'Simulate delivery',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
