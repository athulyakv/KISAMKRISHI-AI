import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';
import '../../core/widgets/neu_button.dart';
import '../auth/screens/login_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const routePath = '/onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return GradientScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: const [
                  _OnboardPage(
                    icon: Icons.bug_report_rounded,
                    title: 'AI Crop Doctor',
                    subtitle: 'Scan kambu leaves and get treatment in Tamil.',
                  ),
                  _OnboardPage(
                    icon: Icons.science_rounded,
                    title: 'Soil + Fertilizer AI',
                    subtitle: 'Soil score, NPK advice, organic plan, yield tips.',
                  ),
                  _OnboardPage(
                    icon: Icons.water_drop_rounded,
                    title: 'Smart Irrigation',
                    subtitle: 'Weather + soil moisture to save water and boost yield.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  _Dots(activeIndex: _index),
                  const Spacer(),
                  NeuButton(
                    label: s.t('get_started'),
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => context.go(LoginScreen.routePath),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 380.ms).slideY(begin: 0.2, end: 0),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) {
        final active = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          margin: const EdgeInsets.only(right: 8),
          width: active ? 22 : 9,
          height: 9,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: active ? AppColors.gold : Colors.white.withValues(alpha: 0.55),
          ),
        );
      }),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  const _OnboardPage({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: Icon(icon, size: 42, color: AppColors.primaryGreen),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.3,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.74),
                  ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 420.ms).slideY(begin: 0.08, end: 0),
    );
  }
}

