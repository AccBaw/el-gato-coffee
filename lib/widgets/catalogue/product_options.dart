import 'package:flutter/material.dart';

class ProductChoices extends StatelessWidget {
  final List<String> choices;
  final String selected;
  final ValueChanged<String> onChanged;
  const ProductChoices({
    super.key,
    required this.choices,
    required this.selected,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 8,
    children: [
      for (final choice in choices)
        ChoiceChip(
          label: Text(choice),
          selected: selected == choice,
          onSelected: (_) => onChanged(choice),
        ),
    ],
  );
}

class QuantitySelector extends StatelessWidget {
  final int quantity;
  final VoidCallback? onDecrease, onIncrease;
  const QuantitySelector({
    super.key,
    required this.quantity,
    this.onDecrease,
    this.onIncrease,
  });
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: 'Decrease quantity',
        onPressed: onDecrease,
        icon: const Icon(Icons.remove_rounded),
      ),
      Text('$quantity', style: Theme.of(context).textTheme.titleMedium),
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: 'Increase quantity',
        onPressed: onIncrease,
        icon: const Icon(Icons.add_rounded),
      ),
    ],
  );
}
