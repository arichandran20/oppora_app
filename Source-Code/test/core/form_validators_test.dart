import 'package:flutter_test/flutter_test.dart';
import 'package:oppor/core/utils/form_validators.dart';

void main() {
  group('FormValidators', () {
    test('validates full name properly', () {
      expect(FormValidators.validateFullName(''), isNotNull);
      expect(FormValidators.validateFullName('A'), isNotNull);
      expect(FormValidators.validateFullName('Maya Krishnan'), isNull);
    });

    test('validates email addresses properly', () {
      expect(FormValidators.validateEmail(''), isNotNull);
      expect(FormValidators.validateEmail('not-an-email'), isNotNull);
      expect(FormValidators.validateEmail('alex@example'), isNotNull);
      expect(FormValidators.validateEmail('alex@example.com'), isNull);
    });

    test('validates login and strict sign-up passwords', () {
      expect(FormValidators.validatePassword(''), isNotNull);
      expect(FormValidators.validatePassword('12345'), isNotNull);
      expect(FormValidators.validatePassword('secret1'), isNull);

      expect(
        FormValidators.validatePassword('lowercase1', strict: true),
        isNotNull,
      );
      expect(
        FormValidators.validatePassword('NoDigitsHere', strict: true),
        isNotNull,
      );
      expect(
        FormValidators.validatePassword('Short1', strict: true),
        isNotNull,
      );
      expect(
        FormValidators.validatePassword('StrongPass1', strict: true),
        isNull,
      );
    });

    test('validates confirm password matches original', () {
      expect(
        FormValidators.validateConfirmPassword('', 'StrongPass1'),
        isNotNull,
      );
      expect(
        FormValidators.validateConfirmPassword('Mismatch1', 'StrongPass1'),
        isNotNull,
      );
      expect(
        FormValidators.validateConfirmPassword('StrongPass1', 'StrongPass1'),
        isNull,
      );
    });

    test('evaluates password strength levels accurately', () {
      expect(
        FormValidators.evaluatePasswordStrength('').level,
        PasswordStrengthLevel.empty,
      );
      expect(
        FormValidators.evaluatePasswordStrength('abc').level,
        PasswordStrengthLevel.weak,
      );
      expect(
        FormValidators.evaluatePasswordStrength('Abcdefgh').level,
        PasswordStrengthLevel.fair,
      );
      expect(
        FormValidators.evaluatePasswordStrength('Abcdefg1').level,
        PasswordStrengthLevel.good,
      );
      expect(
        FormValidators.evaluatePasswordStrength('Abcdef1!').level,
        PasswordStrengthLevel.strong,
      );
    });

    test('local demo hash is deterministic and case-insensitive on email', () {
      final h1 = FormValidators.hashForLocalDemo(
        email: 'Alex@Example.com',
        password: 'Password1!',
      );
      final h2 = FormValidators.hashForLocalDemo(
        email: 'alex@example.com',
        password: 'Password1!',
      );
      final h3 = FormValidators.hashForLocalDemo(
        email: 'alex@example.com',
        password: 'OtherPassword1!',
      );
      expect(h1, h2);
      expect(h1 == h3, isFalse);
    });
  });
}
