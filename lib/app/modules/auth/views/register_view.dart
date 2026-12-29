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
import '../controller/phone_number.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: '',
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 10.h),
            const ReusableText(
              text: AppStrings.createAccount,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 5.h),
            const ReusableText(
              text: 'Sign up to get started with Flash Trainer',
              fontSize: 13,
              textColor: AppColors.primaryThirdElementText,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),

            // Full Name Input
            ReusableTextField(
              hintText: AppStrings.enterFullName,
              controller: controller.fullNameController,
              prefixIcon: Icons.person_outline,
            ),

            // Username Input
            ReusableTextField(
              hintText: AppStrings.enterUsername,
              controller: controller.usernameController,
              prefixIcon: Icons.account_circle_outlined,
            ),

            // Email Input
            ReusableTextField(
              hintText: AppStrings.enterEmail,
              controller: controller.emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),

            // Phone Input
            ReusableTextField(
              hintText: AppStrings.enterPhone,
              controller: controller.phoneController,
              keyboardType: TextInputType.phone,
              prefixIcon: Icons.phone_outlined,
              prefixText: egyptCountryCode,
            ),

            // Password Input
            Obx(
              () => ReusableTextField(
                hintText: AppStrings.enterPassword,
                controller: controller.passwordController,
                isPassword: !controller.isPasswordVisible.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  onPressed: controller.togglePasswordVisibility,
                ),
              ),
            ),

            // Confirm Password Input
            Obx(
              () => ReusableTextField(
                hintText: AppStrings.enterConfirmPassword,
                controller: controller.confirmPasswordController,
                isPassword: !controller.isConfirmPasswordVisible.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.isConfirmPasswordVisible.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  onPressed: controller.toggleConfirmPasswordVisibility,
                ),
              ),
            ),

            SizedBox(height: 15.h),

            // Submit Button
            Obx(
              () => controller.isRegistering.value
                  ? Container(
                      height: 50.h,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryElement,
                        ),
                      ),
                    )
                  : controller.registrationUnconfirmed.value
                      ? Column(
                          children: [
                            const ReusableText(
                              text: AppStrings.registrationUnconfirmed,
                              fontSize: 13,
                              textColor: AppColors.errorColor,
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 10.h),
                            ReusableButton(
                              title: AppStrings.tryAgain,
                              onTap: controller.retryUnconfirmedRegistration,
                            ),
                          ],
                        )
                      : ReusableButton(
                          title: AppStrings.register,
                          onTap: controller.onRegisterPressed,
                        ),
            ),

            SizedBox(height: 15.h),

            // Login Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const ReusableText(
                  text: AppStrings.alreadyHaveAccount,
                  fontSize: 13,
                  textColor: AppColors.primarySecondaryElementText,
                ),
                SizedBox(width: 5.w),
                GestureDetector(
                  onTap: () {
                    Get.toNamed(Routes.LOGIN);
                  },
                  child: const ReusableText(
                    text: AppStrings.login,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    textColor: AppColors.primaryElement,
                  ),
                ),
              ],
            ),
            SizedBox(height: 15.h),
          ],
        ),
      ],
    );
  }
}
