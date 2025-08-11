import 'package:flutter/material.dart';
import 'package:mobile_travel_app/presentation/homepage/homepage.dart';
import '../presentation/registration_screen/registration_screen.dart';
import '../presentation/app_navigation_screen/app_navigation_screen.dart';

class AppRoutes {
  static const String registrationScreen = '/registration_screen';
  static const String appNavigationScreen = '/app_navigation_screen';
  static const String initialRoute = '/initialRoute';
  static const String homepage = '/homepage';

  static Map<String, WidgetBuilder> get routes => {
        registrationScreen: (context) => RegistrationScreen(),
        appNavigationScreen: (context) => AppNavigationScreen(),
        initialRoute: (context) => HomePageScreen(userProfile: {},),
        // homepage: (context) => BottomNavBar(),
      };
}
