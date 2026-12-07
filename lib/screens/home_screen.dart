import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/roast_filter.dart';
import '../widgets/empty_state.dart';
import 'product_details_screen.dart';
import 'mystery_box_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: context.read<ProductProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();

    context.read<ProductProvider>().clearFilters();

    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final theme = Theme.of(context);

    final products = provider.filteredProducts;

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

                  Card(
                    child: ListTile(
                      leading: Image.asset(
                        'assets/images/perks/mystery_box.png',
                        width: 76,
                      ),
                      title: const Text('Mystery Meow Box'),
                      subtitle: const Text(
                        '750g of surprise coffee · 12 900 ₸',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MysteryBoxScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: provider.setSearchQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search coffee...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: provider.searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();

                                provider.setSearchQuery('');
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
                          'Explore our coffees',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (!provider.isLoading)
                        Text(
                          '${products.length} coffees',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),

                  if (provider.selectedRoast != 'All' ||
                      provider.searchQuery.isNotEmpty)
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
          else if (products.isEmpty)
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
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.crossAxisExtent;

                  final columns = width >= 900
                      ? 4
                      : width >= 600
                      ? 3
                      : width < 290
                      ? 1
                      : 2;

                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: width >= 600 ? 350 : 330,
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final product = products[index];

                      return ProductCard(
                        key: ValueKey(product.id),
                        product: product,
                        onTap: () {
                          FocusScope.of(context).unfocus();

                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) {
                                return ProductDetailsScreen(product: product);
                              },
                            ),
                          );
                        },
                      );
                    }, childCount: products.length),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
