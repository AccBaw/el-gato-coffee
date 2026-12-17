import 'package:flutter/material.dart';
import '../theme/app_layout.dart';
import 'package:provider/provider.dart';

import '../models/perk.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/perks_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_colors.dart';
import '../utils/currency_format.dart';
import '../utils/order_pricing.dart';
import '../widgets/checkout/contact_fields.dart';
import '../widgets/checkout/order_summary_widgets.dart';
import '../widgets/common/theme_toggle_button.dart';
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
            '${formatKzt(checkoutTotal(cart.subtotal, reward))}?\n\n'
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
    final discount = discountFor(subtotal, reward);
    final total = checkoutTotal(subtotal, reward);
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
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.splitWidth,
                  ),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(20),
                      children: [
                        ResponsiveSections(
                          first: [
                            ContactFields(
                              name: _nameController,
                              phone: _phoneController,
                              address: _addressController,
                              enabled: !isBusy,
                            ),
                            const SizedBox(height: 24),
                            PaymentSelector(
                              selected: _paymentMethod,
                              onChanged: isBusy
                                  ? null
                                  : (value) =>
                                        setState(() => _paymentMethod = value),
                            ),
                            const SizedBox(height: 28),
                          ],
                          second: [
                            const OrderSectionTitle(
                              'Order summary',
                              Icons.shopping_bag_outlined,
                            ),

                            const SizedBox(height: 12),

                            if (perks.loading) const LinearProgressIndicator(),
                            if (perks.error != null)
                              TextButton(
                                onPressed: isBusy ? null : perks.refresh,
                                child: const Text(
                                  'Unable to load rewards · Retry',
                                ),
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
                                                  style:
                                                      theme.textTheme.bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),

                                          const SizedBox(width: 12),

                                          Text(
                                            formatKzt(item.subtotal),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const Divider(height: 24),
                                    ],

                                    OrderPriceRow(
                                      'Subtotal',
                                      formatKzt(subtotal),
                                    ),
                                    if (discount > 0)
                                      OrderPriceRow(
                                        'Discount',
                                        '-${formatKzt(discount)}',
                                      ),
                                    if (reward != null && reward != 'passport5')
                                      OrderPriceRow(
                                        RewardOffer.labelFor(reward),
                                        'Free',
                                      ),

                                    OrderPriceRow(
                                      'Delivery',
                                      delivery == 0
                                          ? 'Free'
                                          : formatKzt(delivery),
                                    ),

                                    const Divider(height: 24),

                                    OrderPriceRow(
                                      'Total',
                                      formatKzt(total),
                                      emphasized: true,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            DeliveryProgressCard(
                              remaining: remaining,
                              progress: progress,
                            ),
                            const SizedBox(height: 16),
                            CharityCard(
                              amount: charity,
                              message:
                                  '10% of the discounted coffee subtotal is allocated to our charity initiative at no extra cost.',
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
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth:
                            AppLayout.detailWidth -
                            2 * AppLayout.checkoutPadding,
                      ),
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
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Place order · ${formatKzt(total)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
