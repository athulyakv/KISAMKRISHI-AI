import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../widgets/auth_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isSent = false;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
                const SizedBox(height: 40),
                Text(
                  _isSent ? "Check Your Email" : "Forgot Password?",
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ).animate().slideX(),
                const SizedBox(height: 12),
                Text(
                  _isSent 
                    ? "We have sent password recovery instructions to your email." 
                    : "Enter your registered email or phone number to receive reset instructions.",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 60),
                if (!_isSent) ...[
                  KisanTextField(
                    label: "Email or Phone",
                    icon: Icons.alternate_email,
                    controller: _emailController,
                  ),
                  const SizedBox(height: 40),
                  AnimatedKisanButton(
                    text: "Send Instructions",
                    onPressed: () => setState(() => _isSent = true),
                  ),
                ] else ...[
                  AnimatedKisanButton(
                    text: "Back to Login",
                    onPressed: () => context.go('/login'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
