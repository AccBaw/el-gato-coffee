import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/perks_provider.dart';
import '../models/perk.dart';
import '../providers/product_provider.dart';

import '../theme/app_colors.dart';
import '../widgets/theme_toggle_button.dart';

import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String _paymentMethod = 'Card on delivery';
  String? _rewardCode;
  String? _validReward(PerksProvider p) =>
      p.available.any((r) => r.code == _rewardCode) ? _rewardCode : null;
  int _discount(num subtotal, String? reward) =>
      reward == 'passport5' ? (subtotal * .05).round() : 0;

  String _money(num amount) {
    return '${NumberFormat('#,###', 'en_US').format(amount)} ₸';
  }

  @override
  void initState() {
    super.initState();

    final auth = context.read<AuthProvider>();

    _nameController = TextEditingController(text: auth.fullName);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PerksProvider>().refresh();
    });
  }

  Future<void> _placeOrder() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final orders = context.read<OrderProvider>();
    final products = context.read<ProductProvider>();
    final reward = _validReward(context.read<PerksProvider>());

    if (orders.isPlacingOrder) return;

    if (!auth.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in before placing an order.')),
      );

      return;
    }

    if (cart.isEmpty) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm your order'),
          content: Text(
            'Place your order for '
            '${_money(orders.calculateTotal(cart.subtotal) - _discount(cart.subtotal, reward))}?\n\n'
            'This is a demonstration purchase. '
            'No real payment will be collected.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Confirm order'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final orderId = await orders.placeOrder(
      customerName: _nameController.text,
      phone: _phoneController.text,
      deliveryAddress: _addressController.text,
      paymentMethod: _paymentMethod,
      items: cart.items,
      rewardCode: reward,
    );

    if (orderId == null) return;

    final confirmedOrder = orders.latestOrder;

    cart.clearCart();
    products.loadProducts();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            OrderSuccessScreen(orderId: orderId, order: confirmedOrder),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final orders = context.watch<OrderProvider>();
    final theme = Theme.of(context);

    final subtotal = cart.subtotal;
    final delivery = orders.calculateDelivery(subtotal);
    final perks = context.watch<PerksProvider>();
    final reward = _validReward(perks);
    final discount = _discount(subtotal, reward);
    final total = orders.calculateTotal(subtotal) - discount;
    final charity = orders.calculateCharity(subtotal - discount);

    final remaining = orders.remainingForFreeDelivery(subtotal);

    final progress = (subtotal / OrderProvider.freeDeliveryThreshold)
        .clamp(0.0, 1.0)
        .toDouble();

    final isBusy = orders.isPlacingOrder;

    return PopScope(
      canPop: !isBusy,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Checkout'),
          actions: const [ThemeToggleButton()],
        ),

        body: !auth.isAuthenticated
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Please log in to place an order.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : cart.isEmpty && !isBusy
            ? const Center(child: Text('Your cart is empty.'))
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        _sectionTitle(
                          context,
                          'Contact information',
                          Icons.person_outline,
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _nameController,
                          enabled: !isBusy,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) {
                            if ((value?.trim().length ?? 0) < 2) {
                              return 'Enter your full name';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _phoneController,
                          enabled: !isBusy,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9+() -]'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Phone number',
                            hintText: '+7 700 000 0000',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (value) {
                            final digits = (value ?? '').replaceAll(
                              RegExp(r'\D'),
                              '',
                            );

                            if (digits.length < 10 || digits.length > 15) {
                              return 'Enter a valid phone number';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 28),

                        _sectionTitle(
                          context,
                          'Delivery address',
                          Icons.local_shipping_outlined,
                        ),

                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _addressController,
                          enabled: !isBusy,
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: const InputDecoration(
                            labelText: 'Full address',
                            hintText: 'City, street, building, apartment',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          validator: (value) {
                            if ((value?.trim().length ?? 0) < 5) {
                              return 'Enter your delivery address';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 28),

                        _sectionTitle(
                          context,
                          'Payment method',
                          Icons.payments_outlined,
                        ),

                        const SizedBox(height: 12),

                        _paymentOption(
                          context,
                          title: 'Card on delivery',
                          subtitle: 'Pay by card when your order arrives',
                          icon: Icons.credit_card,
                          enabled: !isBusy,
                        ),

                        const SizedBox(height: 10),

                        _paymentOption(
                          context,
                          title: 'Cash on delivery',
                          subtitle: 'Pay in cash when your order arrives',
                          icon: Icons.payments_outlined,
                          enabled: !isBusy,
                        ),

                        const SizedBox(height: 28),

                        _sectionTitle(
                          context,
                          'Order summary',
                          Icons.shopping_bag_outlined,
                        ),

                        const SizedBox(height: 12),

                        if (perks.loading) const LinearProgressIndicator(),
                        if (perks.error != null)
                          TextButton(
                            onPressed: isBusy ? null : perks.refresh,
                            child: const Text('Unable to load rewards · Retry'),
                          ),
                        if (perks.available.isNotEmpty)
                          DropdownButtonFormField<String>(
                            key: ValueKey(reward),
                            initialValue: reward ?? '',
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Apply one reward',
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text('No reward'),
                              ),
                              for (final r in perks.available)
                                DropdownMenuItem(
                                  value: r.code,
                                  child: Text(
                                    r.label,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: isBusy
                                ? null
                                : (v) => setState(() => _rewardCode = v),
                          ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                for (final item in cart.items) ...[
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.product.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),

                                            const SizedBox(height: 4),

                                            Text(
                                              '${item.optionsLabel} · '
                                              '${item.quantity} × '
                                              '${item.product.weight} g',
                                              style: theme.textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(width: 12),

                                      Text(
                                        _money(item.subtotal),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const Divider(height: 24),
                                ],

                                _priceRow('Subtotal', _money(subtotal)),
                                if (discount > 0)
                                  _priceRow('Discount', '-${_money(discount)}'),
                                if (reward != null && reward != 'passport5')
                                  _priceRow(
                                    RewardOffer.labelFor(reward),
                                    'Free',
                                  ),

                                _priceRow(
                                  'Delivery',
                                  delivery == 0 ? 'Free' : _money(delivery),
                                ),

                                const Divider(height: 24),

                                _priceRow(
                                  'Total',
                                  _money(total),
                                  emphasized: true,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                            : '${_money(remaining)} '
                                                  'until free delivery',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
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
                        ),

                        const SizedBox(height: 16),

                        Card(
                          color: AppColors.lavender.withValues(alpha: 0.15),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.favorite_rounded,
                                  color: AppColors.lavender,
                                  size: 30,
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${_money(charity)} '
                                        'for our cat charity',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      const Text(
                                        '10% of your discounted coffee '
                                        'subtotal is allocated '
                                        'to our charity initiative '
                                        'at no extra cost.',
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (orders.checkoutError != null) ...[
                          const SizedBox(height: 16),

                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              orders.checkoutError!,
                              style: TextStyle(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        Text(
                          'Demonstration checkout. '
                          'No real payment or delivery '
                          'will take place.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),

        bottomNavigationBar: !auth.isAuthenticated || cart.isEmpty
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: FilledButton(
                    onPressed: isBusy ? null : _placeOrder,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.honey,
                      foregroundColor: AppColors.plum,
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    child: isBusy
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            'Place order · ${_money(total)}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                  ),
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

  Widget _paymentOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool enabled,
  }) {
    final selected = _paymentMethod == title;

    final theme = Theme.of(context);

    return Material(
      color: selected
          ? AppColors.lavender.withValues(alpha: 0.15)
          : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: enabled
            ? () {
                setState(() {
                  _paymentMethod = title;
                });
              }
            : null,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppColors.lavender
                  : theme.colorScheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.lavender),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),

                    const SizedBox(height: 4),

                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected
                    ? AppColors.lavender
                    : theme.colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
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
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
                fontSize: emphasized ? 18 : 14,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Flexible(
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
