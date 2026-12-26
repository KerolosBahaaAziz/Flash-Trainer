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
import '../controller/reset_password_controller.dart';

/// Set New Password, opened by a reset link.
class ResetPasswordView extends GetView<ResetPasswordController> {
  const ResetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.setNewPassword,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 20.h),
            const ReusableText(
              text: AppStrings.setNewPassword,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),
            Obx(
              () => controller.status.value == ResetPasswordStatus.linkFailed
                  ? _LinkFailed(controller: controller)
                  : _Form(controller: controller),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.controller});

  final ResetPasswordController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: [
          const ReusableText(
            text: AppStrings.setNewPasswordSubtitle,
            fontSize: 13,
            textColor: AppColors.primaryThirdElementText,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 30.h),
          ReusableTextField(
            hintText: AppStrings.enterNewPassword,
            controller: controller.newPasswordController,
            isPassword: !controller.isNewPasswordVisible.value,
            prefixIcon: Icons.lock_outline,
            suffixIcon: _VisibilityToggle(
              visible: controller.isNewPasswordVisible.value,
              onPressed: controller.toggleNewPasswordVisibility,
            ),
          ),
          ReusableTextField(
            hintText: AppStrings.confirmNewPassword,
            controller: controller.confirmPasswordController,
            isPassword: !controller.isConfirmPasswordVisible.value,
            prefixIcon: Icons.lock_outline,
            suffixIcon: _VisibilityToggle(
              visible: controller.isConfirmPasswordVisible.value,
              onPressed: controller.toggleConfirmPasswordVisibility,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
            child: const ReusableText(
              text: AppStrings.passwordRuleHint,
              fontSize: 12,
              textColor: AppColors.primaryThirdElementText,
            ),
          ),
          if (controller.message.value != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              child: ReusableText(
                text: controller.message.value!,
                fontSize: 13,
                textColor: AppColors.errorColor,
                textAlign: TextAlign.center,
              ),
            ),
          SizedBox(height: 20.h),
          controller.status.value == ResetPasswordStatus.submitting
              ? Container(
                  height: 50.h,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.primaryElement),
                  ),
                )
              : ReusableButton(
                  title: AppStrings.saveNewPassword,
                  onTap: controller.submit,
                ),
        ],
      ),
    );
  }
}

class _LinkFailed extends StatelessWidget {
  const _LinkFailed({required this.controller});

  final ResetPasswordController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 20.h),
        Icon(Icons.link_off, size: 48.sp, color: AppColors.errorColor),
        SizedBox(height: 15.h),
        ReusableText(
          text: controller.linkFailureMessage,
          fontSize: 14,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 30.h),
        ReusableButton(
          title: AppStrings.sendNewLink,
          onTap: controller.sendNewLink,
        ),
      ],
    );
  }
}

class _VisibilityToggle extends StatelessWidget {
  const _VisibilityToggle({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        visible ? Icons.visibility : Icons.visibility_off,
        color: Colors.grey.shade600,
        size: 20.sp,
      ),
      onPressed: onPressed,
    );
  }
}
