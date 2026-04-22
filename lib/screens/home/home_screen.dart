import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/location_service.dart';
import '../../services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();
  final FirestoreService _firestore = FirestoreService();

  LatLng myLocation = LatLng(13.3409, 74.7421);

  @override
  void initState() {
    super.initState();
    _startTracking();
  }

  void _startTracking() async {
    await _locationService.init();

    final pos = await Geolocator.getCurrentPosition();

    final firstLoc = LatLng(pos.latitude, pos.longitude);

    setState(() {
      myLocation = firstLoc;
    });

    _mapController.move(firstLoc, 15);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _firestore.updateLocation(
        uid: user.uid,
        lat: pos.latitude,
        lng: pos.longitude,
      );
    }

    _locationService.getLocationStream().listen((position) {
      final newLoc = LatLng(position.latitude, position.longitude);

      setState(() {
        myLocation = newLoc;
      });

      _mapController.move(newLoc, 15);

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _firestore.updateLocation(
          uid: user.uid,
          lat: position.latitude,
          lng: position.longitude,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("FindMe"),
        backgroundColor: Colors.deepPurple,
      ),

      body: SizedBox.expand(
  child: StreamBuilder<List<Map<String, dynamic>>>(
    stream: _firestore.getAllUsersWithLocations(),
    builder: (context, snapshot) {
      final users = snapshot.data ?? [];

      return FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: myLocation,
          initialZoom: 15,
        ),
        children: [
          TileLayer(
            urlTemplate:
                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: 'com.example.findme',
          ),

          MarkerLayer(
            markers: users.map((user) {
              return Marker(
                point: LatLng(user['lat'], user['lng']),
                width: 100,
                height: 70,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
  user['name'],
  style: const TextStyle(color: Colors.white, fontSize: 12),
),
                    ),
                    const Icon(Icons.location_on,
                        color: Colors.deepPurple),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      );
    },
  ),
),
    );
  }
}

