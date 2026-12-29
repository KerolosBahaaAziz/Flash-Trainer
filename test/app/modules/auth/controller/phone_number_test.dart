import 'package:flash_trainer_app_bloc/app/modules/auth/controller/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local formats become +20 international format', () {
    for (final typed in [
      '01012345678',
      '1012345678',
      '+201012345678',
      '201012345678',
      '010 1234 5678',
      '+20 101-234-5678',
    ]) {
      expect(toEgyptianE164(typed), '+201012345678', reason: typed);
    }
  });

  test('not an Egyptian mobile number → null', () {
    for (final typed in [
      '',
      '0101234567',
      '010123456789',
      '0221234567',
      'abc'
    ]) {
      expect(toEgyptianE164(typed), isNull, reason: typed);
    }
  });
}
