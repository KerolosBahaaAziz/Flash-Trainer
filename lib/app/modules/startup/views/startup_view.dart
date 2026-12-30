import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/values/colors.dart';
import '../../../data/values/strings.dart';
import '../../../data/widgets/reusable_background.dart';
import '../../../data/widgets/reusable_button.dart';
import '../../../data/widgets/reusable_main_app.dart';
import '../../../data/widgets/reusable_text.dart';
import '../controllers/startup_controller.dart';

/// Shown briefly at launch while the app checks the account, or with Retry
/// when the server can't be reached.
class StartupView extends GetView<StartupController> {
  const StartupView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        SizedBox(height: 180.h),
        ReusableMain(
          children: [
            SizedBox(height: 20.h),
            const ReusableText(
              text: AppStrings.appName,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 25.h),
            Obx(
              () => controller.status.value == StartupStatus.checking
                  ? const _Checking()
                  : _Unreachable(
                      message: controller.errorMessage.value,
                      onRetry: controller.retry,
                    ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }
}

class _Checking extends StatelessWidget {
  const _Checking();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryElement),
        ),
        SizedBox(height: 15.h),
        const ReusableText(
          text: AppStrings.checkingAccount,
          fontSize: 14,
          textColor: AppColors.primaryThirdElementText,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Unreachable extends StatelessWidget {
  const _Unreachable({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.cloud_off,
            size: 48.sp, color: AppColors.primaryThirdElementText),
        SizedBox(height: 15.h),
        ReusableText(
          text: message,
          fontSize: 14,
          textColor: AppColors.primarySecondaryElementText,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 15.h),
        ReusableButton(title: AppStrings.retry, onTap: onRetry),
      ],
    );
  }
}
