import 'package:flutter/material.dart';
import 'package:mobile_travel_app/core/app_export.dart';
import 'package:mobile_travel_app/presentation/bottom_navigation_screen/bottom_navigation_screen.dart';
import 'package:mobile_travel_app/presentation/registration_screen/registration_screen.dart';
import 'package:mobile_travel_app/widgets/custom_edit_text.dart';
import 'package:mobile_travel_app/widgets/custom_password_field.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class LoginScreen extends StatefulWidget{
  LoginScreen({Key? key}) : super(key: key);
    @override
    State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  TextEditingController nameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  // Future<String?> login(String username, String password) async {
  //   final prefs = await SharedPreferences.getInstance();
  //   final savedDomain = prefs.getString('apiDomain');

  //   print("🟦 Entered API Domain login: $savedDomain");
  //   final profile = await fetchUserProfile();
  //   Navigator.pushReplacement(
  //             context,
  //             MaterialPageRoute(builder: (context) => BottomNavBar(userProfile: profile!)),
  //           );
  //   if (savedDomain == null || savedDomain.isEmpty) {
  //       AwesomeDialog(
  //         context: context,
  //         dialogType: DialogType.error,
  //         animType: AnimType.rightSlide,
  //         title: 'Error',
  //         desc: 'No API domain found. Please set it first.',
  //         btnOkOnPress: () {},
  //       ).show();
  //       return null;
  //     }

  //   // final url = Uri.parse('http://167.172.73.168:8081/api/account/authenticate');
  //     final url = Uri.parse('$savedDomain/api/account/authenticate');

  //     final body = jsonEncode({
  //       "data": {
  //         "username": username,
  //         "password": password,
  //       }
  //     });

  //    final response = await http.post(
  //     url,
  //     headers: {'Content-Type': 'application/json'},
  //     body: body,
  //     );

  //     final data = jsonDecode(response.body);

  //     print("🔐 Full login response: ${response.body}");

  //     final result = data['data']['result'];

  //     if (result != null && result.toString().startsWith('eyJ')) {
  //       final token = result;
  //        //Save the token
  //       final prefs = await SharedPreferences.getInstance();

  //       await prefs.setString('authToken', token);
  //       print("✅ Token saved: $token");

  //       // 👇 Fetch profile here
  //     final profile = await fetchUserProfile();

  //       AwesomeDialog(
  //         context: context,
  //         dialogType: DialogType.success,
  //         animType: AnimType.rightSlide,
  //         title: 'Success',
  //         desc: 'Login successful!',
  //         btnOkOnPress: () {
  //           Navigator.pushReplacement(
  //             context,
  //             MaterialPageRoute(builder: (context) => BottomNavBar(userProfile: profile!)),
  //           );
  //         },
  //       ).show();
  //       return token;

  //     } else {
  //       print("❌ Login failed: ${response.statusCode}");
  //       AwesomeDialog(
  //         context: context,
  //         dialogType: DialogType.error,
  //         animType: AnimType.rightSlide,
  //         title: 'Login Failed',
  //         desc: 'Login failed. Please try again.',
  //         btnOkOnPress: () {}, // No navigation, just closes dialog
  //       ).show();
  //       return null;
  //     }
  // }

Future<String?> login(String username, String password) async {
  final prefs = await SharedPreferences.getInstance();
  final savedDomain = prefs.getString('apiDomain');

  print("🟦 Entered API Domain login: $savedDomain");

  if (savedDomain == null || savedDomain.isEmpty) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      title: 'Error',
      desc: 'No API domain found. Please set it first.',
      btnOkOnPress: () {},
    ).show();
    return null;
  }

  final url = Uri.parse('$savedDomain/api/account/authenticate');

  final body = jsonEncode({
    "data": {
      "username": username,
      "password": password,
    }
  });

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: body,
  );

  print("🔐 Full login response: ${response.body}");

  final data = jsonDecode(response.body);
  final result = data['data']['result'];

  if (result != null && result.toString().startsWith('eyJ')) {
    
    // Save token
    final token = result;
    await prefs.setString('authToken', token);

    // Fetch user profile AFTER token is saved
    final profile = await fetchUserProfile();

    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.rightSlide,
      title: 'Success',
      desc: 'Login successful!',
      btnOkOnPress: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BottomNavBar(userProfile: profile!),
          ),
        );
      },
    ).show();

    return token;

  } else {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      title: 'Login Failed',
      desc: 'Invalid username or password.',
      btnOkOnPress: () {},
    ).show();
    return null;
  }
}

  Future<Map<String, dynamic>?> fetchUserProfile() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');

  final savedDomain = prefs.getString('apiDomain');

  if (savedDomain == null || savedDomain.isEmpty) {
    print("❌ No API domain found in SharedPreferences.");
    return null;
  }

  // final response = await http.get(
  //   Uri.parse('http://167.172.73.168:8081/api/account/fetch'),
  //   headers: {
  //     'Content-Type': 'application/json',
  //     'Cookie': 'token=$token',
  //   },
  // );

  // print("📦 Response status: ${response.statusCode}");

  // if (response.statusCode == 200) {
  //   final decoded = jsonDecode(response.body);
  //   return decoded['data'];
  // } else {
  //   print("❌ Failed to fetch profile: ${response.body}");
  //   return null;
  // }

    try {
      final response = await http.get(
        Uri.parse('$savedDomain/api/account/fetch'),
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'token=$token',
        },
      );

      print("📦 Response status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return decoded['data'];
      } else {
        print("❌ Failed to fetch profile: ${response.body}");
        return null;
      }
    } catch (e) {
      print("⚠️ Error fetching profile: $e");
      return null;
    }
}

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
                        width: 18.h,
                        height: 18.h,
                        // child: CustomImageView(
                        //   imagePath: ImageConstant.imgIconX,
                        //   height: 18.h,
                        //   width: 18.h,
                        //   fit: BoxFit.cover,
                        // ),
                      ),
                    ),
                    Text(
                      'Sign In',
                      style: TextStyleHelper.instance.headline30SemiBoldInter
                          .copyWith(height: 1.23),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => RegistrationScreen()),
                );
                      },
                      child: Text(
                        'Register',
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
                   _buildSignInForm(),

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

  Widget _buildSignInForm() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start, // optional, for alignment
    children: [
      // Name Input
      CustomEditText(
        controller: nameController, // use correct controller
        hintText: 'Username',
        textInputType: TextInputType.name,
      ),

      // Password Input
      CustomPasswordField(
        controller: passwordController,
        placeholder: 'Password',
      ),
      SizedBox(height: 16.h),
      GestureDetector(
          onTap: () async {
            // Navigate to Home Page
             try {
              await login(
                nameController.text.trim(),
                passwordController.text.trim(),
              );
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Registration failed, please try again')),
              );
            }
          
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
                'Sign In',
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

}

