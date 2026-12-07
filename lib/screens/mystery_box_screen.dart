import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/theme_toggle_button.dart';

class MysteryBoxScreen extends StatefulWidget {
  const MysteryBoxScreen({super.key});
  @override
  State<MysteryBoxScreen> createState() => _MysteryBoxScreenState();
}

class _MysteryBoxScreenState extends State<MysteryBoxScreen> {
  String roast = 'Surprise me', grind = 'Whole beans';
  bool prefer = true;
  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<ProductProvider>();
    final cart = context.watch<CartProvider>();
    final product = catalogue.getProductById(Product.mysteryId);
    final available =
        catalogue.products
            .where((p) => !p.isMystery && p.stock > cart.quantityForProduct(p))
            .length >=
        3;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mystery Meow Box'),
        actions: const [ThemeToggleButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Image.asset(
                'assets/images/perks/mystery_box.png',
                height: 280,
                fit: BoxFit.contain,
              ),
              Text(
                'Mystery Meow Box',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '${product?.formattedPrice ?? "12 900 ₸"} · One-time purchase',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              const Text(
                'A surprise coffee adventure in every box. Discover three different coffee origins, explore new flavors and collect Catventure Passport stamps along the way.',
              ),
              const SizedBox(height: 18),
              Text(
                "What's inside?",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              for (final item in [
                '3 × 250g surprise specialty coffee bags',
                '3 individually packed drip coffee bags',
                '1 surprise cat-themed collectible',
                '3 coffee tasting and brewing cards',
                'Up to 3 new Catventure Passport stamps',
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              const Text(
                'Choose your preferred roast and grind, or let us surprise you. Roast preference is prioritized depending on stock. Passport stamps unlock after receipt.',
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                initialValue: roast,
                decoration: const InputDecoration(
                  labelText: 'Roast preference',
                ),
                items: [
                  for (final r in ['Light', 'Medium', 'Dark', 'Surprise me'])
                    DropdownMenuItem(value: r, child: Text(r)),
                ],
                onChanged: (v) => setState(() => roast = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: grind,
                decoration: const InputDecoration(
                  labelText: 'Grind preference',
                ),
                items: [
                  for (final g in ['Whole beans', 'Coarse', 'Medium', 'Fine'])
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
                onChanged: (v) => setState(() => grind = v!),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: prefer,
                onChanged: (v) => setState(() => prefer = v ?? false),
                title: const Text('Prioritize uncollected coffee origins'),
              ),
              const Text(
                '10% of your purchase contributes to helping cats in need.',
              ),
              const SizedBox(height: 18),
              if (!available)
                const Text(
                  'At least three different coffees must be in stock.',
                ),
              FilledButton.icon(
                onPressed: product == null || !available || !cart.isLoaded
                    ? null
                    : () {
                        final added = cart.addToCart(
                          product: product,
                          grind: '$grind|$roast|$prefer',
                          quantity: 1,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              added
                                  ? 'Mystery Meow Box added to cart'
                                  : 'Check stock and the 10-box cart limit, or remove the existing box with this grind before changing preferences.',
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Add to cart'),
              ),
              if (product == null)
                TextButton(
                  onPressed: catalogue.loadProducts,
                  child: const Text('Refresh availability'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
