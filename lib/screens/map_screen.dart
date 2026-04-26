import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? _userLocation;
  final Distance _distance = const Distance();

  // ---------------------------
  // GET USER LOCATION
  // ---------------------------
  Future<void> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission =
        await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      _userLocation =
          LatLng(position.latitude, position.longitude);
    });
  }

  // ---------------------------
  // DISTANCE LABEL
  // ---------------------------
  String _distanceLabel(double km) {
    if (km <= 1) return "Very Near";
    if (km <= 3) return "Near";
    return "Far";
  }

  Color _markerColor(String type) {
    switch (type) {
      case 'fire':
        return Colors.red;
      case 'medical':
        return Colors.blue;
      case 'accident':
        return Colors.orange;
      default:
        return Colors.black;
    }
  }

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  @override
  Widget build(BuildContext context) {
    if (_userLocation == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Nearby Emergencies"),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('emergencies')
            .where('status', isEqualTo: 'active')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          List<Marker> markers = [];

          // USER LOCATION MARKER
          markers.add(
            Marker(
              point: _userLocation!,
              width: 60,
              height: 60,
              child: const Icon(
                Icons.my_location,
                color: Colors.green,
                size: 35,
              ),
            ),
          );

          // EMERGENCY MARKERS
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;

            double lat = data['latitude'];
            double lng = data['longitude'];
            String type = data['type'];

            final LatLng emergencyLocation =
                LatLng(lat, lng);

            double meters = _distance(
                _userLocation!, emergencyLocation);

            double km = meters / 1000;

            markers.add(
              Marker(
                point: emergencyLocation,
                width: 70,
                height: 70,
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => Container(
                        padding:
                            const EdgeInsets.all(16),
                        height: 180,
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "${km.toStringAsFixed(2)} km away",
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _distanceLabel(km),
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.location_on,
                    color: _markerColor(type),
                    size: 40,
                  ),
                ),
              ),
            );
          }

          return FlutterMap(
            options: MapOptions(
              initialCenter: _userLocation!,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName:
                    "com.example.community_united",
              ),
              MarkerLayer(markers: markers),
            ],
          );
        },
      ),
    );
  }
}
