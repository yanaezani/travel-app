import 'package:flutter/material.dart';

import '../core/app_export.dart';

class CustomDropdownFormField<T> extends StatelessWidget {

  const CustomDropdownFormField({
    Key? key,
    required this.items,
    this.onChanged,
    this.value,
    this.hintText,
    this.validator,
    this.isEnabled = true,
  }) : super(key: key);

  final List<DropdownMenuItem<T>> items;
  final T? value;
  final String? hintText;
  final bool isEnabled;
  final void Function(T?)? onChanged;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 328.h,
      height: 50.h,
      child: DropdownButtonFormField<T>(
        value: value,
        items: items,
        onChanged: isEnabled ? onChanged : null,
        validator: validator,
        icon: Icon(Icons.keyboard_arrow_down),
        style: TextStyleHelper.instance.title16MediumInter.copyWith(
          color: appTheme.colorFF0000,
        ),
        decoration: InputDecoration(
          hintText: hintText ?? "Please select",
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

// List<String> interestsFromApi = []; // Fetched from API
// String? selectedInterest;

// Future<void> loadInterests() async {
//   final response = await http.get(Uri.parse("https://api.example.com/interests"));
//   if (response.statusCode == 200) {
//     final data = jsonDecode(response.body);
//     setState(() {
//       interestsFromApi = List<String>.from(data); // Ensure it is a list of string
//     });
//   }
// }