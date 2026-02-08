import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/emergency_service.dart';

class EmergencyListScreen extends StatelessWidget {
  const EmergencyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EmergencyService emergencyService = EmergencyService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Emergencies'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: emergencyService.getActiveEmergencies(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No active emergencies 🚑',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final emergencies = snapshot.data!.docs;

          return ListView.builder(
            itemCount: emergencies.length,
            itemBuilder: (context, index) {
              final data = emergencies[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ListTile(
                  leading: Icon(
                    data['type'] == 'fire'
                        ? Icons.local_fire_department
                        : data['type'] == 'medical'
                            ? Icons.medical_services
                            : Icons.car_crash,
                    color: Colors.red,
                  ),
                  title: Text(
                    data['type'].toString().toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Lat: ${data['latitude']}\nLng: ${data['longitude']}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
