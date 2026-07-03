class ApiConfig {
  // PENTING - sesuaikan base URL sesuai environment kamu:
  // - Android Emulator -> gunakan 10.0.2.2 (alias localhost dari host)
  // - iOS Simulator / Chrome / Desktop -> gunakan localhost
  // - HP fisik -> gunakan IP address komputer kamu di jaringan yang sama, misal http://192.168.1.5:3000
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';
  static const String profile = '$baseUrl/auth/profile';

  static const String products = '$baseUrl/products';
  static const String categories = '$baseUrl/products/categories/all';

  static const String cart = '$baseUrl/cart';

  static const String orders = '$baseUrl/orders';
  static const String checkout = '$baseUrl/orders/checkout';
}
