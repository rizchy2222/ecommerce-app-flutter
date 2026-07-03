import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import '../utils/currency_formatter.dart';
import '../widgets/custom_button.dart';
import 'order_success_screen.dart';

enum PaymentMethod { transferBank, eWallet, cod }

class PaymentScreen extends StatefulWidget {
  final String shippingAddress;
  final double totalAmount;

  const PaymentScreen({super.key, required this.shippingAddress, required this.totalAmount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.transferBank;
  bool _isProcessing = false;

  String get _methodLabel {
    switch (_selectedMethod) {
      case PaymentMethod.transferBank:
        return 'Transfer Bank';
      case PaymentMethod.eWallet:
        return 'E-Wallet';
      case PaymentMethod.cod:
        return 'Bayar di Tempat (COD)';
    }
  }

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);
    try {
      final order = await OrderService.checkout(
        paymentMethod: _methodLabel,
        shippingAddress: widget.shippingAddress,
      );
      if (!mounted) return;
      context.read<CartProvider>().clearCart();

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(order: order!)),
        (route) => route.isFirst,
      );
    } catch (e) {
      setState(() => _isProcessing = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pembayaran gagal: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                const Text('Total yang harus dibayar', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.format(widget.totalAmount),
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Pilih Metode Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          _paymentOption(
            method: PaymentMethod.transferBank,
            icon: Icons.account_balance_outlined,
            title: 'Transfer Bank',
            subtitle: 'BCA, BNI, BRI, Mandiri',
          ),
          _paymentOption(
            method: PaymentMethod.eWallet,
            icon: Icons.account_balance_wallet_outlined,
            title: 'E-Wallet',
            subtitle: 'GoPay, OVO, DANA, ShopeePay',
          ),
          _paymentOption(
            method: PaymentMethod.cod,
            icon: Icons.local_shipping_outlined,
            title: 'Bayar di Tempat (COD)',
            subtitle: 'Bayar tunai saat barang tiba',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Ini adalah simulasi pembayaran untuk keperluan demo/skripsi. Tidak ada transaksi uang sungguhan.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CustomButton(
            text: 'Bayar Sekarang',
            onPressed: _processPayment,
            isLoading: _isProcessing,
          ),
        ),
      ),
    );
  }

  Widget _paymentOption({
    required PaymentMethod method,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = _selectedMethod == method;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: () => setState(() => _selectedMethod = method),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade300, width: selected ? 2 : 1),
            borderRadius: BorderRadius.circular(12),
            color: selected ? Theme.of(context).colorScheme.primary.withOpacity(0.05) : Colors.white,
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? Theme.of(context).colorScheme.primary : Colors.grey.shade700),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Radio<PaymentMethod>(
                value: method,
                groupValue: _selectedMethod,
                onChanged: (v) => setState(() => _selectedMethod = v!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
