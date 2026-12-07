import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../screens/mystery_box_screen.dart';
import '../../screens/product_details_screen.dart';
import '../../theme/app_colors.dart';
import 'catalogue_grid_layout.dart';
import 'product_card.dart';

Future<void> openProduct(BuildContext context, Product product) async {
  FocusScope.of(context).unfocus();

  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => product.isMystery
          ? const MysteryBoxScreen()
          : ProductDetailsScreen(product: product),
    ),
  );
}

class CatalogueProducts extends StatelessWidget {
  final List<Product> products;
  final String? comingSoon;

  const CatalogueProducts({super.key, required this.products, this.comingSoon});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) => SliverGrid(
          gridDelegate: catalogueGridLayout(constraints.crossAxisExtent),
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index == products.length) {
              return ComingSoonCard(category: comingSoon!);
            }

            final product = products[index];

            return ProductCard(
              key: ValueKey(product.id),
              product: product,
              onTap: () => openProduct(context, product),
            );
          }, childCount: products.length + (comingSoon == null ? 0 : 1)),
        ),
      ),
    );
  }
}

class ComingSoonCard extends StatelessWidget {
  final String category;

  const ComingSoonCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final color = isDark ? AppColors.honey : AppColors.coral;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Coming soon',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.plum,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 42,
              child: Text('Coming soon', style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 103),
          ],
        ),
      ),
    );
  }
}
