import '../../domain/entities/gender.dart';
import '../../domain/entities/user_account.dart';
import 'calendar_date.dart';

/// Response of `GET /users/me`, `POST /users/me/onboarding` and
/// `PATCH /users/me/profile`: `{success, data: UserResponseDto, meta}`
/// (backend: src/modules/users/dto/user-response.dto.ts).
class UserAccountResponse {
  const UserAccountResponse({required this.account, this.requestId});

  final UserAccount account;
  final String? requestId;

  factory UserAccountResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    final meta = json['meta'];
    return UserAccountResponse(
      account: accountFromJson(data),
      requestId:
          meta is Map<String, dynamic> ? meta['requestId']?.toString() : null,
    );
  }

  /// Reads one `UserResponseDto`.
  static UserAccount accountFromJson(Map<String, dynamic> u) {
    double? number(Object? v) => v is num ? v.toDouble() : null;
    final createdAt = u['createdAt'];
    return UserAccount(
      id: u['id'].toString(),
      fullName: u['fullName'].toString(),
      username: u['username'].toString(),
      email: u['email'].toString(),
      isEmailVerified: u['isEmailVerified'] as bool? ?? false,
      phone: u['phone']?.toString(),
      createdAt:
          createdAt == null ? null : DateTime.tryParse(createdAt.toString()),
      isOnboarded: u['isOnboarded'] as bool? ?? false,
      dateOfBirth: parseCalendarDate(u['dateOfBirth']),
      gender: Gender.fromApi(u['gender']),
      heightCm: number(u['heightCm']),
      weightKg: number(u['weightKg']),
    );
  }

  /// The same envelope shape back (used by round-trip tests).
  Map<String, dynamic> toJson() => {
        'success': true,
        'data': {
          'id': account.id,
          'fullName': account.fullName,
          'username': account.username,
          'email': account.email,
          'isEmailVerified': account.isEmailVerified,
          'phone': account.phone,
          'createdAt': account.createdAt?.toUtc().toIso8601String(),
          'isOnboarded': account.isOnboarded,
          'dateOfBirth': account.dateOfBirth == null
              ? null
              : formatCalendarDate(account.dateOfBirth!),
          'gender': account.gender?.apiValue,
          'heightCm': account.heightCm,
          'weightKg': account.weightKg,
        },
        'meta': {'requestId': requestId},
      };

  UserAccount toEntity() => account;
}
