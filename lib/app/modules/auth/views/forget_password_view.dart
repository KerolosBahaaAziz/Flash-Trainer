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

class ForgetPasswordView extends GetView<AuthController> {
  const ForgetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.resetPassword,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 20.h),
            const ReusableText(
              text: AppStrings.resetPassword,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),
            const ReusableText(
              text: AppStrings.forgetPasswordSubtitle,
              fontSize: 13,
              textColor: AppColors.primaryThirdElementText,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30.h),

            // Email Input
            ReusableTextField(
              hintText: AppStrings.enterEmail,
              controller: controller.forgetPasswordEmailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),

            SizedBox(height: 20.h),

            // Submit Button
            Obx(
              () => controller.isSendingForgetPassword.value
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
                      title: AppStrings.sendResetLink,
                      onTap: controller.onForgetPasswordPressed,
                    ),
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }
}
