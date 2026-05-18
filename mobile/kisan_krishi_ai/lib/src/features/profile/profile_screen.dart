import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/models/auth_models.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';
import '../admin/admin_screen.dart';
import '../auth/auth_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const routePath = '/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).valueOrNull;

    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Farmer profile',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                _Kv(label: 'Name', value: auth?.name ?? '-'),
                _Kv(label: 'Phone', value: auth?.phone == null ? '-' : '+91 ${auth!.phone}'),
                _Kv(label: 'Role', value: auth?.role ?? 'farmer'),
                _Kv(label: 'Village', value: auth?.village ?? '-'),
                _Kv(label: 'District', value: auth?.district ?? '-'),
                _Kv(label: 'Land size', value: '${auth?.landSizeAcres ?? 0} acres'),
                _Kv(label: 'Soil type', value: auth?.soilType ?? 'Red loam'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (auth?.role == 'admin')
            GlassCard(
              onTap: () => context.push(AdminScreen.routePath),
              child: const Row(
                children: [
                  Icon(Icons.admin_panel_settings_rounded),
                  SizedBox(width: 10),
                  Expanded(child: Text('Open Admin Panel')),
                  Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          const SizedBox(height: 14),
          GlassCard(
            onTap: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/welcome');
            },
            child: const Row(
              children: [
                Icon(Icons.logout_rounded),
                SizedBox(width: 10),
                Expanded(child: Text('Logout')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

