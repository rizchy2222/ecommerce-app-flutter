import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/cart_item.dart';
import 'auth_service.dart';

class CartService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
  }

  static Future<List<CartItem>> getCart() async {
    final response = await http.get(Uri.parse(ApiConfig.cart), headers: await _headers());
    final body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['success'] == true) {
      return (body['data']['items'] as List).map((e) => CartItem.fromJson(e)).toList();
    }
    throw Exception(body['message'] ?? 'Gagal memuat keranjang.');
  }

  static Future<bool> addToCart(int productId, {int quantity = 1}) async {
    final response = await http.post(
      Uri.parse(ApiConfig.cart),
      headers: await _headers(),
      body: jsonEncode({'product_id': productId, 'quantity': quantity}),
    );
    final body = jsonDecode(response.body);
    return response.statusCode == 201 && body['success'] == true;
  }

  static Future<bool> updateQuantity(int cartItemId, int quantity) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.cart}/$cartItemId'),
      headers: await _headers(),
      body: jsonEncode({'quantity': quantity}),
    );
    final body = jsonDecode(response.body);
    return response.statusCode == 200 && body['success'] == true;
  }

  static Future<bool> removeItem(int cartItemId) async {
    final response = await http.delete(Uri.parse('${ApiConfig.cart}/$cartItemId'), headers: await _headers());
    final body = jsonDecode(response.body);
    return response.statusCode == 200 && body['success'] == true;
  }

  static Future<bool> clearCart() async {
    final response = await http.delete(Uri.parse(ApiConfig.cart), headers: await _headers());
    final body = jsonDecode(response.body);
    return response.statusCode == 200 && body['success'] == true;
  }
}
