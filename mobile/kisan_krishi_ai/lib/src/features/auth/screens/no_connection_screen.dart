import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import '../widgets/auth_widgets.dart';

class NoConnectionScreen extends StatelessWidget {
  final VoidCallback onRetry;
  const NoConnectionScreen({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Animate(
              effects: [
                FadeEffect(duration: 600.ms),
                ShakeEffect(duration: 800.ms, hz: 3)
              ],
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.wifi_off, size: 100, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "No Internet Connection",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ).animate().fadeIn(),
            const SizedBox(height: 12),
            const Text(
              "Please check your connection and try again.",
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: 200,
              child: AnimatedKisanButton(
                text: "Retry",
                onPressed: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
