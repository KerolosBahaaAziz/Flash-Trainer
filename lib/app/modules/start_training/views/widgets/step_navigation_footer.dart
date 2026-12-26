import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_button.dart';
import '../../../../data/widgets/reusable_text.dart';

class StepNavigationFooter extends StatelessWidget {
  final int currentStep;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const StepNavigationFooter({
    super.key,
    required this.currentStep,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (currentStep > 1) ...[
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                side: const BorderSide(color: AppColors.primaryElement),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.w),
                ),
              ),
              onPressed: onBack,
              child: const ReusableText(
                text: "Back",
                fontWeight: FontWeight.bold,
                textColor: AppColors.primaryElement,
              ),
            ),
          ),
          SizedBox(width: 12.w),
        ],
        Expanded(
          flex: 2,
          child: ReusableButton(
            title: currentStep == 4 ? AppStrings.startTraining : "Next Step",
            onTap: onNext,
          ),
        ),
      ],
    );
  }
}
