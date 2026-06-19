import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/recipe_model.dart';
import '../../providers/user_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../services/payment_service.dart';
import '../../widgets/recipe_image.dart';

class PaymentScreen extends StatefulWidget {
  final RecipeModel recipe;

  const PaymentScreen({
    super.key,
    required this.recipe,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.mpesa;
  bool _isProcessing = false;
  String? _errorMessage;

  // M-Pesa
  late TextEditingController _phoneController;

  // Card
  late TextEditingController _emailController;
  late TextEditingController _cardNumberController;
  late TextEditingController _expiryController;
  late TextEditingController _cvvController;
  late TextEditingController _cardNameController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _cardNumberController = TextEditingController();
    _expiryController = TextEditingController();
    _cvvController = TextEditingController();
    _cardNameController = TextEditingController();

    final userProvider = context.read<UserProvider>();
    _emailController.text = userProvider.email;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardNameController.dispose();
    super.dispose();
  }

  Future<void> _handlePayment() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final purchaseProvider = context.read<PurchaseProvider>();

      if (userProvider.currentUser == null) {
        throw Exception('User not authenticated');
      }

      PaymentResult result;

      if (_selectedMethod == PaymentMethod.mpesa) {
        if (_phoneController.text.isEmpty) {
          throw Exception('Please enter your phone number');
        }
        if (!PaymentService.isValidPhoneNumber(_phoneController.text)) {
          throw Exception(
              'Invalid phone number. Use format: 0712345678 or 254712345678');
        }

        // Read real M-Pesa credentials from .env
        final consumerKey = dotenv.env['MPESA_CONSUMER_KEY'] ?? '';
        final consumerSecret = dotenv.env['MPESA_CONSUMER_SECRET'] ?? '';
        final shortCode = dotenv.env['MPESA_SHORT_CODE'] ?? '';
        final passKey = dotenv.env['MPESA_PASS_KEY'] ?? '';

        if (consumerKey.isEmpty || consumerSecret.isEmpty) {
          throw Exception('M-Pesa credentials are not configured. Please check .env file.');
        }

        result = await PaymentService.chargeMpesa(
          phoneNumber: _phoneController.text.trim(),
          amountKES: widget.recipe.price,
          recipeId: widget.recipe.id,
          recipeName: widget.recipe.name,
          consumerKey: consumerKey,
          consumerSecret: consumerSecret,
          shortCode: shortCode,
          passKey: passKey,
        );
      } else {
        // Validate card fields
        if (_cardNameController.text.trim().isEmpty) {
          throw Exception('Please enter the cardholder name');
        }
        final rawCard = _cardNumberController.text.replaceAll(' ', '');
        if (rawCard.length < 16) {
          throw Exception('Please enter a valid 16-digit card number');
        }
        if (_expiryController.text.trim().length < 5) {
          throw Exception('Please enter a valid expiry date (MM/YY)');
        }
        if (_cvvController.text.trim().length < 3) {
          throw Exception('Please enter a valid CVV');
        }
        if (_emailController.text.trim().isEmpty) {
          throw Exception('Please enter your email');
        }

        result = await PaymentService.chargeCard(
          context: context,
          email: _emailController.text.trim(),
          amountKES: widget.recipe.price,
          recipeId: widget.recipe.id,
          recipeName: widget.recipe.name,
          cardNumber: rawCard,
          expiryDate: _expiryController.text.trim(),
          cvv: _cvvController.text.trim(),
          cardholderName: _cardNameController.text.trim(),
        );
      }

      if (!mounted) return;

      if (result.success) {
        // Record purchase in database
        await purchaseProvider.recordPurchase(
          userId: userProvider.currentUser!.uid,
          recipeId: widget.recipe.id,
          amount: widget.recipe.price,
          reference: result.reference,
        );

        _showSuccessDialog();
      } else {
        setState(() {
          _errorMessage = result.error ?? 'Payment failed';
        });
      }
    } catch (e) {
      debugPrint('Payment error: $e');
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(
          Icons.check_circle,
          color: Color(0xFFE85D24),
          size: 60,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Unlocked!',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You now have access to ${widget.recipe.name}',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close payment screen
            },
            child: Text(
              'View Recipe',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFFE85D24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Unlock Recipe',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recipe Summary
              _buildRecipeSummary(),
              const SizedBox(height: 32),

              // Payment Method Selection
              Text(
                'Payment Method',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildPaymentMethodSelector(),
              const SizedBox(height: 24),

              // Payment Input Fields
              _buildPaymentForm(),
              const SizedBox(height: 24),

              // Error Message
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Pay Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _handlePayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE85D24),
                    disabledBackgroundColor: Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isProcessing
                      ? SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Pay KES ${widget.recipe.price.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // Terms
              Center(
                child: Text(
                  'One-time payment • Unlock forever',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeSummary() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade900
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          RecipeImage(
            url: widget.recipe.imageUrl,
            width: 80,
            height: 80,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(12),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.recipe.name,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star_rounded,
                        color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Exotic Recipe',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildMethodCard(
            method: PaymentMethod.mpesa,
            icon: '📱',
            label: 'M-Pesa',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMethodCard(
            method: PaymentMethod.card,
            icon: '💳',
            label: 'Card',
          ),
        ),
      ],
    );
  }

  Widget _buildMethodCard({
    required PaymentMethod method,
    required String icon,
    required String label,
  }) {
    final isSelected = _selectedMethod == method;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = method),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected
                ? const Color(0xFFE85D24)
                : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected
              ? const Color(0xFFE85D24).withAlpha(25)
              : Colors.transparent,
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentForm() {
    if (_selectedMethod == PaymentMethod.mpesa) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Safaricom Phone Number',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              hintText: 'e.g. 0712345678 or 254712345678',
              prefixIcon: const Icon(Icons.phone_android_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 13, color: Colors.green.shade600),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'You will receive an M-Pesa PIN prompt on your phone',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.green.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      );

    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardLabel('Cardholder Name'),
          const SizedBox(height: 8),
          TextField(
            controller: _cardNameController,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            decoration: _cardInputDecoration(
              hint: 'John Doe',
              prefixIcon: Icons.person_outline_rounded,
            ),
          ),
          const SizedBox(height: 16),
          _cardLabel('Card Number'),
          const SizedBox(height: 8),
          TextField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,
            maxLength: 19, // 16 digits + 3 spaces
            inputFormatters: [_CardNumberFormatter()],
            decoration: _cardInputDecoration(
              hint: '1234 5678 9012 3456',
              prefixIcon: Icons.credit_card_rounded,
              counterText: '',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardLabel('Expiry Date'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _expiryController,
                      keyboardType: TextInputType.number,
                      maxLength: 5,
                      inputFormatters: [_ExpiryDateFormatter()],
                      decoration: _cardInputDecoration(
                        hint: 'MM/YY',
                        prefixIcon: Icons.calendar_today_rounded,
                        counterText: '',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardLabel('CVV'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _cvvController,
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      obscureText: true,
                      decoration: _cardInputDecoration(
                        hint: '123',
                        prefixIcon: Icons.lock_outline_rounded,
                        counterText: '',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _cardLabel('Email'),
          const SizedBox(height: 8),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _cardInputDecoration(
              hint: 'your@email.com',
              prefixIcon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.lock_rounded, size: 12, color: Colors.grey.shade500),
              const SizedBox(width: 4),
              Text(
                'Your card details are encrypted and secure',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      );
    }
  }

  Widget _cardLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade600,
      ),
    );
  }

  InputDecoration _cardInputDecoration({
    required String hint,
    required IconData prefixIcon,
    String? counterText,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(prefixIcon, size: 20, color: Colors.grey.shade500),
      counterText: counterText,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
    );
  }
}

/// Formats card number input as "1234 5678 9012 3456"
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length && i < 16; i++) {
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

/// Formats expiry as "MM/YY"
class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length && i < 4; i++) {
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
