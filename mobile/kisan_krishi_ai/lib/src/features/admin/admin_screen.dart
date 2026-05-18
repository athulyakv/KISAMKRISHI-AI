import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_scaffold.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  static const routePath = '/admin';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GradientScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Admin Panel'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        children: const [
          GlassCard(
            child: Text(
              'Admin dashboard is provided as a web-ready module.\n\n'
              'This mobile screen is a placeholder; the backend includes admin endpoints and DB schema.\n\n'
              'Recommended: build a Flutter Web admin under `admin_web/` or a React dashboard.',
              style: TextStyle(height: 1.25, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

