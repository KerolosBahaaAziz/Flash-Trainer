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
import '../controller/forgot_password_controller.dart';

class ForgetPasswordView extends GetView<ForgotPasswordController> {
  const ForgetPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.forgotPasswordTitle,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 20.h),
            const ReusableText(
              text: AppStrings.forgotPasswordTitle,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),
            Obx(
              () => controller.status.value == ForgotPasswordStatus.linkSent
                  ? _linkSent()
                  : _form(),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }

  Widget _form() {
    return Column(
      children: [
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
          controller: controller.emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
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

        // Submit Button
        controller.status.value == ForgotPasswordStatus.sending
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
                onTap: controller.submit,
              ),
      ],
    );
  }

  Widget _linkSent() {
    return Column(
      children: [
        SizedBox(height: 20.h),
        Icon(
          Icons.mark_email_read_outlined,
          size: 48.sp,
          color: AppColors.primaryElement,
        ),
        SizedBox(height: 15.h),
        const ReusableText(
          text: AppStrings.checkYourEmail,
          fontSize: 15,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 30.h),
        ReusableButton(
          title: AppStrings.backToSignIn,
          onTap: controller.backToSignIn,
        ),
      ],
    );
  }
}
