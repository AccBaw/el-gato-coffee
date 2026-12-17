import 'package:flutter/material.dart';
import '../theme/app_layout.dart';
import 'package:provider/provider.dart';
import '../providers/passport_provider.dart';
import '../providers/perks_provider.dart';
import '../providers/product_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/passport/passport_cover.dart';
import '../widgets/common/theme_toggle_button.dart';
import '../widgets/passport/passport_palette.dart';
import '../widgets/passport/passport_progress.dart';
import '../widgets/passport/passport_stamp_card.dart';
import 'auth_screen.dart';
import 'stamp_details_screen.dart';

class PassportScreen extends StatelessWidget {
  const PassportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final passport = context.watch<PassportProvider>();
    return Scaffold(
      backgroundColor: PassportPalette.of(context).background,
      appBar: AppBar(
        title: const Text('Catventure Passport'),
        backgroundColor: PassportPalette.of(context).header,
        foregroundColor: PassportPalette.of(context).headerText,
        titleTextStyle: TextStyle(
          color: PassportPalette.of(context).headerText,
          fontSize: 23,
          fontWeight: FontWeight.w700,
        ),
        actions: const [ThemeToggleButton()],
      ),
      body: SafeArea(
        child: CenteredScrollContent(
          maxWidth: 520,
          padding: const EdgeInsets.all(12),
          child: PassportCover(
            collectedCount: passport.collectedCount,
            isAuthenticated: passport.isAuthenticated,
            onOpen: () => Navigator.of(context).push(
              PageRouteBuilder<void>(
                pageBuilder: (_, animation, secondaryAnimation) =>
                    const _PassportCollection(),
                transitionsBuilder: (_, animation, secondaryAnimation, child) =>
                    FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position:
                            Tween<Offset>(
                              begin: const Offset(0.06, 0),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: animation,
                                curve: Curves.easeOutCubic,
                              ),
                            ),
                        child: child,
                      ),
                    ),
                transitionDuration: const Duration(milliseconds: 350),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PassportCollection extends StatelessWidget {
  const _PassportCollection();

  @override
  Widget build(BuildContext context) {
    final passport = context.watch<PassportProvider>();
    final palette = PassportPalette.of(context);
    final ink = palette.ink;
    final catalogue = context.watch<ProductProvider>();
    final products = [...catalogue.products.where((p) => !p.isMystery)]
      ..sort((a, b) => a.id.compareTo(b.id));
    Future<void> refresh() async {
      await Future.wait([
        passport.loadStamps(),
        catalogue.loadProducts(),
        context.read<PerksProvider>().refresh(),
      ]);
    }

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text('Stamp collection'),
        backgroundColor: palette.header,
        foregroundColor: palette.headerText,
        titleTextStyle: TextStyle(
          color: palette.headerText,
          fontSize: 23,
          fontWeight: FontWeight.w700,
        ),
        actions: [
          IconButton(
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh passport',
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth > 1600
                  ? 1600.0
                  : constraints.maxWidth;
              final columns = width >= 1100
                  ? 5
                  : width >= 850
                  ? 4
                  : width >= 620
                  ? 3
                  : width < 300
                  ? 1
                  : 2;
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: (constraints.maxWidth - width) / 2 + 14,
                  vertical: 16,
                ),
                children: [
                  if (!passport.isAuthenticated) ...[
                    Text(
                      'Explore all stamps as a guest. Log in to collect your own.',
                      style: TextStyle(color: ink),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () {
                        context.read<AuthProvider>().clearMessages();
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AuthScreen()),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.header,
                        foregroundColor: palette.headerText,
                      ),
                      child: Text('Log in / Register'),
                    ),
                  ],
                  if (passport.isLoading || catalogue.isLoading)
                    const LinearProgressIndicator(),
                  if (passport.error != null || catalogue.error != null) ...[
                    Text(
                      'Unable to refresh the collection. Please retry.',
                      style: TextStyle(color: ink),
                    ),
                    OutlinedButton(
                      onPressed: refresh,
                      child: Text('Retry', style: TextStyle(color: ink)),
                    ),
                  ],
                  const SizedBox(height: 12),
                  PassportProgress(
                    collectedCount: passport.collectedCount,
                    totalStamps: PassportProvider.totalStamps,
                    totalPurchased: passport.totalPurchased,
                    isAuthenticated: passport.isAuthenticated,
                    isLoaded: passport.isLoaded && passport.error == null,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Coffee origins',
                    style: TextStyle(
                      color: ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (products.isEmpty && !catalogue.isLoading)
                    Text(
                      'No coffee origins available. Pull down to refresh.',
                      style: TextStyle(color: ink),
                    ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent:
                          (width >= 1100 ? 300 : 265) +
                          (MediaQuery.textScalerOf(context).scale(14) - 14)
                                  .clamp(0, 100)
                                  .toDouble() *
                              4,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return PassportStampCard(
                        product: product,
                        stamp: passport.getStamp(product.id),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                StampDetailsScreen(product: product),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
