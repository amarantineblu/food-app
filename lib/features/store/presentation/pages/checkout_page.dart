import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:app_1/features/auth/data/auth_service.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/data/paystack_payment_service.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _paymentService = PaystackPaymentService();
  PaystackCheckout? _checkout;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<String> _requireAccessToken() async {
    final token = await context.read<AuthService>().getAccessToken();
    if (token == null) {
      throw StateError('Please sign in again before continuing to payment.');
    }
    return token;
  }

  String _errorText(Object error) =>
      error.toString().replaceFirst(RegExp(r'^Bad state: '), '');

  Future<void> _startPayment() async {
    if (!_formKey.currentState!.validate()) return;
    final store = context.read<DemoStore>();
    if (store.cartLines.isEmpty) {
      setState(() => _errorMessage = 'Your cart is empty.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final expectedAmountMinor = (store.cartTotal * 100).round();
      final checkout = await _paymentService.initialize(
        accessToken: await _requireAccessToken(),
        currency: 'USD',
        deliveryAddress: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        items: [
          for (final line in store.cartLines)
            (productId: line.product.id, quantity: line.quantity),
        ],
      );
      if (checkout.amountMinor != expectedAmountMinor ||
          checkout.currency != 'USD') {
        throw StateError(
          'The server total does not match your cart. Please refresh and try again.',
        );
      }
      if (!mounted) return;
      setState(() => _checkout = checkout);
      final opened = await launchUrl(
        Uri.parse(checkout.authorizationUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        throw StateError('Could not open the Paystack checkout page.');
      }
    } catch (error) {
      if (mounted) setState(() => _errorMessage = _errorText(error));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _openPaymentPage() async {
    final checkout = _checkout;
    if (checkout == null) return;
    try {
      final opened = await launchUrl(
        Uri.parse(checkout.authorizationUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!opened) {
        throw StateError('Could not open the Paystack checkout page.');
      }
    } catch (error) {
      if (mounted) setState(() => _errorMessage = _errorText(error));
    }
  }

  Future<void> _verifyPayment() async {
    final checkout = _checkout;
    if (checkout == null) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final verification = await _paymentService.verify(
        accessToken: await _requireAccessToken(),
        reference: checkout.reference,
      );
      if (!mounted) return;
      final store = context.read<DemoStore>();
      final currentAmountMinor = (store.cartTotal * 100).round();
      if (!verification.paid) {
        throw StateError('Payment is not confirmed yet. Please try again.');
      }
      if (verification.reference != checkout.reference ||
          verification.amountMinor != checkout.amountMinor ||
          verification.amountMinor != currentAmountMinor ||
          verification.currency != checkout.currency) {
        throw StateError(
          'Payment details do not match this order. Please contact support.',
        );
      }

      final order = store.placeOrder(
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        paymentReference: verification.reference,
      );
      if (order == null) throw StateError('Your cart is empty.');
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/orders',
        (route) => route.isFirst,
      );
    } catch (error) {
      if (mounted) setState(() => _errorMessage = _errorText(error));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<DemoStore>();
    final hasPayment = _checkout != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Where should we bring it?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              const Text(
                'Sign-in is required to pay. Your delivery details stay with this order.',
                style: TextStyle(color: Color(0xFF8C7E75)),
              ),
              const SizedBox(height: 22),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _addressController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Delivery address',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator:
                          (value) =>
                              value == null || value.trim().isEmpty
                                  ? 'Enter a delivery address'
                                  : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator:
                          (value) =>
                              value == null || value.trim().length < 7
                                  ? 'Enter a valid phone number'
                                  : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paystack payment',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Complete payment on Paystack, return here, and verify it. The order is created only after the PHP server confirms payment.',
                        style: TextStyle(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Order total')),
                      Text(
                        '\$${store.cartTotal.toStringAsFixed(2)} USD',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed:
                    _isSubmitting
                        ? null
                        : hasPayment
                        ? _openPaymentPage
                        : _startPayment,
                child:
                    _isSubmitting
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Text(
                          hasPayment
                              ? 'Open Paystack checkout'
                              : 'Continue to Paystack',
                        ),
              ),
              if (hasPayment) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _isSubmitting ? null : _verifyPayment,
                  child: const Text('I have paid — verify payment'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
