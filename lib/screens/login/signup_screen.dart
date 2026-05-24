import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:midcworker/screens/home/home_screen.dart';
import 'package:midcworker/screens/login/login_screen.dart';
import 'package:midcworker/screens/profile/profile_setup_screen.dart';
import 'package:midcworker/services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final authService = AuthService();

  bool isLoading = false;
  bool isGoogleLoading = false;
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      if (!mounted) return;
      final provider = data.session?.user.appMetadata['provider']?.toString() ?? '';
      if (data.event == AuthChangeEvent.signedIn && provider == 'google') {
        await Future.delayed(const Duration(milliseconds: 1000));
        if (!mounted) return;
        final profileComplete = await authService.isProfileComplete();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                profileComplete ? const HomeScreen() : const ProfileSetupScreen(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _dotController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> signUpUser() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      final response = await authService.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (!mounted) return;

      if (response.session != null) {
        _showSnackBar(
          'account_created'.tr(),
          backgroundColor: const Color(0xFF22C55E),
          icon: Icons.check_circle_outline,
        );
        await Future.delayed(const Duration(milliseconds: 1000));
        if (!mounted) return;
        final profileComplete = await authService.isProfileComplete();
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                profileComplete ? const HomeScreen() : const ProfileSetupScreen(),
          ),
        );
      } else {
        _showSnackBar(
          'check_email_confirm'.tr(),
          backgroundColor: const Color(0xFF3F8CFF),
          icon: Icons.mark_email_unread_outlined,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> signUpWithGoogle() async {
    setState(() => isGoogleLoading = true);
    try {
      await authService.signInWithGoogle();
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => isGoogleLoading = false);
    }
  }

  String _friendlyError(String raw) {
    if (raw.contains('User already registered')) return 'email_already_exists'.tr();
    if (raw.contains('Password should be')) return 'password_min_6_short'.tr();
    if (raw.contains('network') || raw.contains('SocketException')) return 'no_internet'.tr();
    return 'something_wrong'.tr();
  }

  void _showSnackBar(String message,
      {Color backgroundColor = Colors.redAccent, IconData icon = Icons.error_outline}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
      ));
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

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
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.arrow_back_ios_new_outlined,
                          size: 18, color: Colors.black87),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('create_account'.tr(),
                      style: const TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Poppins')),
                  Text('sign_up_to_continue'.tr(),
                      style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Poppins')),
                ],
              ),
            ),
          ),

          // ── Form card ─────────────────────────────────────────────────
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
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Email
                      _buildInputLabel('email'.tr()),
                      _buildTextField(
                        'enter_your_email'.tr(),
                        Icons.email_outlined,
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'please_enter_email'.tr();
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                            return 'please_enter_valid_email'.tr();
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Password
                      _buildInputLabel('password'.tr()),
                      _buildTextField(
                        'enter_your_password'.tr(),
                        Icons.lock_outline,
                        isPassword: true,
                        isConfirm: false,
                        controller: passwordController,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'please_enter_password'.tr();
                          if (v.length < 6) return 'password_min_6'.tr();
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // Confirm Password
                      _buildInputLabel('confirm_password'.tr()),
                      _buildTextField(
                        'confirm_your_password'.tr(),
                        Icons.lock_outline,
                        isPassword: true,
                        isConfirm: true,
                        controller: confirmPasswordController,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'please_confirm_password'.tr();
                          if (v != passwordController.text) return 'passwords_no_match'.tr();
                          return null;
                        },
                      ),

                      const SizedBox(height: 25),

                      // Sign Up button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3F8CFF),
                            disabledBackgroundColor: const Color(0xFF3F8CFF).withOpacity(0.7),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                            elevation: 0,
                          ),
                          onPressed: (isLoading || isGoogleLoading) ? null : signUpUser,
                          child: isLoading
                              ? _buildDotLoader(Colors.white)
                              : Text('sign_up'.tr(),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Poppins')),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text('or'.tr(),
                              style: const TextStyle(color: Colors.grey, fontFamily: 'Poppins')),
                        ),
                        const Expanded(child: Divider()),
                      ]),

                      const SizedBox(height: 20),

                      // Google button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade200),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                          ),
                          onPressed: (isLoading || isGoogleLoading) ? null : signUpWithGoogle,
                          child: isGoogleLoading
                              ? _buildDotLoader(const Color(0xFF3F8CFF))
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image(
                                        image: const AssetImage('assets/icons/google.png'),
                                        height: 20),
                                    const SizedBox(width: 12),
                                    Text('continue_with_google'.tr(),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontFamily: 'Poppins',
                                            fontSize: 15,
                                            color: Colors.black87)),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('already_have_account'.tr(),
                              style: const TextStyle(color: Colors.grey, fontFamily: 'Poppins')),
                          TextButton(
                            onPressed: () => Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            ),
                            child: Text('login_link'.tr(),
                                style: const TextStyle(
                                    color: Colors.blueAccent,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Poppins')),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      Center(
                          child: Text('agree_text'.tr(),
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 10, fontFamily: 'Poppins'))),
                      Center(
                          child: Text('terms_privacy'.tr(),
                              style: const TextStyle(
                                  color: Colors.blueAccent,
                                  fontWeight: FontWeight.w400,
                                  fontFamily: 'Poppins',
                                  fontSize: 12))),

                      SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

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
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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

  Widget _buildTextField(
    String hint,
    IconData icon, {
    bool isPassword = false,
    bool isConfirm = false,
    TextEditingController? controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final visible = isConfirm ? isConfirmPasswordVisible : isPasswordVisible;
    return TextFormField(
      controller: controller,
      obscureText: isPassword && !visible,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: Colors.grey, fontSize: 14, fontFamily: 'Poppins', fontWeight: FontWeight.w400),
        prefixIcon: Icon(icon, color: Colors.black54, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                    visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: Colors.black54,
                    size: 20),
                onPressed: () => setState(() {
                  if (isConfirm) {
                    isConfirmPasswordVisible = !isConfirmPasswordVisible;
                  } else {
                    isPasswordVisible = !isPasswordVisible;
                  }
                }),
              )
            : null,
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
      ),
    );
  }
}