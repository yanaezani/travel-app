import 'package:flutter/material.dart';

import '../core/app_export.dart';

/**
 * CustomEditText - A reusable text input field component with consistent styling
 * 
 * This component provides a styled text input field with customizable placeholder text,
 * validation support, and responsive design. It maintains consistent visual appearance
 * across the application with proper focus states and error handling.
 * 
 * @param controller - TextEditingController for managing input text
 * @param hintText - Placeholder text displayed when field is empty
 * @param validator - Optional validation function for form validation
 * @param textInputType - Keyboard type for the input field
 * @param isEnabled - Whether the input field is enabled or disabled
 * @param maxLines - Maximum number of lines for the input field
 * @param obscureText - Whether to obscure the text (for passwords)
 * @param onChanged - Callback function triggered when text changes
 * @param onTap - Callback function triggered when field is tapped
 */
class CustomEditText extends StatelessWidget {
  const CustomEditText({
    Key? key,
    this.controller,
    this.hintText,
    this.validator,
    this.textInputType,
    this.isEnabled,
    this.maxLines,
    this.obscureText,
    this.onChanged,
    this.onTap,
  }) : super(key: key);

  /// Controller for managing the text input
  final TextEditingController? controller;

  /// Placeholder text shown when field is empty
  final String? hintText;

  /// Validation function for form validation
  final String? Function(String?)? validator;

  /// Keyboard type for the input field
  final TextInputType? textInputType;

  /// Whether the input field is enabled
  final bool? isEnabled;

  /// Maximum number of lines for the input field
  final int? maxLines;

  /// Whether to obscure the text (for passwords)
  final bool? obscureText;

  /// Callback function when text changes
  final Function(String)? onChanged;

  /// Callback function when field is tapped
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 328.h,
      height: 50.h,
      child: TextFormField(
        controller: controller,
        keyboardType: textInputType ?? TextInputType.text,
        enabled: isEnabled ?? true,
        maxLines: maxLines ?? 1,
        obscureText: obscureText ?? false,
        onChanged: onChanged,
        onTap: onTap,
        validator: validator,
        style: TextStyleHelper.instance.title16MediumInter.copyWith(
          color: appTheme.colorFF0000,
        ),
        decoration: InputDecoration(
          hintText: hintText ?? "Name",
          hintStyle: TextStyleHelper.instance.title16MediumInter.copyWith(
            color: appTheme.colorFFBDBD,
          ),
          filled: true,
          fillColor: appTheme.colorFFF6F6,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.h,
            vertical: 13.h,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.h),
            borderSide: BorderSide(color: appTheme.colorFFE7E7, width: 1.h),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.h),
            borderSide: BorderSide(color: appTheme.colorFFE7E7, width: 1.h),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.h),
            borderSide: BorderSide(color: appTheme.colorFF0F4C, width: 1.h),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.h),
            borderSide: BorderSide(color: appTheme.redCustom, width: 1.h),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.h),
            borderSide: BorderSide(color: appTheme.redCustom, width: 1.h),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.h),
            borderSide: BorderSide(color: appTheme.colorFFE7E7, width: 1.h),
          ),
        ),
      ),
    );
  }
}
