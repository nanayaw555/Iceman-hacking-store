import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/product.dart';

class StoreApi {
  final String base;
  StoreApi({String? baseUrl}) : base = baseUrl ?? AppConfig.apiBaseUrl;

  Future<List<Product>> products({String? category, String? search}) async {
    final uri = Uri.parse('$base/api/products').replace(queryParameters: {
      if (category != null && category.isNotEmpty) 'category': category,
      if (search != null && search.isNotEmpty) 'search': search,
    });
    final r = await http.get(uri).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw Exception('Could not load products (${r.statusCode})');
    final body = jsonDecode(r.body) as List;
    return body.map((e) => Product.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> createOrder({
    required String email, required String productId,
  }) async {
    final r = await http.post(Uri.parse('$base/api/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'customer_email': email, 'product_id': productId}),
    ).timeout(const Duration(seconds: 20));
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    if (r.statusCode >= 400) throw Exception(data['error'] ?? 'Order failed');
    return data;
  }
}
