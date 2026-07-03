import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  bool _isLoading = false;

  List<CartItem> get items => _items;
  bool get isLoading => _isLoading;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get total => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  Future<void> fetchCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await CartService.getCart();
    } catch (_) {
      _items = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addToCart(int productId, {int quantity = 1}) async {
    final success = await CartService.addToCart(productId, quantity: quantity);
    if (success) await fetchCart();
    return success;
  }

  Future<void> updateQuantity(int cartItemId, int quantity) async {
    if (quantity < 1) return;
    await CartService.updateQuantity(cartItemId, quantity);
    await fetchCart();
  }

  Future<void> removeItem(int cartItemId) async {
    await CartService.removeItem(cartItemId);
    await fetchCart();
  }

  Future<void> clearCart() async {
    await CartService.clearCart();
    _items = [];
    notifyListeners();
  }
}
