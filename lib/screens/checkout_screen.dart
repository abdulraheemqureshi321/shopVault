import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../config/app_theme.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/shared_widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0;
  String _paymentMethod = 'cod';
  AddressModel? _selectedAddress;
  final _addressForm = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _phoneC = TextEditingController();
  final _streetC = TextEditingController();
  final _cityC = TextEditingController();
  final _stateC = TextEditingController();
  final _zipC = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null && user.addresses.isNotEmpty) {
      _selectedAddress = user.addresses.firstWhere((a) => a.isDefault, orElse: () => user.addresses.first);
    }
  }

  @override
  void dispose() {
    _nameC.dispose();
    _phoneC.dispose();
    _streetC.dispose();
    _cityC.dispose();
    _stateC.dispose();
    _zipC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'en_PK', symbol: 'Rs. ', decimalDigits: 0);
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step indicator
            Row(
              children: [
                _stepDot(0, 'Address'),
                _stepLine(0),
                _stepDot(1, 'Payment'),
                _stepLine(1),
                _stepDot(2, 'Confirm'),
              ],
            ),
            const SizedBox(height: 24),

            if (_step == 0) _buildAddressStep(),
            if (_step == 1) _buildPaymentStep(),
            if (_step == 2) _buildConfirmStep(formatter, cart),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          border: Border(top: BorderSide(color: AppColors.border.withValues(alpha: 0.3))),
        ),
        child: SafeArea(
          child: Row(
            children: [
              if (_step > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _step--),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Back'),
                  ),
                ),
              if (_step > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Consumer<OrderProvider>(
                  builder: (_, orderProv, __) => GradientButton(
                    text: _step == 2 ? 'Place Order' : 'Continue',
                    isLoading: orderProv.isLoading,
                    onPressed: _handleNext,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressStep() {
    final user = context.watch<AuthProvider>().user;
    final addresses = user?.addresses ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Shipping Address', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 16),
        if (addresses.isNotEmpty) ...[
          ...addresses.map((addr) => GestureDetector(
            onTap: () => setState(() => _selectedAddress = addr),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _selectedAddress?.id == addr.id ? AppColors.primary : AppColors.border, width: _selectedAddress?.id == addr.id ? 1.5 : 1),
              ),
              child: Row(
                children: [
                  Icon(_selectedAddress?.id == addr.id ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: _selectedAddress?.id == addr.id ? AppColors.primary : AppColors.textHint, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(addr.fullName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        Text(addr.formatted, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        Text(addr.phone, style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border),
          const SizedBox(height: 12),
          Text('Or add a new address:', style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
        ],
        _buildNewAddressForm(),
      ],
    );
  }

  Widget _buildNewAddressForm() {
    return Form(
      key: _addressForm,
      child: Column(
        children: [
          _field(_nameC, 'Full Name', Icons.person_outline),
          _field(_phoneC, 'Phone Number', Icons.phone_outlined, type: TextInputType.phone),
          _field(_streetC, 'Street Address', Icons.location_on_outlined),
          Row(children: [
            Expanded(child: _field(_cityC, 'City', Icons.location_city)),
            const SizedBox(width: 12),
            Expanded(child: _field(_stateC, 'State', Icons.map_outlined)),
          ]),
          _field(_zipC, 'ZIP Code', Icons.pin_outlined, type: TextInputType.number),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, IconData icon, {TextInputType? type}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: AppColors.textHint, size: 20)),
        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
      ),
    );
  }

  Widget _buildPaymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment Method', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 16),
        _paymentOption('cod', 'Cash on Delivery', Icons.money_rounded, 'Pay when your order arrives'),
        _paymentOption('stripe', 'Pay with Card', Icons.credit_card_rounded, 'Secure payment via Stripe'),
      ],
    );
  }

  Widget _paymentOption(String value, String title, IconData icon, String subtitle) {
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _paymentMethod == value ? AppColors.primary : AppColors.border, width: _paymentMethod == value ? 1.5 : 1),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 15)),
              Text(subtitle, style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
            ]),
          ),
          Icon(_paymentMethod == value ? Icons.radio_button_checked : Icons.radio_button_off,
              color: _paymentMethod == value ? AppColors.primary : AppColors.textHint),
        ]),
      ),
    );
  }

  Widget _buildConfirmStep(NumberFormat formatter, CartProvider cart) {
    final address = _selectedAddress ??
        (_nameC.text.isNotEmpty
            ? AddressModel(fullName: _nameC.text, phone: _phoneC.text, street: _streetC.text, city: _cityC.text, state: _stateC.text, zipCode: _zipC.text)
            : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order Summary', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 16),
        // Address summary
        _summaryCard('Shipping To', [
          if (address != null) ...[address.fullName, address.formatted, address.phone],
        ], Icons.location_on_outlined),
        const SizedBox(height: 12),
        _summaryCard('Payment', [_paymentMethod == 'stripe' ? 'Pay with Card (Stripe)' : 'Cash on Delivery'], Icons.payment_rounded),
        const SizedBox(height: 12),
        // Items
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${cart.itemCount} item(s)', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              ...cart.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text('${item.product.name} x${item.quantity}', maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
                    Text(formatter.format(item.itemTotal), style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                  ],
                ),
              )),
              const Divider(color: AppColors.border, height: 20),
              _row('Subtotal', formatter.format(cart.total)),
              _row('Shipping', cart.shippingPrice == 0 ? 'FREE' : formatter.format(cart.shippingPrice)),
              _row('Tax', formatter.format(cart.taxPrice)),
              const SizedBox(height: 6),
              _row('Total', formatter.format(cart.grandTotal), bold: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String title, List<String> lines, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.bgCard, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                ...lines.map((l) => Text(l, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: bold ? AppColors.textPrimary : AppColors.textSecondary, fontSize: 13, fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
          Text(value, style: TextStyle(color: bold ? AppColors.primary : AppColors.textPrimary, fontSize: bold ? 16 : 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
        ],
      ),
    );
  }

  Widget _stepDot(int index, String label) {
    final active = _step >= index;
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : AppColors.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: active ? AppColors.primary : AppColors.border),
            ),
            child: Center(
              child: active && _step > index
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : Text('${index + 1}', style: TextStyle(color: active ? Colors.white : AppColors.textHint, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: active ? AppColors.textPrimary : AppColors.textHint, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _stepLine(int index) {
    return Expanded(child: Container(height: 2, color: _step > index ? AppColors.primary : AppColors.border, margin: const EdgeInsets.only(bottom: 18)));
  }

  void _handleNext() async {
    if (_step == 0) {
      if (_selectedAddress == null) {
        if (!_addressForm.currentState!.validate()) return;
        _selectedAddress = AddressModel(fullName: _nameC.text, phone: _phoneC.text, street: _streetC.text, city: _cityC.text, state: _stateC.text, zipCode: _zipC.text);
      }
      setState(() => _step = 1);
    } else if (_step == 1) {
      setState(() => _step = 2);
    } else {
      // Place order
      final addr = _selectedAddress!;
      final order = await context.read<OrderProvider>().placeOrder(
        shippingAddress: addr.toJson(),
        paymentMethod: _paymentMethod,
      );
      if (order != null && mounted) {
        context.read<CartProvider>().resetCart();
        Navigator.pushReplacementNamed(context, '/order-success', arguments: order.orderNumber);
      }
    }
  }
}
