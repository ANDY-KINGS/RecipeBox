import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _restaurantNameCtrl = TextEditingController();

  String _role = 'user'; // 'user' for Food Lover, 'admin' for Chef
  String _adminTitle = 'Head Chef';
  bool _obscurePassword = true;
  bool _isLoading = false;

  final _adminTitleOptions = [
    'Head Chef',
    'Sous Chef',
    'Restaurant Owner',
    'Home Cook',
    'Nutritionist',
    'Food Blogger',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _restaurantNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userProvider = context.read<UserProvider>();
    final result = await userProvider.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      role: _role,
      adminTitle: _role == 'admin' ? _adminTitle : '',
      restaurantName: _role == 'admin' ? _restaurantNameCtrl.text : '',
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == 'SUCCESS') {
      if (!mounted) return;
      // Show verification email dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Verify Your Email'),
          content: const Text(
            'A verification email has been sent to your inbox. Please verify your email to activate your account before logging in.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back to login
              },
              child: const Text('Go to Login'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header section
                    Padding(
                      padding: const EdgeInsets.only(top: 24.0, bottom: 28.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Create Account',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                              fontSize: 28,
                              letterSpacing: 0.0,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Join the RecipeBox community today',
                            style: GoogleFonts.inter(
                              color: secondaryText,
                              fontSize: 14,
                              letterSpacing: 0.0,
                              height: 1.47,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Full Name input field
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Full Name',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                            fontSize: 14,
                            height: 1.33,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _nameCtrl,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.words,
                          style: GoogleFonts.inter(color: primaryText),
                          decoration: InputDecoration(
                            hintText: 'Enter your name',
                            hintStyle: GoogleFonts.inter(color: Colors.grey.shade500),
                            prefixIcon: Icon(Icons.person_outline_rounded, color: secondaryText),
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
                            if (v == null || v.trim().isEmpty) return 'Enter your name';
                            return null;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Email Address input field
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
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.inter(color: primaryText),
                          decoration: InputDecoration(
                            hintText: 'chef@example.com',
                            hintStyle: GoogleFonts.inter(color: Colors.grey.shade500),
                            prefixIcon: Icon(Icons.mail_outline_rounded, color: secondaryText),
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
                    const SizedBox(height: 20),

                    // Password input field
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Password',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                            fontSize: 14,
                            height: 1.33,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          style: GoogleFonts.inter(color: primaryText),
                          decoration: InputDecoration(
                            hintText: '••••••••',
                            hintStyle: GoogleFonts.inter(color: Colors.grey.shade500),
                            prefixIcon: Icon(Icons.lock_outline_rounded, color: secondaryText),
                            suffixIcon: GestureDetector(
                              onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                              child: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_rounded
                                    : Icons.visibility_rounded,
                                color: secondaryText,
                              ),
                            ),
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
                            if (v == null || v.isEmpty) return 'Enter a password';
                            if (v.length < 6) return 'Password must be at least 6 characters';
                            return null;
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // I am a... Title
                    Text(
                      'I am a...',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Role selection cards
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _role = 'user'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 12.0),
                              decoration: BoxDecoration(
                                color: secondaryBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _role == 'user' ? orange : alternateColor,
                                  width: _role == 'user' ? 2 : 1,
                                ),
                                boxShadow: _role == 'user'
                                    ? [
                                        BoxShadow(
                                          color: orange.withAlpha(20),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        )
                                      ]
                                    : [],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.person_rounded,
                                    color: _role == 'user' ? orange : secondaryText,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Food Lover',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: _role == 'user' ? orange : primaryText,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Browse & save recipes',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      color: secondaryText,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _role = 'admin'),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 12.0),
                              decoration: BoxDecoration(
                                color: secondaryBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _role == 'admin' ? orange : alternateColor,
                                  width: _role == 'admin' ? 2 : 1,
                                ),
                                boxShadow: _role == 'admin'
                                    ? [
                                        BoxShadow(
                                          color: orange.withAlpha(20),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        )
                                      ]
                                    : [],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.restaurant_rounded,
                                    color: _role == 'admin' ? orange : secondaryText,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Chef',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: _role == 'admin' ? orange : primaryText,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Publish your recipes',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      color: secondaryText,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Conditional chef fields (AnimatedSize for smooth transition)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: _role == 'admin'
                          ? Padding(
                              padding: const EdgeInsets.only(top: 24.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Restaurant/Brand Name field
                                  Text(
                                    'Restaurant / Brand Name',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w600,
                                      color: primaryText,
                                      fontSize: 14,
                                      height: 1.33,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _restaurantNameCtrl,
                                    style: GoogleFonts.inter(color: primaryText),
                                    decoration: InputDecoration(
                                      hintText: 'The Spice Garden',
                                      hintStyle: GoogleFonts.inter(color: Colors.grey.shade500),
                                      prefixIcon: Icon(Icons.store_rounded, color: secondaryText),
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
                                      if (_role == 'admin' && (v == null || v.trim().isEmpty)) {
                                        return 'Enter your restaurant or brand name';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 20),

                                  // Professional Title field
                                  Text(
                                    'Professional Title',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w600,
                                      color: primaryText,
                                      fontSize: 14,
                                      height: 1.33,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: secondaryBg,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: alternateColor,
                                        width: 1,
                                      ),
                                    ),
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _adminTitle,
                                      style: GoogleFonts.inter(color: primaryText, fontSize: 14),
                                      dropdownColor: secondaryBg,
                                      decoration: InputDecoration(
                                        prefixIcon: Icon(Icons.badge_outlined, color: secondaryText),
                                        border: InputBorder.none,
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      ),
                                      icon: Icon(Icons.keyboard_arrow_down_rounded, color: secondaryText),
                                      items: _adminTitleOptions.map((title) {
                                        return DropdownMenuItem<String>(
                                          value: title,
                                          child: Text(title, style: GoogleFonts.inter(color: primaryText)),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(() => _adminTitle = val);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 32),

                    // Create Account Button
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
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
                                'Create Account',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Already have an account? Sign In
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: GoogleFonts.inter(
                            color: secondaryText,
                            fontSize: 14,
                            height: 1.47,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Sign In',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              color: orange,
                              fontSize: 14,
                              height: 1.47,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Footer terms and conditions
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'By joining, you agree to our Terms of Service and Privacy Policy',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: secondaryText,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}