import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_locale.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const routePath = '/settings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(s.t('settings')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('dark_mode'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('System')),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (v) => ref.read(themeModeProvider.notifier).setMode(v.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('language'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<Locale?>(
                  value: locale,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Auto')),
                    DropdownMenuItem(value: AppLocale.tamil, child: const Text('தமிழ்')),
                    DropdownMenuItem(value: AppLocale.english, child: const Text('English')),
                    DropdownMenuItem(value: AppLocale.hindi, child: const Text('हिन्दी')),
                  ],
                  onChanged: (v) => ref.read(appLocaleProvider.notifier).setLocale(v),
                  decoration: InputDecoration(
                    labelText: s.t('app_language'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  s.t('offline_mode'),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.25,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.74),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

