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
  final int _pageSize = 6;
  bool _isFetchingMore = false;
  bool _hasMore = true;

  String? selectedInterest;
  String? selectedStyle;
  String? selectedLocation;
  String? _userInterest;
  bool noDataFound = false;
  Map<String, dynamic>? _currentProfile;

  final List<String> interests = ['Beach', 'Mountain', 'City', 'Nature'];
  List<Map<String, dynamic>> travelItems = [];
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();

  Future<String> _getBaseUrl() async {
  final prefs = await SharedPreferences.getInstance();
  final domain = prefs.getString('apiDomain') ?? '';
  return domain.isNotEmpty ? domain : 'http://167.172.73.168:8081'; // fallback
}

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

  @override
  void initState() {
    super.initState();
    print("🔄 initState: Initializing Home Page and loading profile data");
    _initLoad();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 &&
          !_isFetchingMore && _hasMore && !_isLoading) {
        print("⬇️ Scroll near bottom detected, attempting to fetch more travel items...");
        _fetchMoreTravelItems();
      }
    });
  }

// List<Map<String, dynamic>> _removeDuplicatesFromSuggestions(
//     List<Map<String, dynamic>> suggestions,
//     List<Map<String, dynamic>> exploreItems,
// ) {
//   final exploreIds = exploreItems.map((e) => e['id'].toString()).toSet();
//   return suggestions.where((item) => !exploreIds.contains(item['id'].toString())).toList();
// }


Future<void> _fetchMoreTravelItems() async {
  if (!_hasMore || _isFetchingMore) {
    print("🚫 Fetch more skipped: _hasMore=$_hasMore, _isFetchingMore=$_isFetchingMore");
    return;
  }
  _isFetchingMore = true;

  _currentPage++;  // Increment before fetch to load next page
  print("➡️ Fetching page $_currentPage with filters: interest=$selectedInterest, style=$selectedStyle, budget=$selectedLocation");
  
  if (selectedInterest != null || selectedStyle != null || selectedLocation != null) {
    await _loadTravelItemsWithFilters(
      interest: selectedInterest,
      style: selectedStyle,
      budget: selectedLocation,
      isPagination: true,
    );
  } else {
    await _loadTravelItems(isPagination: true);
  }

  _isFetchingMore = false;
}

List<Map<String, dynamic>> _suggestedLocations = [];
bool _isLoadingSuggestions = false;
final suggestions = <Map<String, dynamic>>[];

Future<void> fetchSuggestedLocations({
  String? interest,
  String? style,
  String? budget,
}) async {
  setState(() => _isLoadingSuggestions = true);

  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    print("interest: $interest");
    print("style: $style");
    print("budget: $budget");


    // use user profile instead of _id, _rating etc.
    final profile = _currentProfile ?? widget.userProfile;
    final String category = style ?? profile['style']?.toString().split(',').first ?? 'nature';
    final String budgetType = budget ??  profile['budgetType']?.toString() ?? 'Budget';
    final String userInterest = interest ?? profile['interests']?.toString() ?? 'Leisure';

    // final url = Uri.parse(
    //   'http://167.172.73.168:8081/api/location/list?category=$userInterest&budget=$budgetType&style=$category&rating=3.5&suggest=true&size=6&page=0',
    // );

    final baseUrl = await _getBaseUrl();
    final url = Uri.parse('$baseUrl/api/location/list?category=$userInterest&budget=$budgetType&style=$style&suggest=false&size=$_pageSize&page=$_currentPage');

    print("🎯 Fetching Hidden Gems from: $url");

    final resp = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Cookie': 'token=$token',
      },
    );

    if (resp.statusCode == 200) {
      // final json = jsonDecode(resp.body);
      // final List<dynamic>? rawList = json['dataList'];

      // if (rawList == null || rawList.isEmpty) {
      //   print("ℹ️ No Hidden Gems found.");
      //   setState(() {
      //     _suggestedLocations = [];
      //     _isLoadingSuggestions = false;
      //   });
      //   return;
      // }

      // final suggestions = List<Map<String, dynamic>>.from(rawList);
      // setState(() {
      //   _suggestedLocations = suggestions;
      //    _isLoadingSuggestions = false;
      // });
      if (resp.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(resp.body);
      final List dataList = json['dataList'] ?? [];
      print("📥 Returned ${dataList.length} hidden gem items");

      final List<Map<String, dynamic>> loaded = [];

      for (var item in dataList) {
        final List? imageList = item['images'];
        String? imageId = (imageList != null && imageList.isNotEmpty) ? imageList.first : null;
        Uint8List? imageBytes;

        if (imageId != null) {
          final imageResp = await http.get(
            // Uri.parse('http://167.172.73.168:8081/api/file/fetch?id=$imageId'),
            Uri.parse('$baseUrl/api/file/fetch?id=$imageId'),
            headers: {
              'Content-Type': 'application/json',
              'Cookie': 'active=false; token=$token',
            },
          );

          if (imageResp.statusCode == 200) {
            imageBytes = imageResp.bodyBytes;
            print("🖼️ Loaded hidden gem image for imageId=$imageId");
          } else {
            print("⚠️ Failed to load hidden gem image for imageId=$imageId, HTTP ${imageResp.statusCode}");
          }
        }

        loaded.add({
          'id': item['id'] ?? '',
          'name': item['name'] ?? 'No name',
          'interest': userInterest,
          'style': category,
          'imageBytes': imageBytes,
        });
      }

      if (mounted) {
        setState(() {
          _suggestedLocations = loaded;
          // final uniqueSuggestions = _removeDuplicatesFromSuggestions(loaded, travelItems);
          // _suggestedLocations = uniqueSuggestions;
          _isLoadingSuggestions = false;
        });
      }
    } else {
      print("⚠️ Failed to fetch hidden gems: ${resp.statusCode}");
      setState(() => _isLoadingSuggestions = false);
    }

    } else {
      print("⚠️ Failed to fetch hidden gems: ${resp.statusCode}");
      setState(() {
        _isLoadingSuggestions = false;
      });
    }
  } catch (e) {
    print("❌ Error fetching hidden gems: $e");
    setState(() {
      _isLoadingSuggestions = false;
    });
  }
}


  Future<void> _initLoad() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print("⏳ _initLoad: Fetching user profile...");
      final latestProfile = await _fetchUserProfile();
      if (mounted) {
        setState(() {
          _currentProfile = latestProfile ?? widget.userProfile;
          _currentPage = 0;
          _hasMore = true;
          travelItems.clear();
          _isLoading = true;
        });
        print("✅ Profile loaded: $_currentProfile");
        await _loadTravelItems();
      }
    });
  }

  Future<Map<String, dynamic>?> _fetchUserProfile() async {
    final baseUrl = await _getBaseUrl();
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('authToken');

      print("🔐 Fetching user profile with token: $token");
      final resp = await http.get(
        // Uri.parse('http://167.172.73.168:8081/api/account/fetch'), 
        Uri.parse('$baseUrl/api/account/fetch'),
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'active=false; token=$token',
        },
      );

      if (resp.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(resp.body);
        print("🧾 User profile response data: $data");
        return data['data'] ?? data;
      } else {
        print("❌ Failed fetching user profile: HTTP ${resp.statusCode}");
      }
    } catch (e) {
      print("❌ Exception fetching user profile: $e");
    }
    return null;
  }

  Future<void> _loadTravelItems({bool isPagination = false}) async {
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

    print("🗺️ _loadTravelItems: Loading items page=$_currentPage, size=$_pageSize, styles=$styleList, budget=$budgetType, interest=$userInterest");

    try {
      for (String style in styleList) {
        // final url = Uri.parse(
        //   'http://167.172.73.168:8081/api/location/list?category=$userInterest&budget=$budgetType&style=$style&suggest=false&size=$_pageSize&page=$_currentPage',
        // );

        final baseUrl = await _getBaseUrl();
        final url = Uri.parse('$baseUrl/api/location/list?category=$userInterest&budget=$budgetType&style=$style&suggest=false&size=$_pageSize&page=$_currentPage');

        // print("🌐 Fetching travel items for style: $style, URL: $url");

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
          print("📥 Returned ${dataList.length} items for style: $style");

          for (var item in dataList) {
            final List? imageList = item['images'];
            String? imageId = (imageList != null && imageList.isNotEmpty) ? imageList.first : null;
            Uint8List? imageBytes;
            if (imageId != null) {
              final imageResp = await http.get(
                // Uri.parse('http://167.172.73.168:8081/api/file/fetch?id=$imageId'),
                Uri.parse('$baseUrl/api/file/fetch?id=$imageId'),
                headers: {
                  'Content-Type': 'application/json',
                  'Cookie': 'active=false; token=$token',
                },
              );
              if (imageResp.statusCode == 200) {
                imageBytes = imageResp.bodyBytes;
                // print("🖼️ Loaded image bytes for imageId=$imageId");
              } else {
                print("⚠️ Failed to load image for imageId=$imageId, HTTP ${imageResp.statusCode}");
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
          print("❌ Failed to fetch travel items for style $style: HTTP ${resp.statusCode}");
        }
      }

      if (!mounted) return;

      setState(() {
        if (isPagination) {
            travelItems.addAll(loaded);
            print("➕ Appended ${loaded.length} new items. Total now: ${travelItems.length}");
          } else {
            travelItems = loaded;
            print("🔄 Loaded fresh ${loaded.length} items");
          }
          _isLoading = false;
          _hasMore = loaded.isNotEmpty;
          print("🚦 _hasMore updated to $_hasMore");
        });

        // ✅ Fetch suggestions with same filters
        await fetchSuggestedLocations(
          interest: userInterest,
          style: styleList.isNotEmpty ? styleList.first : null,
          budget: budgetType,
        );

    } catch (e) {
      print("❌ Error loading travel items: $e");
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }
Future<void> _loadTravelItemsWithFilters({
  String? interest,
  String? style,
  String? budget,
  bool isPagination = false,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');

  // Determine style list depending on selected style or user profile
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
  final Set<String> existingIds = isPagination
      ? travelItems.map((e) => e['id'].toString()).toSet()
      : {};

  try {
    // For each style fetch data from backend
    for (String s in styleList) {
      // final url = Uri.parse(
      //   'http://167.172.73.168:8081/api/location/list?category=$userInterest&budget=$budgetType&style=$s&suggest=false&size=$_pageSize&page=$_currentPage',
      // );
      final baseUrl = await _getBaseUrl();
      final url = Uri.parse('$baseUrl/api/location/list?category=$userInterest&budget=$budgetType&style=$s&suggest=false&size=$_pageSize&page=$_currentPage');


      print("🌐 Fetching filtered travel items for style: $s, URL: $url");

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
        print("📥 Returned ${dataList.length} items for style: $s");

        for (var item in dataList) {
          final id = item['id']?.toString() ?? '';
          if (id.isEmpty || existingIds.contains(id)) {
            print("🔄 Skipping duplicate or invalid item id: $id");
            continue; // skip duplicates or invalid IDs
          }
          existingIds.add(id);

          Uint8List? imageBytes;
          final List? imageList = item['images'];
          String? imageId = (imageList != null && imageList.isNotEmpty) ? imageList.first : null;
          if (imageId != null) {
            final imageResp = await http.get(
              // Uri.parse('http://167.172.73.168:8081/api/file/fetch?id=$imageId'),
              Uri.parse('$baseUrl/api/file/fetch?id=$imageId'),
              headers: {
                'Content-Type': 'application/json',
                'Cookie': 'active=false; token=$token',
              },
            );
            if (imageResp.statusCode == 200) {
              imageBytes = imageResp.bodyBytes;
              print("🖼️ Loaded image bytes for imageId=$imageId");
            } else {
              print("⚠️ Failed to load image for imageId=$imageId, HTTP ${imageResp.statusCode}");
            }
          }

          loaded.add({
            'id': id,
            'name': item['name'] ?? 'No name',
            'interest': userInterest,
            'style': s,
            'imageBytes': imageBytes,
          });
        }
      } else {
        print("❌ Failed to fetch filtered travel items for style $s: HTTP ${resp.statusCode}");
      }
    }

    if (!mounted) return;

    setState(() {
      if (isPagination) {
        travelItems.addAll(loaded);  // Append new items on pagination scroll
        print("➕ Appended ${loaded.length} items. Total now: ${travelItems.length}");
      } else {
        travelItems = loaded;        // Replace list on filter or initial load
        print("🔄 Loaded fresh ${loaded.length} items");
      }
      _isLoading = false;
      noDataFound = travelItems.isEmpty;

      // Has more if full page for all styles fetched
      // _hasMore = loaded.length == _pageSize * styleList.length;
      _hasMore = loaded.isNotEmpty;
      print("🚦 _hasMore set to $_hasMore");
    });

    await fetchSuggestedLocations(
      interest: userInterest,
      style: styleList.isNotEmpty ? styleList.first : null,
      budget: budgetType,
    );


  } catch (e) {
    print("❌ Exception loading filtered travel items: $e");
    if (!mounted) return;
    setState(() => _isLoading = false);
  }
}



  String _getFallbackImage(String interest) {
    switch (interest.toLowerCase()) {
      case 'beach':
        return 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e';
      case 'mountain':
        return 'https://images.unsplash.com/photo-1501785888041-af3ef285b470';
      case 'city':
        return 'https://images.unsplash.com/photo-1494526585095-c41746248156';
      case 'nature':
        return 'https://images.unsplash.com/photo-1501004318641-b39e6451bec6';
      default:
        return 'https://images.unsplash.com/photo-1542273917363-3b1817f69a2d';
    }
  }

  @override
  Widget build(BuildContext context) {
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
              // onTap: () async {
              //   print("⚙️ Filter icon tapped, opening filter bottom sheet...");
              //   final result = await showFilterBottomSheet(context, widget.userProfile);
              //   if (result != null && mounted) {
              //     print("🔍 Filter selected: $result");
              //     setState(() {
              //       selectedInterest = result['interest'];
              //       selectedStyle = result['style'];
              //       selectedLocation = result['budget'];
              //       _isLoading = true;
              //       _currentPage = 0;        // reset to first page
              //       _hasMore = true;
              //       travelItems.clear();      // clear old data
              //       print("♻️ Resetting state for filtered load: interest=$selectedInterest, style=$selectedStyle, budget=$selectedLocation");
              //     });
              //     await _loadTravelItemsWithFilters(
              //       interest: selectedInterest,
              //       style: selectedStyle,
              //       budget: selectedLocation,
              //       isPagination: false,    // specifically false to replace
              //     );
              //   } else {
              //     print("⚠️ Filter canceled or null result.");
              //   }
              // },
              onTap: () async {
                print("⚙️ Filter icon tapped, opening filter bottom sheet...");
                final result = await showFilterBottomSheet(context, widget.userProfile);
                if (result != null && mounted) {
                  print("🔍 Filter selected: $result");
                  setState(() {
                    selectedInterest = result['interest'];
                    selectedStyle = result['style'];
                    selectedLocation = result['budget'];
                    _isLoading = true;
                    _currentPage = 0;        // reset to first page
                    _hasMore = true;
                    travelItems.clear();      // clear old data
                    _suggestedLocations.clear(); // ✅ clear old hidden gems
                    _isLoadingSuggestions = true; // show loading spinner
                    print("♻️ Resetting state for filtered load: "
                          "interest=$selectedInterest, style=$selectedStyle, budget=$selectedLocation");
                  });

                  // 🔹 Fetch destinations with filter
                  await _loadTravelItemsWithFilters(
                    interest: selectedInterest,
                    style: selectedStyle,
                    budget: selectedLocation,
                    isPagination: false,
                  );

                  // 🔹 Always fetch hidden gems again with new filter
                  await fetchSuggestedLocations(
                    interest: selectedInterest,
                    style: selectedStyle,
                    budget: selectedLocation,
                  );
                } else {
                  print("⚠️ Filter canceled or null result.");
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
      // body: SafeArea(
      //   child: Column(
      //     children: [
      //       if (_isLoading) ...[
      //         const LinearProgressIndicator(),
      //       ],
      //       Expanded(
      //       child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
      //         child: ListView(
      //           controller: _scrollController,
      //           children: [
      //             // Section 1: Travel Items (only show 6)
      //             Padding(
      //               padding: const EdgeInsets.all(5.0),
      //               child: Text("Explore Destinations",
      //                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      //               ),
      //             ),
      //             GridView.builder(
      //               shrinkWrap: true,
      //               physics: NeverScrollableScrollPhysics(),
      //               itemCount: travelItems.take(6).length,
      //               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      //                 crossAxisCount: 2,
      //                 crossAxisSpacing: 12,
      //                 mainAxisSpacing: 12,
      //                 childAspectRatio: 0.75,
      //               ),
      //               itemBuilder: (context, index) {
      //                 final item = travelItems[index];
      //                 return _buildTravelCard(item);
      //               },
      //             ),

      //             // Section 2: Hidden Gems
      //             Padding(
      //               padding: const EdgeInsets.all(5.0),
      //               child: Text("Hidden Gems",
      //                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      //               ),
      //             ),
      //             if (_isLoadingSuggestions)
      //               Center(child: CircularProgressIndicator())
      //             else if (_suggestedLocations.isEmpty)
      //               Padding(
      //                 padding: const EdgeInsets.all(20),
      //                 child: Text("No Hidden Gems found.",
      //                     style: TextStyle(fontSize: 16, color: Colors.grey)),
      //               )
      //             else
      //               GridView.builder(
      //                 shrinkWrap: true,
      //                 physics: NeverScrollableScrollPhysics(),
      //                 itemCount: _suggestedLocations.length,
      //                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      //                   crossAxisCount: 2,
      //                   crossAxisSpacing: 12,
      //                   mainAxisSpacing: 12,
      //                   childAspectRatio: 0.75,
      //                 ),
      //                 itemBuilder: (context, index) {
      //                   final item = _suggestedLocations[index];
      //                   return _buildTravelCard(item);
      //                 },
      //               ),
      //           ],
      //         ),
      //         )
      //       ),
      //       if (noDataFound) ...[
      //         const Padding(
      //           padding: EdgeInsets.all(20),
      //           child: Text(
      //             'No travel items found.',
      //             style: TextStyle(fontSize: 16, color: Colors.grey),
      //           ),
      //         ),
      //       ],
      //     ],
      //   ),
      // ),
      body: SafeArea(
  child: Column(
    children: [
      if (_isLoading) ...[
        const LinearProgressIndicator(),
        const Expanded(
          child: Center(
            child: Text(
              "Loading destinations...",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
        ),
      ] else ...[
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ListView(
              controller: _scrollController,
              children: [
                // ✅ Section 1: Explore Destinations
                if (travelItems.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Text(
                      "Explore Destinations",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: travelItems.take(6).length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemBuilder: (context, index) {
                      final item = travelItems[index];
                      return _buildTravelCard(item);
                    },
                  ),
                ],

                // ✅ Section 2: Hidden Gems
                if (_suggestedLocations.isNotEmpty || _isLoadingSuggestions) ...[
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Text(
                      "Hidden Gems",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (_isLoadingSuggestions)
                    const Center(child: CircularProgressIndicator())
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: _suggestedLocations.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemBuilder: (context, index) {
                        final item = _suggestedLocations[index];
                        return _buildTravelCard(item);
                      },
                    ),
                ],
              ],
            ),
          ),
        ),
      ],

      if (noDataFound && !_isLoading) ...[
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'No travel items found.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      ],
    ],
  ),
),

    );
  }

  Widget _buildTravelCard(Map<String, dynamic> item) {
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
                  ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                color: Colors.black.withOpacity(0.4),
                padding: const EdgeInsets.all(8),
                child: Text(
                  item['name'] ?? 'Unnamed',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  textAlign: TextAlign.center,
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

        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final currentInterest = selectedInterest ?? interestKey;

              final List<String> stylesForInterest =
                styleOptions[currentInterest] ?? [];

              String? styleValue = stylesForInterest.contains(selectedStyle)
                  ? selectedStyle
                  : (stylesForInterest.isNotEmpty ? stylesForInterest.first : null);

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: DropdownButtonFormField<String>(
                        value: currentInterest,
                        decoration: const InputDecoration(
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
                            if (value != null && styleOptions.containsKey(value)) {
                              // pick the first style from the list
                              selectedStyle = styleOptions[value]!.isNotEmpty
                                  ? styleOptions[value]!.first
                                  : null;
                            } else {
                              selectedStyle = null;
                            }
                          });
                        },

                      ),
                    ),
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
                          print("✅ Applying filter with interest=$selectedInterest, style=$selectedStyle, budget=$selectedBudget");
                          Navigator.of(context).pop({
                            'interest': selectedInterest ?? interestKey,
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
