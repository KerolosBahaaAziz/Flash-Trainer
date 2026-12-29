import 'package:flash_trainer_app_bloc/app/data/errors/errors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../../../routes/app_pages.dart';
import '../../../auth/binding/auth_binding.dart';
import '../../../auth/controller/auth_controller.dart';
import 'bluetooth_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _showLogoutConfirmationDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: const ReusableText(
          text: 'Logout',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        content: const ReusableText(
          text: 'Are you sure you want to log out of your account?',
          fontSize: 14,
          textColor: AppColors.primarySecondaryElementText,
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const ReusableText(
              text: 'Cancel',
              fontSize: 14,
              textColor: AppColors.primarySecondaryElementText,
              fontWeight: FontWeight.w500,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            onPressed: () {
              Get.back();
              // Always sign out for real (clear the saved session), even
              // when no auth screen has been opened yet.
              if (!Get.isRegistered<AuthController>()) {
                AuthBinding().dependencies();
              }
              Get.find<AuthController>().logout();
            },
            child: const ReusableText(
              text: 'Logout',
              fontSize: 14,
              textColor: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 10.h),
        const ReusableText(
          text: "More Options",
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        SizedBox(height: 20.h),

        _buildMoreOptionTile(
          icon: Icons.person_outline,
          title: "Profile & Account",
          onTap: () {
            Get.toNamed(Routes.PROFILE);
          },
        ),

        _buildMoreOptionTile(
          icon: Icons.bluetooth,
          title: AppStrings.bluetoothScreen,
          onTap: () => Get.to(const BluetoothScreen()),
        ),

        _buildMoreOptionTile(
          icon: Icons.history,
          title: AppStrings.history,
          onTap: () => Get.offAllNamed(Routes.HISTROY),
        ),

        _buildMoreOptionTile(
          icon: Icons.settings_outlined,
          title: AppStrings.setSettings,
          onTap: () {
            AppErrorMsg.toastInfo(msg: "Training settings");
          },
        ),

        _buildMoreOptionTile(
          icon: Icons.share,
          title: AppStrings.shareApp,
          onTap: () {
            AppErrorMsg.toastInfo(msg: "Share App");
          },
        ),

        SizedBox(height: 20.h),

        // Logout Option
        _buildMoreOptionTile(
          icon: Icons.logout,
          title: "Logout",
          iconColor: Colors.redAccent,
          textColor: Colors.redAccent,
          onTap: () {
            _showLogoutConfirmationDialog(context);
          },
        ),
      ],
    );
  }

  Widget _buildMoreOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppColors.primaryElement,
    Color textColor = AppColors.primaryText,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppColors.primarySecondaryBackground,
        borderRadius: BorderRadius.circular(15.w),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: ReusableText(
          text: title,
          fontSize: 15,
          textColor: textColor,
          fontWeight: FontWeight.w500,
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16.sp,
          color: Colors.grey.shade400,
        ),
        onTap: onTap,
      ),
    );
  }
}
