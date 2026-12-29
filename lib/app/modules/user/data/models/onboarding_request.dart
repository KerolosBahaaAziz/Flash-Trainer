import '../../domain/entities/profile_details.dart';
import 'calendar_date.dart';

/// Body of `POST /users/me/onboarding`
/// (backend: src/modules/users/dto/onboarding.dto.ts).
///
/// Only filled-in fields are sent; no fields at all (`{}`) means "skip".
class OnboardingRequest {
  const OnboardingRequest(this.details);

  factory OnboardingRequest.fromDetails(ProfileDetails details) =>
      OnboardingRequest(details);

  final ProfileDetails details;

  Map<String, dynamic> toJson() => {
        if (details.dateOfBirth != null)
          'dateOfBirth': formatCalendarDate(details.dateOfBirth!),
        if (details.gender != null) 'gender': details.gender!.apiValue,
        if (details.heightCm != null) 'heightCm': details.heightCm,
        if (details.weightKg != null) 'weightKg': details.weightKg,
      };
}
