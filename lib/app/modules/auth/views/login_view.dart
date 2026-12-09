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
import '../../../routes/app_pages.dart';
import '../controller/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.login,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 20.h),
            const ReusableText(
              text: AppStrings.welcomeBack,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 5.h),
            const ReusableText(
              text: AppStrings.signInSubtitle,
              fontSize: 13,
              textColor: AppColors.primaryThirdElementText,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30.h),

            // Identifier Input (Email or Username)
            ReusableTextField(
              hintText: AppStrings.enterEmailOrUsername,
              controller: controller.loginIdentifierController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.person_outline,
            ),

            // Password Input
            Obx(
              () => ReusableTextField(
                hintText: AppStrings.enterPassword,
                controller: controller.loginPasswordController,
                isPassword: !controller.isLoginPasswordVisible.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isLoginPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  onPressed: controller.toggleLoginPasswordVisibility,
                ),
              ),
            ),

            // Forgot Password Link
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(top: 5.h, right: 10.w),
                child: GestureDetector(
                  onTap: () => Get.toNamed(Routes.FORGET_PASSWORD),
                  child: const ReusableText(
                    text: AppStrings.forgetPassword,
                    fontSize: 13,
                    textColor: AppColors.primaryElement,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Submit Button
            Obx(
              () => controller.isLoggingIn.value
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
                      title: AppStrings.login,
                      onTap: controller.onLoginPressed,
                    ),
            ),

            SizedBox(height: 20.h),

            // Register Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ReusableText(
                  text: AppStrings.dontHaveAccount,
                  fontSize: 13,
                  textColor: AppColors.primarySecondaryElementText,
                ),
                SizedBox(width: 5.w),
                GestureDetector(
                  onTap: () {
                    Get.toNamed(Routes.REGISTER);
                  },
                  child: const ReusableText(
                    text: AppStrings.register,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    textColor: AppColors.primaryElement,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }
}
