import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();

  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userProvider = context.read<UserProvider>();
    final result = await userProvider.resetPassword(_emailCtrl.text);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == 'SUCCESS') {
      setState(() => _emailSent = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result,
            style: const TextStyle(height: 1.5),
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orange = const Color(0xFFE85D24);

    final primaryBg = Theme.of(context).scaffoldBackgroundColor;
    final secondaryBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E1E1E);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final alternateColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: primaryBg,
        appBar: AppBar(
          backgroundColor: primaryBg,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: primaryText),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: _emailSent ? _buildSuccessView(context, orange, primaryText, secondaryText) : _buildFormView(primaryBg, secondaryBg, primaryText, secondaryText, alternateColor, orange),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView(Color primaryBg, Color secondaryBg, Color primaryText, Color secondaryText, Color alternateColor, Color orange) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Logo and App Name
          Padding(
            padding: const EdgeInsets.only(top: 24.0, bottom: 28.0),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: orange.withAlpha(31),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    color: orange,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'RecipeBox',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w800,
                    color: orange,
                    fontSize: 28,
                    letterSpacing: 0.0,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),

          // Title and Description
          Padding(
            padding: const EdgeInsets.only(bottom: 28.0),
            child: Column(
              children: [
                Text(
                  'Reset Your Password',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                    fontSize: 24,
                    letterSpacing: 0.0,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your email and we\'ll send you a link to reset your password',
                  style: GoogleFonts.inter(
                    color: secondaryText,
                    fontSize: 14,
                    letterSpacing: 0.0,
                    height: 1.47,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Email Field
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Email Address',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: primaryText,
                  fontSize: 14,
                  height: 1.33,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                style: GoogleFonts.inter(color: primaryText),
                onFieldSubmitted: (_) => _handleResetPassword(),
                decoration: InputDecoration(
                  hintText: 'chef@recipebox.com',
                  hintStyle: GoogleFonts.inter(color: Colors.grey.shade500),
                  prefixIcon: Icon(Icons.email_outlined, color: secondaryText),
                  filled: true,
                  fillColor: secondaryBg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: alternateColor, width: 1.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: alternateColor, width: 1.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: orange, width: 1.5),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter your email';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Send Reset Link Button
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleResetPassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                disabledBackgroundColor: orange.withAlpha(153),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Send Reset Link',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 20),

          // Helper Text
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: orange.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: orange.withAlpha(76), width: 1),
            ),
            child: Text(
              'We\'ll send a password reset link to your email. Click the link to create a new password.',
              style: GoogleFonts.inter(
                color: secondaryText,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context, Color orange, Color primaryText, Color secondaryText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 40),

        // Success Icon
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: orange.withAlpha(31),
            borderRadius: BorderRadius.circular(50),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.check_circle_rounded,
            color: orange,
            size: 60,
          ),
        ),
        const SizedBox(height: 32),

        // Success Title
        Text(
          'Check Your Email',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: primaryText,
            fontSize: 24,
            letterSpacing: 0.0,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),

        // Success Description
        Text(
          'We\'ve sent a password reset link to:\n${_emailCtrl.text}',
          style: GoogleFonts.inter(
            color: secondaryText,
            fontSize: 14,
            letterSpacing: 0.0,
            height: 1.47,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        // Info Box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: orange.withAlpha(25),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: orange.withAlpha(76), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_rounded, color: orange, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'Next Steps:',
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildStepText('1. Check your email inbox', secondaryText),
              const SizedBox(height: 8),
              _buildStepText('2. Click the reset link', secondaryText),
              const SizedBox(height: 8),
              _buildStepText('3. Enter your new password', secondaryText),
              const SizedBox(height: 8),
              _buildStepText('4. Log in with your new password', secondaryText),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Back to Login Button
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Back to Login',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Resend Link Button
        SizedBox(
          height: 54,
          child: OutlinedButton(
            onPressed: () {
              setState(() => _emailSent = false);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: orange,
              side: BorderSide(color: orange, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Didn\'t receive? Resend Link',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: orange,
              ),
            ),
          ),
        ),

        const SizedBox(height: 40),

        // Help Text
        Text(
          'Tip: Check your spam or junk folder if you don\'t see the email in your inbox.',
          style: GoogleFonts.inter(
            color: secondaryText,
            fontSize: 13,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStepText(String text, Color color) {
    return Text(
      text,
      style: GoogleFonts.inter(
        color: color,
        fontSize: 13,
        height: 1.5,
      ),
    );
  }
}
