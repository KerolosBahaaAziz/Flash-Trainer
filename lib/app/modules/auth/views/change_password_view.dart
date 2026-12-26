import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/values/colors.dart';
import '../../../data/values/strings.dart';
import '../../../data/widgets/reusable_app_bar.dart';
import '../../../data/widgets/reusable_background.dart';
import '../../../data/widgets/reusable_button.dart';
import '../../../data/widgets/reusable_main_app.dart';
import '../../../data/widgets/reusable_text.dart';
import '../../../data/widgets/reusable_text_field.dart';
import '../controller/auth_controller.dart';

class ChangePasswordView extends GetView<AuthController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.changePassword,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 15.h),

            const ReusableText(
              text: AppStrings.changePassword,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 25.h),

            // Current Password Input
            Obx(
              () => ReusableTextField(
                hintText: AppStrings.enterCurrentPassword,
                controller: controller.currentPasswordController,
                isPassword: !controller.isCurrentPasswordVisible.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isCurrentPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  onPressed: controller.toggleCurrentPasswordVisibility,
                ),
              ),
            ),

            // New Password Input
            Obx(
              () => ReusableTextField(
                hintText: AppStrings.enterNewPassword,
                controller: controller.newPasswordController,
                isPassword: !controller.isNewPasswordVisible.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isNewPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  onPressed: controller.toggleNewPasswordVisibility,
                ),
              ),
            ),

            // Confirm New Password Input
            Obx(
              () => ReusableTextField(
                hintText: AppStrings.enterConfirmNewPassword,
                controller: controller.confirmNewPasswordController,
                isPassword: !controller.isConfirmNewPasswordVisible.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isConfirmNewPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  onPressed: controller.toggleConfirmNewPasswordVisibility,
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Submit Button
            Obx(
              () => controller.isChangingPassword.value
                  ? Container(
                      height: 50.h,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryElement,
                        ),
                      ),
                    )
                  : ReusableButton(
                      title: AppStrings.changePassword,
                      onTap: controller.onChangePasswordPressed,
                    ),
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }
}
