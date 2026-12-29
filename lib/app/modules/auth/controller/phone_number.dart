/// Egypt's country calling code, shown before the phone field.
const egyptCountryCode = '+20';

/// Turns an Egyptian mobile number as typed (`01012345678`, `1012345678`,
/// `+20 101 234 5678`, ...) into the international format the backend
/// requires (`+201012345678`). Returns null when it isn't a valid Egyptian
/// mobile number (10 digits starting with 1, after the country code and
/// the leading 0).
String? toEgyptianE164(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('20') && digits.length == 12) {
    digits = digits.substring(2);
  }
  if (digits.startsWith('0')) digits = digits.substring(1);
  if (!RegExp(r'^1\d{9}$').hasMatch(digits)) return null;
  return '$egyptCountryCode$digits';
}
