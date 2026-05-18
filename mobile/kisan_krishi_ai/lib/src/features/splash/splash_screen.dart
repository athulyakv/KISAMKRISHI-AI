import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gradient_scaffold.dart';
import '../auth/auth_state.dart';
import '../dashboard/dashboard_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const routePath = '/splash';

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Safety fallback: If we are still stuck on splash after 4 seconds, force move to welcome.
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && GoRouterState.of(context).uri.toString() == '/splash') {
        context.go('/welcome');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    
    // Proactively listen for auth changes to trigger navigation
    ref.listen(authControllerProvider, (prev, next) {
      if (next is! AsyncLoading && mounted) {
        // The GoRouter redirect SHOULD handle this, but we assist if it's stuck.
        final user = next.valueOrNull;
        if (user == null) {
          context.go('/welcome');
        } else if (!user.profileCompleted) {
          context.go('/profile-setup');
        } else {
          context.go('/dashboard');
        }
      }
    });

    return GradientScaffold(
      safeArea: false,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primaryGreen, AppColors.lightGreen],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryGreen.withValues(alpha: 0.28),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: const Icon(Icons.spa_rounded, color: Colors.white, size: 54),
            )
                .animate()
                .scale(duration: 520.ms, curve: Curves.easeOutBack)
                .fadeIn(duration: 520.ms),
            const SizedBox(height: 18),
            Text(
              s.t('app_name'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
            ).animate().fadeIn(delay: 180.ms, duration: 520.ms),
            const SizedBox(height: 8),
            Text(
              'Smart Kambu farming for Tamil Nadu',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
            ).animate().fadeIn(delay: 240.ms, duration: 520.ms),
          ],
        ),
      ),
    );
  }
}

