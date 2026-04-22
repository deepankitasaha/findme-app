import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/location_service.dart';
import '../services/firestore_service.dart';

class LocationProvider extends ChangeNotifier {
  final _locationService = LocationService();
  final _firestore = FirestoreService();

  void startTracking() async {
    await _locationService.init();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _locationService.getLocationStream().listen((position) {
      _firestore.updateLocation(
        uid: user.uid,
        lat: position.latitude,
        lng: position.longitude,
      );
    });
  }
  
}