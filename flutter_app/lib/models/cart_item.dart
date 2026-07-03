class CartItem {
  final int cartItemId;
  final int productId;
  final String name;
  final double price;
  final String imageUrl;
  final int stock;
  int quantity;

  CartItem({
    required this.cartItemId,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.stock,
    required this.quantity,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartItemId: json['cart_item_id'],
      productId: json['id'],
      name: json['name'] ?? '',
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] ?? '',
      stock: json['stock'] ?? 0,
      quantity: json['quantity'] ?? 1,
    );
  }

  double get subtotal => price * quantity;
}
