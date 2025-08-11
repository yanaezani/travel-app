import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:mobile_travel_app/presentation/login_screen/login_screen.dart';
import 'package:mobile_travel_app/presentation/registration_screen/registration_interest.dart';
import '../../core/app_export.dart';
import '../../widgets/custom_edit_text.dart';
import '../../widgets/custom_password_field.dart';

class RegistrationScreen extends StatefulWidget {
  RegistrationScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  TextEditingController nameController = TextEditingController();

  TextEditingController emailController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool isNewsletterChecked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appTheme.colorFFFFFF,
      body: SizedBox(
        width: 360.h,
        height: 777.h,
        child: Stack(
          children: [
            // App Bar
            Positioned(
              top: 36.h,
              left: 25.h,
              child: Container(
                width: 328.h,
                height: 43.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 22.h,
                        height: 22.h,
                      ),
                    ),
                    Text(
                      'Sign Up',
                      style: TextStyleHelper.instance.headline30SemiBoldInter
                          .copyWith(height: 1.23),
                    ),
                    GestureDetector(
                      onTap: () {
                        // Handle login navigation
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => LoginScreen()),
                              );
                      },
                      child: Text(
                        'Login',
                        style: TextStyleHelper.instance.title16MediumInter
                            .copyWith(height: 1.25),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Main Content
            Positioned(
              top: 105.h,
              left: 16.h,
              right: 16.h,
              bottom: 42.h,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sign Up Form
                    _buildSignUpForm(),

                    // Forgot Password Link
                    SizedBox(height: 15.h),
                    // Center(
                    //   child: GestureDetector(
                    //     onTap: () {
                    //       // Handle forgot password
                    //     },
                    //     child: Text(
                    //       'Forgot your password?',
                    //       style: TextStyleHelper.instance.title16SemiBoldInter
                    //           .copyWith(height: 1.25),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignUpForm() {
    return Column(
      children: [
        // Name Input
        CustomEditText(
          controller: nameController,
          hintText: 'Username',
          textInputType: TextInputType.name,
        ),

        // // Email Input
        // CustomEditText(
        //   controller: emailController,
        //   hintText: 'Email',
        //   textInputType: TextInputType.emailAddress,
        // ),

        // Password Input
        CustomPasswordField(
          controller: passwordController,
          placeholder: 'Password',
        ), 
        // Confirm Password Input
        CustomPasswordField(
          controller: confirmPasswordController,
          placeholder: 'Confirm Password',
        ), 
        // Newsletter Checkbox
        // Row(
        //   crossAxisAlignment: CrossAxisAlignment.start,
        //   children: [
        //     Container(
        //       width: 16.h,
        //       height: 16.h,
        //       child: Checkbox(
        //         value: isNewsletterChecked,
        //         onChanged: (value) {
        //           // Handle checkbox change
        //         },
        //         activeColor: appTheme.colorFF0F4C,
        //         side: BorderSide(color: appTheme.colorFFE7E7, width: 1.h),
        //         shape: RoundedRectangleBorder(
        //           borderRadius: BorderRadius.circular(4.h),
        //         ),
        //       ),
        //     ),
        //     SizedBox(width: 8.h),
        //     Expanded(
        //       child: Text(
        //         'I would like to receive your newsletter and other promotional information.',
        //         style: TextStyleHelper.instance.body14RegularInter.copyWith(
        //           height: 1.14,
        //         ),
        //       ),
        //     ),
        //   ],
        // ),
        SizedBox(height: 16.h),
        // Sign Up Button
        GestureDetector(
          onTap: () {
            _handleSignUp();
          },
          child: Container(
            width: 328.h,
            height: 51.h,
            decoration: BoxDecoration(
              color: appTheme.colorFF0F4C,
              borderRadius: BorderRadius.circular(25.h),
            ),
            child: Center(
              child: Text(
                'Sign Up',
                style: TextStyleHelper.instance.title16SemiBoldInter.copyWith(
                  color: appTheme.colorFFFFFF,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleSignUp() {
  String name = nameController.text.trim();
  String password = passwordController.text.trim();
  String confirmPassword = confirmPasswordController.text.trim();

  // Username validations
  if (name.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
    _showErrorDialog("All fields are required.");
    return;
  } 
  if (name.length < 6) {
    _showErrorDialog("Username must be at least 6 characters.");
    return;
  }
  if (name.contains(' ')) {
    _showErrorDialog("Username must not contain spaces.");
    return;
  }
  if (password.length < 6) {
    _showErrorDialog("Password must be at least 6 characters.");
    return;
  }
  if (password != confirmPassword) {
    _showErrorDialog("Passwords do not match.");
    return;
  }
  // Handle successful registration
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => RegistrationInterest(
        name: name,
        password: password,
      ),
    ),
  );
}

  void _showErrorDialog(String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.bottomSlide,
      title: 'Error',
      desc: message,
      btnOkOnPress: () {},
    ).show();
  }

 }
