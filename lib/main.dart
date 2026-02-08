import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'services/emergency_service.dart';
import 'services/location_service.dart';

import 'screens/map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CommunityUnitedApp());
}

// =======================================================
// ROOT APP
// =======================================================
class CommunityUnitedApp extends StatelessWidget {
  const CommunityUnitedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Community United',
      theme: ThemeData(primarySwatch: Colors.red),
      home: const HomeScreen(),
    );
  }
}

// =======================================================
// HOME SCREEN
// =======================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  double _opacity = 1.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final offset = _scrollController.offset;
      setState(() {
        _opacity = (1 - offset / 80).clamp(0.0, 1.0);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ===================== APP BAR =====================
      appBar: AppBar(
        centerTitle: true,
        elevation: 6,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.red.shade900,
                Colors.red.shade600,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.groups, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Community United',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
      ),

      // ===================== BODY =====================
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                const SizedBox(height: 80),

                // 🔴 ALERT BUTTON
                Opacity(
                  opacity: _opacity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 22,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EmergencyTypeScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'ALERT',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // 🗺️ MAP (REPLACES THE BUTTON)
                SizedBox(
                  height: 300,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: const MapScreen(),
                  ),
                ),

                const SizedBox(height: 40),

                // -------- ABOUT SECTION --------
                const Text(
                  'Why Community United?',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                const Text(
                  'In emergencies such as fires, accidents, or medical situations, '
                  'people nearby can often help faster than official services.\n\n'
                  'Community United allows anyone to instantly alert people in the '
                  'surrounding area so help arrives within minutes, not hours.\n\n'
                  'This platform empowers communities to respond together before '
                  'a situation becomes severe.',
                  style: TextStyle(fontSize: 16, height: 1.6),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// EMERGENCY TYPE SCREEN
// =======================================================
class EmergencyTypeScreen extends StatelessWidget {
  const EmergencyTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EmergencyService emergencyService = EmergencyService();
    final LocationService locationService = LocationService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Emergency'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            emergencyButton(
              context,
              '🔥 Fire',
              () async {
                final pos = await locationService.getCurrentLocation();
                await emergencyService.createEmergency(
                  type: 'fire',
                  latitude: pos.latitude,
                  longitude: pos.longitude,
                  description: 'Fire emergency reported',
                );
              },
            ),
            const SizedBox(height: 15),
            emergencyButton(
              context,
              '🚑 Medical',
              () async {
                final pos = await locationService.getCurrentLocation();
                await emergencyService.createEmergency(
                  type: 'medical',
                  latitude: pos.latitude,
                  longitude: pos.longitude,
                  description: 'Medical emergency',
                );
              },
            ),
            const SizedBox(height: 15),
            emergencyButton(
              context,
              '🚗 Accident',
              () async {
                final pos = await locationService.getCurrentLocation();
                await emergencyService.createEmergency(
                  type: 'accident',
                  latitude: pos.latitude,
                  longitude: pos.longitude,
                  description: 'Accident reported',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget emergencyButton(
    BuildContext context,
    String text,
    Future<void> Function() onPressed,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          await onPressed();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$text alert sent')),
          );
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
        child: Text(text, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}
