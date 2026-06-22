import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:mobile_travel_app/presentation/login_screen/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePageScreen extends StatefulWidget{
  final Map<String, dynamic> userProfile;
  const ProfilePageScreen({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<ProfilePageScreen> createState() => _ProfilePageScreenState();
}

class _ProfilePageScreenState extends State<ProfilePageScreen>{
  // late String username; late String style; late String password; late String interest;
  String username = ''; String style = ''; String password = ''; String interest = ''; 

  File? _pickedImage;

  
  String profileImageUrl = 'http://167.172.73.168:8081/api/logo/fetch'; // default fetch URL
  final ImagePicker _picker = ImagePicker();
  late Map<String, dynamic> userProfile;
  double budget = 0;
  String budgetType = ''; // default
  // in your _ProfilePageScreenState class

  String? _selectedStyleCategory;  // e.g. "Preferred Types", "Activity Style", ...
  List<String> _styleDropdownOptions = [];
  String? _selectedStyleValue;


  void _onInterestChanged(String newInterest) {
    _updateAvailableStyles(newInterest);
    _selectedStyleCategory = null; // reset selection
    _styleDropdownOptions = [];
    setState(() {});
  }
   void _onStyleCategorySelected(String? category) {
  if (category != null && _availableStyleCategories.containsKey(category)) {
    _styleDropdownOptions = _availableStyleCategories[category]!;
    _selectedStyleCategory = category;

    // Reset _selectedStyleValue if using single selection
    _selectedStyleValue = null;

    // Optionally, if you want to load previously saved styles from _selectedStyleValues,
    // you can do this here:
    final selectedSet = _selectedStyleValues[category];
    if (selectedSet == null || selectedSet.isEmpty) {
      // No styles selected yet
      _selectedStyleValue = null;
    } else if (selectedSet.length == 1) {
      // If exactly one style selected, preselect it
      _selectedStyleValue = selectedSet.first;
    } else {
      // For multiple selected, handle accordingly (e.g. multi-select chips)
      // This depends on your UI.
    }
  } else {
    _styleDropdownOptions = [];
    _selectedStyleCategory = null;
    _selectedStyleValue = null;
  }
  setState(() {});
}



void _onStyleSelected(String? selectedStyle) {
  if (selectedStyle == null) return;

  _selectedStyleValue = selectedStyle;

  if (_selectedStyleCategory != null) {
    _selectedStyleValues.putIfAbsent(_selectedStyleCategory!, () => <String>{});
    _selectedStyleValues[_selectedStyleCategory!]!.add(selectedStyle);

    final combinedStyle = _selectedStyleValues.values
        .expand((set) => set)
        .toSet()
        .join(', ');

    updateProfileToBackend({'style': combinedStyle});
  }
  setState(() {});
}

Future<String?> signout() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final jsessionid = prefs.getString('jsessionid');

  final savedDomain = prefs.getString('apiDomain');
final uploadUrl = Uri.parse('$savedDomain/api/logo/upload');


  final response = await http.get(
    Uri.parse('$savedDomain/api/account/sign-out'),
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'JSESSIONID=$jsessionid; active=false; token=$token',
    },
  );

  if (response.statusCode == 200) {
    await prefs.remove('authToken');
    await prefs.remove('jsessionid');
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.rightSlide,
      title: 'Signed Out',
      desc: 'You have been signed out.',
      btnOkOnPress: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen()),
          (route) => false,
        );
      },
    ).show();
  } else {
    print("❌ Sign out failed: ${response.statusCode}");
    print("Response body: ${response.body}");
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      title: 'Sign Out Failed',
      desc: 'Sign out failed. Please try again.',
      btnOkOnPress: () {},
    ).show();
  }

  return null;
}
Future<bool> _deleteCurrentProfileImage() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');

  if (token == null) {
    print("⚠️ Token missing. Cannot delete profile image.");
    return false;
  }

  // final deleteUrl = Uri.parse('http://167.172.73.168:8081/api/logo/delete');
  // final prefs = await SharedPreferences.getInstance();
  final savedDomain = prefs.getString('apiDomain');
  if (savedDomain == null || savedDomain.isEmpty) return false;

  final deleteUrl = Uri.parse('$savedDomain/api/logo/delete');


  try {
    final response = await http.delete(deleteUrl, headers: {
      'Cookie': 'active=false; token=$token',
    });

    if (response.statusCode == 200) {
      print("✅ Profile image deleted successfully.");
      return true;
    } else {
      print("❌ Failed to delete image. Status: ${response.statusCode}");
      print("⚠️ Response body: ${response.body}");
      return false;
    }
  } catch (e) {
    print("❌ Exception during delete: $e");
    return false;
  }
}
Future<void> _pickAndUploadImage() async {
final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('authToken');

if (pickedFile != null && token != null) {
  setState(() {
    _pickedImage = File(pickedFile.path);
  });

  bool deleted = await _deleteCurrentProfileImage();
  if (!deleted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Failed to delete current profile picture')),
    );
    return;
  }
  
  // final uploadUrl = Uri.parse('http://167.172.73.168:8081/api/logo/upload');
  final prefs = await SharedPreferences.getInstance();
  final savedDomain = prefs.getString('apiDomain');
  if (savedDomain == null || savedDomain.isEmpty) return;

final uploadUrl = Uri.parse('$savedDomain/api/logo/upload');

  final request = http.MultipartRequest('POST', uploadUrl);

  // Add image file
  request.files.add(await http.MultipartFile.fromPath('file', pickedFile.path));

  // ✅ Send token exactly like your curl with `active=false` too
  request.headers['Cookie'] = 'active=false; token=$token';

  try {
    final response = await request.send();

    if (response.statusCode == 200) {
      print("✅ Upload success");
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.rightSlide,
        title: '',
        desc: 'Upload Success',
        btnOkOnPress: () {},
      ).show();
      await _checkProfileImage(); // Refresh image after successful upload
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture updated')),
      );
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.rightSlide,
        title: 'Image Error',
        desc: 'The chosen image cannot be used. \nPlease select a different one.',
        btnOkOnPress: () {},
      ).show(); 
    }
  } catch (e) {
    print("❌ Exception during upload: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Upload failed (network error)')),
    );
  }
} else {
  print("⚠️ No image picked or missing token.");
}
}
Uint8List? _imageBytes;
Future<void> _checkProfileImage() async {
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('authToken');

// final url = Uri.parse('http://167.172.73.168:8081/api/logo/fetch');
final savedDomain = prefs.getString('apiDomain');
if (savedDomain == null || savedDomain.isEmpty) return;

final url = Uri.parse('$savedDomain/api/logo/fetch');

// final response = await http.get(url, headers: {
//   'Content-Type': 'application/json',
//   'Cookie': 'active=false; token=$token',
// });


print("🧪 Fetching image with headers:");
print("Cookie: active=true; token=$token");
print("URL: $url");

final response = await http.get(url, headers: {
  'Content-Type': 'application/json',
  'Cookie': 'active=false; token=$token',

});


if (response.statusCode == 200) {
  print("✅ Profile image fetched successfully.");
  setState(() {
    _imageBytes = response.bodyBytes;
  });
} else {
  print("❌ Failed to fetch profile image (${response.statusCode})");
  print("⚠️ Response body: ${response.body}");
    // fallback: no image from server
    setState(() {
      _imageBytes = null; // This will trigger fallback to default_avatar
    });
}
}
Future<void> updateProfileToBackend(Map<String, dynamic> updatedFields) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    final updatedProfile = Map<String, dynamic>.from(userProfile);
    updatedProfile.addAll(updatedFields);
    updatedProfile['updatedAt'] = DateTime.now().toIso8601String();
    // Force overwrite style when interest changes
    if (updatedFields.containsKey('interests')) {
      updatedProfile['style'] = ""; // make sure old style doesn't override
    }
    final requestBody = jsonEncode({'data': updatedProfile});

  print("🔄 Sending update request to backend...");
    print("📦 Body: $requestBody");
    print("Request body to backend:\n${jsonEncode({'data': updatedProfile})}");
  final savedDomain = prefs.getString('apiDomain');



    final response = await http.post(
      // Uri.parse("http://167.172.73.168:8081/api/account/update"),
      Uri.parse("$savedDomain/api/account/update"),
      headers: {
        'Content-Type': 'application/json',
        'Cookie': 'active=false; token=$token',
        'token': 'bearer $token',
      },
      body: requestBody,
    );

    print("✅ Update response status: ${response.statusCode}");
    print("📨 Response body: ${response.body}");

    if (response.statusCode == 200) {
      await _fetchLatestProfile();
      _updateAvailableStyles(interest);
      AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.rightSlide,
          title: 'Success',
          desc: 'Profile updated successfully!',
          btnOkOnPress: () async {
            setState(() {
              username = userProfile['username'] ?? '';
              interest = userProfile['interests'] ?? '';
              style = userProfile['style'] ?? '';
              budget = double.tryParse(userProfile['budget']?.toString() ?? '0') ?? 0;
              budgetType = userProfile['budgetType'] ?? 'Budget';
            });

          },
        ).show();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to update (${response.statusCode})")),
      );
      AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.rightSlide,
          title: 'Failed to update',
          desc: 'Please choose other image.',
          btnOkOnPress: () {
          },
        ).show();
    }
  }
  bool isLoading = true;
// Future<void> _fetchLatestProfile() async {
//   final prefs = await SharedPreferences.getInstance();
//   final token = prefs.getString('authToken');

//   final response = await http.get(
//     Uri.parse('http://167.172.73.168:8081/api/account/fetch'),
//     headers: {
//       'Content-Type': 'application/json',
//       'Cookie': 'active=false; token=$token',
//     },
//   );

//   if (response.statusCode == 200) {
//     final responseData = jsonDecode(response.body);
//     setState(() {
//       userProfile = responseData['data'];
//       username = userProfile['username'] ?? '';
//       interest = userProfile['interests'] ?? '';
//       style = userProfile['style'] ?? '';
//       budget = double.tryParse(userProfile['budget']?.toString() ?? '0') ?? 0;
//       budgetType = userProfile['budgetType'] ?? 'Budget';
//       isLoading = false;
//     });
//   } else {
//     print("❌ Failed to fetch profile: ${response.statusCode}");
//     setState(() => isLoading = false);
//   }
// }

Future<void> _fetchLatestProfile() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final savedDomain = prefs.getString('apiDomain');

  if (savedDomain == null || savedDomain.isEmpty) {
    print("❌ No API domain found in SharedPreferences.");
    setState(() => isLoading = false);
    return;
  }

  final response = await http.get(
    Uri.parse('$savedDomain/api/account/fetch'),
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'active=false; token=$token',
    },
  );

  if (response.statusCode == 200) {
    final responseData = jsonDecode(response.body);
    setState(() {
      userProfile = responseData['data'];
      username = userProfile['username'] ?? '';
      interest = userProfile['interests'] ?? '';
      style = userProfile['style'] ?? '';
      budget = double.tryParse(userProfile['budget']?.toString() ?? '0') ?? 0;
      budgetType = userProfile['budgetType'] ?? 'Budget';
      isLoading = false;
    });
  } else {
    print("❌ Failed to fetch profile: ${response.statusCode}");
    setState(() => isLoading = false);
  }
}


// @override
// void initState() {
//   super.initState();
//   // _initializeProfileData(widget.userProfile);
//   _fetchLatestProfile(); // Always fetch the latest from backend
//   _checkProfileImage();
// }

@override
void initState() {
  super.initState();
  _fetchLatestProfile().then((_) {
    // After profile is fetched, populate available styles right away
    if (interest.isNotEmpty) {
      _updateAvailableStyles(interest);

      // Preselect styles the user already has (split by comma)
      final savedStyles = style.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
      if (savedStyles.isNotEmpty) {
        _selectedStyleValues["Styles"] = savedStyles.toSet();
      }
    }
  });

  _checkProfileImage();
}


void _initializeProfileData(Map<String, dynamic> profile) {
  username = profile['username'] ?? '';
  interest = profile['interests'] ?? '';
  password = profile['password'] ?? '';
  style = profile['style'] ?? '';
  budget = double.tryParse(profile['budget']?.toString() ?? '0') ?? 0;
  budgetType = profile['budgetType'] ?? 'Budget';

  _checkProfileImage();
  _fetchLatestProfile();
  _updateAvailableStyles(interest);
}


Map<String, Set<String>> _selectedStyleValues = {};
final Map<String, List<String>> styleOptions = {
  "Nature": [
    "Adventurous",
    "Relaxing",
    "Exploring",
    "Family-friendly"
  ],
  "Historical": [
    "Adventurous",
    "Relaxing",
    "Exploring",
    "Family-friendly"
  ],
  "Leisure": [
    "Adventurous",
    "Relaxing",
    "Exploring",
    "Family-friendly"
  ],
  "Urban": [
    "Adventurous",
    "Relaxing",
    "Exploring",
    "Family-friendly"
  ],
};


Map<String, List<String>> _availableStyleCategories = {};

void _updateAvailableStyles(String selectedInterest) {
  if (styleOptions.containsKey(selectedInterest)) {
    // Now directly assign the list of styles
    _availableStyleCategories = {
      "Styles": styleOptions[selectedInterest]!,
    };
    _selectedStyleValues.clear();
    _selectedStyleCategory = null;
    _styleDropdownOptions = [];
    _selectedStyleValue = null;
  } else {
    _availableStyleCategories = {};
    _selectedStyleValues.clear();
    _selectedStyleCategory = null;
    _styleDropdownOptions = [];
    _selectedStyleValue = null;
  }
  print("✅ Selected Interest: $selectedInterest");
  setState(() {});
}


  @override
  Widget build(BuildContext context) {
     if (isLoading) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      body: Center(child: CircularProgressIndicator()),
    );
  } else {
    return Scaffold(
      appBar: AppBar(
      backgroundColor: Colors.blue[900],
      elevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
      actions: [
        GestureDetector(
          onTap: () => signout(),
          child: const Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Center(child: Text('Logout', style: TextStyle(color: Colors.white, fontSize: 18))),
          ),
        ),
      ],
    ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
        children: [
          SizedBox(
            height: 200, // Ensure there's enough height
            child: Stack(
              clipBehavior: Clip.none, // Allow overflow
              children: [
                Container(
                  height: 100,
                  width: double.infinity,
                  color: Colors.blue[900],
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 30),
                ),
                /// Avatar with edit button
                Positioned(
                  top: 30, // Positioned inside the available height
                  left: MediaQuery.of(context).size.width / 2 - 80,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 80,
                        backgroundImage: _pickedImage != null
                            ? FileImage(_pickedImage!)
                            : _imageBytes != null
                                ? MemoryImage(_imageBytes!)
                                : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
                      ),
                      GestureDetector(
                        onTap: () => _pickAndUploadImage(),
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.blue,
                          child: const Icon(Icons.edit, size: 18, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Text(username.isNotEmpty ? username : 'Loading...', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          // Buttons list
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                ProfileOptionCard(icon: Icons.person, label: 'Update Name', isTextField: true, initialValue: username, onSave: (value) => print("Save name: \$value")),
                SizedBox(height: 16), 
                ProfileOptionCard(
                  icon: Icons.interests,
                  label: 'Update Interest',
                  initialValue: interest,
                  dropdownOptions: ['Nature', 'Historical', 'Leisure', 'Urban'],
                    onSave: (value) async {
                      if (value is String) {
                        setState(() {   // <-- Add this
                          interest = value;
                        });

                        _updateAvailableStyles(value);
                        _selectedStyleValues.clear();

                        await updateProfileToBackend({
                          'interests': value,
                          'style': '',
                        });

                        await _fetchLatestProfile();  // Optional, to refresh profile from backend
                      }
                    }
 
                ),
                SizedBox(height: 16),
                ProfileOptionCard(
                  icon: Icons.style,
                  label: 'Update Styles',
                  isTextField: false,
                  onSave: (dynamic _) {},
                  childContent: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_availableStyleCategories.isNotEmpty) ...[
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _availableStyleCategories["Styles"]!.map((styleOption) {
                            final isSelected = _selectedStyleValues["Styles"]?.contains(styleOption) ?? false;
                            return FilterChip(
                              label: Text(styleOption),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  final selectedSet = _selectedStyleValues.putIfAbsent("Styles", () => <String>{});
                                  if (selected) {
                                    selectedSet.add(styleOption);
                                  } else {
                                    selectedSet.remove(styleOption);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            final combinedStyle = _selectedStyleValues.values
                                .expand((set) => set)
                                .toSet()
                                .join(', ');
                            if (combinedStyle.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please select at least one style.')),
                              );
                              return;
                            }
                            updateProfileToBackend({'style': combinedStyle});
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ],
                  ),
                ),

              const SizedBox(height: 16),
                BudgetOptionCard(initialType: budgetType,
                  onSave: (type) {
                    setState(() {
                      budgetType = type;
                    });
                    updateProfileToBackend({
                      'budgetType': type,
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      ) 
    );
  }
    }
  }


class ProfileOptionCard extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isTextField;
  final String? initialValue;
  final List<String>? dropdownOptions;
  final Function(dynamic value) onSave; 
  final Widget? childContent;

  const ProfileOptionCard({
    Key? key,
    required this.icon,
    required this.label,
    this.initialValue,
    this.isTextField = false,
    this.dropdownOptions,
    required this.onSave,
    this.childContent,
  }) : super(key: key);

  @override
  State<ProfileOptionCard> createState() => _ProfileOptionCardState();
}

class _ProfileOptionCardState extends State<ProfileOptionCard> {
  bool _isExpanded = false;
  late TextEditingController _controller;
  List<String> _selectedOptions = [];
  late Map<String, dynamic> fullProfile;
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _confirmPasswordController;

@override
  void dispose() {
    _controller.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String _getFieldNameFromLabel(String label) {
  switch (label) {
    case 'Update Name':
      return 'username';
    case 'Change Password':
      return 'password';
    case 'Update Interest':
      return 'interests';
    case 'Update Style':
      return 'style';
    default:
      return 'unknown';
  }
}

@override
void initState() {
  super.initState();
  _controller = TextEditingController(text: widget.initialValue);
 _confirmPasswordController = TextEditingController();

  if (widget.label == 'Update Interest' && widget.dropdownOptions != null && widget.initialValue != null) {
    final List<String> userInterests = widget.initialValue!.split(',').map((e) => e.trim()).toList();
    _selectedOptions = widget.dropdownOptions!.where((item) => userInterests.contains(item)).toList();
  }


  fullProfile = (context.findAncestorStateOfType<_ProfilePageScreenState>()!).widget.userProfile;

}

  @override 
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: _isExpanded ?  const Color.fromARGB(255, 197, 229, 255) : Colors.blue[900],
        borderRadius: BorderRadius.circular(25),
      ),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(25),
        color: Colors.transparent,
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                child: Row(
                  children: [
                    Icon(widget.icon, size: 24),
                    const SizedBox(width: 16),
                    Expanded(child: Text(widget.label, style: const TextStyle(fontSize: 16))),
                    Icon(_isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 24),
                  ],
                ),
              ),
            ),
            if (_isExpanded)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: widget.childContent ??
                //child: Form(
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.isTextField)
                        TextFormField(
                          controller: _controller,
                          obscureText: widget.label.toLowerCase().contains('password'),
                          decoration: const InputDecoration(labelText: 'Enter value'),
                          validator: (value) {
                            if (widget.label == 'Update Name') {
                              if (value == null || value.trim().isEmpty) return 'Username required';
                              if (value.contains(' ')) return 'No spaces allowed';
                              if (value.length < 6) return 'At least 6 characters';
                            }
                            if (widget.label == 'Change Password') {
                              if (value == null || value.length < 6) return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                      if (widget.label == 'Change Password')
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Re-enter password'),
                          validator: (value) {
                            if (value != _controller.text) return 'Passwords do not match';
                            return null;
                          },
                        ),
                      if (widget.dropdownOptions != null)
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: widget.dropdownOptions!.map((option) {
                            final isSelected = _selectedOptions.contains(option);
                            return SizedBox(
                              width: 100,
                              child: Container(
                                child: FilterChip(
                                  label: Text(option, style: const TextStyle(color: Colors.black)),
                                  selected: isSelected,
                                  backgroundColor: Colors.white,
                                  selectedColor: Colors.white,
                                  shape: const StadiumBorder(side: BorderSide(color: Colors.transparent)),
                                  onSelected: (selected) {
                                setState(() {
                                  if (widget.label == 'Update Interest') {
                                    if (selected) {
                                      if (_selectedOptions.length >= 1) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('You can only select one interest')),
                                        );
                                        return;
                                      }
                                      _selectedOptions = [option]; // ✅ replace existing
                                    } else {
                                      _selectedOptions.remove(option);
                                    }
                                  } else {
                                    if (selected) {
                                      _selectedOptions.add(option);
                                    } else {
                                      _selectedOptions.remove(option);
                                    }
                                  }
                                });
                              },

                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState?.validate() ?? false) {
                            final value = widget.isTextField ? _controller.text : _selectedOptions;
                            final profileState = context.findAncestorStateOfType<_ProfilePageScreenState>();
                            final fieldName = _getFieldNameFromLabel(widget.label);

                            if (value != null && value.toString().isNotEmpty) {
                              widget.onSave(value);
                              await profileState?.updateProfileToBackend({
                                'id': fullProfile['id'],
                                'password': fullProfile['password'],
                                fieldName: value is List<String> ? value.join(', ') : value,
                              });

                              if (fieldName == 'password' || fieldName == 'username') {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.remove('authToken');

                                if (context.mounted) {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text('${fieldName == 'password' ? 'Password' : 'Username'} Updated'),
                                      content: const Text('Please log in again to continue.'),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(builder: (_) => LoginScreen()),
                                              (route) => false,
                                            );
                                          },
                                          child: const Text('OK'),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              }

                              setState(() => _isExpanded = false);
                            }
                          }
                        },
                        child: const Text("Save"),
                      ),
                    ],
                  ),
                ),
              ),

          ],
        ),
      ),
    );
  }
}

class BudgetOptionCard extends StatefulWidget {
  final String initialType;
  final void Function(String) onSave;

  const BudgetOptionCard({
    super.key,
    required this.initialType,
    required this.onSave,
  });

  @override
  State<BudgetOptionCard> createState() => _BudgetOptionCardState();
}

class _BudgetOptionCardState extends State<BudgetOptionCard> {
  bool _isExpanded = false;
  late String _selectedType;
  final List<String> _types = ['Budget', 'Moderate', 'Luxury'];

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: _isExpanded ? Colors.lightBlue[50] : Colors.blue[900],
        borderRadius: BorderRadius.circular(25),
      ),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(25),
        color: Colors.transparent,
        child: Column(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                child: Row(
                  children: const [
                    Icon(Icons.attach_money, size: 24),
                    SizedBox(width: 16),
                    Expanded(child: Text('Update Budget', style: TextStyle(fontSize: 16))),
                    Icon(Icons.keyboard_arrow_down, size: 24),
                  ],
                ),
              ),
            ),
            if (_isExpanded)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedType,
                      onChanged: (val) => setState(() => _selectedType = val!),
                      items: _types
                          .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        widget.onSave(_selectedType);
                        setState(() => _isExpanded = false);
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

