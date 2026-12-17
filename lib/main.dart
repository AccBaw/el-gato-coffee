import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'services/secure_auth_storage.dart';
import 'services/product_link_controller.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/order_provider.dart';
import 'providers/passport_provider.dart';
import 'providers/perks_provider.dart';
import 'screens/main_screen.dart';
import 'screens/reset_password_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final productLinks = ProductLinkController()..start();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
    authOptions: FlutterAuthClientOptions(
      localStorage: SecureSessionStorage(),
      pkceAsyncStorage: SecurePkceStorage(),
      authFlowType: AuthFlowType.pkce,
    ),
  );
  final preferences = await SharedPreferences.getInstance();
  final authProvider = AuthProvider();
  final orderProvider = OrderProvider();
  final passportProvider = PassportProvider();
  final perksProvider = PerksProvider();
  String? previousBirthday;
  String? previousAccount;
  void synchronizeOrders() {
    passportProvider.setUser(authProvider.userId);
    perksProvider.setUser(authProvider.userId);
    if (previousAccount == authProvider.userId &&
        previousBirthday != authProvider.birthday &&
        authProvider.userId != null) {
      perksProvider.refresh();
    }
    previousAccount = authProvider.userId;
    previousBirthday = authProvider.birthday;
    orderProvider.setUser(authProvider.userId);
  }

  String? lastConfirmation;
  orderProvider.addListener(() {
    final id = orderProvider.confirmedOrderId;
    if (id == lastConfirmation) return;
    lastConfirmation = id;
    if (id != null) {
      passportProvider.loadStamps();
      perksProvider.refresh();
    }
  });
  authProvider.addListener(synchronizeOrders);
  synchronizeOrders();
  final favoritesProvider = FavoritesProvider(
    preferences,
    userId: authProvider.userId,
  );
  await favoritesProvider.loadFavorites();
  final productProvider = ProductProvider();
  final cartProvider = CartProvider(preferences, userId: authProvider.userId);
  void synchronizeLocalAccount() {
    cartProvider.setUser(authProvider.userId);
    favoritesProvider.setUser(authProvider.userId);
  }

  authProvider.addListener(synchronizeLocalAccount);
  bool restoringCart = false;
  Future<void> synchronizeCart() async {
    if (productProvider.isLoading || productProvider.error != null) return;
    final products = productProvider.products;
    if (cartProvider.isLoaded || restoringCart) {
      cartProvider.synchronizeProducts(products);
      return;
    }
    restoringCart = true;
    try {
      await cartProvider.loadCart(products);
    } finally {
      restoringCart = false;
    }
  }

  productProvider.addListener(synchronizeCart);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(preferences)),
        ChangeNotifierProvider.value(value: productLinks),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: productProvider),
        ChangeNotifierProvider.value(value: favoritesProvider),
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: orderProvider),
        ChangeNotifierProvider.value(value: passportProvider),
        ChangeNotifierProvider.value(value: perksProvider),
      ],
      child: const ElGatoApp(),
    ),
  );
  await productProvider.loadProducts();
}

class ElGatoApp extends StatelessWidget {
  const ElGatoApp({super.key});
  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final recovering = context.select<AuthProvider, bool>(
      (auth) => auth.passwordRecovery,
    );
    return MaterialApp(
      title: 'EL GATO Coffee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeProvider.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 250),
      themeAnimationCurve: Curves.easeInOut,
      builder: (context, child) {
        final theme = Theme.of(context);
        final desktop = MediaQuery.sizeOf(context).width >= 1000;
        return Theme(
          data: desktop
              ? theme.copyWith(
                  textTheme: theme.textTheme.apply(fontSizeFactor: 1.10),
                )
              : theme,
          child: child!,
        );
      },
      home: recovering ? const ResetPasswordScreen() : const MainScreen(),
    );
  }
}
