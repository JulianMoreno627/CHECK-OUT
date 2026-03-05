import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'database_helper.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<Map<String, dynamic>> _cartItems = [];
  String _selectedMethod = 'Credit';
  bool _saveCard = true;

  final _cardNumberCtrl = TextEditingController();
  final _validUntilCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  final _cardHolderCtrl = TextEditingController();

  static const Color primaryBlue = Color(0xFF4B6EF5);
  static const Color bgColor = Color(0xFFF0F2F5);

  @override
  void initState() {
    super.initState();
    _loadCart();
    _loadDefaultCard();
  }

  Future<void> _loadCart() async {
    final items = await DatabaseHelper.instance.getCartWithProducts();
    if (mounted) setState(() => _cartItems = items);
  }

  Future<void> _loadDefaultCard() async {
    final cards = await DatabaseHelper.instance.getSavedCards();
    if (cards.isNotEmpty && mounted) {
      final card = cards.last;
      setState(() {
        _cardNumberCtrl.text = card['card_number'];
        _validUntilCtrl.text = card['valid_until'];
        _cvvCtrl.text = card['cvv'];
        _cardHolderCtrl.text = card['card_holder'];
      });
    }
  }

  double get _totalPrice => _cartItems.fold(
        0.0,
        (sum, item) => sum + (item['price'] as double) * (item['quantity'] as int),
      );

  Future<void> _proceed() async {
    if (_saveCard && _cardNumberCtrl.text.isNotEmpty) {
      await DatabaseHelper.instance.saveCard({
        'card_number': _cardNumberCtrl.text,
        'valid_until': _validUntilCtrl.text,
        'cvv': _cvvCtrl.text,
        'card_holder': _cardHolderCtrl.text,
        'is_default': 1,
      });
    }
    if (!mounted) return;
    final rawNumber = _cardNumberCtrl.text.replaceAll(' ', '');
    final last4 = rawNumber.length >= 4
        ? rawNumber.substring(rawNumber.length - 4)
        : '****';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          cardHolder: _cardHolderCtrl.text,
          cardLast4: last4,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _validUntilCtrl.dispose();
    _cvvCtrl.dispose();
    _cardHolderCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_back_ios_new,
                color: Color(0xFF1A1A2E), size: 16),
          ),
        ),
        title: const Text(
          'Payment data',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // Total price
            const Text(
              'Total price',
              style: TextStyle(
                  color: Color(0xFF8A94A6),
                  fontSize: 14,
                  fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 2),
            Text(
              '\$${_totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                color: primaryBlue,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 22),

            // Payment Method
            const Text(
              'Payment Method',
              style: TextStyle(
                color: Color(0xFF1A1A2E),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildPaymentMethodSelector(),
            const SizedBox(height: 22),

            // Card number
            const Text(
              'Card number',
              style: TextStyle(
                  color: Color(0xFF1A1A2E),
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildCardNumberField(),
            const SizedBox(height: 16),

            // Valid until + CVV
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Valid until',
                        style: TextStyle(
                            color: Color(0xFF1A1A2E),
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      _buildValidUntilField(),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CVV',
                        style: TextStyle(
                            color: Color(0xFF1A1A2E),
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      _buildCVVField(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Card holder
            const Text(
              'Card holder',
              style: TextStyle(
                  color: Color(0xFF1A1A2E),
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _cardHolderCtrl,
              hint: 'Your name and surname',
              inputType: TextInputType.name,
            ),
            const SizedBox(height: 20),

            // Save card toggle
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Save card data for future payments',
                    style: TextStyle(
                      color: Color(0xFF1A1A2E),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Switch(
                    value: _saveCard,
                    onChanged: (v) => setState(() => _saveCard = v),
                    thumbColor: WidgetStateProperty.all(Colors.white),
                    trackColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return primaryBlue;
                      }
                      return const Color(0xFFDEE2E6);
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Proceed button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _proceed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32)),
                  elevation: 0,
                ),
                child: const Text(
                  'Proceed to confirm',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Payment Method Selector ─────────────────────────────────────────────────
  Widget _buildPaymentMethodSelector() {
    final methods = ['PayPal', 'Credit', 'Wallet'];
    return Row(
      children: [
        for (int i = 0; i < methods.length; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedMethod = methods[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 48,
                decoration: BoxDecoration(
                  color: _selectedMethod == methods[i]
                      ? primaryBlue
                      : primaryBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      methods[i],
                      style: TextStyle(
                        color: _selectedMethod == methods[i]
                            ? Colors.white
                            : const Color(0xFF6C757D),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    if (_selectedMethod == methods[i]) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, size: 12, color: Colors.white),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (i != methods.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }

  // ── Card Number Field ───────────────────────────────────────────────────────
  Widget _buildCardNumberField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: _cardNumberCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(16),
          _CardNumberFormatter(),
        ],
        style: const TextStyle(
          color: Color(0xFF1A1A2E),
          fontSize: 15,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: '•••• •••• •••• ••••',
          hintStyle: const TextStyle(
            color: Color(0xFFBFC8D6),
            letterSpacing: 2,
            fontSize: 15,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: _mastercardIcon(),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
        ),
      ),
    );
  }

  // ── Valid Until Field (MM/YY) ───────────────────────────────────────────────
  Widget _buildValidUntilField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: _validUntilCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
          _DateFormatter(),
        ],
        style: const TextStyle(
            color: Color(0xFF1A1A2E), fontSize: 15),
        decoration: const InputDecoration(
          hintText: '02/26',
          hintStyle:
              TextStyle(color: Color(0xFFBFC8D6), fontSize: 15),
          border: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  // ── CVV Field ───────────────────────────────────────────────────────────────
  Widget _buildCVVField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: _cvvCtrl,
        keyboardType: TextInputType.number,
        obscureText: true,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        style: const TextStyle(
            color: Color(0xFF1A1A2E), fontSize: 15),
        decoration: const InputDecoration(
          hintText: '•••',
          hintStyle: TextStyle(
              color: Color(0xFFBFC8D6),
              fontSize: 20,
              letterSpacing: 2),
          border: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  // ── Generic Text Field ──────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType inputType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        style: const TextStyle(
            color: Color(0xFF1A1A2E), fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              color: Color(0xFFBFC8D6), fontSize: 15),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  // ── Mastercard circles icon ─────────────────────────────────────────────────
  Widget _mastercardIcon() {
    return SizedBox(
      width: 42,
      height: 26,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(
              color: Color(0xFFEB001B),
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            left: 14,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: const Color(0xFFF79E1B).withValues(alpha: 0.88),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Card Number Formatter ───────────────────────────────────────────────────
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// ── Date Formatter MM/YY ────────────────────────────────────────────────────
class _DateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('/', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
