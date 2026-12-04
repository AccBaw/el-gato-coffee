import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback onExplore;

  const FavoritesScreen({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    final products = context.watch<ProductProvider>();
    final theme = Theme.of(context);

    final savedProducts = favorites.getFavorites(products.products);

    if (!favorites.isLoaded || products.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (products.error != null && products.products.isEmpty) {
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Unable to load coffees',
        description: 'Check your internet connection.',
        buttonText: 'Try again',
        onPressed: () {
          products.loadProducts();
        },
      );
    }

    if (savedProducts.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'Your favorite coffees',
        description: 'Save the coffees you love and find them here.',
        buttonText: 'Explore coffees',
        onPressed: onExplore,
      );
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Your favorites',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  '${savedProducts.length} coffees',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          sliver: SliverLayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.crossAxisExtent;

              final columns = width >= 900
                  ? 4
                  : width >= 600
                  ? 3
                  : width < 290
                  ? 1
                  : 2;

              return SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: width >= 600 ? 350 : 330,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final product = savedProducts[index];

                  return ProductCard(
                    key: ValueKey(product.id),
                    product: product,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ProductDetailsScreen(product: product),
                        ),
                      );
                    },
                  );
                }, childCount: savedProducts.length),
              );
            },
          ),
        ),
      ],
    );
  }
}
