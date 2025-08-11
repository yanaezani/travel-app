import 'package:flutter/material.dart';

import '../core/app_export.dart';

/**
 * CustomPasswordField - A reusable password input field with show/hide toggle functionality
 * 
 * This widget provides a styled password input field with the following features:
 * - Password visibility toggle button
 * - Focus state handling with dynamic styling
 * - Form validation support
 * - Responsive design using SizeUtils
 * - Customizable placeholder text
 * 
 * @param controller - TextEditingController for managing the input text
 * @param placeholder - Placeholder text shown when field is empty
 * @param onChanged - Callback function triggered when text changes
 * @param validator - Form validation function
 * @param enabled - Whether the field is enabled for input
 * @param focusNode - FocusNode for managing focus state
 */
class CustomPasswordField extends StatefulWidget {
  final TextEditingController? controller;
  final String? placeholder;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool? enabled;
  final FocusNode? focusNode;

  const CustomPasswordField({
    Key? key,
    this.controller,
    this.placeholder,
    this.onChanged,
    this.validator,
    this.enabled,
    this.focusNode,
  }) : super(key: key);

  @override
  State<CustomPasswordField> createState() => _CustomPasswordFieldState();
}

class _CustomPasswordFieldState extends State<CustomPasswordField> {
  bool _isPasswordVisible = false;
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordVisible = !_isPasswordVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 16.h),
      child: Stack(
        children: [
          TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: !_isPasswordVisible,
            enabled: widget.enabled ?? true,
            onChanged: widget.onChanged,
            validator: widget.validator,
            style: TextStyleHelper.instance.title16MediumInter.copyWith(
              color: appTheme.colorFF0000,
            ),
            decoration: InputDecoration(
              hintText: widget.placeholder ?? 'Password',
              hintStyle: TextStyleHelper.instance.title16MediumInter.copyWith(
                color: appTheme.colorFFBDBD,
              ),
              filled: true,
              fillColor:
                  _isFocused ? appTheme.whiteCustom : appTheme.colorFFF6F6,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.h),
                borderSide: BorderSide(
                  color:
                      _isFocused ? appTheme.colorFF0F4C : appTheme.colorFFE7E7,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.h),
                borderSide: BorderSide(color: appTheme.colorFFE7E7, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.h),
                borderSide: BorderSide(color: appTheme.colorFF0F4C, width: 1),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.h),
                borderSide: BorderSide(color: appTheme.redCustom, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.h),
                borderSide: BorderSide(color: appTheme.redCustom, width: 1),
              ),
              contentPadding: EdgeInsets.fromLTRB(16.h, 13.h, 75.h, 13.h),
            ),
          ),
          Positioned(
            right: 16.h,
            top: 13.h,
            child: TextButton(
              onPressed: _togglePasswordVisibility,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                _isPasswordVisible ? 'Hide' : 'Show',
                style: TextStyleHelper.instance.title16MediumInter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
