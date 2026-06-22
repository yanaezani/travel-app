// import 'package:flutter/material.dart';
// import 'package:mobile_travel_app/presentation/splash_screen/splashScreen.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class ApiDomainScreen extends StatefulWidget {
//   const ApiDomainScreen({Key? key}) : super(key: key);

//   @override
//   _ApiDomainScreenState createState() => _ApiDomainScreenState();
// }

// class _ApiDomainScreenState extends State<ApiDomainScreen> {
//   final TextEditingController _controller = TextEditingController();

//   Future<void> _saveDomain() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('apiDomain', _controller.text.trim());

//     // Navigate to onboarding after saving
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (_) => const SplashScreens()),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text("Enter API Domain", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//               SizedBox(height: 16),
//               TextField(
//                 controller: _controller,
//                 decoration: InputDecoration(
//                   hintText: "e.g. http://192.168.1.100:8000",
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//               SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: _saveDomain,
//                 child: Text("Continue"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:mobile_travel_app/presentation/splash_screen/splashScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiDomainScreen extends StatefulWidget {
  const ApiDomainScreen({Key? key}) : super(key: key);

  @override
  _ApiDomainScreenState createState() => _ApiDomainScreenState();
}

class _ApiDomainScreenState extends State<ApiDomainScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  Future<void> _saveDomain() async {
    final domain = _controller.text.trim();

     print("🟦 Entered API Domain: $domain");

    if (domain.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Please enter a valid API domain")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('apiDomain', domain);

    // Simulate loading delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() => _isLoading = false);

    // Navigate to splash screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreens()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F4C75), Color(0xFF3282B8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🌐 Illustration
                  Image.asset(
                    'assets/images/api_setup.png',
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                  // 🧭 Title & Description
                  const Text(
                    "Set Up API Domain",
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Enter your backend API base URL to continue",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 32),

                  // 🧱 Input Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _controller,
                          decoration: InputDecoration(
                            labelText: "API Domain",
                            hintText: "e.g. http://192.168.1.100:8000",
                            prefixIcon: const Icon(Icons.link_rounded),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 🔘 Continue Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _saveDomain,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F4C75),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "Continue",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Text(
                    "Example: http://10.0.2.2/travel_app",
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
