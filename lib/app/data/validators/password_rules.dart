/// The backend's password rule, mirrored so the app can explain a problem
/// before sending (backend: src/common/validators/is-strong-password.validator.ts).
const int passwordMinLength = 8;
const int passwordMaxLength = 64;

/// Which part of the password rule is not met.
enum PasswordRuleViolation { tooShort, tooLong, noLetter, noNumber }

final RegExp _letter = RegExp(r'\p{L}', unicode: true);
final RegExp _digit = RegExp(r'\p{Nd}', unicode: true);

/// Returns the first rule [value] breaks, or `null` if it is valid.
///
/// Length is counted in Unicode code points, like the backend, so an emoji
/// or an accented letter counts as one character.
PasswordRuleViolation? checkPassword(String value) {
  final length = value.runes.length;
  if (length < passwordMinLength) return PasswordRuleViolation.tooShort;
  if (length > passwordMaxLength) return PasswordRuleViolation.tooLong;
  if (!_letter.hasMatch(value)) return PasswordRuleViolation.noLetter;
  if (!_digit.hasMatch(value)) return PasswordRuleViolation.noNumber;
  return null;
}
