import 'package:capstone_patrick/features/users/providers/auth_provider.dart';
import 'package:capstone_patrick/features/users/screens/forgot_password_sreen.dart';
import 'package:capstone_patrick/features/events/screens/home_screen.dart';
import 'package:capstone_patrick/features/users/screens/login_screen.dart';
import 'package:capstone_patrick/features/users/screens/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRoutes {
  static const splash = '/splash';
  static const home = '/';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const publicRoutes = {login, register, forgotPassword};
}

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;

      if (!auth.isInitialized) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isPublic = AppRoutes.publicRoutes.contains(location);

      if (!auth.isAuthenticated) {
        return isPublic ? null : AppRoutes.login;
      }

      if (isPublic || location == AppRoutes.splash) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, __) => const _SplashScreen()),
      GoRoute(path: AppRoutes.home, builder: (_, __) => const HomeScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
    ],
  );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}