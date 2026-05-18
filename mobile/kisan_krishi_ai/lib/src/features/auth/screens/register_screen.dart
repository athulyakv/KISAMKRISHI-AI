import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../auth_state.dart';
import '../widgets/auth_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  static const routePath = '/register';

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _villageController = TextEditingController();
  final _districtController = TextEditingController();
  String _selectedRole = 'farmer';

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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => context.pop(),
                    ),
                    const Text(
                      "Register Account",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: GlassBox(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KisanTextField(label: "Full Name", icon: Icons.person, controller: _nameController),
                          const SizedBox(height: 16),
                          KisanTextField(label: "Phone Number", icon: Icons.phone, controller: _phoneController, keyboardType: TextInputType.phone),
                          const SizedBox(height: 16),
                          KisanTextField(label: "Email Address", icon: Icons.email, controller: _emailController, keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 16),
                          KisanTextField(label: "Password", icon: Icons.lock, isPassword: true, controller: _passwordController),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: KisanTextField(label: "Village", icon: Icons.home, controller: _villageController)),
                              const SizedBox(width: 12),
                              Expanded(child: KisanTextField(label: "District", icon: Icons.location_city, controller: _districtController)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text("Register as:", style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 8),
                          _buildRoleSelector(),
                          const SizedBox(height: 32),
                          AnimatedKisanButton(
                            text: "Create Account",
                            isLoading: authState.isLoading,
                            onPressed: _handleRegister,
                          ),
                          const SizedBox(height: 16),
                          Center(
                            child: TextButton(
                              onPressed: () => context.pop(),
                              child: const Text("Already have an account? Login", style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelector() {
    final roles = ['farmer', 'agronomist', 'buyer', 'admin'];
    return Wrap(
      spacing: 8,
      children: roles.map((role) {
        final isSelected = _selectedRole == role;
        return InkWell(
          onTap: () => setState(() => _selectedRole = role),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              role.toUpperCase(),
              style: TextStyle(
                color: isSelected ? const Color(0xFF1B5E20) : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      final data = {
        'full_name': _nameController.text,
        'phone': _phoneController.text,
        'email': _emailController.text,
        'password': _passwordController.text,
        'village': _villageController.text,
        'district': _districtController.text,
        'role': _selectedRole,
      };
      await ref.read(authControllerProvider.notifier).register(data);
      if (ref.read(authControllerProvider).hasValue && ref.read(authControllerProvider).value != null) {
        context.go('/profile-setup');
      }
    }
  }
}
