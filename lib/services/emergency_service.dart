import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // CREATE EMERGENCY
  Future<void> createEmergency({
    required String type,           // fire | medical | accident
    required double latitude,
    required double longitude,
    String? description,            // OPTIONAL
  }) async {
    await _firestore.collection('emergencies').add({
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'description': description ?? '',
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // GET ACTIVE EMERGENCIES (REAL-TIME)
  Stream<QuerySnapshot> getActiveEmergencies() {
    return _firestore
        .collection('emergencies')
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
