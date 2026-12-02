import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/session_service.dart';

/// Optional onboarding: saves display name for the current Firebase user.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  static const Color _bgColor = Color(0xFFDCE6D2);
  static const Color _primaryGreen = Color(0xFF8FA486);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _name = TextEditingController();
  final _gender = TextEditingController();
  final _country = TextEditingController();
  final _phone = TextEditingController();
  final _language = TextEditingController();
  final _food = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _gender.dispose();
    _country.dispose();
    _phone.dispose();
    _language.dispose();
    _food.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final name = _name.text.trim();
    await SessionService.instance.setSession(
      userId: user.uid,
      email: user.email ?? '',
    );
    await SessionService.instance.setDisplayName(
      name.isEmpty ? 'User' : name,
    );

    if (!mounted) return;
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.popUntil((route) => route.isFirst);
    }
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileSetupScreen._bgColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 30),
              const Text(
                "Let's Setup Your Profile!",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 30),
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              _buildField(
                controller: _name,
                hint: 'Name',
                icon: Icons.person,
              ),
              const SizedBox(height: 15),
              _buildField(
                controller: _gender,
                hint: 'Gender',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 15),
              _buildField(
                controller: _country,
                hint: 'Country / Region',
                icon: Icons.location_on,
              ),
              const SizedBox(height: 15),
              _buildField(
                controller: _phone,
                hint: 'Phone Number',
                icon: Icons.phone,
              ),
              const SizedBox(height: 15),
              _buildField(
                controller: _language,
                hint: 'Language Preferences',
                icon: Icons.language,
              ),
              const SizedBox(height: 15),
              _buildField(
                controller: _food,
                hint: 'Favourite Food',
                icon: Icons.fastfood,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProfileSetupScreen._primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text("Save Profile"),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
