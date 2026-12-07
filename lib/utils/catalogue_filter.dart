import '../models/product.dart';

const catalogueCategories = ['All', 'Light', 'Medium', 'Dark', 'Other'];

List<Product> filterCatalogue(
  List<Product> products,
  String category,
  String search,
) {
  final query = search.trim().toLowerCase();
  final matches = products.where((p) {
    final group = p.isMystery ? 'Other' : p.roast;
    return (category == 'All' || category == group) &&
        (query.isEmpty ||
            [
              p.name,
              p.country,
              p.region,
              ...p.tastingNotes,
            ].any((value) => value.toLowerCase().contains(query)));
  }).toList();
  // Keep the Mystery Box at the end without disturbing the coffee order.
  return [
    ...matches.where((p) => !p.isMystery),
    ...matches.where((p) => p.isMystery),
  ];
}

bool showComingSoon(String category, String search) =>
    category != 'All' &&
    catalogueCategories.contains(category) &&
    search.trim().isEmpty;
