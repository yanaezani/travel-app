import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_travel_app/presentation/homepage/detail_page/detail_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavouritePage extends StatefulWidget {
  final Map<String, dynamic> userProfile;
  const FavouritePage({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<FavouritePage> createState() => _FavouritePageState();
}

class _FavouritePageState extends State<FavouritePage> {
  List<Map<String, dynamic>> favouriteItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
     final domain = prefs.getString('apiDomain');
    // final url = Uri.parse('http://167.172.73.168:8081/api/favourite/list');
    final url = Uri.parse('$domain/api/favourite/list');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Cookie': 'active=false; token=$token',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List favList = json['dataList'] ?? [];

        final List<Map<String, dynamic>> fetchedItems = [];

        for (var fav in favList) {
          final locationId = fav['locationId'];
          final detailResp = await http.get(
            // Uri.parse('http://167.172.73.168:8081/api/location/fetch?id=$locationId'),
            Uri.parse('$domain/api/location/fetch?id=$locationId'),
            headers: {
              'Content-Type': 'application/json',
              'Cookie': 'active=false; token=$token',
            },
          );

          if (detailResp.statusCode == 200) {
            final locationData = jsonDecode(detailResp.body)['data'];
            final List? imageList = locationData['images'];
            Uint8List? imageBytes;

            // Fetch image bytes if exists
            if (imageList != null && imageList.isNotEmpty) {
              final imageId = imageList.first;
              final imageResponse = await http.get(
                // Uri.parse('http://167.172.73.168:8081/api/file/fetch?id=$imageId'),
                Uri.parse('$domain/api/file/fetch?id=$imageId'),
                headers: {
                  'Content-Type': 'application/json',
                  'Cookie': 'token=$token',
                },
              );

              if (imageResponse.statusCode == 200) {
                imageBytes = imageResponse.bodyBytes;
              } else {
                print("❌ Failed to fetch image for ID: $locationId");
              }
            }

            fetchedItems.add({
              'id': locationData['id'].toString(),
              'title': locationData['name'],
              'category': locationData['category'],
              'interest': locationData['interest'] ?? '',
              'imageBytes': imageBytes,
            });
          }
        }

        if (!mounted) return;
        setState(() {
          favouriteItems = fetchedItems;
          _isLoading = false;
        });
      } else {
        print('❌ Failed to fetch favourites: ${response.statusCode}');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('❌ Error loading favourites: $e');
      setState(() => _isLoading = false);
    }
  }

  String _getFallbackImage(String? interest) {
    switch (interest?.toLowerCase()) {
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
        title: Row(
          children: const [
            Icon(Icons.favorite, color: Colors.black),
            SizedBox(width: 8),
            Text(
              'Your Favourite',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : favouriteItems.isEmpty
              ? const Center(child: Text("No favourites yet!"))
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: GridView.builder(
                    itemCount: favouriteItems.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemBuilder: (context, index) {
                      final item = favouriteItems[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPage(
                                id: item['id'],
                                accountId: widget.userProfile['id'].toString(),
                              ),
                            ),
                          ).then((_) {
                          // 🔄 Refresh favourites when coming back
                          _loadFavourites();
                        });
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              item['imageBytes'] != null
                                  ? Image.memory(
                                      item['imageBytes'],
                                      fit: BoxFit.cover,
                                    )
                                  : Image.network(
                                      _getFallbackImage(item['interest']),
                                      fit: BoxFit.cover,
                                    ),
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  width: double.infinity,
                                  color: Colors.black.withOpacity(0.4),
                                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                                  child: Text(
                                    item['title'], // <-- make sure it's 'title' not 'name'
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
    );
  }
}
