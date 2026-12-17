import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/theme_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_layout.dart';
import 'theme_toggle_button.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.isDarkMode;

    return AppBar(
      toolbarHeight: 64,
      titleSpacing:
          ((MediaQuery.sizeOf(context).width - AppLayout.catalogueWidth) / 2)
              .clamp(18.0, double.infinity)
              .toDouble(),
      title: Row(
        children: [
          Image.asset(
            'assets/images/branding/app_icon.png',
            width: 46,
            height: 46,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'EL GATO',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  color: isDark ? AppColors.honey : AppColors.plum,
                ),
              ),
              Text(
                'SPECIALTY COFFEE',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                  color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(
            right:
                ((MediaQuery.sizeOf(context).width - AppLayout.catalogueWidth) /
                        2)
                    .clamp(18.0, double.infinity)
                    .toDouble(),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.sand,
              shape: BoxShape.circle,
            ),
            child: const ThemeToggleButton(),
          ),
        ),
      ],
    );
  }
}
