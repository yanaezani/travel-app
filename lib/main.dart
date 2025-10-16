import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_travel_app/presentation/splash_screen/splashScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/app_export.dart';
import 'package:mobile_travel_app/presentation/api_domain_screen.dart';


var globalMessengerKey = GlobalKey<ScaffoldMessengerState>();
void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  
  // Load SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final String? domain = prefs.getString('apiDomain');
  print("DEBUG >> saved domain: $domain");
  // runApp(MyApp());
  runApp(MyApp(initialScreen: domain == null ? ApiDomainScreen() : SplashScreens()));
}

class MyApp extends StatelessWidget {
  final Widget initialScreen;
  const MyApp({Key? key, required this.initialScreen}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp(
          title: 'yanaezani_s_application',
          debugShowCheckedModeBanner: false,
          //initialRoute: AppRoutes.homepage,
          // home: SplashScreens(),
          home: initialScreen,
          routes: AppRoutes.routes,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(1.0)),
              child: child!,
            );
          },
        );
      },
    );
  }
}
