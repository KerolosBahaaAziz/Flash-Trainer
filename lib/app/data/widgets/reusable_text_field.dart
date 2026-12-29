import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReusableTextField extends StatelessWidget {
  final String hintText;
  final double width;
  final bool withImage;
  final String? imageName;
  final bool isPassword;
  final TextInputType keyboardType;
  final Function(String)? onChanged;
  final TextEditingController? controller;
  final Widget? suffixIcon;
  final IconData? prefixIcon;

  /// Fixed text shown before the input, e.g. a country code.
  final String? prefixText;

  const ReusableTextField({
    super.key,
    required this.hintText,
    this.width = 320,
    this.withImage = false,
    this.imageName,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.onChanged,
    this.controller,
    this.suffixIcon,
    this.prefixIcon,
    this.prefixText,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasLeadingWidget = withImage || prefixIcon != null;

    return Container(
      margin: EdgeInsets.only(top: 8.h, bottom: 12.h),
      width: width.w,
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(15.w)),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (withImage && imageName != null)
            Container(
              width: 16.w,
              height: 16.h,
              margin: EdgeInsets.only(left: 15.w),
              child: Image(image: AssetImage(imageName!)),
            )
          else if (prefixIcon != null)
            Container(
              margin: EdgeInsets.only(left: 15.w),
              child: Icon(prefixIcon, color: Colors.grey.shade600, size: 20.sp),
            ),
          if (prefixText != null)
            Container(
              margin: EdgeInsets.only(left: 10.w),
              padding: EdgeInsets.only(right: 10.w),
              decoration: BoxDecoration(
                border: Border(right: BorderSide(color: Colors.grey.shade400)),
              ),
              child: Text(
                prefixText!,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(
                  left: hasLeadingWidget ? 10.w : 15.w, right: 10.w),
              child: TextField(
                controller: controller,
                autocorrect: false,
                obscureText: isPassword,
                keyboardType: keyboardType,
                onChanged: onChanged,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 14.sp,
                  ),
                  suffixIcon: suffixIcon,
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
