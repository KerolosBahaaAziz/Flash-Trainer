import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/profile_formatters.dart';
import '../../domain/entities/user_account.dart';

/// The member's details at the top of the Profile screen. Anything not
/// entered reads "Not entered yet".
class ProfileDetailsSection extends GetView<ProfileController> {
  const ProfileDetailsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final account = controller.account.value;
      if (account != null) return _Details(account: account);
      if (controller.error.value != null) {
        return _LoadError(
          message: controller.error.value!,
          onRetry: controller.retry,
        );
      }
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 20.h),
        child: const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryElement),
        ),
      );
    });
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.account});

  final UserAccount account;

  @override
  Widget build(BuildContext context) {
    String orPlaceholder(String? value) =>
        value == null || value.isEmpty ? AppStrings.notEnteredYet : value;

    return Column(
      children: [
        ReusableText(
          text: account.fullName,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4.h),
        ReusableText(
          text: '@${account.username}',
          fontSize: 14,
          textColor: AppColors.primaryThirdElementText,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 20.h),
        Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.symmetric(vertical: 6.h),
          decoration: BoxDecoration(
            color: AppColors.primarySecondaryBackground,
            borderRadius: BorderRadius.circular(15.w),
          ),
          child: Column(
            children: [
              _DetailRow(
                icon: Icons.email_outlined,
                label: AppStrings.email,
                value: account.email,
                badge: account.isEmailVerified ? null : AppStrings.notVerified,
              ),
              _DetailRow(
                icon: Icons.phone_outlined,
                label: AppStrings.phone,
                value: orPlaceholder(account.phone),
                isPlaceholder: account.phone == null,
              ),
              _DetailRow(
                icon: Icons.cake_outlined,
                label: AppStrings.dateOfBirth,
                value: orPlaceholder(account.dateOfBirth == null
                    ? null
                    : formatDate(account.dateOfBirth!)),
                isPlaceholder: account.dateOfBirth == null,
              ),
              _DetailRow(
                icon: Icons.wc_outlined,
                label: AppStrings.gender,
                value: orPlaceholder(account.gender == null
                    ? null
                    : genderLabel(account.gender!)),
                isPlaceholder: account.gender == null,
              ),
              _DetailRow(
                icon: Icons.height,
                label: AppStrings.heightCm,
                value: orPlaceholder(account.heightCm == null
                    ? null
                    : '${formatMeasurement(account.heightCm!)} ${AppStrings.cm}'),
                isPlaceholder: account.heightCm == null,
              ),
              _DetailRow(
                icon: Icons.monitor_weight_outlined,
                label: AppStrings.weightKg,
                value: orPlaceholder(account.weightKg == null
                    ? null
                    : '${formatMeasurement(account.weightKg!)} ${AppStrings.kg}'),
                isPlaceholder: account.weightKg == null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.badge,
    this.isPlaceholder = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? badge;
  final bool isPlaceholder;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.primaryElement),
      title: ReusableText(
        text: label,
        fontSize: 12,
        textColor: AppColors.primaryThirdElementText,
      ),
      subtitle: ReusableText(
        text: value,
        fontSize: 15,
        fontWeight: isPlaceholder ? FontWeight.w400 : FontWeight.w500,
        textColor: isPlaceholder
            ? AppColors.primaryThirdElementText
            : AppColors.primaryText,
      ),
      trailing: badge == null
          ? null
          : Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: AppColors.errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.w),
              ),
              child: ReusableText(
                text: badge!,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                textColor: AppColors.errorColor,
              ),
            ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        children: [
          ReusableText(
            text: message,
            fontSize: 13,
            textColor: AppColors.primarySecondaryElementText,
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: onRetry,
            child: const ReusableText(
              text: AppStrings.retry,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              textColor: AppColors.primaryElement,
            ),
          ),
        ],
      ),
    );
  }
}
