import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_layout.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/product_provider.dart';
import '../services/product_link_controller.dart';
import 'product_details_screen.dart';
import 'mystery_box_screen.dart';
import '../widgets/common/app_header.dart';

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
  final _heroControllers = List.generate(
    4,
    (_) => MaterialApp.createMaterialHeroController(),
  );

  late final List<_TabNavigatorObserver> _observers;
  late final ProductLinkController _links;
  late final ProductProvider _catalogue;
  late final OrderProvider _orders;
  bool _linkScheduled = false;
  int? _openLinkId;

  @override
  void initState() {
    super.initState();
    _links = context.read<ProductLinkController>();
    _catalogue = context.read<ProductProvider>();
    _orders = context.read<OrderProvider>();
    _links.addListener(_scheduleProductLink);
    _catalogue.addListener(_scheduleProductLink);
    _orders.addListener(_scheduleProductLink);
    _scheduleProductLink();

    _observers = List.generate(
      4,
      (index) => _TabNavigatorObserver(
        onChanged: (hasDetails) {
          _updateNavigation(index, hasDetails);
        },
      ),
    );
  }

  void _scheduleProductLink() {
    if (_linkScheduled || _links.pendingId == null) return;
    _linkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _linkScheduled = false;
      if (!mounted) return;
      _openPendingProduct();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _openPendingProduct() {
    final id = _links.pendingId;
    final navigator = _navigatorKeys[0].currentState;
    if (id == null ||
        navigator == null ||
        _orders.isPlacingOrder ||
        _catalogue.isLoading ||
        _catalogue.error != null ||
        _catalogue.products.isEmpty) {
      return;
    }
    _links.consume(id);
    final product = _catalogue.getProductById(id);
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This product is not available.')),
      );
      return;
    }
    if (_openLinkId == id && _selectedIndex == 0 && navigator.canPop()) return;
    _selectTab(0);
    // Wait for the Home tab to be visible before starting its route transition.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (_orders.isPlacingOrder) {
        _links.accept(Uri.parse('narxoz://store/product/$id'));
        return;
      }
      _openLinkId = id;
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => product.isMystery
              ? const MysteryBoxScreen()
              : ProductDetailsScreen(product: product),
        ),
      );
      if (mounted && _openLinkId == id) _openLinkId = null;
    });
  }

  @override
  void dispose() {
    _links.removeListener(_scheduleProductLink);
    _catalogue.removeListener(_scheduleProductLink);
    _orders.removeListener(_scheduleProductLink);
    super.dispose();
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
    return HeroMode(
      enabled: index == _selectedIndex,
      child: HeroControllerScope(
        controller: _heroControllers[index],
        child: NavigatorPopHandler<void>(
          enabled: index == _selectedIndex,
          onPopWithResult: (_) {
            if (!context.read<OrderProvider>().isPlacingOrder) {
              _navigatorKeys[index].currentState?.maybePop();
            }
          },
          child: Navigator(
            key: _navigatorKeys[index],
            observers: [_observers[index]],
            onGenerateRoute: (settings) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: index < 2
                          ? AppLayout.catalogueWidth
                          : AppLayout.splitWidth,
                    ),
                    child: screen,
                  ),
                ),
              );
            },
          ),
        ),
      ),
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
    final cartCount = context.select<CartProvider, int>(
      (cart) => cart.itemCount,
    );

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

      body: IndexedStack(
        index: _selectedIndex,
        children: [
          for (int i = 0; i < screens.length; i++)
            _buildNavigator(i, screens[i]),
        ],
      ),

      bottomNavigationBar: AbsorbPointer(
        absorbing: isPlacingOrder,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: isPlacingOrder ? 0.5 : 1.0,
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: NavigationBar(
                  height:
                      MediaQuery.sizeOf(context).width >=
                          AppLayout.desktopBreakpoint
                      ? 68
                      : 76,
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
                      icon: _cartIcon(Icons.shopping_bag_outlined, cartCount),
                      selectedIcon: _cartIcon(
                        Icons.shopping_bag_rounded,
                        cartCount,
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
