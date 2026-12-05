import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/app_header.dart';

import 'home_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final _navigatorKeys = List.generate(4, (_) => GlobalKey<NavigatorState>());

  final _hasDetails = List.filled(4, false);

  late final List<_TabNavigatorObserver> _observers;

  @override
  void initState() {
    super.initState();

    _observers = List.generate(
      4,
      (index) => _TabNavigatorObserver(
        onChanged: (hasDetails) {
          _updateNavigation(index, hasDetails);
        },
      ),
    );
  }

  void _selectTab(int index) {
    if (context.read<OrderProvider>().isPlacingOrder) {
      return;
    }

    _navigatorKeys[_selectedIndex].currentState?.popUntil(
      (route) => route.isFirst,
    );

    if (index != _selectedIndex) {
      _navigatorKeys[index].currentState?.popUntil((route) => route.isFirst);
    }

    setState(() {
      _hasDetails[_selectedIndex] = false;
      _hasDetails[index] = false;
      _selectedIndex = index;
    });
  }

  void _goHome() {
    _selectTab(0);
  }

  void _updateNavigation(int index, bool hasDetails) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hasDetails[index] == hasDetails) {
        return;
      }

      setState(() {
        _hasDetails[index] = hasDetails;
      });
    });
  }

  Widget _buildNavigator(int index, Widget screen) {
    return Navigator(
      key: _navigatorKeys[index],
      observers: [_observers[index]],
      onGenerateRoute: (settings) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => screen,
        );
      },
    );
  }

  Widget _cartIcon(IconData icon, int count) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final isPlacingOrder = context.select<OrderProvider, bool>(
      (provider) => provider.isPlacingOrder,
    );

    final screens = [
      const HomeScreen(),
      FavoritesScreen(onExplore: _goHome),
      CartScreen(onExplore: _goHome),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: _hasDetails[_selectedIndex] ? null : const AppHeader(),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              for (int i = 0; i < screens.length; i++)
                _buildNavigator(i, screens[i]),
            ],
          ),
        ),
      ),

      bottomNavigationBar: AbsorbPointer(
        absorbing: isPlacingOrder,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isPlacingOrder ? 0.5 : 1.0,
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.favorite_border_rounded),
                selectedIcon: Icon(Icons.favorite_rounded),
                label: 'Favorites',
              ),
              NavigationDestination(
                icon: _cartIcon(Icons.shopping_bag_outlined, cart.itemCount),
                selectedIcon: _cartIcon(
                  Icons.shopping_bag_rounded,
                  cart.itemCount,
                ),
                label: 'Cart',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabNavigatorObserver extends NavigatorObserver {
  final ValueChanged<bool> onChanged;

  _TabNavigatorObserver({required this.onChanged});

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onChanged(!route.isFirst);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    onChanged(previousRoute != null && !previousRoute.isFirst);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) {
      onChanged(!newRoute.isFirst);
    }
  }
}
