import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../domain/profile_rules.dart';
import '../../controllers/profile_formatters.dart';

/// A tappable row that shows the date of birth (or a hint) and opens a date
/// picker limited to the backend's range. [onChanged] gets `null` on Clear.
class DateOfBirthField extends StatelessWidget {
  const DateOfBirthField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final today = ProfileRules.utcToday();
    final earliest = ProfileRules.earliestDateOfBirth();
    final first = DateTime(earliest.year, earliest.month, earliest.day);
    final last = DateTime(today.year, today.month, today.day);
    final current = value == null
        ? DateTime(last.year - 25, last.month, last.day)
        : DateTime(value!.year, value!.month, value!.day);
    final initial = current.isBefore(first)
        ? first
        : (current.isAfter(last) ? last : current);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    return Container(
      margin: EdgeInsets.only(top: 8.h, bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColors.primarySecondaryBackground,
        borderRadius: BorderRadius.circular(15.w),
      ),
      child: ListTile(
        leading:
            const Icon(Icons.cake_outlined, color: AppColors.primaryElement),
        title: ReusableText(
          text: hasValue ? formatDate(value!) : AppStrings.selectDateOfBirth,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          textColor: hasValue
              ? AppColors.primaryText
              : AppColors.primaryThirdElementText,
        ),
        trailing: hasValue
            ? TextButton(
                onPressed: () => onChanged(null),
                child: const ReusableText(
                  text: AppStrings.clear,
                  fontSize: 13,
                  textColor: AppColors.primaryElement,
                  fontWeight: FontWeight.w600,
                ),
              )
            : Icon(Icons.calendar_today_outlined,
                size: 18.sp, color: Colors.grey.shade400),
        onTap: () => _pick(context),
      ),
    );
  }
}
