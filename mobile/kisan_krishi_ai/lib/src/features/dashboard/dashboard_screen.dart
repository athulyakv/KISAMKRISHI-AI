import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';
import '../auth/auth_state.dart';
import '../../core/providers/weather_provider.dart';
import '../chatbot/chatbot_screen.dart';
import '../crop_doctor/crop_doctor_screen.dart';
import '../farm_manager/farm_manager_screen.dart';
import '../irrigation/irrigation_screen.dart';
import '../market/market_screen.dart';
import '../profile/profile_screen.dart';
import '../reports/reports_screen.dart';
import '../settings/settings_screen.dart';
import '../soil_analyzer/soil_analyzer_screen.dart';
import '../../core/providers/history_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const routePath = '/dashboard';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final auth = ref.watch(authControllerProvider).valueOrNull;

    final now = DateTime.now();
    final greeting = now.hour < 12
        ? s.t('good_morning')
        : now.hour < 18
            ? s.t('good_afternoon')
            : s.t('good_evening');

    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(s.t('dashboard')),
        actions: [
          IconButton(
            tooltip: s.t('settings'),
            onPressed: () => context.push(SettingsScreen.routePath),
            icon: const Icon(Icons.settings_rounded),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.push(ProfileScreen.routePath),
            icon: const Icon(Icons.account_circle_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: const Color(0xFF1A1402),
        onPressed: () => context.push(ChatbotScreen.routePath),
        label: Text(s.t('chatbot')),
        icon: const Icon(Icons.smart_toy_rounded),
      ).animate().fadeIn(duration: 260.ms).scale(begin: const Offset(0.98, 0.98), end: const Offset(1, 1)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
        children: [
          GlassCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.78),
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        auth?.name ?? 'Kambu Farmer',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 10),
                      ref.watch(weatherProvider).when(
                        data: (w) => Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _Pill(icon: Icons.cloud_rounded, label: '${w.temp.round()}°C • ${w.condition}'),
                            const _Pill(icon: Icons.water_drop_rounded, label: 'Moisture: 24%'),
                            const _Pill(icon: Icons.show_chart_rounded, label: 'Crop age: 36 days'),
                          ],
                        ),
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) => const Text('Weather sync failed'),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.skyBlue, AppColors.lightGreen],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.skyBlue.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 34),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 360.ms).slideY(begin: 0.06, end: 0),
          const SizedBox(height: 14),
          _SectionTitle(title: s.t('quick_actions')),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, c) {
              final width = c.maxWidth;
              final cols = width >= 720 ? 4 : 2;
              return GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _ActionCard(
                    icon: Icons.bug_report_rounded,
                    color: AppColors.primaryGreen,
                    title: s.t('scan_disease'),
                    subtitle: s.t('scan_subtitle'),
                    onTap: () => context.push(CropDoctorScreen.routePath),
                  ),
                  _ActionCard(
                    icon: Icons.science_rounded,
                    color: AppColors.soilBrown,
                    title: s.t('soil_analyzer'),
                    subtitle: s.t('soil_subtitle'),
                    onTap: () => context.push(SoilAnalyzerScreen.routePath),
                  ),
                  _ActionCard(
                    icon: Icons.water_drop_rounded,
                    color: AppColors.skyBlue,
                    title: s.t('irrigation'),
                    subtitle: s.t('irrigation_subtitle'),
                    onTap: () => context.push(IrrigationScreen.routePath),
                  ),
                  _ActionCard(
                    icon: Icons.currency_rupee_rounded,
                    color: AppColors.gold,
                    title: s.t('market_prices'),
                    subtitle: s.t('market_subtitle'),
                    onTap: () => context.push(MarketScreen.routePath),
                  ),
                  _ActionCard(
                    icon: Icons.event_note_rounded,
                    color: const Color(0xFF8E24AA),
                    title: s.t('farm_manager'),
                    subtitle: s.t('farm_subtitle'),
                    onTap: () => context.push(FarmManagerScreen.routePath),
                  ),
                  _ActionCard(
                    icon: Icons.bar_chart_rounded,
                    color: const Color(0xFFEF6C00),
                    title: s.t('reports'),
                    subtitle: s.t('reports_subtitle'),
                    onTap: () => context.push(ReportsScreen.routePath),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          _SectionTitle(title: s.t('smart_suggestions')),
          const SizedBox(height: 10),
          ref.watch(weatherProvider).when(
            data: (w) => Column(
              children: [
                GlassCard(
                  onTap: () => context.push(IrrigationScreen.routePath),
                  child: Row(
                    children: [
                      Icon(
                        w.rainProb > 0.4 ? Icons.water_drop_rounded : Icons.check_circle_rounded,
                        color: w.rainProb > 0.4 ? AppColors.skyBlue : AppColors.success,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.rainProb > 0.4 ? s.t('advice_skip_watering') : s.t('advice_watering_needed'),
                              style: const TextStyle(fontWeight: FontWeight.w900),
                            ),
                            Text(
                              w.rainProb > 0.4 
                                ? '${s.t('rain_warning')} ${(w.rainProb * 100).round()}% ${s.t('today')}.'
                                : s.t('forecast_clear'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
          GlassCard(
            onTap: () => context.push(MarketScreen.routePath),
            child: Row(
              children: [
                const Icon(Icons.trending_up_rounded, color: AppColors.success),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.t('price_rising'),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(title: s.t('recent_activity')),
          const SizedBox(height: 10),
          GlassCard(
            child: Column(
              children: [
                if (ref.watch(historyProvider).isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(s.t('no_recent_activity'), style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  )
                else
                  ...ref.watch(historyProvider).map((item) => Column(
                    children: [
                      _TimelineItem(
                        icon: item.icon,
                        text: item.titleKey.contains('{}') 
                          ? s.t(item.titleKey.split(':')[0]).replaceFirst('{}', item.subtitle)
                          : '${s.t(item.titleKey)} • ${item.subtitle}',
                      ),
                      if (item != ref.watch(historyProvider).last) const Divider(height: 22),
                    ],
                  )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.2,
          ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.70)],
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.20),
                  blurRadius: 16,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
                        height: 1.15,
                      ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _TimelineItem extends ConsumerWidget {
  const _TimelineItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        const SizedBox(width: 2),
        Icon(icon, color: AppColors.primaryGreen),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700))),
        Text(
          ref.watch(stringsProvider).t('today'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
        ),
      ],
    );
  }
}

