import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/shadows.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../../home/views/screens/bluetooth_screen.dart';
import '../../controllers/start_training_controller.dart';

class Step1GroupingView extends GetView<StartTrainingController> {
  const Step1GroupingView({super.key});

  @override
  Widget build(BuildContext context) {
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
                          text: controller.getDeviceName(),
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

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const ReusableText(
              text: "Pods Active",
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            Obx(() {
              final allSelected = controller.areAllPodsSelected;
              return GestureDetector(
                onTap: controller.selectAllPods,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: allSelected
                        ? AppColors.primaryElement
                        : AppColors.primaryElement.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10.w),
                    border: Border.all(
                      color: AppColors.primaryElement,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        allSelected ? Icons.check_circle : Icons.select_all,
                        color: allSelected
                            ? Colors.white
                            : AppColors.primaryElement,
                        size: 16.sp,
                      ),
                      SizedBox(width: 4.w),
                      ReusableText(
                        text: allSelected ? "All Selected" : "Select All",
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        textColor: allSelected
                            ? Colors.white
                            : AppColors.primaryElement,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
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
          itemCount: StartTrainingController.totalPods,
          itemBuilder: (context, index) {
            final podId = index + 1;
            return Obx(() {
              final isSelected = controller.allPodsSelected.contains(podId);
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
}
