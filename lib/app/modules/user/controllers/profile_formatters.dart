import 'package:intl/intl.dart';

import '../../../data/values/strings.dart';
import '../domain/entities/gender.dart';

/// "14 May 2001".
String formatDate(DateTime date) =>
    DateFormat('d MMM yyyy').format(DateTime(date.year, date.month, date.day));

/// "178" or "178.5": at most one decimal, no trailing ".0".
String formatMeasurement(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);

String genderLabel(Gender gender) => switch (gender) {
      Gender.male => AppStrings.genderMale,
      Gender.female => AppStrings.genderFemale,
      Gender.preferNotToSay => AppStrings.genderPreferNotToSay,
    };
