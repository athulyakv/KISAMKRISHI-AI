import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import '../auth_state.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const routePath = '/login';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isOTPLogin = false;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Animate(
                    effects: [
                      FadeEffect(duration: 600.ms), 
                      ScaleEffect(duration: 600.ms, curve: Curves.easeOutBack)
                    ],
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.lock_person, size: 90, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "KisanKrishi AI",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ).animate().slideY(begin: -0.5),
                  const Text(
                    "Smart Agriculture for Kambu Farmers",
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 40),
                  GlassBox(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          KisanTextField(
                            label: _isOTPLogin ? "Phone Number" : "Email or Phone",
                            icon: _isOTPLogin ? Icons.phone : Icons.email,
                            controller: _loginController,
                            validator: (v) => v!.isEmpty ? "Required" : null,
                          ),
                          const SizedBox(height: 16),
                          if (!_isOTPLogin)
                            KisanTextField(
                              label: "Password",
                              icon: Icons.lock,
                              isPassword: true,
                              controller: _passwordController,
                              validator: (v) => v!.length < 6 ? "Too short" : null,
                            ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => context.push('/forgot-password'),
                              child: const Text(
                                "Forgot Password?",
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: AnimatedKisanButton(
                                  text: _isOTPLogin ? "Send OTP" : "Login",
                                  isLoading: authState.isLoading,
                                  onPressed: _handleLogin,
                                ),
                              ),
                              const SizedBox(width: 12),
                              FutureBuilder<bool>(
                                future: ref.read(authControllerProvider.notifier).canUseBiometrics(),
                                builder: (context, snapshot) {
                                  if (snapshot.data == true) {
                                    return IconButton(
                                      onPressed: () => ref.read(authControllerProvider.notifier).biometricLogin(),
                                      icon: const Icon(Icons.fingerprint, color: Colors.white, size: 32),
                                      style: IconButton.styleFrom(
                                        backgroundColor: Colors.white.withOpacity(0.1),
                                        padding: const EdgeInsets.all(16),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Expanded(child: Divider(color: Colors.white30)),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Text("OR", style: TextStyle(color: Colors.white30)),
                              ),
                              const Expanded(child: Divider(color: Colors.white30)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: () => ref.read(authControllerProvider.notifier).googleLogin(),
                            icon: const Icon(Icons.g_mobiledata, color: Colors.white),
                            label: const Text("Continue with Google"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white30),
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("New here?", style: TextStyle(color: Colors.white70)),
                              TextButton(
                                onPressed: () => context.push('/register'),
                                child: const Text("Create Account", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () => setState(() => _isOTPLogin = !_isOTPLogin),
                            child: Text(
                              _isOTPLogin ? "Use Email & Password" : "Login with Phone OTP",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      if (_isOTPLogin) {
        final phone = _loginController.text.trim();
        await ref.read(authControllerProvider.notifier).sendOtp(phone);
        if (!mounted) return;
        if (!ref.read(authControllerProvider).hasError) {
          context.push('/otp-verify', extra: phone);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ref.read(authControllerProvider).error.toString())));
        }
      } else {
        await ref.read(authControllerProvider.notifier).login(
          login: _loginController.text,
          password: _passwordController.text,
        );
        if (ref.read(authControllerProvider).hasValue && ref.read(authControllerProvider).value != null) {
          context.go('/dashboard');
        }
      }
    }
  }
}
