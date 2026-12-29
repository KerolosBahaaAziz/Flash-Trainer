/// The backend's profile limits, mirrored so the app can explain a problem
/// before sending (backend: src/modules/users/profile.constants.ts,
/// `PROFILE_LIMITS`; dates: src/common/validators/calendar-date.validators.ts).
///
/// Change these only when the backend changes.
class ProfileRules {
  ProfileRules._();

  static const double heightMinCm = 50;
  static const double heightMaxCm = 272;
  static const double weightMinKg = 20;
  static const double weightMaxKg = 500;
  static const int dateOfBirthMaxAgeYears = 120;
  static const int fullNameMaxLength = 100;

  /// Digits with at most one decimal place, dot as separator ("178", "178.5").
  static final RegExp _measurement = RegExp(r'^\d+(\.\d)?$');

  /// Today's calendar date in UTC, like the backend's check.
  static DateTime utcToday([DateTime? now]) {
    final utc = (now ?? DateTime.now()).toUtc();
    return DateTime.utc(utc.year, utc.month, utc.day);
  }

  /// The oldest allowed date of birth: today (UTC) minus 120 years.
  static DateTime earliestDateOfBirth([DateTime? now]) {
    final today = utcToday(now);
    return DateTime.utc(
        today.year - dateOfBirthMaxAgeYears, today.month, today.day);
  }

  /// The number in [text], or `null` when it is empty or not a plain number
  /// with at most one decimal place. Surrounding spaces are ignored.
  static double? parseMeasurement(String text) {
    final trimmed = text.trim();
    if (!_measurement.hasMatch(trimmed)) return null;
    return double.parse(trimmed);
  }

  /// Checks height text (data-model.md `ProfileDetails.heightCm`,
  /// `ProfileChanges.heightCm`). Empty text is valid (not given / cleared).
  static ProfileRuleViolation? checkHeight(String text) => _checkMeasurement(
      text, heightMinCm, heightMaxCm, ProfileRuleViolation.heightInvalid);

  /// Checks weight text (data-model.md `ProfileDetails.weightKg`,
  /// `ProfileChanges.weightKg`). Empty text is valid (not given / cleared).
  static ProfileRuleViolation? checkWeight(String text) => _checkMeasurement(
      text, weightMinKg, weightMaxKg, ProfileRuleViolation.weightInvalid);

  /// Checks a date of birth (data-model.md `ProfileDetails.dateOfBirth`,
  /// `ProfileChanges.dateOfBirth`). Only the calendar day counts; `null` is
  /// valid. Both limits are inclusive.
  static ProfileRuleViolation? checkDateOfBirth(DateTime? date,
      [DateTime? now]) {
    if (date == null) return null;
    final day = DateTime.utc(date.year, date.month, date.day);
    if (day.isAfter(utcToday(now))) {
      return ProfileRuleViolation.dateOfBirthInFuture;
    }
    if (day.isBefore(earliestDateOfBirth(now))) {
      return ProfileRuleViolation.dateOfBirthTooOld;
    }
    return null;
  }

  /// Checks a full name (data-model.md `ProfileChanges.fullName`): required,
  /// 1–100 characters after trimming. Characters are Unicode code points.
  static ProfileRuleViolation? checkFullName(String text) {
    final length = text.trim().runes.length;
    if (length == 0) return ProfileRuleViolation.fullNameRequired;
    if (length > fullNameMaxLength) {
      return ProfileRuleViolation.fullNameTooLong;
    }
    return null;
  }

  static ProfileRuleViolation? _checkMeasurement(
      String text, double min, double max, ProfileRuleViolation violation) {
    if (text.trim().isEmpty) return null;
    final value = parseMeasurement(text);
    if (value == null || value < min || value > max) return violation;
    return null;
  }
}

/// Which profile rule a value breaks.
enum ProfileRuleViolation {
  heightInvalid,
  weightInvalid,
  dateOfBirthInFuture,
  dateOfBirthTooOld,
  fullNameRequired,
  fullNameTooLong,
}
