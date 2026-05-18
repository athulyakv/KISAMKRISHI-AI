import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../auth/widgets/auth_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Animate(
                  effects: [
                    ScaleEffect(duration: 800.ms, curve: Curves.easeOutBack),
                    ShimmerEffect(duration: 1200.ms, delay: 500.ms, color: Colors.white24)
                  ],
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Colors.black26, blurRadius: 20, offset: const Offset(0, 10))
                      ],
                    ),
                    child: const Icon(Icons.agriculture, size: 120, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 24),
                Animate(
                  effects: [FadeEffect(), MoveEffect(begin: const Offset(0, 20))],
                  child: const Text(
                    "KisanKrishi AI",
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                Animate(
                  effects: [FadeEffect(delay: 200.ms)],
                  child: const Text(
                    "Smart Farming • Better Yield • Sustainable Agriculture",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
                const Spacer(),
                AnimatedKisanButton(
                  text: "Login",
                  onPressed: () => context.push('/login'),
                ),
                const SizedBox(height: 16),
                Animate(
                  effects: [FadeEffect(delay: 400.ms), MoveEffect(begin: const Offset(0, 20))],
                  child: OutlinedButton(
                    onPressed: () => context.push('/register'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 2),
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text(
                      "Create Account",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                const Text(
                  "Available in தமிழ் & English",
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
