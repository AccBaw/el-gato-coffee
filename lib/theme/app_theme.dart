import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return _buildTheme(Brightness.light);
  }

  static ThemeData get dark {
    return _buildTheme(Brightness.dark);
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    final mutedColor = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.lavender,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? AppColors.honey : const Color(0xFF67518F),
          onPrimary: isDark ? AppColors.plum : Colors.white,
          secondary: AppColors.honey,
          onSecondary: AppColors.plum,
          tertiary: AppColors.coral,
          surface: surface,
          onSurface: textColor,
          onSurfaceVariant: mutedColor,
          outline: borderColor,
          error: isDark ? const Color(0xFFFFB4AB) : AppColors.error,
        );

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
    );

    return baseTheme.copyWith(
      scaffoldBackgroundColor: background,

      textTheme: baseTheme.textTheme.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 64,
        titleTextStyle: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),

      chipTheme: baseTheme.chipTheme.copyWith(
        selectedColor: AppColors.lavender.withValues(alpha: isDark ? .35 : .20),
        side: BorderSide(color: borderColor),
      ),
      dividerTheme: DividerThemeData(color: borderColor, thickness: 1),

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: borderColor),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: mutedColor),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.lavender, width: 2),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.honey,
          foregroundColor: AppColors.plum,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        height: 76,
        indicatorColor: isDark
            ? const Color(0xFF51446D)
            : AppColors.lightLavender,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final selected = states.contains(WidgetState.selected);

          return TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? colorScheme.primary : mutedColor,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final selected = states.contains(WidgetState.selected);

          return IconThemeData(
            size: 27,
            color: selected ? colorScheme.primary : mutedColor,
          );
        }),
      ),
    );
  }
}
