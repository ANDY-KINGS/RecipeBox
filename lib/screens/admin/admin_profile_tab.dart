// ignore_for_file: deprecated_member_use, sized_box_for_whitespace, unused_local_variable, use_build_context_synchronously, curly_braces_in_flow_control_structures
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/user_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/theme_provider.dart';
import 'admin_analytics_screen.dart';

class AdminProfileTab extends StatefulWidget {
  const AdminProfileTab({super.key});

  @override
  State<AdminProfileTab> createState() => _AdminProfileTabState();
}

class _AdminProfileTabState extends State<AdminProfileTab> {
  bool _salesNotifications = true;

  DateTime _getStartOfWeek() {
    final now = DateTime.now();
    final weekday = now.weekday;
    final monday = now.subtract(Duration(days: weekday - 1));
    return DateTime(monday.year, monday.month, monday.day);
  }

  // ─── Restaurant Branding ────────────────────────────────────────────────────
  void _showRestaurantBrandingSheet(UserProvider userProvider) {
    final nameCtrl =
        TextEditingController(text: userProvider.restaurantName);
    final titleCtrl =
        TextEditingController(text: userProvider.adminTitle);
    final logoCtrl =
        TextEditingController(text: userProvider.restaurantLogo);
    final bannerCtrl =
        TextEditingController(text: userProvider.restaurantBanner);
    final descCtrl =
        TextEditingController(text: userProvider.restaurantDescription);
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.store_rounded,
                            color: Colors.blue.shade600, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Restaurant Branding',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sheetLabel('Restaurant / Brand Name'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    decoration: _sheetDecor(
                      hint: 'e.g. Mama\'s Kitchen',
                      icon: Icons.store_rounded,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetLabel('Admin Title / Role'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleCtrl,
                    decoration: _sheetDecor(
                      hint: 'e.g. Executive Chef',
                      icon: Icons.badge_rounded,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetLabel('Logo Image URL'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: logoCtrl,
                    decoration: _sheetDecor(
                      hint: 'https://example.com/logo.png',
                      icon: Icons.image_rounded,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetLabel('Banner Image URL'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: bannerCtrl,
                    decoration: _sheetDecor(
                      hint: 'https://example.com/banner.png',
                      icon: Icons.landscape_rounded,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetLabel('Description'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Tell us about your brand...',
                      prefixIcon: const Icon(Icons.description_rounded, size: 20),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 13),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE85D24),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              setModalState(() => saving = true);
                              try {
                                final uid =
                                    userProvider.currentUser!.uid;
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(uid)
                                    .update({
                                  'restaurantName':
                                      nameCtrl.text.trim(),
                                  'adminTitle': titleCtrl.text.trim(),
                                  'restaurantLogo': logoCtrl.text.trim(),
                                  'restaurantBanner': bannerCtrl.text.trim(),
                                  'restaurantDescription': descCtrl.text.trim(),
                                });
                                await userProvider.setUser(
                                    userProvider.currentUser);
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(
                                    content: Text(
                                        'Branding updated successfully!'),
                                    backgroundColor: Colors.green,
                                  ));
                                }
                              } catch (e) {
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                          content:
                                              Text('Error: $e')));
                                }
                              } finally {
                                setModalState(() => saving = false);
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2))
                          : Text('Save Changes',
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  // ─── Payout Settings ────────────────────────────────────────────────────────
  void _showPayoutSettingsSheet(UserProvider userProvider) {
    final uid = userProvider.currentUser!.uid;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return FutureBuilder<DocumentSnapshot>(
          future:
              FirebaseFirestore.instance.collection('users').doc(uid).get(),
          builder: (ctx, snap) {
            final data =
                snap.hasData ? (snap.data!.data() as Map<String, dynamic>?) : null;
            final mpesaCtrl = TextEditingController(
                text: data?['payoutMpesa'] ?? '');
            final bankCtrl = TextEditingController(
                text: data?['payoutBank'] ?? '');
            final accountCtrl = TextEditingController(
                text: data?['payoutBankAccount'] ?? '');
            bool saving = false;

            return StatefulBuilder(builder: (ctx, setModalState) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Colors.green.shade600,
                                size: 22),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Payout Settings',
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Configure where your earnings are sent.',
                        style: GoogleFonts.inter(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 20),
                      _sheetLabel('M-Pesa Phone Number'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: mpesaCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: _sheetDecor(
                          hint: '0712 345 678',
                          icon: Icons.phone_android_rounded,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _sheetLabel('Bank Name'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: bankCtrl,
                        decoration: _sheetDecor(
                          hint: 'e.g. KCB, Equity, NCBA',
                          icon: Icons.account_balance_rounded,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _sheetLabel('Bank Account Number'),
                      const SizedBox(height: 6),
                      TextField(
                        controller: accountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _sheetDecor(
                          hint: 'e.g. 1234567890',
                          icon: Icons.credit_card_rounded,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: saving
                              ? null
                              : () async {
                                  setModalState(() => saving = true);
                                  try {
                                    await FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(uid)
                                        .update({
                                      'payoutMpesa':
                                          mpesaCtrl.text.trim(),
                                      'payoutBank':
                                          bankCtrl.text.trim(),
                                      'payoutBankAccount':
                                          accountCtrl.text.trim(),
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                        content: Text(
                                            'Payout info saved!'),
                                        backgroundColor: Colors.green,
                                      ));
                                    }
                                  } catch (e) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx)
                                          .showSnackBar(SnackBar(
                                              content:
                                                  Text('Error: $e')));
                                    }
                                  } finally {
                                    setModalState(
                                        () => saving = false);
                                  }
                                },
                          child: saving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2))
                              : Text('Save Payout Info',
                                  style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            });
          },
        );
      },
    );
  }

  // ─── Security (Change Password) ──────────────────────────────────────────────
  void _showSecuritySheet() {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool saving = false;
    String? errorMsg;
    bool obscureCurrent = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.security_rounded,
                            color: Colors.red.shade600, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Change Password',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (errorMsg != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        errorMsg!,
                        style: GoogleFonts.inter(
                            color: Colors.red.shade700, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _sheetLabel('Current Password'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: currentCtrl,
                    obscureText: obscureCurrent,
                    decoration: _sheetDecor(
                      hint: '••••••••',
                      icon: Icons.lock_outline_rounded,
                      suffixIcon: IconButton(
                        icon: Icon(obscureCurrent
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setModalState(
                            () => obscureCurrent = !obscureCurrent),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetLabel('New Password'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: newCtrl,
                    obscureText: obscureNew,
                    decoration: _sheetDecor(
                      hint: 'Min. 6 characters',
                      icon: Icons.lock_rounded,
                      suffixIcon: IconButton(
                        icon: Icon(obscureNew
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setModalState(
                            () => obscureNew = !obscureNew),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _sheetLabel('Confirm New Password'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: confirmCtrl,
                    obscureText: obscureConfirm,
                    decoration: _sheetDecor(
                      hint: 'Repeat new password',
                      icon: Icons.lock_rounded,
                      suffixIcon: IconButton(
                        icon: Icon(obscureConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                        onPressed: () => setModalState(
                            () => obscureConfirm = !obscureConfirm),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: saving
                          ? null
                          : () async {
                              final current = currentCtrl.text;
                              final newPass = newCtrl.text;
                              final confirm = confirmCtrl.text;

                              if (current.isEmpty ||
                                  newPass.isEmpty ||
                                  confirm.isEmpty) {
                                setModalState(() =>
                                    errorMsg = 'Please fill all fields.');
                                return;
                              }
                              if (newPass.length < 6) {
                                setModalState(() => errorMsg =
                                    'New password must be at least 6 characters.');
                                return;
                              }
                              if (newPass != confirm) {
                                setModalState(() => errorMsg =
                                    'Passwords do not match.');
                                return;
                              }

                              setModalState(() {
                                saving = true;
                                errorMsg = null;
                              });

                              try {
                                final user = FirebaseAuth.instance.currentUser!;
                                final credential =
                                    EmailAuthProvider.credential(
                                  email: user.email!,
                                  password: current,
                                );
                                await user.reauthenticateWithCredential(
                                    credential);
                                await user.updatePassword(newPass);

                                if (ctx.mounted) Navigator.pop(ctx);
                                if (mounted) {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(const SnackBar(
                                    content: Text(
                                        'Password changed successfully!'),
                                    backgroundColor: Colors.green,
                                  ));
                                }
                              } on FirebaseAuthException catch (e) {
                                setModalState(() {
                                  saving = false;
                                  if (e.code == 'wrong-password') {
                                    errorMsg =
                                        'Current password is incorrect.';
                                  } else {
                                    errorMsg = e.message ??
                                        'Failed to change password.';
                                  }
                                });
                              } catch (e) {
                                setModalState(() {
                                  saving = false;
                                  errorMsg = e.toString();
                                });
                              }
                            },
                      child: saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : Text('Update Password',
                              style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────────
  Widget _sheetLabel(String text) => Text(
        text,
        style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600),
      );

  InputDecoration _sheetDecor({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon,
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      );

  void _handleSignOut(UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              userProvider.signOut();
            },
            child:
                const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final recipeProvider = context.watch<RecipeProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orange = const Color(0xFFE85D24);
    final gold = const Color(0xFFFFD700);

    final primaryBg = Theme.of(context).scaffoldBackgroundColor;
    final secondaryBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E1E1E);
    final secondaryText =
        isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final alternateColor =
        isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    final myRecipes = recipeProvider.recipes
        .where((r) => r.createdBy == userProvider.currentUser!.uid)
        .toList();
    final exoticCount = myRecipes.where((r) => r.isExotic).length;
    final totalPurchases =
        myRecipes.fold<int>(0, (acc, r) => acc + r.accessCount);

    return Scaffold(
      backgroundColor: primaryBg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ────────────────────────────────────────────────────────
            Container(
              height: 280,
              child: Stack(
                alignment: AlignmentDirectional(-1, -1),
                children: [
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [orange, Colors.white],
                        stops: const [0, 1],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(
                          top: 50, left: 24, right: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: secondaryBg,
                              shape: BoxShape.circle,
                              border:
                                  Border.all(color: secondaryBg, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(26),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              userProvider.initials,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.bold,
                                color: orange,
                                fontSize: 32,
                                height: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                userProvider.displayName,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  color: primaryText,
                                  fontSize: 22,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.verified_rounded,
                                  color: orange, size: 20),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (userProvider.adminTitle.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(
                                color: gold,
                                borderRadius:
                                    BorderRadius.circular(9999),
                              ),
                              child: Text(
                                userProvider.adminTitle,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF856404),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          const SizedBox(height: 4),
                          if (userProvider.restaurantName.isNotEmpty)
                            Text(
                              '${userProvider.restaurantName} • Nairobi',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w500,
                                color: secondaryText,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Stats Row ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      label: 'Recipes',
                      value: '${myRecipes.length}',
                      color: orange,
                      bg: secondaryBg,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      dividerColor: alternateColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      label: 'Exotic',
                      value: '$exoticCount',
                      color: const Color(0xFFFFB300),
                      bg: secondaryBg,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      dividerColor: alternateColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      label: 'Sales',
                      value: '$totalPurchases',
                      color: Colors.green.shade600,
                      bg: secondaryBg,
                      primaryText: primaryText,
                      secondaryText: secondaryText,
                      dividerColor: alternateColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Weekly Revenue Bar Chart ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Container(
                decoration: BoxDecoration(
                  color: secondaryBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: alternateColor, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(5),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Weekly Revenue (KES)',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: primaryText,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const AdminAnalyticsScreen()),
                            ),
                            icon: Icon(Icons.open_in_new_rounded,
                                size: 14, color: orange),
                            label: Text(
                              'Full Report',
                              style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: orange),
                            ),
                            style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collectionGroup('purchases')
                            .snapshots(),
                        builder: (context, snapshot) {
                          final weeklyValues =
                              List<double>.filled(7, 0.0);
                          if (snapshot.hasData) {
                            final myRecipeIds =
                                myRecipes.map((r) => r.id).toSet();
                            final startOfWeek = _getStartOfWeek();
                            for (var doc in snapshot.data!.docs) {
                              final data = doc.data()
                                  as Map<String, dynamic>;
                              final recipeId =
                                  data['recipeId'] as String?;
                              if (recipeId != null &&
                                  myRecipeIds.contains(recipeId)) {
                                final paidAt =
                                    (data['paidAt'] as Timestamp?)
                                        ?.toDate();
                                if (paidAt != null &&
                                    paidAt.isAfter(startOfWeek)) {
                                  final dayIndex =
                                      paidAt.weekday - 1;
                                  if (dayIndex >= 0 &&
                                      dayIndex < 7) {
                                    weeklyValues[dayIndex] +=
                                        (data['amount'] as num?)
                                                ?.toDouble() ??
                                            0.0;
                                  }
                                }
                              }
                            }
                          }
                          return _buildWeeklyBarChart(
                              weeklyValues,
                              orange,
                              secondaryText,
                              alternateColor,
                              secondaryBg);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Management Section ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Management',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildManagementTile(
                    title: 'Restaurant Branding',
                    subtitle: 'Logo, banner & description',
                    icon: Icons.store_rounded,
                    iconColor: Colors.blue.shade600,
                    bg: secondaryBg,
                    border: alternateColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () =>
                        _showRestaurantBrandingSheet(userProvider),
                  ),
                  _buildManagementTile(
                    title: 'Payout Settings',
                    subtitle: 'Manage M-Pesa & Bank info',
                    icon: Icons.account_balance_wallet_rounded,
                    iconColor: Colors.green.shade600,
                    bg: secondaryBg,
                    border: alternateColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () =>
                        _showPayoutSettingsSheet(userProvider),
                  ),
                  _buildManagementTile(
                    title: 'Detailed Analytics',
                    subtitle: 'Deep dive into sales data',
                    icon: Icons.insights_rounded,
                    iconColor: Colors.amber.shade700,
                    bg: secondaryBg,
                    border: alternateColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const AdminAnalyticsScreen()),
                    ),
                  ),
                  _buildManagementTile(
                    title: 'Security',
                    subtitle: 'Password & Two-factor auth',
                    icon: Icons.security_rounded,
                    iconColor: Colors.red.shade600,
                    bg: secondaryBg,
                    border: alternateColor,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                    onTap: _showSecuritySheet,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Preferences Section ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Preferences',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: secondaryBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: alternateColor, width: 1),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Dark Mode',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: primaryText,
                                ),
                              ),
                              Switch.adaptive(
                                value: themeProvider.isDarkMode,
                                activeTrackColor:
                                    orange.withOpacity(0.5),
                                activeThumbColor: orange,
                                onChanged: (val) =>
                                    themeProvider.toggleTheme(),
                              ),
                            ],
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8.0),
                            child: Divider(
                                height: 16,
                                thickness: 1,
                                color: alternateColor),
                          ),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Sales Notifications',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: primaryText,
                                ),
                              ),
                              Switch.adaptive(
                                value: _salesNotifications,
                                activeTrackColor:
                                    orange.withOpacity(0.5),
                                activeThumbColor: orange,
                                onChanged: (val) => setState(
                                    () => _salesNotifications = val),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Sign Out ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => _handleSignOut(userProvider),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: alternateColor, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(Icons.logout_rounded,
                      color: primaryText, size: 18),
                  label: Text(
                    'Sign Out',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required Color color,
    required Color bg,
    required Color primaryText,
    required Color secondaryText,
    required Color dividerColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dividerColor, width: 1),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color bg,
    required Color border,
    required Color primaryText,
    required Color secondaryText,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(26),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: secondaryText, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyBarChart(
    List<double> values,
    Color orange,
    Color secondaryText,
    Color alternateColor,
    Color bg,
  ) {
    double maxVal = values.fold(0.0, (m, v) => v > m ? v : m);
    if (maxVal == 0) maxVal = 1000.0;

    final weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (index) {
        final value = values[index];
        final heightFactor = value / maxVal;
        final double barHeight = value > 0
            ? (heightFactor * 120.0).clamp(12.0, 120.0)
            : 6.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 14,
              child: Text(
                value > 0
                    ? (value >= 1000
                        ? '${(value / 1000).toStringAsFixed(1)}k'
                        : value.toStringAsFixed(0))
                    : '',
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: orange,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 16,
              height: barHeight,
              decoration: BoxDecoration(
                color: value > 0 ? orange : alternateColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdays[index],
              style: GoogleFonts.inter(
                fontSize: 10,
                color: secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      }),
    );
  }
}