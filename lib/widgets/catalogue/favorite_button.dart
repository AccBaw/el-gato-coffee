import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/favorites_provider.dart';

class FavoriteButton extends StatelessWidget {
  final Product product;

  const FavoriteButton({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final selected = context.select<FavoritesProvider, bool>(
      (p) => p.isFavorite(product),
    );
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: selected ? 'Remove from favorites' : 'Add to favorites',
        onPressed: () {
          context.read<FavoritesProvider>().toggleFavorite(product);
        },
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: Icon(
            selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(selected),
            color: selected
                ? const Color(0xFFE47F91)
                : theme.colorScheme.onSurfaceVariant,
            size: 23,
          ),
        ),
      ),
    );
  }
}
