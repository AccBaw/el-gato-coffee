import 'package:flutter/material.dart';
import 'passport_palette.dart';

class PassportCover extends StatelessWidget {
  final VoidCallback onOpen;
  final int collectedCount;
  final bool isAuthenticated;

  const PassportCover({
    super.key,
    required this.onOpen,
    required this.collectedCount,
    required this.isAuthenticated,
  });

  static const Color burgundy = Color(0xFF641F32);
  static const Color gold = Color(0xFFE8C58B);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = PassportPalette.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Catventure Passport',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: palette.ink,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Explore the world, one coffee at a time.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.muted,
                ),
              ),

              const SizedBox(height: 24),

              Semantics(
                button: true,
                label: 'Open Catventure Passport',
                child: GestureDetector(
                  onTap: onOpen,
                  child: Hero(
                    tag: 'catventure_passport',
                    child: Image.asset(
                      'assets/images/perks/passport_cover.png',
                      height: (MediaQuery.sizeOf(context).width * .85)
                          .clamp(220.0, 400.0)
                          .toDouble(),
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                isAuthenticated
                    ? '$collectedCount of 10 stamps collected'
                    : 'Your coffee adventure starts here',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),

              const SizedBox(height: 18),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.menu_book_rounded),
                  label: const Text('Open passport'),
                  style: FilledButton.styleFrom(
                    backgroundColor: burgundy,
                    foregroundColor: gold,
                    minimumSize: const Size(0, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
