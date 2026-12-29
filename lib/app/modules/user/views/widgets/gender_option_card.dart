import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../domain/entities/gender.dart';
import '../../controllers/profile_formatters.dart';

/// One gender answer, in the same card style as the training setup's options.
class GenderOptionCard extends StatelessWidget {
  const GenderOptionCard({
    super.key,
    required this.gender,
    required this.selected,
    required this.onTap,
  });

  final Gender gender;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (gender) {
        Gender.male => Icons.male,
        Gender.female => Icons.female,
        Gender.preferNotToSay => Icons.do_not_disturb_alt,
      };

  @override
  Widget build(BuildContext context) {
    // A radio button for screen readers and keyboards: focusable,
    // activated with Enter/Space, and announced as checked or not.
    // Activating the checked one clears the answer (onTap decides).
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        label: genderLabel(gender),
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(15.w),
            child: Ink(
              padding: EdgeInsets.all(15.w),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryElement.withValues(alpha: 0.08)
                    : AppColors.primarySecondaryBackground,
                borderRadius: BorderRadius.circular(15.w),
                border: Border.all(
                  color:
                      selected ? AppColors.primaryElement : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primaryElement
                          : Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _icon,
                      color: selected ? Colors.white : Colors.grey.shade700,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ReusableText(
                      text: genderLabel(gender),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      textColor: selected
                          ? AppColors.primaryElement
                          : AppColors.primaryText,
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: selected ? AppColors.primaryElement : Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
