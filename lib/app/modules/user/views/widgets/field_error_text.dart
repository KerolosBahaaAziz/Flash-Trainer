import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/values/colors.dart';
import '../../../../data/widgets/reusable_text.dart';

/// A red message under a field; nothing when [message] is `null`.
class FieldErrorText extends StatelessWidget {
  const FieldErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(left: 5.w, bottom: 10.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ReusableText(
          text: message!,
          fontSize: 12,
          textColor: AppColors.errorColor,
        ),
      ),
    );
  }
}
