import 'package:flash_trainer_app_bloc/app/modules/user/domain/profile_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('height', () {
    test('accepts the limits and one decimal', () {
      for (final text in ['50', '272', '178.5', ' 180 ', '']) {
        expect(ProfileRules.checkHeight(text), isNull, reason: text);
      }
    });

    test('rejects out of range, two decimals, comma and text', () {
      for (final text in ['49.9', '272.1', '178.55', '178,5', 'abc', '-170']) {
        expect(
            ProfileRules.checkHeight(text), ProfileRuleViolation.heightInvalid,
            reason: text);
      }
    });
  });

  group('weight', () {
    test('accepts the limits', () {
      for (final text in ['20', '500', '72.3', '']) {
        expect(ProfileRules.checkWeight(text), isNull, reason: text);
      }
    });

    test('rejects out of range', () {
      for (final text in ['19.9', '500.1', '72.34']) {
        expect(
            ProfileRules.checkWeight(text), ProfileRuleViolation.weightInvalid,
            reason: text);
      }
    });
  });

  test('parseMeasurement', () {
    expect(ProfileRules.parseMeasurement(' 178.5 '), 178.5);
    expect(ProfileRules.parseMeasurement('72'), 72);
    expect(ProfileRules.parseMeasurement(''), isNull);
    expect(ProfileRules.parseMeasurement('1.25'), isNull);
  });

  group('date of birth', () {
    final now = DateTime.utc(2026, 12, 29, 15);

    test('accepts today, exactly 120 years ago and null', () {
      expect(
          ProfileRules.checkDateOfBirth(DateTime(2026, 12, 29), now), isNull);
      expect(
          ProfileRules.checkDateOfBirth(DateTime(1906, 12, 29), now), isNull);
      expect(ProfileRules.checkDateOfBirth(null, now), isNull);
    });

    test('rejects tomorrow and one day too old', () {
      expect(ProfileRules.checkDateOfBirth(DateTime(2026, 12, 30), now),
          ProfileRuleViolation.dateOfBirthInFuture);
      expect(ProfileRules.checkDateOfBirth(DateTime(1906, 12, 28), now),
          ProfileRuleViolation.dateOfBirthTooOld);
    });

    test('uses the UTC day', () {
      // 23:30 on the 28th in UTC-5 is already the 29th in UTC.
      final lateEvening = DateTime.utc(2026, 12, 29, 4, 30);
      expect(ProfileRules.utcToday(lateEvening), DateTime.utc(2026, 12, 29));
    });
  });

  group('full name', () {
    test('required, trimmed', () {
      expect(ProfileRules.checkFullName('   '),
          ProfileRuleViolation.fullNameRequired);
      expect(ProfileRules.checkFullName('  Ada  '), isNull);
    });

    test('100 characters max', () {
      expect(ProfileRules.checkFullName('a' * 100), isNull);
      expect(ProfileRules.checkFullName('a' * 101),
          ProfileRuleViolation.fullNameTooLong);
    });
  });
}
