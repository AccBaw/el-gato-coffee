import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import 'perks_screen.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image_carousel.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String _selectedGrind = 'Whole beans';
  int _quantity = 1;

  static const grinds = ['Whole beans', 'Coarse', 'Medium', 'Fine'];

  Product get product =>
      context.read<ProductProvider>().getProductById(widget.product.id) ??
      widget.product;

  String _formatPrice(int price) {
    final formatted = price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ' ',
    );

    return '$formatted ₸';
  }

  int _remainingStock(CartProvider cart) {
    final remaining = product.stock - cart.quantityForProduct(product);

    return remaining > 0 ? remaining : 0;
  }

  int _effectiveQuantity(CartProvider cart) {
    final remaining = _remainingStock(cart);

    if (remaining <= 0 || !product.isAvailable) {
      return 0;
    }

    return _quantity.clamp(1, remaining).toInt();
  }

  void _addToCart() {
    final cart = context.read<CartProvider>();
    final quantity = _effectiveQuantity(cart);

    if (!cart.isLoaded || quantity <= 0) {
      return;
    }

    final added = cart.addToCart(
      product: product,
      grind: _selectedGrind,
      quantity: quantity,
    );

    if (added) {
      setState(() {
        _quantity = _remainingStock(cart) > 0 ? 1 : 0;
      });
    }

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '${product.name} added to your cart'
              : 'Not enough stock available',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cart = context.watch<CartProvider>();
    final catalogue = context.watch<ProductProvider>();
    final exists = catalogue.getProductById(widget.product.id) != null;

    final remainingStock = _remainingStock(cart);
    final effectiveQuantity = _effectiveQuantity(cart);

    final canAdd =
        cart.isLoaded && exists && product.isAvailable && effectiveQuantity > 0;

    final totalPrice = product.price * effectiveQuantity;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Coffee details',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FavoriteButton(product: product),
          ),
        ],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
            children: [
              ProductImageCarousel(product: product),

              const SizedBox(height: 24),

              Text(
                product.name,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                '${product.country} · ${product.region}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Image.asset(
                    product.roastIcon,
                    width: 34,
                    height: 34,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text('${product.roast} roast · ${product.weight} g'),
                  ),

                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.honey,
                    size: 23,
                  ),

                  const SizedBox(width: 4),

                  Text(
                    product.rating.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                product.formattedPrice,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                !product.isAvailable
                    ? 'Currently sold out'
                    : remainingStock <= 0
                    ? 'Available stock already in your cart'
                    : 'In stock',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: product.isAvailable && remainingStock > 0
                      ? isDark
                            ? const Color(0xFFA5D6A7)
                            : AppColors.success
                      : AppColors.error,
                ),
              ),

              const SizedBox(height: 24),

              FreshnessInfo(product: product),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: product.isAvailable
                    ? () => openRefillDialog(
                        context,
                        product,
                        _selectedGrind,
                        effectiveQuantity > 0 ? effectiveQuantity : 1,
                      )
                    : null,
                icon: const Icon(Icons.autorenew),
                label: const Text('Set up automatic refill'),
              ),
              const SizedBox(height: 24),
              _sectionTitle(context, 'Tasting notes'),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final note in product.tastingNotes)
                    _infoChip(context, note),
                ],
              ),

              const SizedBox(height: 22),

              Text(
                product.description,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              ),

              const SizedBox(height: 24),

              _sectionTitle(context, 'Recommended brewing'),

              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final method in product.brewingMethods)
                    _infoChip(context, method),
                ],
              ),

              const SizedBox(height: 24),

              const Divider(),

              const SizedBox(height: 18),

              _sectionTitle(context, 'Choose your grind'),

              const SizedBox(height: 6),

              Text(
                'Select the grind that suits your brewing method.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 12),

              LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = (constraints.maxWidth - 10) / 2;

                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final grind in grinds)
                        SizedBox(
                          width: itemWidth,
                          child: _grindOption(context, grind),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(child: _sectionTitle(context, 'Quantity')),

                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.colorScheme.outline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Decrease quantity',
                          onPressed: effectiveQuantity > 1
                              ? () {
                                  setState(() {
                                    _quantity = effectiveQuantity - 1;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.remove_rounded),
                        ),

                        SizedBox(
                          width: 28,
                          child: Text(
                            '$effectiveQuantity',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        IconButton(
                          tooltip: 'Increase quantity',
                          onPressed:
                              product.isAvailable &&
                                  effectiveQuantity < remainingStock
                              ? () {
                                  setState(() {
                                    _quantity = effectiveQuantity + 1;
                                  });
                                }
                              : null,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.lightLavender,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      product.stampImage,
                      width: 82,
                      height: 82,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Catventure Passport',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Collect the ${product.name} stamp '
                            'with a completed purchase.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        bottom: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.colorScheme.outline)),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total price', style: theme.textTheme.bodySmall),

                        const SizedBox(height: 3),

                        Text(
                          _formatPrice(totalPrice),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 10),

                  FilledButton.icon(
                    onPressed: canAdd ? _addToCart : null,
                    icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                    label: const Text('Add to cart'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.honey,
                      foregroundColor: AppColors.plum,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w900,
        fontSize: 17,
      ),
    );
  }

  Widget _infoChip(BuildContext context, String label) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.sand,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _grindOption(BuildContext context, String grind) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selected = _selectedGrind == grind;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            setState(() {
              _selectedGrind = grind;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            decoration: BoxDecoration(
              color: selected
                  ? isDark
                        ? AppColors.darkCard
                        : AppColors.lightLavender
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AppColors.lavender
                    : theme.colorScheme.outline,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    grind,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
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
