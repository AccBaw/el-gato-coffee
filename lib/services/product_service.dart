import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/product.dart';

class ProductService {
  Future<List<Product>> fetchProducts() async {
    final uri = Uri.parse(
      SupabaseConfig.productsEndpoint,
    ).replace(queryParameters: {'select': '*', 'order': 'id.asc'});

    try {
      final response = await http
          .get(uri, headers: SupabaseConfig.headers)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;

        return data
            .map((item) => Product.fromJson(item as Map<String, dynamic>))
            .toList();
      }

      throw Exception(
        'API error ${response.statusCode}: '
        '${response.body}',
      );
    } on TimeoutException {
      throw Exception('Connection timed out. Please try again.');
    } on http.ClientException {
      throw Exception('Unable to connect. Check your internet connection.');
    }
  }

  Future<Product> fetchProductById(int id) async {
    final uri = Uri.parse(
      SupabaseConfig.productsEndpoint,
    ).replace(queryParameters: {'select': '*', 'id': 'eq.$id'});

    final response = await http
        .get(uri, headers: SupabaseConfig.headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Unable to load product: ${response.statusCode}');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;

    if (data.isEmpty) {
      throw Exception('Product not found.');
    }

    return Product.fromJson(data.first as Map<String, dynamic>);
  }
}
