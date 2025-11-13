import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/order_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

const Color kDeepTeal = Color(0xFF00695C);
const Color kTeal = Color(0xFF00897B);
const Color kLightTeal = Color(0xFF4DB6AC);
const Color kAmber = Color(0xFFFFB300);
const Color kLightAmber = Color(0xFFFFE082);
const Color kOffWhite = Color(0xFFFAFAFA);
const Color kRichBlack = Color(0xFF1A1A1A);
const Color kGrey = Color(0xFF424242);

enum PaymentMethod { card, gcash, bank }

class PaymentScreen extends StatefulWidget {
  final double totalAmount;

  const PaymentScreen({super.key, required this.totalAmount});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.card;
  bool _isLoading = false;

  Future<void> _processPayment() async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(const Duration(seconds: 3));
      await cartProvider.placeOrder();
      await cartProvider.clearCart();

      if (!mounted) return;
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OrderSuccessScreen()),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to place order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String formattedTotal = '₱${widget.totalAmount.toStringAsFixed(2)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Payment'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Total Amount:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              formattedTotal,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: kTeal,
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            Text(
              'Select Payment Method:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Column(
              children: [
                RadioListTile<PaymentMethod>(
                  title: const Text('Credit/Debit Card'),
                  secondary: const Icon(Icons.credit_card),
                  value: PaymentMethod.card,
                  groupValue: _selectedMethod,
                  onChanged: (PaymentMethod? value) {
                    if (value != null) {
                      setState(() {
                        _selectedMethod = value;
                      });
                    }
                  },
                ),
                RadioListTile<PaymentMethod>(
                  title: const Text('GCash'),
                  secondary: const Icon(Icons.phone_android),
                  value: PaymentMethod.gcash,
                  groupValue: _selectedMethod,
                  onChanged: (PaymentMethod? value) {
                    if (value != null) {
                      setState(() {
                        _selectedMethod = value;
                      });
                    }
                  },
                ),
                RadioListTile<PaymentMethod>(
                  title: const Text('Bank Transfer'),
                  secondary: const Icon(Icons.account_balance),
                  value: PaymentMethod.bank,
                  groupValue: _selectedMethod,
                  onChanged: (PaymentMethod? value) {
                    if (value != null) {
                      setState(() {
                        _selectedMethod = value;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: kTeal,
              ),
              onPressed: _isLoading ? null : _processPayment,
              child: _isLoading
                  ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
                  : Text(
                'Pay Now ($formattedTotal)',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}