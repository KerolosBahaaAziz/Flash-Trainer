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
import '../controller/verify_email_controller.dart';

/// Verify Email, opened by a verification link.
class VerifyEmailView extends GetView<VerifyEmailController> {
  const VerifyEmailView({super.key});

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.verifyEmailTitle,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 40.h),
            Obx(() => _content()),
            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }

  Widget _content() {
    switch (controller.status.value) {
      case VerifyEmailStatus.verifying:
        return _Message(
          top: _spinner(),
          text: AppStrings.verifyingEmail,
        );
      case VerifyEmailStatus.verified:
        return const _Message(
          top:
              _StatusIcon(Icons.check_circle_outline, AppColors.primaryElement),
          text: AppStrings.emailVerified,
        );
      case VerifyEmailStatus.alreadyVerified:
        return const _Message(
          top:
              _StatusIcon(Icons.check_circle_outline, AppColors.primaryElement),
          text: AppStrings.emailAlreadyVerified,
        );
      case VerifyEmailStatus.resent:
        return const _Message(
          top: _StatusIcon(
              Icons.mark_email_read_outlined, AppColors.primaryElement),
          text: AppStrings.verificationEmailSent,
        );
      case VerifyEmailStatus.error:
        return _Message(
          top: const _StatusIcon(Icons.wifi_off, AppColors.errorColor),
          text: controller.message.value ?? '',
          button: ReusableButton(
            title: AppStrings.retry,
            onTap: controller.verify,
          ),
        );
      case VerifyEmailStatus.linkFailed:
      case VerifyEmailStatus.resending:
        return _linkFailed();
    }
  }

  Widget _linkFailed() {
    final Widget action;
    if (controller.status.value == VerifyEmailStatus.resending) {
      action = _spinner();
    } else if (controller.canResend.value) {
      action = ReusableButton(
        title: AppStrings.resend,
        onTap: controller.resend,
      );
    } else {
      action = Column(
        children: [
          const ReusableText(
            text: AppStrings.signInToRequestNewLink,
            fontSize: 13,
            textColor: AppColors.primaryThirdElementText,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          ReusableButton(title: AppStrings.signIn, onTap: controller.signIn),
        ],
      );
    }

    return _Message(
      top: const _StatusIcon(Icons.link_off, AppColors.errorColor),
      text: controller.linkFailureMessage,
      detail: controller.message.value,
      button: action,
    );
  }

  Widget _spinner() => Container(
        height: 50.h,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryElement),
        ),
      );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.top,
    required this.text,
    this.detail,
    this.button,
  });

  final Widget top;
  final String text;
  final String? detail;
  final Widget? button;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        top,
        SizedBox(height: 15.h),
        ReusableText(
          text: text,
          fontSize: 15,
          textAlign: TextAlign.center,
        ),
        if (detail != null) ...[
          SizedBox(height: 10.h),
          ReusableText(
            text: detail!,
            fontSize: 13,
            textColor: AppColors.errorColor,
            textAlign: TextAlign.center,
          ),
        ],
        if (button != null) ...[
          SizedBox(height: 30.h),
          button!,
        ],
      ],
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Icon(icon, size: 48.sp, color: color);
}
