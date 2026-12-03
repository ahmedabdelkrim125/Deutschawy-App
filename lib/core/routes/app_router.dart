import 'package:flutter/material.dart';
import '../../feat/auth/data/auth_service.dart';
import '../../feat/auth/ui/auth_screen.dart';
import '../../feat/auth/ui/forget_password_screen.dart';
import '../../feat/auth/ui/login_screen.dart';
import '../../feat/auth/ui/otp_screen.dart';
import '../../feat/auth/ui/register_screen.dart';
import '../../feat/main/ui/main_screen.dart';
import '../../feat/onboarding/ui/onboarding_screen.dart';
import '../../feat/splash/ui/splash_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.onboarding:
        return _fade(const OnboardingScreen(), settings, 800);
      case AppRoutes.auth:
        return _slideFade(const AuthScreen(), settings);
      case AppRoutes.login:
        return _slideFade(const LoginScreen(), settings);
      case AppRoutes.register:
        return _slideFade(const RegisterScreen(), settings);
      case AppRoutes.forgetPassword:
        return _slideFade(const ForgetPasswordScreen(), settings);
      case AppRoutes.otp:
        final args = settings.arguments;
        final otpArgs = args is OtpScreenArgs
            ? args
            : OtpScreenArgs(email: args as String? ?? '');
        return _slideFade(
          OtpScreen(
            email: otpArgs.email,
            fullName: otpArgs.fullName,
            mode: otpArgs.mode,
          ),
          settings,
        );
      case AppRoutes.home:
        return _slideFade(const MainScreen(), settings);
      case AppRoutes.splash:
      default:
        return _fade(const SplashScreen(), settings, 400);
    }
  }

  static PageRoute<dynamic> _fade(
    Widget page,
    RouteSettings settings,
    int milliseconds,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: Duration(milliseconds: milliseconds),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static PageRoute<dynamic> _slideFade(Widget page, RouteSettings settings) {
    final curve = CurveTween(curve: Curves.easeOutCubic);
    final offset = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    );

    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation.drive(curve),
          child: SlideTransition(
            position: animation.drive(offset.chain(curve)),
            child: child,
          ),
        );
      },
    );
  }
}
