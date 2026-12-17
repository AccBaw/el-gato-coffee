import 'package:flutter/material.dart';
import 'perks_screen.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/order_provider.dart';
import '../providers/passport_provider.dart';
import 'passport_screen.dart';

import '../theme/app_colors.dart';

import 'auth_screen.dart';
import 'edit_profile_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _openAuth(BuildContext context) {
    context.read<AuthProvider>().clearMessages();

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
  }

  void _editProfile(BuildContext context) {
    context.read<AuthProvider>().clearMessages();

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const EditProfileScreen()));
  }

  Future<void> _openOrders(BuildContext context) async {
    final auth = context.read<AuthProvider>();

    if (!auth.isAuthenticated) {
      auth.clearMessages();

      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
    }

    if (!context.mounted) return;

    if (!context.read<AuthProvider>().isAuthenticated) {
      return;
    }

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const OrderHistoryScreen()));
  }

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Log out?'),
          content: const Text(
            'You can continue exploring coffee '
            'as a guest.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Log out'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) {
      return;
    }

    final success = await auth.signOut();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'You have been logged out'
              : auth.error ?? 'Unable to log out',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final themeProvider = context.watch<ThemeProvider>();

    final auth = context.watch<AuthProvider>();

    final orders = context.watch<OrderProvider>();
    final passport = context.watch<PassportProvider>();

    final isDark = themeProvider.isDarkMode;

    final birthday = DateTime.tryParse(auth.birthday ?? '');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 76,
                          height: 76,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : AppColors.sand,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Image.asset(
                            'assets/images/branding/app_icon.png',
                            fit: BoxFit.contain,
                          ),
                        ),

                        const SizedBox(width: 16),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                auth.isAuthenticated
                                    ? auth.fullName
                                    : 'Coffee Explorer',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                auth.isAuthenticated
                                    ? auth.email
                                    : 'Guest account',
                                style: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (auth.isAuthenticated)
                      OutlinedButton.icon(
                        onPressed: () => _editProfile(context),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit profile'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                      )
                    else ...[
                      const Text(
                        'Create an account to make your '
                        'coffee adventure even more personal.',
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 16),

                      FilledButton.icon(
                        onPressed: () => _openAuth(context),
                        icon: const Icon(Icons.person_outline),
                        label: const Text('Log in / Register'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.honey,
                          foregroundColor: AppColors.plum,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'My orders',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 12),

            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.lavender.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.lavender,
                  ),
                ),
                title: const Text(
                  'Order history',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  !auth.isAuthenticated
                      ? 'Log in to view your purchases'
                      : orders.isLoading
                      ? 'Loading your orders...'
                      : !orders.isLoaded
                      ? 'View your purchases'
                      : orders.orderCount == 0
                      ? 'No orders yet'
                      : '${orders.orderCount} '
                            '${orders.orderCount == 1 ? 'order' : 'orders'}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _openOrders(context),
              ),
            ),

            if (auth.isAuthenticated) ...[
              const SizedBox(height: 24),

              Text(
                'Personal information',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: const Text('Full name'),
                      subtitle: Text(auth.fullName),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: const Text('Email address'),
                      subtitle: Text(auth.email),
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: const Icon(Icons.cake_outlined),
                      title: const Text('Birthday'),
                      subtitle: Text(
                        birthday == null
                            ? 'Not added yet'
                            : DateFormat('dd MMMM yyyy').format(birthday),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _editProfile(context),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            Text(
              'Your coffee adventure',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 12),

            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PassportScreen()),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Hero(
                        tag: 'catventure_passport',
                        child: Image.asset(
                          'assets/images/perks/passport_cover.png',
                          width: (MediaQuery.sizeOf(context).width * .32)
                              .clamp(100.0, 142.0)
                              .toDouble(),
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Catventure Passport',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Discover coffee origins and collect stamps.',
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value: passport.isLoading
                                  ? null
                                  : passport.progress,
                              minHeight: 8,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              passport.error != null
                                  ? 'Open passport to retry'
                                  : passport.isLoading || !passport.isLoaded
                                  ? 'Loading stamps…'
                                  : '${passport.collectedCount} of 10 stamps',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Open passport',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Card(
              child: ListTile(
                leading: const Icon(Icons.card_giftcard),
                title: const Text('Rewards & automatic refill'),
                subtitle: const Text(
                  'Birthday gifts, Passport rewards and subscriptions',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const PerksScreen())),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Settings',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 12),

            Card(
              child: SwitchListTile(
                secondary: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                ),
                title: const Text('Dark mode'),
                subtitle: const Text('Change application appearance'),
                value: isDark,
                onChanged: (value) {
                  themeProvider.setDarkMode(value);
                },
              ),
            ),

            if (auth.isAuthenticated) ...[
              const SizedBox(height: 16),

              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.logout_rounded,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(
                    'Log out',
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: auth.isLoading ? null : () => _signOut(context),
                ),
              ),
            ],

            const SizedBox(height: 24),

            Center(
              child: Text(
                'EL GATO Coffee · Version 1.0.0',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
