import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midcworker/helpers/app_colors.dart';
import 'package:midcworker/helpers/app_routes.dart';
import 'package:midcworker/screens/home/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:midcworker/screens/login/signup_screen.dart';
import 'package:midcworker/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final authService = AuthService();

  bool isLoading = false;
  bool isGoogleLoading = false;
  bool isPasswordVisible = false;

  late AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      if (data.event == AuthChangeEvent.signedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _dotController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> loginUser() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => isLoading = true);

    try {
      final response = await authService.signIn(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      if (!mounted) return;

      if (response.session != null) {
        _showSnackBar(
          'welcome_back_toast'.tr(),
          backgroundColor: const Color(0xFF22C55E),
          icon: Icons.check_circle_outline,
        );
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        _showSnackBar('sign_in_failed'.tr());
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> loginWithGoogle() async {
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
    if (raw.contains('Invalid login credentials')) return 'incorrect_credentials'.tr();
    if (raw.contains('Email not confirmed')) return 'verify_email_first'.tr();
    if (raw.contains('network') || raw.contains('SocketException')) return 'no_internet'.tr();
    return 'something_wrong'.tr();
  }

  void _showSnackBar(
    String message, {
    Color backgroundColor = Colors.redAccent,
    IconData icon = Icons.error_outline,
  }) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: backgroundColor,
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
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
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'welcome_back'.tr(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  Text(
                    'sign_in_to_continue'.tr(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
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
                      // ── Language selector ───────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _langBtn(context, 'English', 'en'),
                          const SizedBox(width: 8),
                          _langBtn(context, 'हिंदी', 'hi'),
                          const SizedBox(width: 8),
                          _langBtn(context, 'मराठी', 'mr'),
                        ],
                      ),
                      const SizedBox(height: 20),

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
                        controller: passwordController,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'please_enter_password'.tr();
                          if (v.length < 6) return 'password_min_6'.tr();
                          return null;
                        },
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.forgotPassword),
                          child: Text(
                            'forgot_password'.tr(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins',
                              color: Colors.blueAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Sign In button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3F8CFF),
                            disabledBackgroundColor: const Color(0xFF3F8CFF).withOpacity(0.7),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 0,
                          ),
                          onPressed: (isLoading || isGoogleLoading) ? null : loginUser,
                          child: isLoading
                              ? _buildDotLoader(Colors.white)
                              : Text(
                                  'sign_in'.tr(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Poppins',
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              'or'.tr(),
                              style: const TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Google button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade200),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          onPressed: (isLoading || isGoogleLoading) ? null : loginWithGoogle,
                          child: isGoogleLoading
                              ? _buildDotLoader(const Color(0xFF3F8CFF))
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image(
                                      image: const AssetImage('assets/icons/google.png'),
                                      height: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'continue_with_google'.tr(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Poppins',
                                        fontSize: 15,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'no_account'.tr(),
                            style: const TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SignupScreen()),
                            ),
                            child: Text(
                              'sign_up_link'.tr(),
                              style: const TextStyle(
                                color: Colors.blueAccent,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          'agree_text'.tr(),
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 10, fontFamily: 'Poppins'),
                        ),
                      ),
                      Center(
                        child: Text(
                          'terms_privacy'.tr(),
                          style: const TextStyle(
                            color: Colors.blueAccent,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Poppins',
                            fontSize: 12,
                          ),
                        ),
                      ),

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

  Widget _langBtn(BuildContext context, String label, String code) {
    final isActive = context.locale.languageCode == code;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: isActive ? const Color(0xFF3F8CFF) : Colors.transparent,
        side: BorderSide(
          color: isActive ? const Color(0xFF3F8CFF) : Colors.grey.shade300,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () => context.setLocale(Locale(code)),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white : Colors.black54,
        ),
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
      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
          color: Colors.black87,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildTextField(
    String hint,
    IconData icon, {
    bool isPassword = false,
    TextEditingController? controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && !isPasswordVisible,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: isPassword ? TextInputAction.done : TextInputAction.next,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: Colors.grey, fontSize: 14, fontFamily: 'Poppins', fontWeight: FontWeight.w400),
        prefixIcon: Icon(icon, color: Colors.black54, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: Colors.black54,
                  size: 20,
                ),
                onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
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
        errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5, color: Colors.redAccent),
      ),
    );
  }
}