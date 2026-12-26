import 'package:flash_trainer_app_bloc/app/data/validators/password_rules.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the backend's `isStrongPassword`
/// (src/common/validators/is-strong-password.validator.ts).
void main() {
  test('7 characters is too short, 8 is enough', () {
    expect(checkPassword('abcdef1'), PasswordRuleViolation.tooShort);
    expect(checkPassword('abcdefg1'), isNull);
  });

  test('64 characters is the maximum, 65 is too long', () {
    expect(checkPassword('a' * 63 + '1'), isNull);
    expect(checkPassword('a' * 64 + '1'), PasswordRuleViolation.tooLong);
  });

  test('counts an emoji as one character, like the backend', () {
    // 7 characters + 1 emoji (2 UTF-16 units) = 8 code points.
    expect(checkPassword('abcdef1😀'), isNull);
  });

  test('needs a letter', () {
    expect(checkPassword('12345678'), PasswordRuleViolation.noLetter);
  });

  test('needs a number', () {
    expect(checkPassword('abcdefgh'), PasswordRuleViolation.noNumber);
  });

  test('accepts letters and digits from any language', () {
    // Arabic letters and an Arabic-Indic digit.
    expect(checkPassword('كلمةسرية٣'), isNull);
  });

  test('length is checked first', () {
    expect(checkPassword(''), PasswordRuleViolation.tooShort);
  });
}
