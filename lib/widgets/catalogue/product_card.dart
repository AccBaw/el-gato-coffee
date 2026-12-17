import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

import '../../models/product.dart';
import '../../theme/app_colors.dart';
import 'favorite_button.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final desktop = MediaQuery.sizeOf(context).width >= 1000;
    final isDark = theme.brightness == Brightness.dark;
    final available = product.isMystery
        ? context.select<CartProvider, bool>(
            (cart) => cart.canAddMysteryBoxes(1),
          )
        : product.isAvailable;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBackground : AppColors.cream,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: Hero(
                            tag: 'product-${product.id}',
                            child: Image.asset(
                              product.imageFront,
                              cacheWidth: 480,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stack) {
                                return const Icon(
                                  Icons.broken_image_outlined,
                                  size: 40,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: FavoriteButton(product: product),
                      ),
                      if (!available)
                        Positioned(
                          top: 5,
                          left: 5,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.coral,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              product.isMystery ? 'Unavailable' : 'Sold out',
                              style: const TextStyle(
                                color: AppColors.plum,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: desktop ? 56 : 42,
                child: Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: desktop ? 20 : 15,
                    height: 1.3,
                  ),
                ),
              ),
              Row(
                children: [
                  if (product.isMystery)
                    Icon(
                      Icons.inventory_2_outlined,
                      size: desktop ? 30 : 24,
                      color: isDark ? AppColors.honey : AppColors.plum,
                    )
                  else
                    Image.asset(
                      product.roastIcon,
                      width: desktop ? 30 : 24,
                      height: desktop ? 30 : 24,
                      fit: BoxFit.contain,
                    ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      product.isMystery
                          ? 'Surprise · ${product.weight} g'
                          : '${product.roast} · ${product.weight} g',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: desktop ? 16 : 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              SizedBox(
                height: desktop ? 44 : 32,
                child: Text(
                  product.isMystery
                      ? '3 specialty coffees + surprises'
                      : product.tastingNotes.join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: desktop ? 16 : 12,
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      product.formattedPrice,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: desktop ? 24 : 17,
                      ),
                    ),
                  ),
                  Container(
                    width: desktop ? 44 : 34,
                    height: desktop ? 44 : 34,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCard
                          : AppColors.lightLavender,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: desktop ? 24 : 19,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
