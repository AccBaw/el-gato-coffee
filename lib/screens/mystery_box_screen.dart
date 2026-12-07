import 'package:flutter/material.dart';
import '../theme/app_layout.dart';
import 'package:provider/provider.dart';

import '../models/coffee_options.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/common/theme_toggle_button.dart';
import '../widgets/catalogue/favorite_button.dart';
import '../widgets/catalogue/product_options.dart';
import '../widgets/catalogue/product_photo.dart';
import '../widgets/checkout/order_summary_widgets.dart';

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
    final available = cart.canAddMysteryBoxes(1);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mystery Meow Box'),
        actions: [
          const ThemeToggleButton(),
          if (product != null) FavoriteButton(product: product),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.detailWidth),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GestureDetector(
                onTap: () => showProductPhoto(
                  context,
                  'assets/images/perks/mystery_box.png',
                  'Mystery Meow Box',
                ),
                child: Hero(
                  tag: 'product-${Product.mysteryId}',
                  child: Image.asset(
                    'assets/images/perks/mystery_box.png',
                    height: (MediaQuery.sizeOf(context).width * .75)
                        .clamp(260.0, 440.0)
                        .toDouble(),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 20),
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
              Text(
                'Roast preference',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ProductChoices(
                choices: const ['Light', 'Medium', 'Dark', 'Surprise me'],
                selected: roast,
                onChanged: (value) => setState(() => roast = value),
              ),
              const SizedBox(height: 20),
              Text(
                'Grind preference',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ProductChoices(
                choices: coffeeGrinds,
                selected: grind,
                onChanged: (value) => setState(() => grind = value),
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: prefer,
                onChanged: (v) => setState(() => prefer = v ?? false),
                title: const Text('Prioritize uncollected coffee origins'),
              ),
              const CharityCard(
                message:
                    '10% of the coffee subtotal contributes to helping cats in need.',
              ),
              const SizedBox(height: 18),
              if (!available)
                const Text(
                  'Not enough distinct coffees for another box, or the 10-box cart limit has been reached.',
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
                label: Text(
                  'Add to cart · ${product?.formattedPrice ?? "12 900 ₸"}',
                ),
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
