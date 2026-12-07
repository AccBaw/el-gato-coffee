import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/catalogue/catalogue_products.dart';
import '../utils/catalogue_filter.dart';
import '../widgets/catalogue/roast_filter.dart';
import '../widgets/common/empty_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _searchController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: context.read<ProductProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    _debounce?.cancel();
    setState(() {});
    if (query.isEmpty) {
      context.read<ProductProvider>().setSearchQuery('');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) context.read<ProductProvider>().setSearchQuery(query);
    });
  }

  void _clearFilters() {
    _debounce?.cancel();
    _searchController.clear();

    context.read<ProductProvider>().clearFilters();

    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final theme = Theme.of(context);

    final products = provider.filteredProducts;
    final comingSoon =
        showComingSoon(provider.selectedRoast, _searchController.text)
        ? provider.selectedRoast
        : null;

    return RefreshIndicator(
      onRefresh: provider.loadProducts,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.asset(
                      'assets/images/banners/el_gato_banner.png',
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: _searchController,
                    onChanged: _search,
                    onSubmitted: (value) {
                      _debounce?.cancel();
                      provider.setSearchQuery(value);
                    },
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();

                                _search('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Roast level',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 10),

                  RoastFilter(
                    selectedRoast: provider.selectedRoast,
                    onChanged: provider.setRoast,
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Explore our collection',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (!provider.isLoading)
                        Text(
                          '${products.length} products',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),

                  if (provider.selectedRoast != 'All' ||
                      _searchController.text.isNotEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(
                          Icons.filter_alt_off_outlined,
                          size: 17,
                        ),
                        label: const Text('Clear filters'),
                      ),
                    ),

                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),

          if (provider.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(50),
                child: Center(child: CircularProgressIndicator()),
              ),
            )
          else if (provider.error != null)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'Unable to load coffees',
                description: 'Check your internet connection and try again.',
                buttonText: 'Try again',
                onPressed: () {
                  provider.loadProducts();
                },
              ),
            )
          else if (products.isEmpty && comingSoon == null)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No coffees found',
                description: 'Try another search or select a different roast.',
                buttonText: 'Clear filters',
                onPressed: _clearFilters,
              ),
            )
          else
            CatalogueProducts(products: products, comingSoon: comingSoon),
        ],
      ),
    );
  }
}
