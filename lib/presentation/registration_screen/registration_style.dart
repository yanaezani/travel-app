import 'package:flutter/material.dart';
import 'package:mobile_travel_app/theme/text_style_helper.dart';
import 'package:http/http.dart' as http;
import 'package:awesome_dialog/awesome_dialog.dart'; 
import 'dart:convert';
import 'package:mobile_travel_app/presentation/login_screen/login_screen.dart';

class StyleSelectionPage extends StatefulWidget {
  final String name;
  final String password;
  final List<String> selectedInterests;

  StyleSelectionPage({
    Key? key,
    required this.name,
    required this.password,
    required this.selectedInterests,
  }) : super(key: key);

  @override
  _StyleSelectionPageState createState() => _StyleSelectionPageState();
}

class _StyleSelectionPageState extends State<StyleSelectionPage> {
String selectedBudget = '';
   final List<String> budgetOptions = [
      'Budget',     
      'Mid-range',  
      'Luxury',     
    ];

  final Map<String, List<String>> styleOptions = {
    "Nature - Preferred Types": [
      "Mountains & Hills",
      "Beaches & Islands",
      "Forests & Parks",
      "Waterfalls & Rivers"
    ],
    "Nature - Activity Style": [
      "Nature Walks / Light Hiking",
      "Camping / Eco-Stays",
      "Wildlife Watching",
      "Scenic Photography"
    ],
    "Nature - Vibe ": [
      "Quiet & Remote",
      "Adventurous",
      "Relaxing Picnic Spots"
    ],
    "Historical - Preferred Sites ": [
      "Ancient Temples / Ruins",
      "Forts & Palaces",
      "Religious Heritage Sites",
      "Museums & Galleries"
    ],
    "Historical - Tour Type": [
      "Local Guided Tour",
      "DIY Exploration"
    ],
    "Historical - Cultural Add-ons ": [
      "Traditional Food",
      "Cultural Performances",
      "Heritage Crafts / Souvenirs"
    ],
    "Leisure - Preferred Spot ": [
      "Hangout",
      "Nature",
      "River / Sunset Cruise",
      "Shopping"
    ],
    "Leisure - Pace of Travel": [
      "Slow & Relaxed",
      "Balanced",
      "Planned but Flexible"
    ],
    "Leisure - Food & Drink": [
      "Fine Dining",
      "Eatery/Cafe/Bar",
      "High Tea"
    ],
    "Urban - What You Love in Cities": [
      "Shopping Streets",
      "Street Art",
      "Food Markets",
      "City Views"
    ],
    "Urban - Night Activity Style": [
      "Live Music",
      "Night Markets",
      "Night Photography",
      "Prefer Early Nights"
    ],
    "Urban - Urban Experiences": [
      "Local Walks",
      "AR Tours",
      "Cooking Class"
    ],
  };

  final Set<String> selectedStyles = {};

  void toggleStyle(String style) {
    setState(() {
      if (selectedStyles.contains(style)) {
        selectedStyles.remove(style);
      } else {
        selectedStyles.add(style);
      }
    });
  }

  Future<void> submitRegistration(
    {
      required String name,
      required String password,
      required List<String> interest,
      required String budget,
    }
  ) async {
    
    final styleString = selectedStyles.join(', ');
    final interestString = widget.selectedInterests.join(', ');

    final url = Uri.parse('http://167.172.73.168:8081/api/account/sign-up');

    final body = jsonEncode({
      "data": {
        "username": widget.name,
        "password": widget.password,
        "role": "USER",
        "status": "active",
        "interests": interestString,
        "style": styleString,
        "lastLogin": DateTime.now().toUtc().toIso8601String(),
        "profilePicture": "default.jpg",
        "budgetType": selectedBudget,
        "budgetAmount": 0
      }
    });

    print('📤 Sending data to server:\nURL: $url\n📩 Request body: $body');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.rightSlide,
        title: 'Success',
        desc: 'Registration successful!',
        btnOkOnPress: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
        },
      ).show();
    } else {
      print("❌ Registration failed: ${response.statusCode}");
      print("Body: ${response.body}");
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: 'Registration Failed',
        desc: 'Please try again later.',
        btnOkOnPress: () {},
      ).show();
    }
  }

  // Sample image mapper
  String getImageForStyle(String style) {
    final safe = style.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return 'assets/images/${safe}.jpg';
  }

  @override
  Widget build(BuildContext context) {
    final filteredStyleKeys = styleOptions.keys.where((k) {
      return widget.selectedInterests.any(
        (interest) => k.toLowerCase().contains(interest.toLowerCase()),
      );
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Choose Your Style"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...filteredStyleKeys.map((section) {
            final items = styleOptions[section]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 3 / 4,
                  ),
                  itemBuilder: (context, index) {
                    final style = items[index];
                    final selected = selectedStyles.contains(style);
                    final imagePath = getImageForStyle(style);

                    return GestureDetector(
                      onTap: () => toggleStyle(style),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              image: DecorationImage(
                                image: AssetImage(imagePath),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          if (selected)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 6, horizontal: 8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.6),
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                              ),
                              child: Text(
                                style,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              width: double.infinity,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          }),
              Text(
                'Select your budget',
                style: TextStyleHelper.instance.title16SemiBoldInter,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedBudget.isNotEmpty ? selectedBudget : null,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
                ),
                items: budgetOptions.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedBudget = value ?? '';
                    // Remove slider logic
                  });
                },
              ),
              const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () { 
               submitRegistration(
                  name: widget.name,
                  password: widget.password,
                  interest: widget.selectedInterests,
                  budget: selectedBudget,
            );
              final String styleString = selectedStyles.join(', ');
              print("Submitted styles: $styleString");
              // You can submit or navigate forward from here
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              "Finish Registration",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
