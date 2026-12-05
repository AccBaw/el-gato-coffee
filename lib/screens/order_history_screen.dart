import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/theme_toggle_button.dart';

import 'order_details_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<OrderProvider>().loadOrders();
    });
  }

  String _money(num amount) {
    return '${NumberFormat('#,###', 'en_US').format(amount)} ₸';
  }

  Color _statusColor(String status) {
    switch (status) {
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
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order history'),
        actions: [
          IconButton(
            tooltip: 'Refresh orders',
            onPressed: provider.isLoading || !auth.isAuthenticated
                ? null
                : () {
                    context.read<OrderProvider>().loadOrders();
                  },
            icon: const Icon(Icons.refresh_rounded),
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: !auth.isAuthenticated
          ? _emptyState(
              context,
              icon: Icons.lock_outline,
              title: 'Log in to view your orders',
              description:
                  'Your coffee adventures are saved '
                  'to your personal account.',
            )
          : provider.isLoading && provider.orders.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null && provider.orders.isEmpty
          ? _errorState(context, provider.error!)
          : provider.orders.isEmpty
          ? _emptyState(
              context,
              icon: Icons.shopping_bag_outlined,
              title: 'No orders yet',
              description:
                  'Your first coffee adventure '
                  'is waiting for you.',
              showRefresh: true,
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 750),
                child: RefreshIndicator(
                  onRefresh: () {
                    return context.read<OrderProvider>().loadOrders();
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (provider.isLoading)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: LinearProgressIndicator(),
                        ),

                      _summaryCard(context, provider),

                      const SizedBox(height: 24),

                      Text(
                        'Your orders',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (provider.error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            provider.error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),

                      for (final order in provider.orders)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _orderCard(context, order),
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _summaryCard(BuildContext context, OrderProvider provider) {
    final theme = Theme.of(context);

    return Card(
      color: AppColors.lavender.withValues(alpha: 0.15),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your coffee journey',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _stat(
                    context,
                    Icons.shopping_bag_outlined,
                    '${provider.orderCount}',
                    'Orders',
                  ),
                ),
                Expanded(
                  child: _stat(
                    context,
                    Icons.favorite_outline,
                    _money(provider.totalCharity),
                    'Cat charity',
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Row(
              children: [
                const Expanded(child: Text('Total order value')),
                Flexible(
                  child: Text(
                    _money(provider.totalSpent),
                    textAlign: TextAlign.right,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: AppColors.lavender, size: 28),
        const SizedBox(height: 10),
        Text(
          value,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _orderCard(BuildContext context, CoffeeOrder order) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(order.status);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.orderNumber,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd MMM yyyy').format(order.createdAt),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),

              const Divider(height: 28),

              for (final item in order.items.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${item.quantity} × ${item.productName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

              if (order.items.length > 2)
                Text(
                  '+ ${order.items.length - 2} more',
                  style: theme.textTheme.bodySmall,
                ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${order.itemCount} packages',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Text(
                    _money(order.total),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    bool showRefresh = false,
  }) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 76, color: AppColors.lavender),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            if (showRefresh)
              OutlinedButton.icon(
                onPressed: () {
                  context.read<OrderProvider>().loadOrders();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Go back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState(BuildContext context, String message) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 20),
            Text(
              'Could not load orders',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                context.read<OrderProvider>().loadOrders();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
