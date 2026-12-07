import 'package:flutter/material.dart';

/// Content widths, not viewport widths. Page backgrounds and app bars remain full width.
class AppLayout {
  AppLayout._();
  static const double catalogueWidth = 1100;
  static const double detailWidth = 760;
  static const double formWidth = 520;
  static const double checkoutPadding = 20;
  static double perkIcon(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? 72 : 88;
  static double refillIcon(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? 54 : 64;
}

/// Centers short forms while allowing scrolling with a keyboard or small viewport.
class CenteredScrollContent extends StatelessWidget {
  final double maxWidth;
  final Widget child;
  final EdgeInsets padding;
  const CenteredScrollContent({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.formWidth,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final minHeight = (constraints.maxHeight - padding.vertical)
          .clamp(0.0, double.infinity)
          .toDouble();
      return SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}
