import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart';

class AuthResult {
  final bool success;
  final String message;
  final User? user;
  final String? token;

  AuthResult({required this.success, required this.message, this.user, this.token});
}

class AuthService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> _saveSession(User user, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setString('user', jsonEncode(user.toJson()));
  }

  static Future<User?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr == null) return null;
    return User.fromJson(jsonDecode(userStr));
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
  }

  static Future<AuthResult> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final body = jsonDecode(response.body);

      if (response.statusCode == 200 && body['success'] == true) {
        final user = User.fromJson(body['data']['user']);
        final token = body['data']['token'];
        await _saveSession(user, token);
        return AuthResult(success: true, message: body['message'], user: user, token: token);
      }
      return AuthResult(success: false, message: body['message'] ?? 'Login gagal.');
    } catch (e) {
      return AuthResult(success: false, message: 'Tidak dapat terhubung ke server: $e');
    }
  }

  static Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'address': address,
        }),
      );
      final body = jsonDecode(response.body);

      if (response.statusCode == 201 && body['success'] == true) {
        final user = User.fromJson(body['data']['user']);
        final token = body['data']['token'];
        await _saveSession(user, token);
        return AuthResult(success: true, message: body['message'], user: user, token: token);
      }
      return AuthResult(success: false, message: body['message'] ?? 'Registrasi gagal.');
    } catch (e) {
      return AuthResult(success: false, message: 'Tidak dapat terhubung ke server: $e');
    }
  }

  static Future<User?> updateProfile({String? name, String? phone, String? address}) async {
    final token = await getToken();
    if (token == null) return null;

    final response = await http.put(
      Uri.parse(ApiConfig.profile),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'name': name, 'phone': phone, 'address': address}),
    );
    final body = jsonDecode(response.body);
    if (response.statusCode == 200 && body['success'] == true) {
      final user = User.fromJson(body['data']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(user.toJson()));
      return user;
    }
    return null;
  }
}
