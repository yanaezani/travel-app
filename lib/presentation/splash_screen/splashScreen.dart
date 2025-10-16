import 'package:flutter/material.dart';
import 'package:mobile_travel_app/presentation/api_domain_screen.dart';
import 'package:mobile_travel_app/presentation/registration_screen/registration_screen.dart';
import 'package:mobile_travel_app/theme/text_style_helper.dart';
import 'package:mobile_travel_app/theme/theme_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreens extends StatefulWidget {
  const SplashScreens({super.key});

  @override
  State<SplashScreens> createState() => _SplashScreensState();
}

class _SplashScreensState extends State<SplashScreens> {
  PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Widget> splashPages = [
    SplashPage(image: 'assets/images/splash1.png', title: 'Plan your', subtitle: 'Luxurious\nVacation'),
    SplashPage(image: 'assets/images/splash2.png', title: 'Find your', subtitle: 'Perfect Destination'),
    SplashPage(image: 'assets/images/splash3.png', title: 'Enjoy your', subtitle: 'Holiday Moments'),
  ];


  @override
  void initState() {
    super.initState();
    ApiDomainScreen();
  }
/// 🔍 Check if API domain is saved
  Future<void> _checkApiDomain() async {
    final prefs = await SharedPreferences.getInstance();
    final apiDomain = prefs.getString('apiDomain');

    if (apiDomain == null || apiDomain.isEmpty) {
      // If no domain found, go to ApiDomainScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ApiDomainScreen()),
      );
    }
  }
  
  void _nextPage() {
    if (_currentPage < splashPages.length - 1) {
      _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      // ✅ Navigate to SignUpPage
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => RegistrationScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: splashPages.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) => splashPages[index],
          ),
          Positioned(
            bottom: 30,
            left: 16,
            right: 16,
            child: GestureDetector(
              onTap: _nextPage,
              child: Container(
                width: 328,
                height: 51,
                decoration: BoxDecoration(
                  color: appTheme.colorFF0F4C,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Center(
                  child: Text(
                    _currentPage == splashPages.length - 1 ? 'Get Started' : 'Next',
                    style: TextStyleHelper.instance.title16SemiBoldInter.copyWith(
                      color: appTheme.colorFFFFFF,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
            ),
          ), 
        ],
      ),
    );
  }
}

class SplashPage extends StatelessWidget {
  final String image, title, subtitle;

  const SplashPage({
    required this.image,
    required this.title,
    required this.subtitle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(image, fit: BoxFit.cover),
        ),
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.center,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 100,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 18, color: Colors.white)),
              Text(subtitle, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}
