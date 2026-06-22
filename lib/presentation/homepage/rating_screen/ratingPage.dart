import 'dart:convert';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:mobile_travel_app/core/app_export.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RatingPage extends StatefulWidget {
   final String locationId;
  final String locationName;
  final String accountId;
  RatingPage({Key? key, required this.locationId,
    required this.locationName, required this.accountId,}) : super(key: key);
  
  @override
  _RatingPageState createState() => _RatingPageState();
}

class _RatingPageState extends State<RatingPage> {
  double averageRating = 0.0;
  int totalReviews = 0;
  Map<int, int> ratingCounts = {
    5: 0,
    4: 0,
    3: 0,
    2: 0,
    1: 0,
  };

Future<String> _getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final domain = prefs.getString('apiDomain') ?? '';
    return domain.isNotEmpty ? domain : 'http://167.172.73.168:8081'; // fallback
  }


void _showDebugDialog(String title, String message) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Text(message),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    ),
  );
}


Future<void> _submitReview({
  required String accountId,
  required String locationId,
  required int rating,
  required String comment,
  required bool isRecommended,
}) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken'); // Use your stored JWT token
  final baseUrl = await _getBaseUrl();
  // final url = Uri.parse('http://167.172.73.168:8081/api/review/create');
  final url = Uri.parse('$baseUrl/api/review/create');

  final body = jsonEncode({
    "data": {
      "accountId": widget.accountId,
      "locationId": widget.locationId,
      "rating": rating,
      "comment": comment,
      "isRecommended": isRecommended,
    }
  });

  try {
    final resp = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Cookie': 'active=false; token=$token'
        
      },
      body: body,
    );

    if (resp.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Review submitted successfully!")),
      );
      // Refresh reviews & update location rating
      await fetchReviews();
      await updateLocationRating(averageRating);
    } else {
      print("❌ Failed: ${resp.statusCode}");
      print("Response: ${resp.body}");
        _showDebugDialog(
          "Review Submission Failed",
          "Status: ${resp.statusCode}\nBody: ${resp.body}\nToken: $token",
        );
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text("Failed to submit review")),
      // );
      // ScaffoldMessenger.of(context).showSnackBar(
      // SnackBar(
      //   content: Text(
      //     "Failed to submit review: ${resp.statusCode} - ${resp.body}, ${token}, ${baseUrl}",
      //     maxLines: 3,
      //   ),
      //   backgroundColor: Colors.red,
      // ),
    // );
    }
  } catch (e) {
    print("❌ Error: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Error occurred submitting review")),
    );
  }
}

Future<void> fetchReviews() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final locationId = widget.locationId;
  final baseUrl = await _getBaseUrl();
  final url = Uri.parse(
    // 'http://167.172.73.168:8081/api/review/list?locationId=$locationId',
    '$baseUrl/api/review/list?locationId=$locationId',
  );

  final response = await http.get(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'active=false; token=$token',
    },
  );

  print('📥 Response status: ${response.statusCode}');
  print('📥 Response body: ${response.body}');

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);
    final List<dynamic> reviews = json['dataList'];

    setState(() {
      fetchedReviews = reviews.map((r) => {
        'name': r['accountName'] ?? 'Anonymous',
        'rating': r['rating'],
        'time': DateFormat('yyyy-MM-dd HH:mm').format(
          DateTime.fromMillisecondsSinceEpoch(r['createdAt']),
        ),
        'text': r['comment'] ?? null,
        'avatar': 'https://i.pravatar.cc/150?u=${r['accountId']}',
      }).toList();
    });

    totalReviews = fetchedReviews.length;
    double totalRating = 0.0;
    ratingCounts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

    for (var r in fetchedReviews) {
      final rating = r['rating'];
      totalRating += rating;
      if (ratingCounts.containsKey(rating)) {
        ratingCounts[rating] = ratingCounts[rating]! + 1;
      }
    }
    averageRating = totalReviews > 0 ? totalRating / totalReviews : 0.0;

    print('✅ Reviews loaded: ${fetchedReviews.length}');
  } else {
    print("❌ Failed to fetch reviews: ${response.statusCode}");
    print("Response: ${response.body}");
  }
}

List<Map<String, dynamic>> fetchedReviews = [];

Future<Map<String, dynamic>?> fetchLocationDetails() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final baseUrl = await _getBaseUrl();
  // final url = Uri.parse('http://167.172.73.168:8081/api/location/fetch?id=${widget.locationId}');
  
  final url = Uri.parse('$baseUrl/api/location/fetch?id=${widget.locationId}');
  final response = await http.get(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'token=$token',
    },
  );

print('Submitting to: $baseUrl/api/review/create');
print('Token: $token');

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);
    return json['data'];
  } else {
    print('❌ Failed to fetch location details: ${response.statusCode}');
    return null;
  }
}
Future<void> updateLocationRating(double newRating) async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('authToken');
  final baseUrl = await _getBaseUrl();
  // Fetch existing location details
  final locationData = await fetchLocationDetails();
  if (locationData == null) return;

  // Update the rating value
  locationData['rating'] = newRating;

  // final url = Uri.parse('http://167.172.73.168:8081/api/location/update');
  final url = Uri.parse('$baseUrl/api/location/update');

  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Cookie': 'token=$token',
    },
    body: jsonEncode({"data": locationData}),
  );

  if (response.statusCode == 200) {
    print('✅ Location updated with new rating: $newRating');
  } else {
    print('❌ Failed to update location: ${response.statusCode}');
    print('📩 Body: ${response.body}');
  }
}



@override
void initState() {
  super.initState();
  fetchReviews();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(),
        title: Text(widget.locationName),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Ratings Summary
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: ratingCounts.entries.map((entry) {
                        final star = entry.key;
                        final count = entry.value;
                        final percentage = totalReviews > 0 ? count / totalReviews : 0.0;
                        return Row(
                          children: [
                            Text('$star'),
                            const SizedBox(width: 4),
                            const Icon(Icons.star, size: 16, color: Colors.amber),
                            const SizedBox(width: 6),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: percentage,
                                backgroundColor: Colors.grey.shade300,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('($count)'),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    children: [
                      Text(
                        averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 40, fontWeight: FontWeight.bold),
                      ),
                      const Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star_border, color: Colors.amber, size: 20),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$totalReviews Reviews',
                        style: const TextStyle(color: Colors.grey),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
          fetchedReviews.isEmpty
            ? const Expanded(
                child: Center(
                  child: Text("No reviews yet."),
                ),
              )
            :Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: fetchedReviews.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final review = fetchedReviews[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(review['avatar']),
                  ),
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(review['name']),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: List.generate(
                          review['rating'],
                          (i) => const Icon(Icons.star,
                              size: 16, color: Colors.amber),
                        ),
                      ),
                      Text(
                        review['time'],
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(review['text'] ?? 'No comment'),
                    ],
                  ),
                  // trailing: const Icon(Icons.more_vert),
                );
              },
            ),
          ),

          // Write Review Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: GestureDetector(
          onTap: () {
            _showReviewDialog(context);
          },
          child: Container(
            width: 328.h,
            height: 51.h,
            decoration: BoxDecoration(
              color: appTheme.colorFF0F4C,
              borderRadius: BorderRadius.circular(25.h),
            ),
            child: Center(
              child: Text(
                'Write Review',
                style: TextStyleHelper.instance.title16SemiBoldInter.copyWith(
                  color: appTheme.colorFFFFFF,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ),
            ),
          )
        ],
      ),
    );
  }
  void _showReviewDialog(BuildContext context) {
  double selectedRating = 4;
  String? comment;
  bool isRecommended = false;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder( // To allow local state update
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: const Text("Write a Review"),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Your Rating"),
                  const SizedBox(height: 8),
                  RatingBar.builder(
                    initialRating: selectedRating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    itemSize: 30,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 2),
                    itemBuilder: (context, _) =>
                        const Icon(Icons.star, color: Colors.amber),
                    onRatingUpdate: (rating) {
                      setState(() {
                        selectedRating = rating;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text("Your Comment"),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: appTheme.colorFF0F4C, width: 1.5),
                      borderRadius: BorderRadius.circular(25.h),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: TextField(
                      maxLines: 3,
                      onChanged: (value) => comment = value,
                      decoration: const InputDecoration.collapsed(
                        hintText: "Write something...",
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Recommend this place?"),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isRecommended = true;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isRecommended
                              ? appTheme.colorFF0F4C
                              : Colors.grey.shade300,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text("Yes", style: TextStyle(color: Colors.white)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isRecommended = false;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: !isRecommended
                              ? appTheme.colorFF0F4C
                              : Colors.grey.shade300,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text("No", style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: appTheme.colorFF0F4C,
                ),
                onPressed: () async {
                  Navigator.pop(context); // Close the dialog first
                  await _submitReview(
                    accountId: widget.accountId,
                    locationId: widget.locationId,
                    rating: selectedRating.toInt(),
                    comment: comment?.trim() ?? '',
                    isRecommended: isRecommended,
                  );
                  Navigator.pop(context, true); // Pop RatingPage and signal refresh
                },

                child: const Text("Submit"),
              ),
            ],
          );
        },
      );
    },
  );
}
}