import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/emergency_service.dart';
import '../services/location_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final EmergencyService emergencyService = EmergencyService();
  final LocationService locationService = LocationService();

  bool _veryNearAlertShown = false;

  // Marker color by emergency type
  BitmapDescriptor _markerColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueRed,
        );
      case 'medical':
        return BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueAzure,
        );
      case 'accident':
        return BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueOrange,
        );
      default:
        return BitmapDescriptor.defaultMarker;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Emergencies'),
        centerTitle: true,
      ),

      // STEP 1 — GET USER LOCATION
      body: FutureBuilder(
        future: locationService.getCurrentLocation(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userPos = userSnapshot.data!;

          // STEP 2 — LISTEN TO EMERGENCIES
          return StreamBuilder<QuerySnapshot>(
            stream: emergencyService.getActiveEmergencies(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final Set<Marker> markers = {};

              // USER LOCATION MARKER (BLUE)
              markers.add(
                Marker(
                  markerId: const MarkerId('user_location'),
                  position: LatLng(
                    userPos.latitude,
                    userPos.longitude,
                  ),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueBlue,
                  ),
                  infoWindow: const InfoWindow(
                    title: 'You are here',
                  ),
                ),
              );

              // LOOP THROUGH EMERGENCIES
              for (var doc in snapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;

                final double distanceKm =
                    locationService.calculateDistance(
                  userPos.latitude,
                  userPos.longitude,
                  data['latitude'],
                  data['longitude'],
                );

                // STEP 6.1 — IGNORE FAR EMERGENCIES (> 3 km)
                if (distanceKm > 3) continue;

                // STEP 6.3 — AUTO ALERT IF VERY NEAR (≤ 1 km)
                if (distanceKm <= 1 && !_veryNearAlertShown) {
                  _veryNearAlertShown = true;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('🚨 Emergency Nearby'),
                        content: const Text(
                          'An emergency is within 1 km of your location.\n'
                          'If you are safe, please consider helping.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  });
                }

                // DISTANCE LABEL
                String label =
                    distanceKm <= 1 ? 'Very Near' : 'Near';

                // ADD EMERGENCY MARKER
                markers.add(
                  Marker(
                    markerId: MarkerId(doc.id),
                    position: LatLng(
                      data['latitude'],
                      data['longitude'],
                    ),
                    icon: _markerColor(data['type']),
                    infoWindow: InfoWindow(
                      title:
                          '${data['type'].toString().toUpperCase()} • $label',
                      snippet:
                          '${(distanceKm * 1000).toStringAsFixed(0)} meters away',
                    ),
                  ),
                );
              }

              // STEP 3 — SHOW MAP
              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    userPos.latitude,
                    userPos.longitude,
                  ),
                  zoom: 13,
                ),
                markers: markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
              );
            },
          );
        },
      ),
    );
  }
}
