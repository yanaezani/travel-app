import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_travel_app/presentation/homepage/detail_page/detail_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePageScreen extends StatefulWidget {
  final Map<String, dynamic> userProfile;
  HomePageScreen({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<HomePageScreen> createState() => TravelHomePage();
}

class TravelHomePage extends State<HomePageScreen> {
  int _currentPage = 0;
  final int _pageSize = 10;
  bool _isFetchingMore = false; // prevent duplicate loads

 // State for selected valuesx
  String? selectedInterest;
  String? selectedStyle;
  String? selectedLocation;
  String? _userInterest; 
  bool noDataFound = false;
  Map<String, dynamic>? _currentProfile;

  // Sample hardcoded items
  final List<String> interests = ['Beach', 'Mountain', 'City', 'Nature'];

  List<Map<String, dynamic>> travelItems = [];
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initLoad();
    _scrollController.addListener(() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 && !_isFetchingMore) {
        _fetchMoreTravelItems();
        }
    });

  }

  Future<void> _fetchMoreTravelItems() async {
    _isFetchingMore = true;
    _currentPage++;
    await _loadTravelItems(); // or _loadTravelItemsWithFilters if filters are applied
    _isFetchingMore = false;
  }


Future<void> _initLoad() async {
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final latestProfile = await _fetchUserProfile();
    if (mounted) {
      setState(() {
        _currentProfile = latestProfile ?? widget.userProfile;
      });
      await _loadTravelItems();
    }
  });
}

Future<Map<String, dynamic>?> _fetchUserProfile() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');

    final resp = await http.get(
      Uri.parse('http://167.172.73.168:8081/api/account/fetch'),
      headers: {
        'Content-Type': 'application/json',
        'Cookie': 'active=false; token=$token',
      },
    );

    if (resp.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(resp.body);

      print("🧾 Fetch latest UserProfile: $data");

      // Return only the 'data' part which holds the actual profile
      return data['data'] ?? data;
    } else {
      print("❌ Failed to fetch profile: ${resp.statusCode}");
    }
  } catch (e) {
    print("❌ Error fetching profile: $e");
  }
  return null;
}


final Map<String, Map<String, List<String>>> styleOptions = {
  "nature": {
    "Preferred Types": [
      "Mountains & Hills",
      "Beaches & Islands",
      "Forests & Parks",
      "Waterfalls & Rivers"
    ],
    "Activity Style": [
      "Nature Walks / Light Hiking",
      "Camping / Eco-Stays",
      "Wildlife Watching",
      "Scenic Photography"
    ],
    "Vibe Preference": [
      "Quiet & Remote",
      "Adventurous",
      "Relaxing Picnic Spots"
    ]
  },
  "historical": {
    "Preferred Types": [
      "Ancient Temples / Ruins",
      "Forts & Palaces",
      "Religious Heritage Sites",
      "Museums & Galleries"
    ],
    "Activity Style": [
      "Local Guided Tour",
      "DIY Exploration",
      "Traditional Food",
      "Cultural Performances"
    ],
    "Vibe Preference": [
      "Heritage Crafts / Souvenirs"
    ]
  },
  "leisure": {
    "Preferred Types": [
      "Hangout",
      "Nature",
      "Sport / Physical",
      "Shopping"
    ],
    "Pace Preference": [
      "Historical",
      "Nature",
      "Urban"
    ],
    "Food & Drink": [
      "Fine Dining",
      "Eatery/Cafe/Bar",
      "High Tea"
    ]
  },
  "urban": {
    "Preferred Types": [
      "Shopping Streets",
      "Street Art",
      "Food Markets",
      "City Views"
    ],
    "Nightlife & Entertainment": [
      "Live Music",
      "Night Markets",
      "Night Photography",
      "Prefer Early Nights"
    ],
    "Activity Style": [
      "Local Walks",
      "AR Tours",
      "Cooking Class"
    ]
  }
};



Future<void> _loadTravelItems() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final profile = _currentProfile!;

  final String userInterest = profile['interests']?.toString() ?? 'Leisure';
  _userInterest = userInterest;
  final List<String> styleList = (profile['style']?.toString() ?? '')
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  final String budgetType = profile['budgetType']?.toString() ?? 'Budget';
  final List<Map<String, dynamic>> loaded = [];

  try {
    for (String style in styleList) {
      final url = Uri.parse(
        // Replace with actual backend support for style query when available
        'http://167.172.73.168:8081/api/location/list?category=$style&budget=$budgetType&style=$userInterest&suggest=false&size=$_pageSize&page=$_currentPage',
      );

      print("🌐 Fetching for style: $style, URL: $url");

      final resp = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'active=false; token=$token',
        },
      );

      if (resp.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(resp.body);
        final List dataList = json['dataList'] ?? [];

        for (var item in dataList) {
          final List? imageList = item['images'];
          String? imageId = (imageList != null && imageList.isNotEmpty) ? imageList.first : null;

          Uint8List? imageBytes;
          if (imageId != null) {
            final imageResp = await http.get(
              Uri.parse('http://167.172.73.168:8081/api/file/fetch?id=$imageId'),
              headers: {
                'Content-Type': 'application/json',
                'Cookie': 'active=false; token=$token',
              },
            );
            if (imageResp.statusCode == 200) {
              imageBytes = imageResp.bodyBytes;
            }
          }

          loaded.add({
            'id': item['id'] ?? '',
            'name': item['name'] ?? 'No name',
            'interest': userInterest,
            'style': style,
            'imageBytes': imageBytes,
          });
        }
      } else {
        print("❌ Failed for style $style: ${resp.statusCode}");
      }
    }

    if (!mounted) return;

    setState(() {
      travelItems = loaded;
      _isLoading = false;
    });
  } catch (e) {
    print("❌ Error: $e");
    if (!mounted) return;
    setState(() => _isLoading = false);
  }
}
Future<void> _loadTravelItemsWithFilters({
  String? interest,
  String? style,
  String? budget,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');

  final List<String> styleList = style != null && style.isNotEmpty
    ? [style]
    : (_currentProfile?['style']?.toString() ?? '')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

  final String userInterest = interest ?? _currentProfile?['interests'] ?? 'Leisure';
  final String budgetType = budget ?? _currentProfile?['budgetType'] ?? 'Budget';

  final List<Map<String, dynamic>> loaded = [];

  try {
    for (String s in styleList) {
      final url = Uri.parse(
        'http://167.172.73.168:8081/api/location/list?category=$s&budget=$budgetType&style=$userInterest&suggest=false&size=$_pageSize&page=$_currentPage',
      );

      print("🌐 Fetching for style: $s, URL: $url");

      final resp = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'active=false; token=$token',
        },
      );

      if (resp.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(resp.body);
        final List dataList = json['dataList'] ?? [];

        for (var item in dataList) {
          final List? imageList = item['images'];
          String? imageId = (imageList != null && imageList.isNotEmpty) ? imageList.first : null;

          Uint8List? imageBytes;
          if (imageId != null) {
            final imageResp = await http.get(
              Uri.parse('http://167.172.73.168:8081/api/file/fetch?id=$imageId'),
              headers: {
                'Content-Type': 'application/json',
                'Cookie': 'active=false; token=$token',
              },
            );
            if (imageResp.statusCode == 200) {
              imageBytes = imageResp.bodyBytes;
            }
          }

          loaded.add({
            'id': item['id'] ?? '',
            'name': item['name'] ?? 'No name',
            'interest': userInterest,
            'style': s,
            'imageBytes': imageBytes,
          });
        }
      } else {
        print("❌ Failed for style $s: ${resp.statusCode}");
      }
    }

    if (!mounted) return;

    setState(() {
      travelItems = loaded;
      _isLoading = false;
      noDataFound = travelItems.isEmpty;
    });
  } catch (e) {
    print("❌ Error: $e");
    if (!mounted) return;
    setState(() => _isLoading = false);
  }
}
String _getFallbackImage(String interest) {
  switch (interest.toLowerCase()) {
    case 'beach':
      return 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e'; // beach
    case 'mountain':
      return 'https://images.unsplash.com/photo-1501785888041-af3ef285b470'; // mountain
    case 'city':
      return 'https://images.unsplash.com/photo-1494526585095-c41746248156'; // city
    case 'nature':
      return 'https://images.unsplash.com/photo-1501004318641-b39e6451bec6'; // nature
    default:
      return 'https://images.unsplash.com/photo-1542273917363-3b1817f69a2d'; // generic
  }
}


  @override
  Widget build(BuildContext context) {
    // print("🧾 userProfile: ${widget.userProfile}");
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: const [
            Icon(Icons.home_filled, color: Colors.black),
            SizedBox(width: 8),
            Text(
              'Homepage',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: () async {
                print('Filter icon tapped!');
                final result = await showFilterBottomSheet(context, widget.userProfile);

                if (result != null && mounted) {
                  print("Raw result: $result");
                  print("Interest: ${result['interest']}");
                  print("Style: ${result['style']}");
                  print("Budget: ${result['budget']}");
                  
                  setState(() {
                    selectedInterest = result['interest'];
                    selectedStyle = result['style'];
                    selectedLocation = result['budget'];
                    _isLoading = true;
                  });

                  // Call the same loading logic but with filters applied
                  await _loadTravelItemsWithFilters(
                    interest: result['interest'],
                    style: result['style'],
                    budget: result['budget'],
                  );
                } 
              },
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(Icons.filter_alt_outlined, color: Colors.black),
              ),
            ),
          ),
        ],

        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            //   child: Row(
            //     children: [
            //       Expanded(
            //         child: TextField(
            //           decoration: InputDecoration(
            //             hintText: 'Search',
            //             prefixIcon: Icon(Icons.search),
            //             contentPadding: EdgeInsets.symmetric(vertical: 10),
            //             border: OutlineInputBorder(
            //               borderRadius: BorderRadius.circular(30),
            //               borderSide: BorderSide(color: Colors.grey),
            //             ),
            //           ),
            //         ),
            //       ),
            //       SizedBox(width: 10),
            //       GestureDetector(
            //         onTap: () {
            //           print('Filter icon tapped!');
            //           // For example: Navigate to filter screen
            //           showFilterBottomSheet(context, widget.userProfile);

            //         },
            //         child: Container(
            //           padding: EdgeInsets.all(10),
            //           decoration: BoxDecoration(
            //             color: Colors.grey.shade200,
            //             borderRadius: BorderRadius.circular(30),
            //           ),
            //           child: Icon(Icons.filter_alt_outlined),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
           Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: GridView.builder(
                       controller: _scrollController,
                      itemCount: travelItems.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemBuilder: (context, index) {
                        final item = travelItems[index];
                        return GestureDetector(
                          onTap: () {
                            final accountId = widget.userProfile['id'].toString();

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPage(
                                  id: item['id'].toString(),
                                  accountId: accountId,
                                ),
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                item['imageBytes'] != null
                                    ? Image.memory(item['imageBytes'], fit: BoxFit.cover)
                                    : Image.network(
                                        _getFallbackImage(item['interest'] ?? _userInterest ?? ''),
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            Image.network(_getFallbackImage(item['interest'] ?? _userInterest ?? ''), fit: BoxFit.cover),
                                      ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: double.infinity,
                                    color: Colors.black.withOpacity(0.4),
                                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                                    child: Text(
                                      item['name'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                      softWrap: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          ),
                        );
                      },
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  
  Future<dynamic> showFilterBottomSheet(BuildContext context, Map<String, dynamic> userProfile) async {
    
  String? selectedBudget = userProfile['budgetType'];
  String? selectedStyle = userProfile['style'];
  String? selectedInterest = userProfile['interests'];

  String? _getValidSelectedStyle(String? value) {
    if (value == null) return null;
    final validOptions = ['shopping', 'eatery/cafe/bar', 'nature', 'hangout'];
    return validOptions.firstWhere(
      (option) => value.toLowerCase().contains(option),
      orElse: () => validOptions.first,
    );
  }

  String? _getValidSelectedInterest(String? value) {
    if (value == null) return null;
    final validOptions = ['nature', 'historical', 'leisure', 'urban'];
    return validOptions.firstWhere(
      (option) => value.toLowerCase().contains(option),
      orElse: () => validOptions.first,
    );
  }

  return showModalBottomSheet<Map<String, String>>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (BuildContext context) {
    final interestKey = _getValidSelectedInterest(selectedInterest) ?? 'nature';

    // Flatten styles from options map
    final List<String> stylesForInterest = [];
    if (styleOptions.containsKey(interestKey)) {
      styleOptions[interestKey]!.values.forEach((list) {
        stylesForInterest.addAll(list);
      });
    }

    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: StatefulBuilder(
        builder: (context, setModalState) {
    final currentInterest = selectedInterest ?? interestKey;

    // Dynamically compute styles for currentInterest every build
    final List<String> stylesForInterest = [];
    if (styleOptions.containsKey(currentInterest.toLowerCase())) {
      styleOptions[currentInterest.toLowerCase()]!.values.forEach((list) {
        stylesForInterest.addAll(list);
      });
    }

    // For style dropdown value, ensure selectedStyle is valid for current interest
    String? styleValue = stylesForInterest.contains(selectedStyle) ? selectedStyle : (stylesForInterest.isNotEmpty ? stylesForInterest.first : null);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Interest Dropdown
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DropdownButtonFormField<String>(
              value: currentInterest,
              decoration: InputDecoration(
                labelText: "Interest",
                border: OutlineInputBorder(),
              ),
              items: ['Nature', 'Historical', 'Leisure', 'Urban']
                  .map((interest) => DropdownMenuItem(
                        value: interest,
                        child: Text(interest),
                      ))
                  .toList(),
              onChanged: (value) {
                setModalState(() {
                  selectedInterest = value;
                  
                  // Reset selectedStyle whenever interest changes
                  if (value != null && styleOptions.containsKey(value.toLowerCase())) {
                    selectedStyle = styleOptions[value.toLowerCase()]!.values.expand((list) => list).first;
                  } else {
                    selectedStyle = null;
                  }
                });
              },
            ),
          ),

          // Style Dropdown: uses dynamically computed stylesForInterest
          DropdownButtonFormField<String>(
            value: styleValue,
            decoration: const InputDecoration(labelText: "Select Style"),
            items: stylesForInterest
                .map((style) => DropdownMenuItem(
                      value: style,
                      child: Text(style),
                    ))
                .toList(),
            onChanged: (value) {
              setModalState(() => selectedStyle = value);
            },
          ),

                const SizedBox(height: 16),

                // Budget dropdown unchanged
                DropdownButtonFormField<String>(
                  value: selectedBudget,
                  decoration: const InputDecoration(labelText: "Select Budget"),
                  items: ['Budget', 'Mid-range', 'Luxury']
                      .map((budget) => DropdownMenuItem(value: budget, child: Text(budget)))
                      .toList(),
                  onChanged: (value) {
                    setModalState(() => selectedBudget = value);
                  },
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop({
                        'interest': interestKey,  // use interestKey fixed value
                        'style': selectedStyle ?? '',
                        'budget': selectedBudget ?? '',
                      });
                    },
                    child: const Text("Apply Filter"),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  },
);
}
}
