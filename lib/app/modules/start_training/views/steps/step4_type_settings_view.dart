import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/shadows.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../controllers/start_training_controller.dart';

class Step4TypeSettingsView extends GetView<StartTrainingController> {
  const Step4TypeSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final mode = controller.selectedTrainingMode.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReusableText(
            text: AppStrings.trainingTypeSettings,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
          SizedBox(height: 5.h),
          ReusableText(
            text: "Configure settings for '$mode' mode",
            fontSize: 13,
            textColor: AppColors.primaryThirdElementText,
          ),
          SizedBox(height: 20.h),

          // Render Mode Specific Configuration UI
          if (mode == AppStrings.homeBase) ...[
            _buildHomeBaseTypeSettings(),
          ] else if (mode == AppStrings.focus) ...[
            _buildFocusTypeSettings(),
          ] else if (mode == AppStrings.allAtOnce) ...[
            _buildAllAtOnceTypeSettings(),
          ] else ...[
            _buildNormalSequenceTypeSettings(),
          ],
        ],
      );
    });
  }

  // Home base: Color + Home Pod
  Widget _buildHomeBaseTypeSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReusableText(
          text: "Select Home Pod",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),

        Row(
          children: List.generate(4, (index) {
            final podNum = index + 1;
            return Obx(() {
              final isSelected = controller.homePodIndex.value == podNum;
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.homePodIndex.value = podNum,
                  child: Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryElement
                          : AppColors.primarySecondaryBackground,
                      borderRadius: BorderRadius.circular(10.w),
                    ),
                    alignment: Alignment.center,
                    child: ReusableText(
                      text: "Pod $podNum",
                      fontWeight: FontWeight.bold,
                      textColor:
                          isSelected ? Colors.white : AppColors.primaryText,
                    ),
                  ),
                ),
              );
            });
          }),
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Home Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        Obx(
          () => _buildColorPicker(
            selectedColor: controller.homePodColor.value,
            onColorSelected: (col) => controller.homePodColor.value = col,
          ),
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Target Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        Obx(
          () => _buildColorPicker(
            selectedColor: controller.targetPodColor.value,
            onColorSelected: (col) => controller.targetPodColor.value = col,
          ),
        ),
      ],
    );
  }

  // Focus: Colors
  Widget _buildFocusTypeSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReusableText(
          text: "Target Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        Obx(
          () => _buildColorPicker(
            selectedColor: controller.focusTargetColor.value,
            onColorSelected: (col) => controller.focusTargetColor.value = col,
          ),
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Distraction Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        Obx(
          () => _buildColorPicker(
            selectedColor: controller.focusDistractionColor.value,
            onColorSelected: (col) =>
                controller.focusDistractionColor.value = col,
          ),
        ),
      ],
    );
  }

  // All at once: General Color + Different Color
  Widget _buildAllAtOnceTypeSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReusableText(
          text: "General Pods Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        Obx(
          () => _buildColorPicker(
            selectedColor: controller.generalPodColor.value,
            onColorSelected: (col) => controller.generalPodColor.value = col,
          ),
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Different Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        Obx(
          () => _buildColorPicker(
            selectedColor: controller.differentPodColor.value,
            onColorSelected: (col) =>
                controller.differentPodColor.value = col,
          ),
        ),
      ],
    );
  }

  // Normal / Sequence: Colors
  Widget _buildNormalSequenceTypeSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReusableText(
          text: "Select Pod Colors",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        Obx(
          () => _buildColorPicker(
            selectedColor: controller.targetPodColor.value,
            onColorSelected: (col) => controller.targetPodColor.value = col,
          ),
        ),
      ],
    );
  }

  Widget _buildColorPicker({
    required String selectedColor,
    required Function(String) onColorSelected,
  }) {
    final colorsMap = {
      'Blue': Colors.blue,
      'Green': Colors.green,
      'Red': Colors.red,
      'Yellow': Colors.amber,
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: colorsMap.entries.map((entry) {
        final colorName = entry.key;
        final colorVal = entry.value;
        final isSelected = selectedColor == colorName;

        return GestureDetector(
          onTap: () => onColorSelected(colorName),
          child: Container(
            width: 45.w,
            height: 45.w,
            decoration: BoxDecoration(
              color: colorVal,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.black : Colors.transparent,
                width: 3,
              ),
              boxShadow: isSelected ? const [AppShadows.greyShadow] : [],
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
