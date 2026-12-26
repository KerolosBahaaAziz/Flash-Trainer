import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../../../data/widgets/reusable_text_field.dart';
import '../../controllers/start_training_controller.dart';

class Step3SensingTimingView extends GetView<StartTrainingController> {
  const Step3SensingTimingView({super.key});

  @override
  Widget build(BuildContext context) {
    final sensingOptions = ['Touch', 'Motion'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReusableText(
          text: AppStrings.sensingAndTiming,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 5.h),
        const ReusableText(
          text: "Set up sensor sensitivity, time, and off-delays",
          fontSize: 13,
          textColor: AppColors.primaryThirdElementText,
        ),
        SizedBox(height: 15.h),

        // Sensing Method
        const ReusableText(
          text: "Sensing Method",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 8.h),
        Row(
          children: sensingOptions.map((opt) {
            return Obx(() {
              final isSelected = controller.sensingMethod.value == opt;
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.sensingMethod.value = opt,
                  child: Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryElement
                          : AppColors.primarySecondaryBackground,
                      borderRadius: BorderRadius.circular(10.w),
                    ),
                    alignment: Alignment.center,
                    child: ReusableText(
                      text: opt,
                      fontWeight: FontWeight.bold,
                      textColor:
                          isSelected ? Colors.white : AppColors.primaryText,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            });
          }).toList(),
        ),

        SizedBox(height: 20.h),

        // Training Time Input + Unit Selector (sec / min)
        const ReusableText(
          text: "Training Time",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 8.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: ReusableTextField(
                hintText: "Enter duration",
                controller: controller.trainingTimeController,
                keyboardType: TextInputType.number,
              ),
            ),
            SizedBox(width: 10.w),
            Obx(
              () => Container(
                margin: EdgeInsets.only(top: 8.h, bottom: 12.h),
                height: 50.h,
                decoration: BoxDecoration(
                  color: AppColors.primarySecondaryBackground,
                  borderRadius: BorderRadius.circular(15.w),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: Row(
                  children: ['sec', 'min'].map((unit) {
                    final isSelected =
                        controller.trainingTimeUnit.value == unit;
                    return GestureDetector(
                      onTap: () => controller.trainingTimeUnit.value = unit,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryElement
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                        child: ReusableText(
                          text: unit,
                          fontWeight: FontWeight.bold,
                          textColor: isSelected
                              ? Colors.white
                              : AppColors.primaryText,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 15.h),

        // On Act Off (Optional) - Text field always in seconds (sec)
        const ReusableText(
          text: "On Act Off (Optional)",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 8.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: ReusableTextField(
                hintText: "Enter delay (e.g. 0.5)",
                controller: controller.onActOffController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Container(
              margin: EdgeInsets.only(top: 8.h, bottom: 12.h),
              height: 50.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: AppColors.primarySecondaryBackground,
                borderRadius: BorderRadius.circular(15.w),
                border: Border.all(color: Colors.grey.shade400),
              ),
              alignment: Alignment.center,
              child: const ReusableText(
                text: "sec",
                fontWeight: FontWeight.bold,
                textColor: AppColors.primaryElement,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
