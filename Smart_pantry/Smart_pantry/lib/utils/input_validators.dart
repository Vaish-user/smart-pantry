final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

bool isValidEmail(String value) => _emailRegex.hasMatch(value.trim());

String? emailErrorMessage(String value) {
  final v = value.trim();
  if (v.isEmpty) return 'Enter your email';
  if (!isValidEmail(v)) return 'Enter a valid email address';
  return null;
}

String? passwordSignupErrorMessage(String value) {
  if (value.isEmpty) return 'Enter a password';
  if (value.length < 6) return 'Use at least 6 characters';
  return null;
}

String? passwordLoginErrorMessage(String value) {
  if (value.isEmpty) return 'Enter your password';
  return null;
}
