import '../widgets/common/theme_toggle_button.dart';
import 'package:flutter/material.dart';
import '../theme/app_layout.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../widgets/passport/passport_palette.dart';
import '../providers/passport_provider.dart';
import 'product_details_screen.dart';

class StampDetailsScreen extends StatelessWidget {
  final Product product;
  const StampDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final palette = PassportPalette.of(context);
    final ink = palette.ink;
    final passport = context.watch<PassportProvider>();
    final stamp = passport.getStamp(product.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Passport stamp'),
        backgroundColor: palette.header,
        foregroundColor: palette.headerText,
        titleTextStyle: TextStyle(
          color: palette.headerText,
          fontSize: 23,
          fontWeight: FontWeight.w700,
        ),
        actions: const [ThemeToggleButton()],
      ),
      backgroundColor: palette.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.detailWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      product.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ink,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${product.country} · ${product.region}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ink),
                    ),
                    const SizedBox(height: 18),
                    PassportStampImage(
                      path: product.stampImage,
                      collected: stamp != null,
                      height: 300,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                stamp == null
                                    ? Icons.lock_outline
                                    : Icons.verified_outlined,
                                color: ink,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  stamp == null
                                      ? 'Not collected yet'
                                      : 'Stamp collected',
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (stamp != null) ...[
                            Text(
                              'First collected: ${DateFormat('dd MMMM yyyy').format(stamp.collectedAt)}',
                              style: TextStyle(color: ink),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Bags purchased: ${stamp.totalPurchased}',
                              style: TextStyle(color: ink),
                            ),
                          ] else
                            Text(
                              'Purchase this coffee while signed in to unlock its stamp.',
                              style: TextStyle(color: ink),
                            ),
                          const SizedBox(height: 12),
                          Text(
                            'Roast: ${product.roast}',
                            style: TextStyle(color: ink),
                          ),
                          Text(
                            'Tasting notes: ${product.tastingNotes.join(', ')}',
                            style: TextStyle(color: ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductDetailsScreen(product: product),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.header,
                        foregroundColor: palette.headerText,
                        minimumSize: const Size(0, 50),
                      ),
                      child: const Text('Explore this coffee'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
