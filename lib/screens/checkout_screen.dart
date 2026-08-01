import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  String _paymentMethod = 'Cash on Delivery';
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      if (mounted) {
        final phone =
            (state.currentUser?.phone != null &&
                state.currentUser!.phone.isNotEmpty)
            ? state.currentUser!.phone
            : '+62 812-3456-7890';
        _phoneController.text = phone;

        final address = state.userAddress.isNotEmpty
            ? state.userAddress
            : (state.currentUser?.address.isNotEmpty == true
                  ? state.currentUser!.address
                  : 'Jl. Malioboro No. 12, Danurejan, Yogyakarta');
        _addressController.text = address;
      }
    });
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder(String notes) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isPlacingOrder = true;
    });

    await context.read<AppState>().placeOrder(
      specialNotes: notes,
      deliveryAddress: _addressController.text.isNotEmpty
          ? _addressController.text
          : context.read<AppState>().userAddress,
      paymentMethod: _paymentMethod,
    );

    setState(() {
      _isPlacingOrder = false;
    });

    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/customer/confirmation',
        ModalRoute.withName('/customer/explore'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;
    final notes = (ModalRoute.of(context)?.settings.arguments as String?) ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Delivery Information Display Card (No input fields)
              Card(
                elevation: 0,
                color: BreadHubTheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: BreadHubTheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: BreadHubTheme.primaryColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Delivery Address',
                                style: textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: BreadHubTheme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: BreadHubTheme.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _addressController.text.isNotEmpty
                            ? _addressController.text
                            : state.userAddress,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: BreadHubTheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            color: BreadHubTheme.secondaryColor,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              state.currentUser?.name ?? 'Customer',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.phone_outlined,
                            color: BreadHubTheme.secondaryColor,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _phoneController.text.isNotEmpty
                                ? _phoneController.text
                                : '+62 812-3456-7890',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: BreadHubTheme.secondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Payment Methods
              Text(
                'Payment Method',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _paymentMethod = 'Cash on Delivery';
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.payments_outlined,
                              color: BreadHubTheme.primaryColor,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Cash on Delivery',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Icon(
                              _paymentMethod == 'Cash on Delivery'
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: BreadHubTheme.primaryColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _paymentMethod = 'Bank Transfer';
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.account_balance_outlined,
                              color: BreadHubTheme.primaryColor,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Bank Transfer (BCA / Mandiri / QRIS)',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Icon(
                              _paymentMethod == 'Bank Transfer'
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: BreadHubTheme.primaryColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Summary
              Text(
                'Order Summary',
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                color: BreadHubTheme.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal'),
                          Text(AppState.formatIDR(state.cartSubtotal)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Delivery Fee'),
                          Text(AppState.formatIDR(state.deliveryFee)),
                        ],
                      ),
                      const Divider(
                        height: 24,
                        color: BreadHubTheme.outlineVariant,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Grand Total',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            AppState.formatIDR(state.cartTotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: BreadHubTheme.primaryColor,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              // Pay Button
              _isPlacingOrder
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: BreadHubTheme.primaryColor,
                      ),
                    )
                  : ElevatedButton(
                      onPressed: () => _handlePlaceOrder(notes),
                      child: const Text('Place Order'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
