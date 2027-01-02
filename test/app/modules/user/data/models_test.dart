import 'package:flash_trainer_app_bloc/app/modules/user/data/models/calendar_date.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/data/models/onboarding_request.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/data/models/update_profile_request.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/data/models/user_account_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/field_change.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/gender.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_changes.dart';
import 'package:flash_trainer_app_bloc/app/modules/user/domain/entities/profile_details.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> envelope(Map<String, dynamic> user) => {
      'success': true,
      'data': user,
      'meta': {'requestId': 'req-1', 'timestamp': '2026-12-29T10:00:00.000Z'},
    };

void main() {
  group('UserAccountResponse', () {
    final full = {
      'id': 'u1',
      'fullName': 'Ada Lovelace',
      'username': 'ada',
      'email': 'ada@example.com',
      'isEmailVerified': true,
      'phone': '+201234567890',
      'createdAt': '2026-01-02T03:04:05.000Z',
      'isOnboarded': true,
      'dateOfBirth': '2001-05-14',
      'gender': 'FEMALE',
      'heightCm': 165.5,
      'weightKg': 60,
    };

    test('reads every field', () {
      final account = UserAccountResponse.fromJson(envelope(full)).toEntity();

      expect(account.id, 'u1');
      expect(account.isOnboarded, isTrue);
      expect(account.dateOfBirth, DateTime.utc(2001, 5, 14));
      expect(account.gender, Gender.female);
      expect(account.heightCm, 165.5);
      expect(account.weightKg, 60.0);
      expect(account.createdAt, DateTime.utc(2026, 1, 2, 3, 4, 5));
    });

    test('round-trips a full account', () {
      final response = UserAccountResponse.fromJson(envelope(full));
      final again = UserAccountResponse.fromJson(response.toJson());

      expect(again.toJson(), response.toJson());
      expect(response.toJson()['data']['dateOfBirth'], '2001-05-14');
      expect(response.requestId, 'req-1');
    });

    test('empty profile values stay null', () {
      final account = UserAccountResponse.fromJson(envelope({
        ...full,
        'phone': null,
        'isOnboarded': false,
        'dateOfBirth': null,
        'gender': null,
        'heightCm': null,
        'weightKg': null,
      })).toEntity();

      expect(account.isOnboarded, isFalse);
      expect(account.phone, isNull);
      expect(account.dateOfBirth, isNull);
      expect(account.gender, isNull);
      expect(account.heightCm, isNull);
      expect(account.weightKg, isNull);
    });

    test('unknown gender becomes null', () {
      final account =
          UserAccountResponse.fromJson(envelope({...full, 'gender': 'male'}))
              .toEntity();
      expect(account.gender, isNull);
    });
  });

  group('calendar dates', () {
    test('format pads and ignores time', () {
      expect(formatCalendarDate(DateTime(2001, 5, 4, 23, 59)), '2001-05-04');
    });

    test('parse rejects bad days', () {
      expect(parseCalendarDate('2001-02-30'), isNull);
      expect(parseCalendarDate('2001-5-4'), isNull);
      expect(parseCalendarDate(null), isNull);
    });
  });

  group('OnboardingRequest', () {
    test('skip sends an empty body', () {
      expect(OnboardingRequest.fromDetails(const ProfileDetails()).toJson(),
          isEmpty);
    });

    test('sends only filled fields', () {
      final json = OnboardingRequest.fromDetails(ProfileDetails(
        dateOfBirth: DateTime(2001, 5, 14),
        gender: Gender.preferNotToSay,
        heightCm: 178.5,
      )).toJson();

      expect(json, {
        'dateOfBirth': '2001-05-14',
        'gender': 'PREFER_NOT_TO_SAY',
        'heightCm': 178.5,
      });
    });
  });

  group('UpdateProfileRequest', () {
    test('absent fields are left out, cleared fields are null', () {
      final json = UpdateProfileRequest.fromChanges(const ProfileChanges(
        weightKg: FieldChange(74),
        gender: FieldChange(null),
        heightCm: FieldChange(null),
      )).toJson();

      expect(json, {'weightKg': 74.0, 'gender': null, 'heightCm': null});
      expect(json.containsKey('fullName'), isFalse);
      expect(json.containsKey('dateOfBirth'), isFalse);
    });

    test('name is trimmed and the date formatted', () {
      final json = UpdateProfileRequest.fromChanges(ProfileChanges(
        fullName: const FieldChange('  Ada  '),
        dateOfBirth: FieldChange(DateTime.utc(1990, 1, 2)),
      )).toJson();

      expect(json, {'fullName': 'Ada', 'dateOfBirth': '1990-01-02'});
    });
  });
}
