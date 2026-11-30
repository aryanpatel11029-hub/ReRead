import 'package:flutter/material.dart';
import '../../features/auth/screens/login_page.dart';
import '../../features/auth/screens/register_page.dart';
import '../../features/auth/screens/verification_page.dart';
import '../../features/auth/screens/forgot_password_page.dart';
import '../../features/auth/screens/forgot_password_otp_page.dart';
import '../../features/auth/screens/reset_password_page.dart';
import '../../features/seller/screens/seller_main_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String login = '/';
  static const String register = '/register';
  static const String verification = '/verification';
  static const String forgotPassword = '/forgot-password';
  static const String forgotPasswordOtp = '/forgot-password-otp';
  static const String resetPassword = '/reset-password';
  static const String sellerPanel = '/seller-panel';
  static const String sellPanel = '/sell-panel';
}

class AppRouter {
  AppRouter._();

  static Map<String, WidgetBuilder> get routes => {
    AppRoutes.login: (context) => const LoginPage(),
    AppRoutes.register: (context) => const RegisterPage(),
    AppRoutes.verification: (context) => const VerificationPage(),
    AppRoutes.forgotPassword: (context) => const ForgotPasswordPage(),
    AppRoutes.forgotPasswordOtp: (context) => const ForgotPasswordOtpPage(),
    AppRoutes.resetPassword: (context) => const ResetPasswordPage(),
    AppRoutes.sellerPanel: (context) => const SellPanalMainScreen(),
    AppRoutes.sellPanel: (context) => const SellPanalMainScreen(),
  };
}
