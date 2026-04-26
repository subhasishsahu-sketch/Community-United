import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --------------------------------------------------
  // CREATE EMERGENCY
  // --------------------------------------------------
  Future<void> createEmergency({
    required String type, // fire | medical | accident
    required double latitude,
    required double longitude,
    String? description,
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

  // --------------------------------------------------
  // GET ACTIVE EMERGENCIES (AUTO EXPIRE AFTER 30 MIN)
  // --------------------------------------------------
  Stream<QuerySnapshot> getActiveEmergencies() {
    final thirtyMinutesAgo = Timestamp.fromDate(
      DateTime.now().subtract(const Duration(minutes: 30)),
    );

    return _firestore
        .collection('emergencies')
        .where('status', isEqualTo: 'active')
        .where('createdAt', isGreaterThan: thirtyMinutesAgo)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
