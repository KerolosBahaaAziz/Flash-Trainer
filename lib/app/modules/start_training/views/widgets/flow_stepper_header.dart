import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/widgets/reusable_text.dart';

class FlowStepperHeader extends StatelessWidget {
  final int currentStep;

  const FlowStepperHeader({
    super.key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(4, (index) {
            final stepNum = index + 1;
            final isCompleted = stepNum < currentStep;
            final isCurrent = stepNum == currentStep;

            return Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                height: 6.h,
                decoration: BoxDecoration(
                  color: isCurrent || isCompleted
                      ? AppColors.primaryElement
                      : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3.w),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 10.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ReusableText(
              text: "SCREEN $currentStep OF 4",
              fontSize: 11,
              fontWeight: FontWeight.bold,
              textColor: AppColors.primaryElement,
            ),
          ],
        ),
      ],
    );
  }
}
