import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/values/strings.dart';
import '../../../../data/widgets/reusable_text.dart';
import '../../../../data/widgets/reusable_text_field.dart';
import '../../controllers/profile_form_state.dart';
import '../../domain/entities/gender.dart';
import 'date_of_birth_field.dart';
import 'field_error_text.dart';
import 'gender_option_card.dart';

/// Date of birth, gender, height and weight, each with its error message.
/// Used by Onboarding and Edit profile. Every field can be left empty.
class ProfileFormFields extends StatelessWidget {
  const ProfileFormFields({super.key, required this.form});

  final ProfileFormState form;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final errors = form.fieldErrors;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Label(AppStrings.dateOfBirth),
          DateOfBirthField(
            value: form.dateOfBirth.value,
            onChanged: form.pickDateOfBirth,
          ),
          FieldErrorText(errors[ProfileField.dateOfBirth]),
          const _Label(AppStrings.gender),
          SizedBox(height: 8.h),
          for (final gender in Gender.values)
            GenderOptionCard(
              gender: gender,
              selected: form.gender.value == gender,
              onTap: () => form.toggleGender(gender),
            ),
          FieldErrorText(errors[ProfileField.gender]),
          const _Label(AppStrings.heightCm),
          ReusableTextField(
            hintText: AppStrings.heightHint,
            controller: form.heightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            prefixIcon: Icons.height,
            suffixIcon: const _Unit(AppStrings.cm),
            onChanged: (_) => errors.remove(ProfileField.heightCm),
          ),
          FieldErrorText(errors[ProfileField.heightCm]),
          const _Label(AppStrings.weightKg),
          ReusableTextField(
            hintText: AppStrings.weightHint,
            controller: form.weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            prefixIcon: Icons.monitor_weight_outlined,
            suffixIcon: const _Unit(AppStrings.kg),
            onChanged: (_) => errors.remove(ProfileField.weightKg),
          ),
          FieldErrorText(errors[ProfileField.weightKg]),
        ],
      );
    });
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 5.w, top: 6.h),
      child: ReusableText(
        text: text,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        textColor: AppColors.primarySecondaryElementText,
      ),
    );
  }
}

class _Unit extends StatelessWidget {
  const _Unit(this.unit);

  final String unit;

  @override
  Widget build(BuildContext context) {
    return Center(
      widthFactor: 1,
      child: ReusableText(
        text: unit,
        fontSize: 13,
        textColor: AppColors.primaryThirdElementText,
      ),
    );
  }
}
