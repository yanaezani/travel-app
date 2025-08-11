import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class MapViewPage extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String locationName;

  const MapViewPage({
    Key? key,
    required this.latitude,
    required this.longitude,
    required this.locationName,
  }) : super(key: key);

  @override
  State<MapViewPage> createState() => _MapViewPageState();
}

class _MapViewPageState extends State<MapViewPage> {
  late GoogleMapController _mapController;
  Position? _currentPosition;
  double? _distanceInKm;

  Future<void> _requestLocationPermission() async {
    var status = await Permission.location.status;
    if (!status.isGranted) {
      await Permission.location.request();
    }
  }

  Future<void> _getCurrentLocationAndCalculateDistance() async {
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      if (_currentPosition != null) {
        double distance = Geolocator.distanceBetween(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          widget.latitude,
          widget.longitude,
        );

        setState(() {
          _distanceInKm = distance / 1000; // convert to KM
        });
      }
    } catch (e) {
      print("❌ Failed to get current location: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _requestLocationPermission().then((_) {
      _getCurrentLocationAndCalculateDistance();
    });
  }

  @override
  Widget build(BuildContext context) {
    final LatLng fallbackLocation = const LatLng(3.1390, 101.6869); // KL
    final LatLng targetLocation = (widget.latitude == 0.0 && widget.longitude == 0.0)
        ? fallbackLocation
        : LatLng(widget.latitude, widget.longitude);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const SizedBox(width: 8),
            Text(
              widget.locationName,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: (controller) => _mapController = controller,
            myLocationEnabled: true,
            initialCameraPosition: CameraPosition(
              target: targetLocation,
              zoom: 14,
            ),
            markers: {
              Marker(
                markerId: const MarkerId('locationMarker'),
                position: targetLocation,
                infoWindow: const InfoWindow(title: 'Destination'),
              ),
            },
          ),
          if (_distanceInKm != null)
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
                ),
                child: Text(
                  "📍 Your distance to ${widget.locationName}: ${_distanceInKm!.toStringAsFixed(2)} km",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
