import 'package:flutter/material.dart';
import 'package:midcworker/screens/login/forget_password_screen.dart';
import 'package:midcworker/screens/login/password_reset_screen.dart';

import '../screens/splash/splash_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/login/signup_screen.dart';
import '../screens/home/home_screen.dart';

class AppRoutes {
  // Route names
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  // Route generator
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {

      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );

      case signup:
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        );

      case forgotPassword:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
        );

      case resetPassword:
        return MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
        );

      default:
        // ✅ Show a loader instead of "Route not found" error.
        // This handles Supabase deep link URLs like /?code=... or
        // /#access_token=... that hit the router before the deep link
        // handler processes them. The handler will navigate away instantly.
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            backgroundColor: Color(0xFFF5F9FF),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF3F8CFF),
              ),
            ),
          ),
        );
    }
  }
}