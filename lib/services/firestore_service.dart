import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 🔥 Create user
  Future<void> createUser({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _db.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
    });
  }

  // 🔥 Update location
  Future<void> updateLocation({
    required String uid,
    required double lat,
    required double lng,
  }) async {
    await _db.collection('locations').doc(uid).set({
      'lat': lat,
      'lng': lng,
      'updatedAt': FieldValue.serverTimestamp(),
      'isSharing': true,
    });
  }

  Stream<List<Map<String, dynamic>>> getAllUsersWithLocations() {
  return _db.collection('locations').snapshots().asyncMap((snapshot) async {
    List<Map<String, dynamic>> result = [];

    for (var doc in snapshot.docs) {
      final uid = doc.id;
      final loc = doc.data();

      if (loc['lat'] == null || loc['lng'] == null) continue;

      final userDoc = await _db.collection('users').doc(uid).get();
      final userData = userDoc.data();

      result.add({
        'uid': uid,
        'lat': loc['lat'],
        'lng': loc['lng'],
        'name': userData?['name'] ?? 'User',
      });
    }

    return result;
  });
}
}