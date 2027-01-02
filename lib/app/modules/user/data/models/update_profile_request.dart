import '../../domain/entities/field_change.dart';
import '../../domain/entities/profile_changes.dart';
import 'calendar_date.dart';

/// Body of `PATCH /users/me/profile`
/// (backend: src/modules/users/dto/update-profile.dto.ts).
///
/// A field that didn't change is left out; a cleared field is sent as `null`.
class UpdateProfileRequest {
  const UpdateProfileRequest(this.changes);

  factory UpdateProfileRequest.fromChanges(ProfileChanges changes) =>
      UpdateProfileRequest(changes);

  final ProfileChanges changes;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    void put<T>(
        String key, FieldChange<T>? change, Object? Function(T) encode) {
      if (change == null) return;
      final value = change.value;
      json[key] = value == null ? null : encode(value);
    }

    put<String>('fullName', changes.fullName, (v) => v.trim());
    put<DateTime>('dateOfBirth', changes.dateOfBirth, formatCalendarDate);
    put('gender', changes.gender, (g) => g.apiValue);
    put<double>('heightCm', changes.heightCm, (v) => v);
    put<double>('weightKg', changes.weightKg, (v) => v);
    return json;
  }
}
