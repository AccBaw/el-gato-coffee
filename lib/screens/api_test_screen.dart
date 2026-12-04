import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F2),
      appBar: AppBar(
        title: const Text('EL GATO — API Test'),
        backgroundColor: const Color(0xFFFFC067),
        foregroundColor: const Color(0xFF3C3351),
        actions: [
          IconButton(
            onPressed: provider.isLoading
                ? null
                : () => provider.loadProducts(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(ProductProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Connection failed'),
              const SizedBox(height: 8),
              Text(provider.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => provider.loadProducts(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final products = provider.filteredProducts;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: const Color(0xFFE3EFDF),
          child: Text(
            'API connected: '
            '${provider.products.length} products loaded',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF365D38),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search coffee...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _searchController.clear();
                  provider.setSearchQuery('');
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final roast in ['All', 'Light', 'Medium', 'Dark'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(roast),
                    selected: provider.selectedRoast == roast,
                    onSelected: (_) {
                      provider.setRoast(roast);
                    },
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text('Showing ${products.length} products'),
        ),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('No products found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: SizedBox(
                          width: 65,
                          height: 80,
                          child: Image.asset(
                            product.imageFront,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) {
                              return const Icon(
                                Icons.broken_image,
                                color: Colors.red,
                              );
                            },
                          ),
                        ),
                        title: Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${product.country}\n'
                          '${product.roast} roast\n'
                          '${product.tastingNotes.join(", ")}',
                        ),
                        isThreeLine: true,
                        trailing: Text(
                          product.formattedPrice,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        onTap: () {
                          showDialog<void>(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                title: Text(product.name),
                                content: SingleChildScrollView(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        product.imageBack,
                                        height: 220,
                                        fit: BoxFit.contain,
                                        errorBuilder: (context, error, stack) {
                                          return const Icon(Icons.broken_image);
                                        },
                                      ),
                                      const SizedBox(height: 12),
                                      Text(product.description),
                                      const SizedBox(height: 12),
                                      Image.asset(
                                        product.stampImage,
                                        height: 90,
                                        errorBuilder: (context, error, stack) {
                                          return const Icon(Icons.broken_image);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Close'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
