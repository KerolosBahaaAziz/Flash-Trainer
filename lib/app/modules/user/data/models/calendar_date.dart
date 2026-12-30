/// `YYYY-MM-DD` dates as the backend sends and accepts them
/// (backend: src/common/utils/calendar-date.util.ts).
final RegExp _calendarDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// The date's calendar day as `YYYY-MM-DD`. Only year, month and day are
/// used, so a date picked in the local time zone keeps its day.
String formatCalendarDate(DateTime date) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
}

/// Parses `YYYY-MM-DD` to 00:00 UTC that day, or `null` if it isn't one.
DateTime? parseCalendarDate(Object? value) {
  if (value is! String) return null;
  final match = _calendarDate.firstMatch(value);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime.utc(year, month, day);
  // Reject days that roll over, e.g. 2001-02-30.
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}
