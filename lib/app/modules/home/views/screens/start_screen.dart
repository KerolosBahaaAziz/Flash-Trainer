import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/providers/storage_provider.dart';
import '../../../../data/repository/database_repository.dart';
import '../../../../data/values/colors.dart';
import '../../../../data/values/shadows.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_button.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../../../data/widgets/reusable_text_field.dart';
import '../../../training/controllers/training_controller.dart';
import '../../controllers/home_controller.dart';
import 'bluetooth_screen.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  TrainingController get controller {
    if (!Get.isRegistered<TrainingController>()) {
      Get.put(
        TrainingController(
          repository: DatabaseRepository(storage: StorageProvider()),
        ),
      );
    }
    return Get.find<TrainingController>();
  }

  HomeController get homeController {
    if (!Get.isRegistered<HomeController>()) {
      Get.put(
        HomeController(
          repository: DatabaseRepository(storage: StorageProvider()),
        ),
      );
    }
    return Get.find<HomeController>();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10.h),
          // Flow Progress Header
          _buildFlowStepperHeader(),

          SizedBox(height: 15.h),

          // Render active Screen (1, 2, 3, or 4)
          _buildCurrentStepBody(controller.currentStep.value),

          SizedBox(height: 25.h),

          // Navigation Footer (Back / Next / Start)
          _buildStepNavigationFooter(),

          SizedBox(height: 15.h),
        ],
      ),
    );
  }

  // MARK: Step Progress Indicator (1 to 4)
  Widget _buildFlowStepperHeader() {
    final stepTitles = [
      AppStrings.grouping,
      AppStrings.trainingMode,
      AppStrings.sensingAndTiming,
      AppStrings.trainingTypeSettings,
    ];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(4, (index) {
            final stepNum = index + 1;
            final isCompleted = stepNum < controller.currentStep.value;
            final isCurrent = stepNum == controller.currentStep.value;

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
              text: "SCREEN ${controller.currentStep.value} OF 4",
              fontSize: 11,
              fontWeight: FontWeight.bold,
              textColor: AppColors.primaryElement,
            ),
            /*ReusableText(
              text: stepTitles[controller.currentStep.value - 1],
              fontSize: 13,
              fontWeight: FontWeight.bold,
              textColor: AppColors.primaryText,
            ),*/
          ],
        ),
      ],
    );
  }

  // MARK: Current Step Router
  Widget _buildCurrentStepBody(int step) {
    switch (step) {
      case 1:
        return _buildScreen1Grouping();
      case 2:
        return _buildScreen2TrainingMode();
      case 3:
        return _buildScreen3SensingAndTiming();
      case 4:
        return _buildScreen4TrainingTypeSettings();
      default:
        return _buildScreen1Grouping();
    }
  }

  // ==========================================
  // SCREEN 1: Grouping (Pods Active)
  // ==========================================
  Widget _buildScreen1Grouping() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReusableText(
          text: AppStrings.grouping,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 5.h),
        const ReusableText(
          text: "Configure active pods for this training session",
          fontSize: 13,
          textColor: AppColors.primaryThirdElementText,
        ),
        SizedBox(height: 20.h),

        // Connected Device Card
        Container(
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            color: AppColors.primarySecondaryBackground,
            borderRadius: BorderRadius.circular(15.w),
            boxShadow: const [AppShadows.greyShadow],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bluetooth_audio,
                      color: AppColors.primaryElement, size: 28.sp),
                  SizedBox(width: 10.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ReusableText(
                        text: AppStrings.bluetoothDevice,
                        fontWeight: FontWeight.bold,
                      ),
                      Obx(
                        () => ReusableText(
                          text: homeController
                              .getDeviceName(homeController
                                  .bluetoothServices.connectedDevice.value)
                              .value,
                          fontSize: 12,
                          textColor: AppColors.primarySecondaryElementText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Get.to(const BluetoothScreen()),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: AppColors.primaryElement,
                    borderRadius: BorderRadius.circular(10.w),
                  ),
                  child: const ReusableText(
                    text: "Scan Pods",
                    textColor: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Pods Active",
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 10.h),

        // Pod Selector Grid (Pods 1 to 6)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            childAspectRatio: 2.2,
          ),
          itemCount: 6,
          itemBuilder: (context, index) {
            final podId = index + 1;
            return Obx(() {
              final isSelected =
                  controller.allPodsSelected.contains(podId);
              return GestureDetector(
                onTap: () => controller.togglePodSelection(podId),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryElement
                        : AppColors.primarySecondaryBackground,
                    borderRadius: BorderRadius.circular(12.w),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryElement
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected ? Colors.white : Colors.grey,
                        size: 16.sp,
                      ),
                      SizedBox(width: 5.w),
                      ReusableText(
                        text: "Pod $podId",
                        fontWeight: FontWeight.bold,
                        textColor:
                            isSelected ? Colors.white : AppColors.primaryText,
                        fontSize: 13,
                      ),
                    ],
                  ),
                ),
              );
            });
          },
        ),

        SizedBox(height: 15.h),

        Obx(
          () => Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.primaryElement.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.w),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const ReusableText(
                  text: "Total Pods Active:",
                  fontWeight: FontWeight.bold,
                ),
                ReusableText(
                  text: "${controller.allPodsSelected.length} Pods",
                  fontWeight: FontWeight.bold,
                  textColor: AppColors.primaryElement,
                  fontSize: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SCREEN 2: Training Mode
  // ==========================================
  Widget _buildScreen2TrainingMode() {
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
                          color: isSelected ? Colors.white : Colors.grey.shade700,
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

  // ==========================================
  // SCREEN 3: Sensing & Timing
  // ==========================================
  Widget _buildScreen3SensingAndTiming() {
    final sensingOptions = ['Touch', 'Motion'];
    final onTimeOffOptions = ['1.0s', '2.0s', '3.0s', '5.0s', 'None'];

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

        // Sensing Option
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

        // Training Time Option (Text field + unit toggle sec/min)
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
                    final isSelected = controller.trainingTimeUnit.value == unit;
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
                          textColor:
                              isSelected ? Colors.white : AppColors.primaryText,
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

        SizedBox(height: 15.h),

        // On Time Off (Optional)
        /*const ReusableText(
          text: "On Time Off (Optional)",
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        SizedBox(height: 8.h),
        Row(
          children: onTimeOffOptions.map((opt) {
            return Obx(() {
              final isSelected = controller.onTimeOffDuration.value == opt;
              return Expanded(
                child: GestureDetector(
                  onTap: () => controller.onTimeOffDuration.value = opt,
                  child: Container(
                    margin: EdgeInsets.only(right: 6.w),
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryElement.withValues(alpha: 0.8)
                          : AppColors.primarySecondaryBackground,
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    alignment: Alignment.center,
                    child: ReusableText(
                      text: opt,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w400,
                      textColor:
                          isSelected ? Colors.white : AppColors.primaryText,
                    ),
                  ),
                ),
              );
            });
          }).toList(),
        ),*/
      ],
    );
  }

  // ==========================================
  // SCREEN 4: Training Type Settings (Per Mode)
  // ==========================================
  Widget _buildScreen4TrainingTypeSettings() {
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
        _buildColorPicker(
          selectedColor: controller.homePodColor.value,
          onColorSelected: (col) => controller.homePodColor.value = col,
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Target Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        _buildColorPicker(
          selectedColor: controller.targetPodColor.value,
          onColorSelected: (col) => controller.targetPodColor.value = col,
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
        _buildColorPicker(
          selectedColor: controller.focusTargetColor.value,
          onColorSelected: (col) => controller.focusTargetColor.value = col,
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Distraction Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        _buildColorPicker(
          selectedColor: controller.focusDistractionColor.value,
          onColorSelected: (col) =>
              controller.focusDistractionColor.value = col,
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
        _buildColorPicker(
          selectedColor: controller.generalPodColor.value,
          onColorSelected: (col) => controller.generalPodColor.value = col,
        ),

        SizedBox(height: 20.h),

        const ReusableText(
          text: "Different Pod Color",
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
        SizedBox(height: 10.h),
        _buildColorPicker(
          selectedColor: controller.differentPodColor.value,
          onColorSelected: (col) => controller.differentPodColor.value = col,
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
        _buildColorPicker(
          selectedColor: controller.targetPodColor.value,
          onColorSelected: (col) => controller.targetPodColor.value = col,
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
      //'Purple': Colors.purple,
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

  // MARK: Bottom Navigation Bar for Setup Wizard (Back / Next / Start)
  Widget _buildStepNavigationFooter() {
    final current = controller.currentStep.value;

    return Row(
      children: [
        if (current > 1) ...[
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                side: const BorderSide(color: AppColors.primaryElement),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.w),
                ),
              ),
              onPressed: controller.previousStep,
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
            title: current == 4 ? AppStrings.startTraining : "Next Step",
            onTap: () {
              if (current < 4) {
                controller.nextStep();
              } else {
                controller.startTraining();
              }
            },
          ),
        ),
      ],
    );
  }
}
