import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_state.dart';
import '../../features/auth/models/auth_models.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/otp_verify_screen.dart';
import '../../features/auth/screens/profile_setup_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/chatbot/chatbot_screen.dart';
import '../../features/crop_doctor/crop_doctor_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/farm_manager/farm_manager_screen.dart';
import '../../features/irrigation/irrigation_screen.dart';
import '../../features/market/market_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/soil_analyzer/soil_analyzer_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/admin/admin_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (prev, next) {
    notifier.value++;
  });

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/otp-verify',
        builder: (context, state) => OTPVerifyScreen(phone: state.extra as String),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      // ... (rest of the routes stay same)
      GoRoute(
        path: '/crop-doctor',
        builder: (context, state) => const CropDoctorScreen(),
      ),
      GoRoute(
        path: '/soil',
        builder: (context, state) => const SoilAnalyzerScreen(),
      ),
      GoRoute(
        path: '/irrigation',
        builder: (context, state) => const IrrigationScreen(),
      ),
      GoRoute(
        path: '/market',
        builder: (context, state) => const MarketScreen(),
      ),
      GoRoute(
        path: '/farm',
        builder: (context, state) => const FarmManagerScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatbotScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminScreen(),
      ),
    ],
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final isAuthKnown = auth is! AsyncLoading;
      final user = auth.valueOrNull;
      final isLoggedIn = user != null;

      final loc = state.uri.toString();
      final isSplash = loc == '/splash';
      final isWelcome = loc == '/welcome';
      final isLogin = loc == '/login';
      final isRegister = loc == '/register';
      final isForgot = loc == '/forgot-password';

      if (!isAuthKnown) return null;

      if (!isLoggedIn) {
        if (isLogin || isRegister || isForgot || isWelcome || isSplash || loc == '/otp-verify') return null;
        return '/welcome';
      }

      if (!user!.profileCompleted && loc != '/profile-setup') {
        return '/profile-setup';
      }

      if (isLogin || isRegister || isWelcome || isSplash) return '/dashboard';
      return null;
    },
  );
});

