/// A member's gender as the backend accepts it (backend `gender.enum.ts`).
///
/// `null` (not this enum) means "not answered"; [preferNotToSay] is an answer.
enum Gender {
  male('MALE'),
  female('FEMALE'),
  preferNotToSay('PREFER_NOT_TO_SAY');

  const Gender(this.apiValue);

  /// The exact, case-sensitive string the API uses.
  final String apiValue;

  /// The gender for an API string, or `null` for `null` or an unknown value.
  static Gender? fromApi(Object? value) {
    for (final gender in Gender.values) {
      if (gender.apiValue == value) return gender;
    }
    return null;
  }
}
