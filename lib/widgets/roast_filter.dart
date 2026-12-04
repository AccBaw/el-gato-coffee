import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class RoastFilter extends StatelessWidget {
  final String selectedRoast;
  final ValueChanged<String> onChanged;

  const RoastFilter({
    super.key,
    required this.selectedRoast,
    required this.onChanged,
  });

  static const roasts = ['All', 'Light', 'Medium', 'Dark'];

  static const images = {
    'Light': 'assets/images/branding/roast_light.png',
    'Medium': 'assets/images/branding/roast_medium.png',
    'Dark': 'assets/images/branding/roast_dark.png',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        for (int i = 0; i < roasts.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _buildFilter(context, roasts[i], isDark)),
        ],
      ],
    );
  }

  Widget _buildFilter(BuildContext context, String roast, bool isDark) {
    final theme = Theme.of(context);
    final selected = selectedRoast == roast;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onChanged(roast),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: selected
                  ? isDark
                        ? AppColors.darkCard
                        : AppColors.lightLavender
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? AppColors.lavender
                    : theme.colorScheme.outline,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 34,
                  child: roast == 'All'
                      ? Icon(
                          Icons.grid_view_rounded,
                          size: 25,
                          color: selected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        )
                      : Image.asset(
                          images[roast]!,
                          width: 40,
                          height: 34,
                          fit: BoxFit.contain,
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  roast,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
