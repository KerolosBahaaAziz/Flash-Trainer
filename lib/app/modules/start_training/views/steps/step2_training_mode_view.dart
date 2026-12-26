import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../controllers/start_training_controller.dart';

class Step2TrainingModeView extends GetView<StartTrainingController> {
  const Step2TrainingModeView({super.key});

  @override
  Widget build(BuildContext context) {
    final modes = [
      {
        'title': AppStrings.allAtOnce,
        'desc': 'All active pods light up simultaneously.',
        'icon': Icons.flash_on,
      },
      {
        'title': AppStrings.focus,
        'desc': 'Target pod lights up among distraction pods.',
        'icon': Icons.center_focus_strong,
      },
      {
        'title': AppStrings.homeBase,
        'desc': 'Return to a base pod after hitting each target.',
        'icon': Icons.home,
      },
      {
        'title': AppStrings.sequence,
        'desc': 'Pods light up in a sequence or random order.',
        'icon': Icons.swap_calls,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReusableText(
          text: AppStrings.trainingMode,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 5.h),
        const ReusableText(
          text: "Select a training pattern for your session",
          fontSize: 13,
          textColor: AppColors.primaryThirdElementText,
        ),
        SizedBox(height: 15.h),

        Column(
          children: modes.map((mode) {
            return Obx(() {
              final isSelected =
                  controller.selectedTrainingMode.value == mode['title'];
              return GestureDetector(
                onTap: () {
                  controller.selectedTrainingMode.value =
                      mode['title'] as String;
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  padding: EdgeInsets.all(15.w),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryElement.withValues(alpha: 0.08)
                        : AppColors.primarySecondaryBackground,
                    borderRadius: BorderRadius.circular(15.w),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryElement
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryElement
                              : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          mode['icon'] as IconData,
                          color:
                              isSelected ? Colors.white : Colors.grey.shade700,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ReusableText(
                              text: mode['title'] as String,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              textColor: isSelected
                                  ? AppColors.primaryElement
                                  : AppColors.primaryText,
                            ),
                            SizedBox(height: 3.h),
                            ReusableText(
                              text: mode['desc'] as String,
                              fontSize: 12,
                              textColor:
                                  AppColors.primarySecondaryElementText,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? AppColors.primaryElement
                            : Colors.grey,
                      ),
                    ],
                  ),
                ),
              );
            });
          }).toList(),
        ),
      ],
    );
  }
}
