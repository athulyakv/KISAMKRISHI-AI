import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../auth_state.dart';
import '../widgets/auth_widgets.dart';

class OTPVerifyScreen extends ConsumerStatefulWidget {
  final String phone;
  const OTPVerifyScreen({super.key, required this.phone});

  @override
  ConsumerState<OTPVerifyScreen> createState() => _OTPVerifyScreenState();
}

class _OTPVerifyScreenState extends ConsumerState<OTPVerifyScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  int _secondsLeft = 59;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    setState(() => _secondsLeft = 59);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) { controller.dispose(); }
    for (var node in _focusNodes) { node.dispose(); }
    super.dispose();
  }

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
                const Text(
                  "Verification",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ).animate().slideX(),
                Text(
                  "Enter the 6-digit code sent to ${widget.phone}",
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 60),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(6, (index) => _buildOTPField(index)),
                ),
                const SizedBox(height: 40),
                AnimatedKisanButton(
                  text: "Verify & Continue",
                  isLoading: authState.isLoading,
                  onPressed: _handleVerify,
                ),
                const SizedBox(height: 24),
                Center(
                  child: Column(
                    children: [
                      const Text("Didn't receive the code?", style: TextStyle(color: Colors.white70)),
                      TextButton(
                        onPressed: _secondsLeft > 0 ? null : () async {
                          await ref.read(authControllerProvider.notifier).sendOtp(widget.phone);
                          if (!mounted) return;
                          if (!ref.read(authControllerProvider).hasError) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("OTP Resent!")));
                            _startTimer();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ref.read(authControllerProvider).error.toString())));
                          }
                        },
                        child: Text(
                          _secondsLeft > 0 ? "Resend in 00:${_secondsLeft.toString().padLeft(2, '0')}" : "Resend OTP", 
                          style: TextStyle(
                            color: _secondsLeft > 0 ? Colors.white38 : Colors.white, 
                            fontWeight: FontWeight.bold
                          )
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOTPField(int index) {
    return SizedBox(
      width: 50,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: "",
          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white.withOpacity(0.3))),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          }
        },
      ),
    ).animate().fadeIn(delay: (index * 100).ms);
  }

  void _handleVerify() async {
    final otp = _controllers.map((e) => e.text).join();
    if (otp.length == 6) {
      await ref.read(authControllerProvider.notifier).login(login: widget.phone, otp: otp);
      if (ref.read(authControllerProvider).hasValue && ref.read(authControllerProvider).value != null) {
        context.go('/dashboard');
      }
    }
  }
}
