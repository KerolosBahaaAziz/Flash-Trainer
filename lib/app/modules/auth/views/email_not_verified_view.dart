import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/values/colors.dart';
import '../../../data/values/strings.dart';
import '../../../data/widgets/reusable_background.dart';
import '../../../data/widgets/reusable_button.dart';
import '../../../data/widgets/reusable_main_app.dart';
import '../../../data/widgets/reusable_text.dart';
import '../controller/auth_controller.dart';
import '../controller/email_not_verified_controller.dart';

/// Blocks the app until the member's email is verified.
class EmailNotVerifiedView extends GetView<EmailNotVerifiedController> {
  const EmailNotVerifiedView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        SizedBox(height: 60.h),
        ReusableMain(
          children: [
            SizedBox(height: 15.h),
            CircleAvatar(
              radius: 35.r,
              backgroundColor: AppColors.primaryElement,
              child: Icon(Icons.mark_email_unread_outlined,
                  size: 36.sp, color: Colors.white),
            ),
            SizedBox(height: 15.h),
            const ReusableText(
              text: AppStrings.verifyYourEmail,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10.h),
            const ReusableText(
              text: AppStrings.verifyEmailMessage,
              fontSize: 13,
              textColor: AppColors.primaryThirdElementText,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 15.h),
            if (controller.email.isNotEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 15.w),
                decoration: BoxDecoration(
                  color: AppColors.primarySecondaryBackground,
                  borderRadius: BorderRadius.circular(15.w),
                ),
                child: ReusableText(
                  text: controller.email,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  textAlign: TextAlign.center,
                ),
              ),
            SizedBox(height: 15.h),
            Obx(
              () => controller.isChecking.value
                  ? const _Spinner()
                  : ReusableButton(
                      title: AppStrings.verifiedContinue,
                      onTap: controller.checkAgain,
                    ),
            ),
            Obx(() {
              if (controller.isSending.value) return const _Spinner();
              final seconds = controller.secondsLeft.value;
              return ReusableButton(
                title: seconds > 0
                    ? AppStrings.resendIn(seconds)
                    : AppStrings.resendEmail,
                background: seconds > 0
                    ? Colors.grey.shade300
                    : AppColors.primarySecondaryBackground,
                textColor: seconds > 0
                    ? AppColors.primaryThirdElementText
                    : AppColors.primaryElement,
                onTap: seconds > 0 ? null : controller.resend,
              );
            }),
            TextButton(
              onPressed: () => Get.find<AuthController>().logout(),
              child: const ReusableText(
                text: AppStrings.signOut,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                textColor: AppColors.errorColor,
              ),
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ],
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 18.h),
      child: const CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryElement),
      ),
    );
  }
}
