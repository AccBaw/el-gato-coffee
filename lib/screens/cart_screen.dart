import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback onExplore;

  const CartScreen({super.key, required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.shopping_bag_outlined,
      title: 'Your coffee bag is empty',
      description:
          'Every great coffee adventure starts '
          'with a bag of delicious beans.',
      buttonText: 'Find your coffee',
      onPressed: onExplore,
    );
  }
}
