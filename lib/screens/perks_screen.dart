import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../models/perk.dart';
import '../providers/auth_provider.dart';
import '../providers/perks_provider.dart';
import '../providers/product_provider.dart';
import '../providers/order_provider.dart';
import '../providers/passport_provider.dart';
import '../widgets/theme_toggle_button.dart';
import 'auth_screen.dart';

class FreshnessInfo extends StatelessWidget {
  final Product product;
  const FreshnessInfo({super.key, required this.product});
  @override
  Widget build(BuildContext context) {
    final date = product.roastDate;
    final now = DateTime.now();
    final days = date == null
        ? null
        : DateTime(
            now.year,
            now.month,
            now.day,
          ).difference(DateTime(date.year, date.month, date.day)).inDays;
    final status = days == null || days < 0
        ? 'Roast date not available'
        : days < 7
        ? 'Resting'
        : days <= 30
        ? 'Peak freshness'
        : days <= 60
        ? 'Fresh'
        : 'Past peak freshness';
    return Card(
      child: ListTile(
        leading: const Icon(Icons.eco_outlined),
        title: Text('Freshness · $status'),
        subtitle: Text(
          days == null || days < 0
              ? 'No verified roast date recorded.'
              : '${product.roastDateIsDemo ? 'Demo roast date' : 'Roasted'}: ${DateFormat('dd MMM yyyy').format(date!)} · $days days ago. Quality guide, not an expiration date.',
        ),
      ),
    );
  }
}

Future<void> openRefillDialog(
  BuildContext context,
  Product product,
  String grind,
  int quantity,
) async {
  final auth = context.read<AuthProvider>();
  if (!auth.isAuthenticated) {
    auth.clearMessages();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
    if (!context.mounted || !auth.isAuthenticated) return;
  }
  if (!context.mounted) return;
  final perks = context.read<PerksProvider>();
  int interval = 4;
  final selected = await showDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('Automatic refill'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${product.name} · $grind · $quantity bag(s)'),
              Text(
                '${product.price * quantity} ₸ per refill, delivery calculated separately.',
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: interval,
                decoration: const InputDecoration(labelText: 'Frequency'),
                items: [
                  for (final n in [2, 4, 8])
                    DropdownMenuItem(value: n, child: Text('Every $n weeks')),
                ],
                onChanged: (v) => setState(() => interval = v!),
              ),
              const SizedBox(height: 12),
              const Text(
                'Demo scheduling only. No automatic payment. Current coffee price applies at delivery.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, interval),
            child: const Text('Subscribe'),
          ),
        ],
      ),
    ),
  );
  if (selected == null || !context.mounted) return;
  try {
    await perks.create(product.id, grind, quantity, selected);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Refill created. Manage it in Profile.')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}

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
                  constraints: const BoxConstraints(maxWidth: 650),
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
                      Text(
                        'Your rewards',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      for (final r in RewardOffer.offers)
                        Card(
                          child: ListTile(
                            leading: Icon(
                              perks.redeemed.contains(r.code)
                                  ? Icons.check_circle_outline
                                  : Icons.card_giftcard,
                            ),
                            title: Text(r.label),
                            subtitle: Text(
                              perks.redeemed.contains(r.code)
                                  ? 'Redeemed'
                                  : perks.available.any((a) => a.code == r.code)
                                  ? 'Available at checkout'
                                  : perks.loading || perks.error != null
                                  ? 'Checking eligibility'
                                  : r.code == 'birthday_drip'
                                  ? 'Available in your birthday month. Set your birthday in Profile.'
                                  : 'Collect more Passport stamps',
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      Text(
                        'Automatic refill',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Text(
                        'Create a refill from a coffee product page. Simulated deliveries use the contact and payment details of your most recent order.',
                      ),
                      if (perks.refills.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No subscriptions yet'),
                        ),
                      for (final r in perks.refills)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  catalogue.getProductById(r.productId)?.name ??
                                      'Coffee #${r.productId}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                Text(
                                  '${r.quantity} bag(s) · ${r.grind} · Every ${r.intervalWeeks} weeks',
                                ),
                                Text('Status: ${r.status}'),
                                if (r.status != 'cancelled')
                                  Text(
                                    'Next delivery: ${DateFormat('dd MMM yyyy').format(r.nextDelivery)}',
                                  ),
                                if (r.status != 'cancelled')
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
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
                                        child: const Text('Cancel'),
                                      ),
                                      if (r.status == 'active')
                                        OutlinedButton(
                                          onPressed: perks.busy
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
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
