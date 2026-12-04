import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/product_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  final favoritesProvider = FavoritesProvider();
  await favoritesProvider.loadFavorites();

  final productProvider = ProductProvider();
  final cartProvider = CartProvider();

  Future<void> initializeCart() async {
    if (!productProvider.isLoading &&
        productProvider.error == null &&
        !cartProvider.isLoaded &&
        productProvider.products.isNotEmpty) {
      await cartProvider.loadCart(productProvider.products);
    }
  }

  productProvider.addListener(initializeCart);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider(preferences)),
        ChangeNotifierProvider.value(value: productProvider),
        ChangeNotifierProvider.value(value: favoritesProvider),
        ChangeNotifierProvider.value(value: cartProvider),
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

    return MaterialApp(
      title: 'EL GATO Coffee',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeProvider.themeMode,
      themeAnimationDuration: const Duration(milliseconds: 250),
      themeAnimationCurve: Curves.easeInOut,
      home: const MainScreen(),
    );
  }
}
