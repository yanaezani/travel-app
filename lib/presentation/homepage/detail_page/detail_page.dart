import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_travel_app/presentation/homepage/detail_page/view_map.dart';
import 'package:mobile_travel_app/presentation/homepage/rating_screen/ratingPage.dart';
import 'package:mobile_travel_app/theme/theme_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailPage extends StatefulWidget {
  final String id;
  final String accountId;

   DetailPage({
    Key? key,
    required this.id,
    required this.accountId,
  }) : super(key: key);

  @override
  _DetailPageState createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  String _title = ''; 
  String _id = '';
  String _description = '';
  String _category= '';
  String _address= '';
  bool _wifi = false;
  bool _parking = false;
  bool _dinner = false;
  bool _pool = false;
  String _interest= '';
  String _style = '';
  bool _publicTransport = false;
  bool _breakfastIncluded = false;
  bool _lunchIncluded = false;
  bool _tubAvailable = false;
  bool _pet = false;
  bool isFavorited = false;
  String _accountId= '';
  double _latitude = 0.0;
  double _longitude = 0.0;
  double _rating = 0.0;
  String _budget = '';

  List<Uint8List> _imageBytesList = [];
  List<Map<String, dynamic>> _suggestedLocations = [];
  
final List<Map<String, dynamic>> allFacilities = [
  {'key': 'wifiAvailable', 'label': 'WiFi', 'icon': Icons.wifi},
  {'key': 'parkingAvailable', 'label': 'Parking', 'icon': Icons.local_parking},
  {'key': 'petFriendly', 'label': 'Pet Friendly', 'icon': Icons.pets},
  {'key': 'publicTransportAccess', 'label': 'Public Transport', 'icon': Icons.directions_bus},
  {'key': 'breakfastIncluded', 'label': 'Breakfast', 'icon': Icons.free_breakfast},
  {'key': 'lunchIncluded', 'label': 'Lunch', 'icon': Icons.lunch_dining},
  {'key': 'dinnerIncluded', 'label': 'Dinner', 'icon': Icons.restaurant},
  {'key': 'tubAvailable', 'label': 'Tub', 'icon': Icons.bathtub},
  {'key': 'swimmingPool', 'label': 'Pool', 'icon': Icons.pool},
];

 Future<String> getApiDomain() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('apiDomain') ?? 'http://167.172.73.168:8081';
}

Future<void> fetchDetail() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');

  // final response = await http.get(
  //   Uri.parse('http://167.172.73.168:8081/api/location/fetch?id=${widget.id}'),
  //   headers: {
  //     'Content-Type': 'application/json',
  //     'Cookie': 'token=$token',
  //   },
  // );

  final baseUrl = await getApiDomain();
  final response = await http.get(
    Uri.parse('$baseUrl/api/location/fetch?id=${widget.id}'),
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'token=$token',
    },
  );

  print('📨 Raw response body: ${response.body}');

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);
    final data = json['data'];

    final List imageList = data['images'] ?? [];

    setState(() {
      _id = data['id'];
      _title = data['name'];
      _description = data['description'];
      _category = data['category'];
      _interest = data['interest'] ?? '';
      _address = data['address'];
      _budget = data['budget'];
      _publicTransport = data['publicTransportAccess'] ?? false;
      _breakfastIncluded = data['breakfastIncluded'] ?? false;
      _lunchIncluded = data['lunchIncluded'] ?? false;
      _tubAvailable = data['tubAvailable'] ?? false;
      _wifi = data['wifiAvailable'] ?? false;
      _parking = data['parkingAvailable'] ?? false;
      _dinner = data['dinnerIncluded'] ?? false;
      _pool = data['swimmingPool'] ?? false;
      _pet = data['petFriendly'] ?? false;
      _latitude = data['latitude']?.toDouble() ?? 0.0;
      _longitude = data['longitude']?.toDouble() ?? 0.0;
      _rating = data['rating'];
    });

    // ✅ Fetch image if exists
    _imageBytesList.clear();

    for (var imageId in imageList) {
      final imageResponse = await http.get(
        Uri.parse('$baseUrl/api/file/fetch?id=$imageId'),
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'token=$token',
        },
      );

      if (imageResponse.statusCode == 200) {
        setState(() {
          _imageBytesList.add(imageResponse.bodyBytes);
        });
      } else {
        print("❌ Failed to fetch image ID $imageId: ${imageResponse.statusCode}");
      }
    }
 
    fetchSuggestedLocations(); 

    print('📌 Suggested locations count: ${_suggestedLocations.length}');



    print('✅ Detail data: $data');
    checkIfFavorited();
  } else {
    print('❌ Failed to fetch detail: ${response.statusCode}');
  }
}

Future<void> fetchSuggestedLocations() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');

  final String currentLocationId = _id;
  final double roundedRating = (_rating * 2).round() / 2; 
  final baseUrl = await getApiDomain();
  
// for (var rating in ratingRange) {
  final url = Uri.parse(
    '$baseUrl/api/location/list?category=$_category&budget=$_budget&style=$_interest&rating=$roundedRating&suggest=true&size=2&page=0'
  );

  print("🎯 Fetching suggestions from: $url");

  final response = await http.get(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'token=$token',
    },
  );

  if (response.statusCode == 200) {
  final json = jsonDecode(response.body);

  final List<dynamic>? rawList = json['dataList'];
  
  if (rawList == null || rawList.isEmpty) {
    print("ℹ️ No suggested locations found.");
    setState(() {
      _suggestedLocations = [];
    });
    return;
  }

  final suggestions = List<Map<String, dynamic>>.from(rawList);

  setState(() {
    _suggestedLocations = suggestions
        .where((loc) => loc['id'].toString() != widget.id)
        .take(2)
        .toList();
  });
}
}

List<Map<String, dynamic>> get activeFacilities {
  return allFacilities.where((facility) {
    final key = facility['key'];
    switch (key) {
      case 'wifiAvailable':
        return _wifi;
      case 'parkingAvailable':
        return _parking;
      case 'petFriendly':
        return _pet;
      case 'publicTransportAccess':
        return _publicTransport;
      case 'breakfastIncluded':
        return _breakfastIncluded;
      case 'lunchIncluded':
        return _lunchIncluded;
      case 'dinnerIncluded':
        return _dinner;
      case 'tubAvailable':
        return _tubAvailable;
      case 'swimmingPool':
        return _pool;
      default:
        return false;
    }
  }).toList();
}

Future<Uint8List?> fetchSuggestionImage(String imageId) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final response = await http.get(
    Uri.parse('http://167.172.73.168:8081/api/file/fetch?id=$imageId'),
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'token=$token',
    },
  );
  return response.statusCode == 200 ? response.bodyBytes : null;
}

Future<void> addToFavourite() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final baseUrl = await getApiDomain();
  print('🪪 Token: $token');
  // final url = Uri.parse('http://167.172.73.168:8081/api/favourite/add');
  final url = Uri.parse('$baseUrl/api/favourite/add');

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'active=false; token=$token'
    },
    body: jsonEncode({
      'data': {'locationId': widget.id}
    }),
  );

  print('📩 widget id: ${widget.id}');


  if (response.statusCode == 200) {
    setState(() {
      isFavorited = true;
    });
    print('✅ Added to favorites!');
  } else {
    print('❌ Failed to add to favorites: ${response.statusCode}');
      print('📩 Body: ${response.body}');
  }
}
Future<void> removeFromFavourite() async {
  if (favouriteId == null) {
    print("⚠ No favouriteId found — cannot remove.");
    return;
  }
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final baseUrl = await getApiDomain();
  // final url = Uri.parse('http://167.172.73.168:8081/api/favourite/delete');
  final url = Uri.parse('$baseUrl/api/favourite/delete');
  final request = http.Request("DELETE", url);
  request.headers.addAll({
    'Content-Type': 'application/json',
    'Cookie': 'token=$token',
  });

  request.body = jsonEncode({
    // "data": {"id": widget.id.toString()},
    "data": {"id": favouriteId}, // use favourite record ID
  });

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  if (response.statusCode == 200) {
    setState(() {
      isFavorited = false;
      favouriteId = null;
    });

    print('✅ Removed from favorites!');

  } else {
    print('❌ Failed to remove from favorites: ${response.statusCode}');
    print('📩 Body: ${response.body}');
  }
}

void toggleFavourite() {
  if (isFavorited) {
    removeFromFavourite();
  } else {
    addToFavourite();
  }
}
String? favouriteId;
Future<void> checkIfFavorited() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final baseUrl = await getApiDomain();
  // final url = Uri.parse('http://167.172.73.168:8081/api/favourite/list');
  final url = Uri.parse('$baseUrl/api/favourite/list');
  final response = await http.get(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'active=false; token=$token',
    },
  );

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);
    final List<dynamic> favList = json['dataList'];

    // Check if this locationId exists in the list
    // final isFav = favList.any((fav) => fav['locationId'].toString() == widget.id.toString());
    final favItem = favList.firstWhere(
      (fav) => fav['locationId'].toString() == widget.id.toString(),
      orElse: () => null,
    );

    setState(() {
      // isFavorited = isFav;
      isFavorited = favItem != null;
      favouriteId = favItem?['id']?.toString(); // store the favourite record ID
    });

    print('✅ Is Favorited: $isFavorited');
  } else {
    print('❌ Failed to check favourites: ${response.statusCode}');
  }
}


@override
void initState() {
  super.initState();
  print('📦 DetailPage loaded with ID: ${widget.id}'); 
  fetchDetail(); 
}
 Widget _buildImageCarousel() {
  if (_imageBytesList.isEmpty) {
    return Container(
      width: double.infinity,
      height: 300,
      color: Colors.grey[300],
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  PageController _pageController = PageController();
  int _currentIndex = 0;

  return StatefulBuilder(builder: (context, setInnerState) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 300,
          width: double.infinity,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _imageBytesList.length,
            onPageChanged: (index) {
              setInnerState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Image.memory(
                _imageBytesList[index],
                fit: BoxFit.cover,
              );
            },
          ),
        ),

        // ⬅️ Left arrow container
        if (_imageBytesList.length > 1)
          Positioned(
            left: 10,
            child: GestureDetector(
              onTap: () {
                if (_currentIndex > 0) {
                  _pageController.previousPage(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              },
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),

        // ➡️ Right arrow container
        if (_imageBytesList.length > 1)
          Positioned(
            right: 10,
            child: GestureDetector(
              onTap: () {
                if (_currentIndex < _imageBytesList.length - 1) {
                  _pageController.nextPage(
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              },
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
      ],
    );
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 1.0),
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 15, right: 15),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 300,
                    width: double.infinity,
                    child: _buildImageCarousel(),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Row(
                    children: [
                      // Love Icon Button
                      IconButton(
                        icon: Icon(
                          isFavorited ? Icons.favorite : Icons.favorite_border,
                          color: isFavorited ? Colors.red : Colors.white,
                          size: 38,
                        ),
                        onPressed: toggleFavourite,
                      ),
                      SizedBox(width: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 20, right: 15, top: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      _category,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: appTheme.colorFF0F4C,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'View Map',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 1),
                      GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MapViewPage(
                              latitude: _latitude,
                              longitude: _longitude,
                              locationName: _title,
                            ),
                          ),
                        );
                      },
                      child: Icon(
                        Icons.location_pin,
                        size: 30,
                        color: Colors.redAccent,
                      ),
                    ),

                    ],
                  ),
                ],
              ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: Colors.amber, // Gold color
                      size: 20,
                    ),
                    SizedBox(width: 4),
                    Text(
                       _rating.toStringAsFixed(1),
                      style: TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(width: 6), 
                    GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RatingPage(
                            accountId: widget.accountId,
                            locationId: widget.id,
                            locationName: _title,
                          ),
                        ),
                      ).then((_) {
                        // Refresh data AFTER returning from RatingPage
                        fetchDetail();
                      });
                    },
                    child: Text(
                      '(Reviews)',
                      style: TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                        fontSize: 14,
                      ),
                    ),
                  )
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  _title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  _description,
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 12),
                if (activeFacilities.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Facilities',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: activeFacilities
                        .map((facility) => SizedBox(
                              width: MediaQuery.of(context).size.width / 3 - 20,
                              child: facilityCard(facility['icon'], facility['label']),
                            ))
                        .toList(),
                  ),
                ],
                buildSuggestionSection(),
              ]
          ),
          ),
        ]
      ),
        )
        ),
      );
      
  }
  Widget buildSuggestionSection() {
  if (_suggestedLocations.isEmpty) return SizedBox();

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 20),
      const Text(
        'Suggestions For You',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 10),
      ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: _suggestedLocations.length,
        itemBuilder: (context, index) {
          final item = _suggestedLocations[index];
          final List<dynamic> images = item['images'] ?? [];
          final imageId = images.isNotEmpty ? images[0] : '';
          final rating = item['rating']?.toDouble() ?? 0.0;

          return FutureBuilder<Uint8List?>(
            future: fetchSuggestionImage(imageId),
            builder: (context, snapshot) {
              return GestureDetector(
                onTap: () {
                  final locationId = item['id'].toString();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailPage(
                        id: locationId,
                        accountId: widget.accountId,
                      ),
                    ),
                  );
                },
                child: Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        child: snapshot.hasData
                            ? Image.memory(snapshot.data!, height: 180, width: double.infinity, fit: BoxFit.cover)
                            : Container(height: 180, width: double.infinity, color: Colors.grey[300]),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(rating.toStringAsFixed(1)),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      )
    ],
  );
}
}
Widget facilityCard(IconData icon, String label) {
  return Card(
    shadowColor: Colors.black,
    color: const Color.fromARGB(175, 174, 215, 249),
    child: SizedBox(
      height: 90,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: Colors.white),
            SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

