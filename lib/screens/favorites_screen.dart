import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback onExplore;

  const FavoritesScreen({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.favorite_border_rounded,
      title: 'Your favorite coffees',
      description:
          'Save the coffees you love and find them '
          'here whenever you need your next favorite brew.',
      buttonText: 'Explore coffees',
      onPressed: onExplore,
    );
  }
}
