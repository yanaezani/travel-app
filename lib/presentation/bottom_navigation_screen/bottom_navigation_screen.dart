import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_travel_app/presentation/homepage/discoverPage.dart';
import 'package:mobile_travel_app/presentation/homepage/favourite_screen/favourite_page.dart';
import 'package:mobile_travel_app/presentation/homepage/homepage.dart';
import 'package:mobile_travel_app/presentation/homepage/profilePage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class BottomNavBar extends StatefulWidget {
  final Map<String, dynamic> userProfile;
  const BottomNavBar({Key? key, required this.userProfile}) : super(key: key);

  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _currentIndex = 0;
  late List<Widget> _pages;
  late Map<String, dynamic> _userProfile;
  late String username; late String style; late String interest;late String budgetType;

  @override
  void initState() {
    super.initState();
    _userProfile = Map.from(widget.userProfile);
    _pages = [
      HomePageScreen(userProfile: _userProfile),
      FavouritePage(userProfile: _userProfile),
      DiscoverPage(userProfile: _userProfile),
      ProfilePageScreen(userProfile: _userProfile),
    ];
  }

  Future<String> _getBaseUrl() async {
  final prefs = await SharedPreferences.getInstance();
  final domain = prefs.getString('apiDomain') ?? '';
  return domain.isNotEmpty ? domain : 'http://167.172.73.168:8081';
}

Future<void> _fetchLatestProfile() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');


final baseUrl = await _getBaseUrl();  // get dynamic base URL


  final response = await http.get(
    // Uri.parse('http://167.172.73.168:8081/api/account/fetch'),
    Uri.parse('$baseUrl/api/account/fetch'),
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'active=false; token=$token',
    },
  );

  if (response.statusCode == 200) {
    final responseData = jsonDecode(response.body);
    setState(() {
      _userProfile = responseData['data'];
      username = _userProfile['username'] ?? '';
      interest = _userProfile['interests'] ?? '';
      style = _userProfile['style'] ?? '';
      budgetType = _userProfile['budgetType'] ?? 'Budget';
    });
  } else {
    print("❌ Failed to fetch profile: ${response.statusCode}");
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: (index) async {
          if (index == 0) {
            await _fetchLatestProfile(); // refresh only when tapping Home
          }
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favourite'),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}
