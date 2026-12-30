import 'gender.dart';

/// Onboarding answers. Every field is optional; all empty means "skip".
class ProfileDetails {
  const ProfileDetails({
    this.dateOfBirth,
    this.gender,
    this.heightCm,
    this.weightKg,
  });

  /// Calendar date (time and zone are ignored).
  final DateTime? dateOfBirth;
  final Gender? gender;
  final double? heightCm;
  final double? weightKg;

  bool get isEmpty =>
      dateOfBirth == null &&
      gender == null &&
      heightCm == null &&
      weightKg == null;
}
