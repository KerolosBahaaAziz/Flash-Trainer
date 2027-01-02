import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/login_response.dart';
import 'package:flash_trainer_app_bloc/app/modules/auth/data/models/register_response.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> authResult({Object? isOnboarded, bool include = true}) => {
      'success': true,
      'data': {
        'user': {
          'id': 'u1',
          'fullName': 'Ada',
          'username': 'ada',
          'email': 'ada@example.com',
          'isEmailVerified': false,
          'phone': null,
          'createdAt': '2026-01-01T00:00:00.000Z',
          if (include) 'isOnboarded': isOnboarded,
        },
        'tokens': {
          'tokenType': 'Bearer',
          'accessToken': 'a',
          'accessTokenExpiresAt': '2026-01-01T00:15:00.000Z',
          'refreshToken': 'r',
          'refreshTokenExpiresAt': '2026-01-31T00:00:00.000Z',
        },
      },
      'meta': {'requestId': 'req'},
    };

void main() {
  group('isOnboarded', () {
    test('login reads true and false', () {
      expect(
          LoginResponse.fromJson(authResult(isOnboarded: true))
              .user
              .isOnboarded,
          isTrue);
      expect(
          LoginResponse.fromJson(authResult(isOnboarded: false))
              .user
              .isOnboarded,
          isFalse);
    });

    test('register reads true', () {
      expect(
          RegisterResponse.fromJson(authResult(isOnboarded: true))
              .user
              .isOnboarded,
          isTrue);
    });

    test('missing means not onboarded', () {
      expect(
          LoginResponse.fromJson(authResult(include: false)).user.isOnboarded,
          isFalse);
      expect(
          RegisterResponse.fromJson(authResult(include: false))
              .user
              .isOnboarded,
          isFalse);
    });
  });
}
