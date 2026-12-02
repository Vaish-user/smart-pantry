import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../utils/input_validators.dart';

/// Sends a Firebase password-reset email (no custom backend).
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  static const Color _bgColor = Color(0xFFE7EEDB);
  static const Color _fieldFill = Color(0xFFE2EAD9);
  static const Color _primaryGreen = Color(0xFF8FA486);

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _email = TextEditingController();

  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  String _firebaseAuthMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-not-found':
        return 'No account found for this email';
      case 'missing-email':
        return 'Please enter your email';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return e.message?.trim().isNotEmpty == true
            ? e.message!.trim()
            : 'Could not send reset email';
    }
  }

  Future<void> _sendReset() async {
    if (_busy) return;

    final email = _email.text.trim();
    final emailErr = emailErrorMessage(email);
    if (emailErr != null) {
      _showSnack(emailErr);
      return;
    }

    setState(() => _busy = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      _showSnack('Password reset link sent to your email');
    } on FirebaseAuthException catch (e) {
      if (mounted) _showSnack(_firebaseAuthMessage(e));
    } catch (_) {
      if (mounted) {
        _showSnack('Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ResetPasswordScreen._bgColor,
      appBar: AppBar(
        backgroundColor: ResetPasswordScreen._primaryGreen,
        foregroundColor: Colors.black,
        title: const Text('Reset password'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                'Enter the email for your account. We will send a link to reset your password.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: InputDecoration(
                  hintText: 'E-mail address',
                  filled: true,
                  fillColor: ResetPasswordScreen._fieldFill,
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _busy ? null : _sendReset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ResetPasswordScreen._primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Send reset link'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
