import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.safeArea = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    final content = Stack(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.heroGradient(dark: dark)),
          child: const SizedBox.expand(),
        ),
        Positioned(
          top: -80,
          left: -40,
          child: _GlowBlob(
            color: AppColors.lightGreen.withValues(alpha: dark ? 0.14 : 0.22),
            size: 220,
          ),
        ),
        Positioned(
          bottom: -120,
          right: -40,
          child: _GlowBlob(
            color: AppColors.skyBlue.withValues(alpha: dark ? 0.12 : 0.20),
            size: 260,
          ),
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(color: Colors.transparent),
        ),
        body,
      ],
    );

    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: safeArea ? SafeArea(child: content) : content,
    );
  }
}

class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, Colors.transparent],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }
}

