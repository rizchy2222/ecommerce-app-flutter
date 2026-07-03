import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product.dart';

class ProductService {
  static Future<List<Product>> getProducts({String? search, int? categoryId}) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (categoryId != null) queryParams['category_id'] = categoryId.toString();

    final uri = Uri.parse(ApiConfig.products).replace(queryParameters: queryParams);
    final response = await http.get(uri);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['success'] == true) {
      return (body['data'] as List).map((e) => Product.fromJson(e)).toList();
    }
    throw Exception(body['message'] ?? 'Gagal memuat produk.');
  }

  static Future<Product> getProductDetail(int id) async {
    final response = await http.get(Uri.parse('${ApiConfig.products}/$id'));
    final body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['success'] == true) {
      return Product.fromJson(body['data']);
    }
    throw Exception(body['message'] ?? 'Produk tidak ditemukan.');
  }

  static Future<List<Category>> getCategories() async {
    final response = await http.get(Uri.parse(ApiConfig.categories));
    final body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['success'] == true) {
      return (body['data'] as List).map((e) => Category.fromJson(e)).toList();
    }
    return [];
  }
}
