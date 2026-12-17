import 'package:flutter/material.dart';

/// Content widths, not viewport widths. Page backgrounds and app bars remain full width.
class AppLayout {
  AppLayout._();
  static const double catalogueWidth = 1680;
  static const double detailWidth = 1120;
  static const double formWidth = 600;
  static const double splitWidth = 1600;
  static const double desktopBreakpoint = 1000;
  static const double checkoutPadding = 20;
  static double perkIcon(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? 72 : 88;
  static double refillIcon(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600 ? 72 : 96;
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

/// Keeps mobile reading order and uses two columns only when both fit.
class ResponsiveSections extends StatelessWidget {
  final List<Widget> first;
  final List<Widget> second;
  const ResponsiveSections({
    super.key,
    required this.first,
    required this.second,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      Widget section(List<Widget> items) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items,
      );
      if (constraints.maxWidth < AppLayout.desktopBreakpoint) {
        return section([...first, ...second]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: section(first)),
          const SizedBox(width: 28),
          Expanded(child: section(second)),
        ],
      );
    },
  );
}
