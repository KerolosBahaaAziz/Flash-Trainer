import 'gender.dart';

/// The signed-in member's account (backend `UserResponseDto`).
///
/// Profile values the member hasn't entered are `null`.
class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.isEmailVerified,
    required this.isOnboarded,
    this.phone,
    this.createdAt,
    this.dateOfBirth,
    this.gender,
    this.heightCm,
    this.weightKg,
  });

  final String id;
  final String fullName;
  final String username;
  final String email;
  final bool isEmailVerified;
  final String? phone;
  final DateTime? createdAt;
  final bool isOnboarded;

  /// Calendar date at 00:00 UTC.
  final DateTime? dateOfBirth;
  final Gender? gender;
  final double? heightCm;
  final double? weightKg;
}
