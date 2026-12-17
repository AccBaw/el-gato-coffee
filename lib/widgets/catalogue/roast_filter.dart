import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/catalogue_filter.dart';

class RoastFilter extends StatelessWidget {
  final String selectedRoast;
  final ValueChanged<String> onChanged;

  const RoastFilter({
    super.key,
    required this.selectedRoast,
    required this.onChanged,
  });

  static const roasts = catalogueCategories;

  static const images = {
    'Light': 'assets/images/branding/roast_light.png',
    'Medium': 'assets/images/branding/roast_medium.png',
    'Dark': 'assets/images/branding/roast_dark.png',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 32) / 5;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final roast in roasts)
              SizedBox(
                width: width.clamp(60.0, double.infinity).toDouble(),
                child: _buildFilter(context, roast, isDark),
              ),
          ],
        );
      },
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
                  child: !images.containsKey(roast)
                      ? Icon(
                          roast == 'All'
                              ? Icons.grid_view_rounded
                              : Icons.inventory_2_outlined,
                          size: 25,
                          color: isDark && roast == 'Other'
                              ? AppColors.honey
                              : selected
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
