import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/order.dart';
import 'auth_service.dart';

class OrderService {
  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
  }

  static Future<Order?> checkout({required String paymentMethod, required String shippingAddress}) async {
    final response = await http.post(
      Uri.parse(ApiConfig.checkout),
      headers: await _headers(),
      body: jsonEncode({'payment_method': paymentMethod, 'shipping_address': shippingAddress}),
    );
    final body = jsonDecode(response.body);

    if (response.statusCode == 201 && body['success'] == true) {
      return Order.fromJson(body['data']);
    }
    throw Exception(body['message'] ?? 'Checkout gagal.');
  }

  static Future<List<Order>> getOrders() async {
    final response = await http.get(Uri.parse(ApiConfig.orders), headers: await _headers());
    final body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['success'] == true) {
      return (body['data'] as List).map((e) => Order.fromJson(e)).toList();
    }
    throw Exception(body['message'] ?? 'Gagal memuat riwayat pesanan.');
  }
}
