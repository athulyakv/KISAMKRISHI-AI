import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../auth_state.dart';
import '../widgets/auth_widgets.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  String? _farmerType;
  String? _mainCrop = 'Pearl Millet (Kambu)';
  String? _soilType;
  final _landController = TextEditingController();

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  "Tell us more about\nyour farm 🌾",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ).animate().fadeIn().slideY(begin: 0.2),
                const SizedBox(height: 40),
                GlassBox(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      _buildDropdown(
                        label: "Farmer Type",
                        value: _farmerType,
                        items: ['Small Scale', 'Medium Scale', 'Large Scale', 'Organic'],
                        onChanged: (v) => setState(() => _farmerType = v),
                      ),
                      const SizedBox(height: 24),
                      _buildDropdown(
                        label: "Soil Type",
                        value: _soilType,
                        items: ['Red Soil', 'Black Soil', 'Alluvial', 'Sandy'],
                        onChanged: (v) => setState(() => _soilType = v),
                      ),
                      const SizedBox(height: 24),
                      KisanTextField(
                        label: "Total Land Area (Acres)",
                        icon: Icons.landscape,
                        controller: _landController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 40),
                      AnimatedKisanButton(
                        text: "Complete Setup",
                        onPressed: _handleComplete,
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

  Widget _buildDropdown({required String label, required String? value, required List<String> items, required Function(String?) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF2E7D32),
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              hint: Text("Select $label", style: TextStyle(color: Colors.white.withOpacity(0.5))),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  void _handleComplete() async {
    await ref.read(authControllerProvider.notifier).updateProfile({
      'soil_type': _soilType,
      'land_size_acres': double.tryParse(_landController.text),
      'profile_completed': true,
    });
    context.go('/dashboard');
  }
}
