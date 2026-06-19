import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../providers/user_provider.dart';
import '../../services/diagnostic_service.dart';

class DiagnosticsScreen extends StatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  Map<String, dynamic>? _diagnostics;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _runDiagnostics();
  }

  Future<void> _runDiagnostics() async {
    setState(() => _isLoading = true);
    final results = await DiagnosticService.runDiagnostics();
    setState(() {
      _diagnostics = results;
      _isLoading = false;
    });
    DiagnosticService.printDiagnosticsReport(results);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Diagnostics & Debug Info'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info Section
            _buildSection(
              title: 'User Information',
              isDark: isDark,
              content: [
                _buildInfoRow('Status', userProvider.isLoggedIn ? '✅ Logged In' : '❌ Not Logged In'),
                if (userProvider.isLoggedIn) ...[
                  _buildInfoRow('Name', userProvider.displayName),
                  _buildInfoRow('Email', userProvider.email),
                  _buildInfoRow('Role', userProvider.role),
                  _buildInfoRow('Email Verified',
                      FirebaseAuth.instance.currentUser?.emailVerified == true ? '✅ Yes' : '❌ No'),
                ],
              ],
            ),
            const SizedBox(height: 16),

            // Diagnostics Section
            if (_diagnostics != null)
              _buildSection(
                title: 'System Health Check',
                isDark: isDark,
                content: [
                  ..._buildDiagnosticsContent(),
                ],
              ),

            const SizedBox(height: 16),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _runDiagnostics,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(
                        'Refresh Diagnostics',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Close',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Help Section
            _buildSection(
              title: 'Troubleshooting Help',
              isDark: isDark,
              content: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🔴 Red Status (Error)',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'There\'s a critical issue. Check your connection and try again.',
                        style: GoogleFonts.inter(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '🟠 Orange Status (Warning)',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Something might not be working correctly. May still function.',
                        style: GoogleFonts.inter(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '🟢 Green Status (OK)',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Everything is working as expected.',
                        style: GoogleFonts.inter(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required bool isDark,
    required List<Widget> content,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...content,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
          Flexible(
            child: Text(
              value,
              style: GoogleFonts.inter(fontSize: 12),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDiagnosticsContent() {
    final checks = _diagnostics!['checks'] as Map<String, dynamic>;
    final widgets = <Widget>[];

    for (final entry in checks.entries) {
      final status = entry.value['status'] ?? 'unknown';
      final statusIcon = status == 'ok'
          ? '✅'
          : status == 'warning'
              ? '⚠️'
              : '❌';
      final message = entry.value['message'] ?? 'No message';

      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$statusIcon ${entry.key.replaceAll('_', ' ').toUpperCase()}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message,
                style: GoogleFonts.inter(fontSize: 11),
              ),
            ],
          ),
        ),
      );
    }

    return widgets;
  }
}
