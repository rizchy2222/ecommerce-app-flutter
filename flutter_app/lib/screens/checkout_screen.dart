import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/currency_formatter.dart';
import '../widgets/custom_button.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _addressController = TextEditingController(text: user?.address ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    const shippingCost = 15000.0;
    final grandTotal = cart.total + shippingCost;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          TextField(
            controller: _addressController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Masukkan alamat lengkap...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
          const SizedBox(height: 24),
          const Text('Ringkasan Pesanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          ...cart.items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(child: Text('${item.name} x${item.quantity}', overflow: TextOverflow.ellipsis)),
                  Text(CurrencyFormatter.format(item.subtotal)),
                ],
              ),
            ),
          ),
          const Divider(height: 28),
          _summaryRow('Subtotal', CurrencyFormatter.format(cart.total)),
          const SizedBox(height: 6),
          _summaryRow('Ongkos Kirim', CurrencyFormatter.format(shippingCost)),
          const Divider(height: 28),
          _summaryRow('Total Bayar', CurrencyFormatter.format(grandTotal), bold: true),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomButton(
            text: 'Lanjut ke Pembayaran',
            onPressed: () {
              if (_addressController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alamat pengiriman wajib diisi.'), backgroundColor: Colors.red),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentScreen(
                    shippingAddress: _addressController.text.trim(),
                    totalAmount: grandTotal,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 17 : 14);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}
