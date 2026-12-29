import 'field_change.dart';
import 'gender.dart';

/// A profile edit: only the fields that changed (see [FieldChange]).
///
/// [fullName] can be changed but never cleared.
class ProfileChanges {
  const ProfileChanges({
    this.fullName,
    this.dateOfBirth,
    this.gender,
    this.heightCm,
    this.weightKg,
  });

  final FieldChange<String>? fullName;
  final FieldChange<DateTime>? dateOfBirth;
  final FieldChange<Gender>? gender;
  final FieldChange<double>? heightCm;
  final FieldChange<double>? weightKg;

  bool get isEmpty =>
      fullName == null &&
      dateOfBirth == null &&
      gender == null &&
      heightCm == null &&
      weightKg == null;
}
