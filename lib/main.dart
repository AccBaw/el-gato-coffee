import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/product_provider.dart';
import 'screens/api_test_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductProvider()..loadProducts(),
        ),
      ],
      child: const ElGatoApp(),
    ),
  );
}

class ElGatoApp extends StatelessWidget {
  const ElGatoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EL GATO Coffee',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF917FC1),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF9F2),
      ),
      home: const ApiTestScreen(),
    );
  }
}
