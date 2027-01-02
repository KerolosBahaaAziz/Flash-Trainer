import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/values/colors.dart';
import '../../../data/values/strings.dart';
import '../../../data/widgets/reusable_background.dart';
import '../../../data/widgets/reusable_button.dart';
import '../../../data/widgets/reusable_main_app.dart';
import '../../../data/widgets/reusable_text.dart';
import '../controllers/onboarding_controller.dart';
import 'widgets/profile_form_fields.dart';

/// Shown once after sign-up (or sign-in) until the member continues or skips.
/// It is the first screen of the stack, so it has no back arrow.
class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        SizedBox(height: 25.h),
        ReusableMain(
          children: [
            SizedBox(height: 15.h),
            CircleAvatar(
              radius: 35.r,
              backgroundColor: AppColors.primaryElement,
              child: Icon(Icons.person_add_alt_1,
                  size: 38.sp, color: Colors.white),
            ),
            SizedBox(height: 15.h),
            const ReusableText(
              text: AppStrings.onboardingTitle,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 5.h),
            const ReusableText(
              text: AppStrings.onboardingSubtitle,
              fontSize: 13,
              textColor: AppColors.primaryThirdElementText,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 25.h),
            ProfileFormFields(form: controller.form),
            SizedBox(height: 10.h),
            Obx(
              () => controller.isSubmitting.value
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      child: const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primaryElement),
                      ),
                    )
                  : ReusableButton(
                      title: AppStrings.continueLabel,
                      onTap: controller.onContinue,
                    ),
            ),
            TextButton(
              onPressed: controller.onSkip,
              child: const ReusableText(
                text: AppStrings.skip,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                textColor: AppColors.primarySecondaryElementText,
              ),
            ),
            SizedBox(height: 10.h),
          ],
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}
