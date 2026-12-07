import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/catalogue/catalogue_products.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback onExplore;

  const FavoritesScreen({super.key, required this.onExplore});

  Future<void> _clearFavorites(BuildContext context) async {
    final provider = context.read<FavoritesProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all favorites?'),
        content: const Text(
          'All saved products will be removed from your favorites.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) await provider.clearFavorites();
  }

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

    return RefreshIndicator(
      onRefresh: products.loadProducts,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${savedProducts.length} products',
                        style: theme.textTheme.bodySmall,
                      ),
                      TextButton.icon(
                        onPressed: () => _clearFavorites(context),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Clear all'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          CatalogueProducts(products: savedProducts),
        ],
      ),
    );
  }
}
