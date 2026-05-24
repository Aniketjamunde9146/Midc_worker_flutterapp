import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:midcworker/helpers/app_colors.dart';

/// This screen is opened when the user taps the reset link in their email.
/// Supabase deep links into: com.midcworker.app.midcworker://reset-password
/// The app_links package (already used for login-callback) picks it up and
/// navigates here.  Supabase SDK auto-exchanges the token from the URL, so by
/// the time this widget builds the user already has a PASSWORD_RECOVERY session.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLoading = false;
  bool _passwordVisible = false;
  bool _confirmVisible = false;
  bool _success = false;

  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _dotController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ── password strength ──────────────────────────────────────────────────────
  int _strength(String pw) {
    int score = 0;
    if (pw.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(pw)) score++;
    if (RegExp(r'[0-9]').hasMatch(pw)) score++;
    if (RegExp(r'[!@#\$&*~%^]').hasMatch(pw)) score++;
    return score; // 0-4
  }

  Color _strengthColor(int s) {
    switch (s) {
      case 1:
        return Colors.redAccent;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 4:
        return const Color(0xFF22C55E);
      default:
        return Colors.grey.shade200;
    }
  }

  String _strengthLabel(int s) {
    switch (s) {
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      default:
        return '';
    }
  }

  // ── submit ─────────────────────────────────────────────────────────────────
  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: _passwordController.text.trim()),
      );
      if (!mounted) return;
      setState(() => _success = true);

      // Sign out so the user logs in fresh with the new password
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _friendlyError(String raw) {
    if (raw.contains('same password')) {
      return 'New password must be different from your old one.';
    }
    if (raw.contains('network') || raw.contains('SocketException')) {
      return 'No internet connection.';
    }
    return 'Something went wrong. Please try again.';
  }

  void _showSnackBar(String message,
      {Color backgroundColor = Colors.redAccent,
      IconData icon = Icons.error_outline}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 3),
          content: Row(children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      color: Colors.white)),
            ),
          ]),
        ),
      );
  }

  // ── build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final pw = _passwordController.text;
    final strength = _strength(pw);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Hero ──────────────────────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.35,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/login.png'),
                  fit: BoxFit.cover,
                ),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 25, vertical: 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          size: 16, color: AppColors.primaryBlue),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'New Password 🔑',
                    style: TextStyle(
                        fontSize: 18,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue),
                  ),
                  const Text(
                    'Choose a strong password to secure your account.',
                    style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w500,
                        color: Colors.black87),
                  ),
                ],
              ),
            ),
          ),

          // ── Card ──────────────────────────────────────────────────────
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: screenHeight * 0.7,
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
                child: _success ? _buildSuccess() : _buildForm(strength),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── success state ──────────────────────────────────────────────────────────
  Widget _buildSuccess() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(36),
          ),
          child: const Icon(Icons.check_circle_outline_rounded,
              color: Color(0xFF22C55E), size: 38),
        ),
        const SizedBox(height: 20),
        const Text(
          'Password Updated!',
          style: TextStyle(
              fontSize: 20,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: Colors.black87),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your password has been changed successfully.\nPlease sign in with your new password.',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 13,
              fontFamily: 'Poppins',
              color: Colors.black54,
              height: 1.6),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3F8CFF),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              elevation: 0,
            ),
            onPressed: () {
              // Pop until login screen
              Navigator.of(context)
                  .popUntil((route) => route.isFirst);
            },
            child: const Text(
              'Go to Sign In',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins'),
            ),
          ),
        ),
      ],
    );
  }

  // ── form ──────────────────────────────────────────────────────────────────
  Widget _buildForm(int strength) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    color: Color(0xFF3F8CFF), size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Use at least 8 characters, including a number and a special character (e.g. ! @ # \$) for a strong password.',
                    style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: Colors.black87,
                        height: 1.5),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // New password
          _buildInputLabel('New Password'),
          TextFormField(
            controller: _passwordController,
            obscureText: !_passwordVisible,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Enter new password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(
                    _passwordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: Colors.black54),
                onPressed: () =>
                    setState(() => _passwordVisible = !_passwordVisible),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter a password';
              if (v.length < 8) return 'Minimum 8 characters required';
              return null;
            },
          ),

          // Strength bar
          if (_passwordController.text.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 4),
                    height: 4,
                    decoration: BoxDecoration(
                      color: i < strength
                          ? _strengthColor(strength)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 4),
            Text(
              _strengthLabel(strength),
              style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: _strengthColor(strength),
                  fontWeight: FontWeight.w500),
            ),
          ],

          const SizedBox(height: 20),

          // Confirm password
          _buildInputLabel('Confirm Password'),
          TextFormField(
            controller: _confirmController,
            obscureText: !_confirmVisible,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _updatePassword(),
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
            decoration: _inputDecoration(
              hint: 'Repeat new password',
              icon: Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(
                    _confirmVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: Colors.black54),
                onPressed: () =>
                    setState(() => _confirmVisible = !_confirmVisible),
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please confirm your password';
              if (v != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),

          const SizedBox(height: 28),

          // Submit button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3F8CFF),
                disabledBackgroundColor:
                    const Color(0xFF3F8CFF).withOpacity(0.7),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              onPressed: _isLoading ? null : _updatePassword,
              child: _isLoading
                  ? _buildDotLoader(Colors.white)
                  : const Text(
                      'Update Password',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins'),
                    ),
            ),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.grey.shade200),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    color: Colors.black87),
              ),
            ),
          ),

          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }

  // ── helpers ────────────────────────────────────────────────────────────────
  Widget _buildDotLoader(Color color) {
    return AnimatedBuilder(
      animation: _dotController,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            final t = ((_dotController.value - i * 0.25) % 1.0);
            final scale = 0.5 + 0.5 * (1 - (2 * t - 1).abs());
            return Transform.scale(
              scale: scale,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(label,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
              color: Colors.black87,
              fontSize: 14)),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
          color: Colors.grey,
          fontSize: 14,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w400),
      prefixIcon: Icon(icon, color: Colors.black54, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.blueAccent)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5)),
      errorStyle: const TextStyle(
          fontFamily: 'Poppins', fontSize: 11.5, color: Colors.redAccent),
    );
  }
}