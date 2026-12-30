import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../data/values/colors.dart';
import '../../../data/values/strings.dart';
import '../../../data/widgets/reusable_app_bar.dart';
import '../../../data/widgets/reusable_background.dart';
import '../../../data/widgets/reusable_main_app.dart';
import '../../../data/widgets/reusable_text.dart';
import '../../../data/widgets/reusable_text_field.dart';
import '../../../routes/app_pages.dart';
import '../../user/controllers/profile_controller.dart';
import '../../user/domain/entities/user_account.dart';
import '../../user/views/widgets/profile_details_section.dart';
import '../controller/auth_controller.dart';

class ProfileView extends GetView<AuthController> {
  const ProfileView({super.key});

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
              controller.logout();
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

  void _showDeleteAccountDialog(BuildContext context) {
    final passwordTextController = TextEditingController();
    final isPasswordObscured = true.obs;

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: const ReusableText(
          text: AppStrings.deleteAccount,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          textColor: Colors.redAccent,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReusableText(
              text: AppStrings.deleteAccountConfirmation,
              fontSize: 13,
              textColor: AppColors.primarySecondaryElementText,
            ),
            SizedBox(height: 15.h),
            Obx(
              () => ReusableTextField(
                hintText: AppStrings.enterPassword,
                controller: passwordTextController,
                isPassword: isPasswordObscured.value,
                prefixIcon: Icons.lock_outline,
                suffixIcon: IconButton(
                  icon: Icon(
                    isPasswordObscured.value
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: Colors.grey.shade600,
                    size: 20.sp,
                  ),
                  onPressed: () {
                    isPasswordObscured.value = !isPasswordObscured.value;
                  },
                ),
              ),
            ),
          ],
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
          Obx(
            () => controller.isDeletingAccount.value
                ? Container(
                    height: 36.h,
                    width: 36.w,
                    padding: EdgeInsets.all(5.w),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.redAccent),
                    ),
                  )
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    onPressed: () {
                      final password = passwordTextController.text;
                      controller.deleteAccount(password);
                    },
                    child: const ReusableText(
                      text: AppStrings.deleteAccount,
                      fontSize: 14,
                      textColor: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.profile,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () => Get.back(),
        ),
        ReusableMain(
          children: [
            SizedBox(height: 15.h),

            // Profile Avatar Icon
            CircleAvatar(
              radius: 40.r,
              backgroundColor: AppColors.primaryElement,
              child: Icon(
                Icons.person,
                size: 45.sp,
                color: Colors.white,
              ),
            ),

            SizedBox(height: 15.h),

            const ReusableText(
              text: AppStrings.profile,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 15.h),

            // Account details (name, email, profile values)
            const ProfileDetailsSection(),

            SizedBox(height: 10.h),

            // Edit Profile Option (once the details have loaded)
            Obx(() {
              final profile = Get.find<ProfileController>();
              final account = profile.account.value;
              if (account == null) return const SizedBox.shrink();
              return Container(
                margin: EdgeInsets.only(bottom: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.primarySecondaryBackground,
                  borderRadius: BorderRadius.circular(15.w),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primaryElement,
                  ),
                  title: const ReusableText(
                    text: AppStrings.editProfile,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios,
                    size: 16.sp,
                    color: Colors.grey.shade400,
                  ),
                  onTap: () async {
                    final updated = await Get.toNamed(Routes.EDIT_PROFILE,
                        arguments: account);
                    if (updated is UserAccount) profile.replaceAccount(updated);
                  },
                ),
              );
            }),

            // Change Password Option
            Container(
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: AppColors.primarySecondaryBackground,
                borderRadius: BorderRadius.circular(15.w),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.lock_reset,
                  color: AppColors.primaryElement,
                ),
                title: const ReusableText(
                  text: AppStrings.changePassword,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16.sp,
                  color: Colors.grey.shade400,
                ),
                onTap: () {
                  Get.toNamed(Routes.CHANGE_PASSWORD);
                },
              ),
            ),

            // Logout Option
            Container(
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: AppColors.primarySecondaryBackground,
                borderRadius: BorderRadius.circular(15.w),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: Colors.redAccent,
                ),
                title: const ReusableText(
                  text: "Logout",
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  textColor: Colors.redAccent,
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16.sp,
                  color: Colors.grey.shade400,
                ),
                onTap: () {
                  _showLogoutConfirmationDialog(context);
                },
              ),
            ),

            // Delete Account Option
            Container(
              decoration: BoxDecoration(
                color: AppColors.primarySecondaryBackground,
                borderRadius: BorderRadius.circular(15.w),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.delete_forever,
                  color: Colors.redAccent,
                ),
                title: const ReusableText(
                  text: AppStrings.deleteAccount,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  textColor: Colors.redAccent,
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 16.sp,
                  color: Colors.grey.shade400,
                ),
                onTap: () {
                  _showDeleteAccountDialog(context);
                },
              ),
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ],
    );
  }
}
