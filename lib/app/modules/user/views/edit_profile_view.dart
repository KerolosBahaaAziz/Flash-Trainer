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
import '../controllers/edit_profile_controller.dart';
import '../controllers/profile_form_state.dart';
import 'widgets/field_error_text.dart';
import 'widgets/profile_form_fields.dart';

/// Edit full name and profile values. Username, email and phone can't be
/// changed, so they aren't here.
class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // No going back while saving: the save closes this screen when it
    // finishes, and would otherwise close Profile instead.
    return Obx(
      () => PopScope(
        canPop: !controller.isSubmitting.value,
        child: _content(),
      ),
    );
  }

  Widget _content() {
    return ReusableBackground(
      children: [
        ReusableAppBar(
          title: AppStrings.editProfile,
          leftIcon: Icons.arrow_back_ios_new,
          leftOnTap: () {
            if (!controller.isSubmitting.value) Get.back();
          },
        ),
        ReusableMain(
          children: [
            SizedBox(height: 10.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.only(left: 5.w, top: 6.h),
                child: const ReusableText(
                  text: AppStrings.fullName,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  textColor: AppColors.primarySecondaryElementText,
                ),
              ),
            ),
            ReusableTextField(
              hintText: AppStrings.enterFullName,
              controller: controller.fullNameController,
              prefixIcon: Icons.person_outline,
              onChanged: controller.onFullNameChanged,
            ),
            Obx(() => FieldErrorText(
                controller.form.fieldErrors[ProfileField.fullName])),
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
                      title: AppStrings.saveChanges,
                      onTap: controller.onSave,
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
