/// Reusable validation helpers for authentication forms.
enum PasswordStrengthLevel {
  empty(0, ''),
  weak(1, 'Weak'),
  fair(2, 'Fair'),
  good(3, 'Good'),
  strong(4, 'Strong');

  const PasswordStrengthLevel(this.segments, this.label);

  final int segments;
  final String label;
}

class PasswordStrengthResult {
  const PasswordStrengthResult({
    required this.level,
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasNumber,
    required this.hasSpecial,
  });

  final PasswordStrengthLevel level;
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasNumber;
  final bool hasSpecial;
}

abstract final class FormValidators {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _uppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _numberPattern = RegExp(r'[0-9]');
  static final RegExp _specialPattern = RegExp(r'[^A-Za-z0-9\s]');

  static String? validateFullName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Please enter your full name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    if (trimmed.length > 50) return 'Name is too long (max 50 characters)';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Please enter your email address';
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email (e.g. alex@example.com)';
    }
    return null;
  }

  static String? validatePassword(String? value, {bool strict = false}) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please enter your password';
    if (raw.length < 6) return 'Password must be at least 6 characters';
    if (strict) {
      if (raw.length < 8) return 'Use at least 8 characters for your account';
      if (!_uppercasePattern.hasMatch(raw)) {
        return 'Include at least one uppercase letter';
      }
      if (!_numberPattern.hasMatch(raw)) {
        return 'Include at least one number';
      }
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Please confirm your password';
    if (raw != password) return 'Passwords do not match';
    return null;
  }

  static PasswordStrengthResult evaluatePasswordStrength(String password) {
    if (password.isEmpty) {
      return const PasswordStrengthResult(
        level: PasswordStrengthLevel.empty,
        hasMinLength: false,
        hasUppercase: false,
        hasNumber: false,
        hasSpecial: false,
      );
    }

    final hasMinLength = password.length >= 8;
    final hasUppercase = _uppercasePattern.hasMatch(password);
    final hasNumber = _numberPattern.hasMatch(password);
    final hasSpecial = _specialPattern.hasMatch(password);

    var score = 0;
    if (hasMinLength) score++;
    if (hasUppercase) score++;
    if (hasNumber) score++;
    if (hasSpecial) score++;

    final level = switch (score) {
      0 || 1 => PasswordStrengthLevel.weak,
      2 => PasswordStrengthLevel.fair,
      3 => PasswordStrengthLevel.good,
      _ => PasswordStrengthLevel.strong,
    };

    return PasswordStrengthResult(
      level: level,
      hasMinLength: hasMinLength,
      hasUppercase: hasUppercase,
      hasNumber: hasNumber,
      hasSpecial: hasSpecial,
    );
  }

  /// Lightweight deterministic digest for offline demo credential comparison
  /// so raw passwords are not stored in plaintext in SharedPreferences.
  ///
  /// Note: Replace with a proper backend auth service (e.g., Firebase Auth /
  /// Supabase) before shipping multi-user production authentication.
  static String hashForLocalDemo({
    required String email,
    required String password,
  }) {
    final input = 'oppora_v1:${email.trim().toLowerCase()}:$password';
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final unit in input.codeUnits) {
      h1 ^= unit;
      h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
      h2 ^= (unit + 0x5bd1e995);
      h2 = (h2 * 0x27d4eb2d) & 0xFFFFFFFF;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}'
        '${h2.toRadixString(16).padLeft(8, '0')}';
  }
}
