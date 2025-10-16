// DiscoverPage.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../homepage/detail_page/detail_page.dart';

class DiscoverPage extends StatefulWidget {
  final Map<String, dynamic> userProfile;
  const DiscoverPage({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  List<Map<String, dynamic>> destinations = [];
  bool _isLoading = true;
  String _searchQuery = '';
  // 🔹 Paging variables
  int _currentPage = 0;
  final int _pageSize = 10;
  bool _isFetchingMore = false;

  Future<String> _getBaseUrl() async {
      final prefs = await SharedPreferences.getInstance();
      final domain = prefs.getString('apiDomain') ?? '';
      return domain.isNotEmpty ? domain : 'http://167.172.73.168:8081'; // fallback
    }

  // 🔹 Scroll controller
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _loadDestinations();

    // Add listener for infinite scroll
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !_isFetchingMore &&
          !_isLoading) {
        _fetchMoreDestinations();
      }
    });
  }

  Future<void> _loadDestinations({bool append = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    final baseUrl = await _getBaseUrl();
    // final url = Uri.parse(
    //     'http://167.172.73.168:8081/api/location/list?page=$_currentPage&size=$_pageSize');
    final url = Uri.parse(
         '$baseUrl/api/location/list?page=$_currentPage&size=$_pageSize');
    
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
        final List dataList = json['dataList'] ?? [];
        final List<Map<String, dynamic>> loaded = [];

        for (var location in dataList) {
          final imageList = location['images'];
          final imageId =
              (imageList != null && imageList.isNotEmpty) ? imageList.first : null;

          Uint8List? imageBytes;
          if (imageId != null) {
            final imageResp = await http.get(
              Uri.parse('$baseUrl/api/file/fetch?id=$imageId'),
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
            'id': location['id'],
            'name': location['name'],
            'description': location['description'],
            'imageBytes': imageBytes,
            'interest': location['interest'],
          });
        }

        if (!mounted) return;
        setState(() {
          if (append) {
            destinations.addAll(loaded);
          } else {
            destinations = loaded;
          }
          _isLoading = false;
          _isFetchingMore = false;
        });
      } else {
        print('❌ Failed to load destinations');
        setState(() {
          _isLoading = false;
          _isFetchingMore = false;
        });
      }
    } catch (e) {
      print('❌ Error: $e');
      setState(() {
        _isLoading = false;
        _isFetchingMore = false;
      });
    }
  }

  // 🔹 Fetch next page
  Future<void> _fetchMoreDestinations() async {
    _isFetchingMore = true;
    _currentPage++;
    await _loadDestinations(append: true);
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
    // 🔹 Apply filtering before building the UI
    final filteredDestinations = destinations.where((item) {
      final name = item['name']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery);
    }).toList();
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        title: Row(
          children: const [
            Icon(Icons.explore, color: Colors.black),
            SizedBox(width: 8),
            Text(
              'Discover',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : destinations.isEmpty
              ? const Center(child: Text('No destinations added yet.'))
              : Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
              children: [
                // 🔹 Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: "Search",
                      border: InputBorder.none,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // 🔹 Destination Grid (use filteredDestinations instead of all)
                    Expanded(
                      child: GridView.builder(
                        controller: _scrollController,
                        itemCount: filteredDestinations.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.75,
                        ),
                        itemBuilder: (context, index) {
                          final item = filteredDestinations[index];
                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPage(
                                  id: item['id'],
                                  accountId: widget.userProfile['id'].toString(),
                                ),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  item['imageBytes'] != null
                                      ? Image.memory(item['imageBytes'],
                                          fit: BoxFit.cover)
                                      : Image.network(
                                          _getFallbackImage(item['interest']),
                                          fit: BoxFit.cover,
                                        ),
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      width: double.infinity,
                                      color: Colors.black.withOpacity(0.4),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8, horizontal: 8),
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
                  ],
                ),
              )
    );
  }
}
