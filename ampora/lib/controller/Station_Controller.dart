// import 'dart:async';
// import 'dart:convert';
// import 'dart:developer';
// import 'dart:io';
// import 'dart:ui';
// import 'package:ampora/modal/BatteryModal.dart';
// import 'package:ampora/modal/StationModal.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:http/http.dart' as http;

// class StationController {
//   List<Station> allStations = [];
//   List<Station> filteredStations = [];

//   bool charging = true;
//   bool swapping = true;
//   bool solar = true;
//   FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
//   FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
//   final String openRouteApiKey =
//       'eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6IjI4ZGIzMTFjYmI4YzQ4YzNhY2IyOWM2YjM2NDg3NWQ4IiwiaCI6Im11cm11cjY0In0=';

//   PolylinePoints polylinePoints = PolylinePoints(
//     apiKey: 'REMOVED_GOOGLE_API_KEY',
//   );
//   List<LatLng> polylineCoordinates = [];
//   Set<Polyline> polylines = {};

//   StreamSubscription<Position>? positionStream;

//   List<Battery> getAvailableBatteries(Station station) {
//     return station.batteries.where((b) => b.available > 0).toList();
//   }

//   // ---------------- Location Permission ----------------
//   Future<Position?> requestLocationPermission() async {
//     var status = await Permission.location.request();
//     if (!status.isGranted) return null;

//     bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) return null;

//     return await Geolocator.getCurrentPosition(
//       desiredAccuracy: LocationAccuracy.high,
//     );
//   }

//   // ---------------- Filter ----------------
//   void filterStations(String query) {
//     filteredStations =
//         allStations.where((station) {
//           final matchSearch = station.name.toLowerCase().contains(
//             query.toLowerCase(),
//           );

//           final matchType =
//               (station.isCharging && charging) ||
//               (station.isSwapping && swapping) ||
//               (station.isSolar && solar);

//           return matchSearch && matchType;
//         }).toList();
//   }

//   Future<void> drawRoute(LatLng start, LatLng end) async {
//     log("🚀 Drawing route with OpenRouteService");
//     log("From: $start");
//     log("To: $end");

//     final url =
//         'https://api.openrouteservice.org/v2/directions/driving-car'
//         '?start=${start.longitude},${start.latitude}'
//         '&end=${end.longitude},${end.latitude}';

//     try {
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {
//           'Authorization': openRouteApiKey,
//           'Content-Type': 'application/json',
//         },
//       );

//       log("📡 Response status: ${response.statusCode}");

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);

//         if (data['features'] != null && data['features'].isNotEmpty) {
//           final List coordinates =
//               data['features'][0]['geometry']['coordinates'];

//           // Note: OpenRoute returns [longitude, latitude]
//           polylineCoordinates =
//               coordinates
//                   .map<LatLng>((coord) => LatLng(coord[1], coord[0]))
//                   .toList();

//           polylines = {
//             Polyline(
//               polylineId: const PolylineId('route'),
//               points: polylineCoordinates,
//               width: 6,
//               color: const Color(0xFF00E5FF),
//             ),
//           };

//           log("✅ Route created with ${polylineCoordinates.length} points");
//         } else {
//           log("❌ No route found in response");
//         }
//       } else {
//         log("❌ API Error: ${response.statusCode}");
//         log("Response: ${response.body}");
//       }
//     } catch (e) {
//       log("❌ Exception while drawing route: $e");
//     }
//   }

//   // ✅ ---------------- Route Info with OpenRouteService ----------------
//   Future<Map<String, String>> getRouteInfo(
//     LatLng origin,
//     LatLng destination,
//   ) async {
//     log("📍 Getting route info from OpenRouteService");

//     final url =
//         'https://api.openrouteservice.org/v2/directions/driving-car'
//         '?start=${origin.longitude},${origin.latitude}'
//         '&end=${destination.longitude},${destination.latitude}';

//     try {
//       final response = await http.get(
//         Uri.parse(url),
//         headers: {
//           'Authorization': openRouteApiKey,
//           'Content-Type': 'application/json',
//         },
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);

//         if (data['features'] != null && data['features'].isNotEmpty) {
//           final summary = data['features'][0]['properties']['summary'];

//           final distanceKm = (summary['distance'] / 1000).toStringAsFixed(1);
//           final durationMin = (summary['duration'] / 60).round();

//           log("✅ Distance: $distanceKm km, Duration: $durationMin min");

//           return {'distance': '$distanceKm km', 'duration': '$durationMin min'};
//         }
//       } else {
//         log("❌ Route info error: ${response.statusCode}");
//       }
//     } catch (e) {
//       log("❌ Exception getting route info: $e");
//     }

//     return {'distance': '--', 'duration': '--'};
//   }

//   // ---------------- Live ETA Tracking ----------------
//   void startTrackingETA(
//     LatLng destination,
//     Function(String distance, String duration) callback,
//   ) {
//     positionStream = Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 10,
//       ),
//     ).listen((Position pos) async {
//       final info = await getRouteInfo(
//         LatLng(pos.latitude, pos.longitude),
//         destination,
//       );
//       callback(info['distance']!, info['duration']!);
//     });
//   }

//   void stopTrackingETA() {
//     positionStream?.cancel();
//   }

//   //----------------distance---------------------
//   double distanceInKm(LatLng from, LatLng to) {
//     final meters = Geolocator.distanceBetween(
//       from.latitude,
//       from.longitude,
//       to.latitude,
//       to.longitude,
//     );
//     return meters / 1000;
//   }

//   Map<MarkerId, double> distanceCache = {};

//   double getDistanceToStation(LatLng userPosition, Station station) {
//     if (!distanceCache.containsKey(station.markerID)) {
//       distanceCache[station.markerID] = distanceInKm(
//         userPosition,
//         station.position,
//       );
//     }
//     return distanceCache[station.markerID]!;
//   }

//   void clearDistanceCache() {
//     distanceCache.clear();
//   }

//   //FIREBASE

//   //Upload image
//   //Upload image
//   Future<void> uploadImage({
//     required String fileName,
//     required File selectedFile,
//   }) async {
//     log("Uploading image to Firebase...");
//     final ref = _firebaseStorage.ref().child("station_images/$fileName");
//     await ref.putFile(selectedFile);
//   }

//   //Download image
//   Future<String> downloadImage({required String fileName}) async {
//     log("Downloading image URL...");
//     final ref = _firebaseStorage.ref().child("station_images/$fileName");
//     String url = await ref.getDownloadURL();
//     return url;
//   }
//   // In StationController

//   // Fetch stations from Firestore
//   Future<List<Station>> getData({bool onlyApproved = true}) async {
//     log("Fetching stations from Firestore...");

//     List<Station> tempList = [];

//     try {
//       Query query = _firebaseFirestore.collection("StationDetails");

//       // Only approved stations for user app
//       if (onlyApproved) {
//         query = query.where('status', isEqualTo: true);
//       }

//       QuerySnapshot querySnapshot = await query.get();
//       log("Stations found: ${querySnapshot.docs.length}");

//       for (var doc in querySnapshot.docs) {
//         Station station = Station.fromMap(doc.data() as Map<String, dynamic>);
//         tempList.add(station);
//       }

//       log("Total stations loaded: ${tempList.length}");
//     } catch (e) {
//       log("Error fetching stations: $e");
//     }

//     return tempList;
//   }

//   // Load stations and set filtered list
//   Future<void> loadStationsFromFirebase({bool onlyApproved = true}) async {
//     log("Loading stations from Firebase (onlyApproved=$onlyApproved)");
//     allStations = await getData(onlyApproved: onlyApproved);
//     filteredStations = List.from(allStations);
//   }
// }
import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:ampora/modal/BatteryModal.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:flutter/services.dart';
import 'Database_Helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class StationController {
  List<Station> allStations = [];
  List<Station> filteredStations = [];

  bool charging = true;
  bool swapping = true;
  bool solar = true;

  FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
  DatabaseHelper _dbHelper = DatabaseHelper();

  final String openRouteApiKey =
      'eyJvcmciOiI1YjNjZTM1OTc4NTExMTAwMDFjZjYyNDgiLCJpZCI6IjI4ZGIzMTFjYmI4YzQ4YzNhY2IyOWM2YjM2NDg3NWQ4IiwiaCI6Im11cm11cjY0In0=';

  PolylinePoints polylinePoints = PolylinePoints(
    apiKey: 'REMOVED_GOOGLE_API_KEY',
  );
  List<LatLng> polylineCoordinates = [];
  Set<Polyline> polylines = {};

  StreamSubscription<Position>? positionStream;

  List<Battery> getAvailableBatteries(Station station) {
    return station.batteries.where((b) => b.available > 0).toList();
  }

  // ---------------- Location Permission ----------------
  Future<Position?> requestLocationPermission() async {
    var status = await Permission.location.request();
    if (!status.isGranted) return null;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // ---------------- Filter ----------------
  void filterStations(String query) {
    filteredStations =
        allStations.where((station) {
          final matchSearch = station.name.toLowerCase().contains(
            query.toLowerCase(),
          );

          final matchType =
              (station.isCharging && charging) ||
              (station.isSwapping && swapping) ||
              (station.isSolar && solar);

          return matchSearch && matchType;
        }).toList();
  }

  // ---------------- Route Drawing ----------------
  Future<void> drawRoute(LatLng start, LatLng end) async {
    log("🚀 Drawing route with OpenRouteService");
    log("From: $start");
    log("To: $end");

    final url =
        'https://api.openrouteservice.org/v2/directions/driving-car'
        '?start=${start.longitude},${start.latitude}'
        '&end=${end.longitude},${end.latitude}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': openRouteApiKey,
          'Content-Type': 'application/json',
        },
      );

      log("📡 Response status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['features'] != null && data['features'].isNotEmpty) {
          final List coordinates =
              data['features'][0]['geometry']['coordinates'];

          polylineCoordinates =
              coordinates
                  .map<LatLng>((coord) => LatLng(coord[1], coord[0]))
                  .toList();

          polylines = {
            Polyline(
              polylineId: const PolylineId('route'),
              points: polylineCoordinates,
              width: 6,
              color: Color(0xFF00E5FF),
            ),
          };

          log("✅ Route created with ${polylineCoordinates.length} points");
        } else {
          log("❌ No route found in response");
        }
      } else {
        log("❌ API Error: ${response.statusCode}");
        log("Response: ${response.body}");
      }
    } catch (e) {
      log("❌ Exception while drawing route: $e");
    }
  }

  // ---------------- Route Info ----------------
  Future<Map<String, String>> getRouteInfo(
    LatLng origin,
    LatLng destination,
  ) async {
    log("📍 Getting route info from OpenRouteService");

    final url =
        'https://api.openrouteservice.org/v2/directions/driving-car'
        '?start=${origin.longitude},${origin.latitude}'
        '&end=${destination.longitude},${destination.latitude}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': openRouteApiKey,
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['features'] != null && data['features'].isNotEmpty) {
          final summary = data['features'][0]['properties']['summary'];

          final distanceKm = (summary['distance'] / 1000).toStringAsFixed(1);
          final durationMin = (summary['duration'] / 60).round();

          log("✅ Distance: $distanceKm km, Duration: $durationMin min");

          return {'distance': '$distanceKm km', 'duration': '$durationMin min'};
        }
      } else {
        log("❌ Route info error: ${response.statusCode}");
      }
    } catch (e) {
      log("❌ Exception getting route info: $e");
    }

    return {'distance': '--', 'duration': '--'};
  }

  // ---------------- Live ETA Tracking ----------------
  void startTrackingETA(
    LatLng destination,
    Function(String distance, String duration) callback,
  ) {
    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position pos) async {
      final info = await getRouteInfo(
        LatLng(pos.latitude, pos.longitude),
        destination,
      );
      callback(info['distance']!, info['duration']!);
    });
  }

  void stopTrackingETA() {
    positionStream?.cancel();
  }

  // ---------------- Distance Calculation ----------------
  double distanceInKm(LatLng from, LatLng to) {
    final meters = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    return meters / 1000;
  }

  Map<MarkerId, double> distanceCache = {};

  double getDistanceToStation(LatLng userPosition, Station station) {
    if (!distanceCache.containsKey(station.markerID)) {
      distanceCache[station.markerID] = distanceInKm(
        userPosition,
        station.position,
      );
    }
    return distanceCache[station.markerID]!;
  }

  void clearDistanceCache() {
    distanceCache.clear();
  }

  // ==================== FIREBASE + SQLITE ====================

  // Check internet connectivity
  Future<bool> isOnline() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Load stations with offline-first approach
  Future<void> loadStationsFromFirebase({bool onlyApproved = true}) async {
    log("🔄 Loading stations (offline-first approach)");

    try {
      // 1. First load from local SQLite (instant)
      final localStations = await _dbHelper.getStations();
      if (localStations.isNotEmpty) {
        allStations =
            localStations.map((data) => _stationFromMap(data)).toList();
        filteredStations = List.from(allStations);
        log("✅ Loaded ${allStations.length} stations from local DB");
      }

      // 2. Then sync from Firebase in background (if online)
      if (await isOnline()) {
        final firebaseStations = await getData(onlyApproved: onlyApproved);

        if (firebaseStations.isNotEmpty) {
          // Save to local DB
          await _dbHelper.insertStations(firebaseStations);

          // Update in-memory list
          allStations = firebaseStations;
          filteredStations = List.from(allStations);

          log("✅ Synced ${firebaseStations.length} stations from Firebase");
        }
      } else {
        log("📴 Offline mode - using cached data");
      }
    } catch (e) {
      log("❌ Error loading stations: $e");
      // Fallback to local data if Firebase fails
      final localStations = await _dbHelper.getStations();
      if (localStations.isNotEmpty) {
        allStations =
            localStations.map((data) => _stationFromMap(data)).toList();
        filteredStations = List.from(allStations);
      }
    }
  }

  // Fetch stations from Firestore
  Future<List<Station>> getData({bool onlyApproved = true}) async {
    log("☁️ Fetching stations from Firestore...");

    List<Station> tempList = [];

    try {
      Query query = _firebaseFirestore.collection("StationDetails");

      if (onlyApproved) {
        query = query.where('status', isEqualTo: true);
      }

      QuerySnapshot querySnapshot = await query.get();
      log("Stations found: ${querySnapshot.docs.length}");

      for (var doc in querySnapshot.docs) {
        Station station = Station.fromMap(doc.data() as Map<String, dynamic>);
        tempList.add(station);
      }

      log("Total stations loaded: ${tempList.length}");
    } catch (e) {
      log("❌ Error fetching from Firestore: $e");
    }

    return tempList;
  }

  // Convert SQLite map to Station object
  Station _stationFromMap(Map<String, dynamic> data) {
    // Parse batteries from JSON string
    List<Battery> batteries = [];
    if (data['batteries'] != null && data['batteries'] != '') {
      try {
        final batteryList = jsonDecode(data['batteries']) as List;
        batteries = batteryList.map((b) => Battery.fromMap(b)).toList();
      } catch (e) {
        log('Error parsing batteries: $e');
      }
    }

    return Station(
      name: data['name'],
      position: LatLng(data['latitude'], data['longitude']),
      price: data['price'] ?? 'N/A',
      available: data['available'] ?? 0,
      type: data['type'] ?? 'charge',
      markerID: MarkerId(data['markerID']),
      address: data['address'],
      chargerTypes: (data['chargerTypes'] as String?)?.split(',') ?? [],
      connectors: (data['connectors'] as String?)?.split(',') ?? [],
      rating: data['rating'] ?? 0,
      total: data['total'] ?? 0,
      batteries: batteries,
      isSwapping: data['isSwapping'] == 1,
      isSolar: data['isSolar'] == 1,
      isCharging: data['isCharging'] == 1,
      openingTime: data['openingTime'],
      closingTime: data['closingTime'],
      phoneNumber: data['phoneNumber'],
      stationImage: data['stationImage'],
      status: data['status'] == 1,
      adminEmail: data['adminEmail'],
    );
  }

  // Search stations (SQLite)
  Future<void> searchStationsLocal(String query) async {
    final results = await _dbHelper.searchStations(query);
    filteredStations = results.map((data) => _stationFromMap(data)).toList();
  }

  // Upload image (existing)
  Future<void> uploadImage({
    required String fileName,
    required File selectedFile,
  }) async {
    log("Uploading image to Firebase...");
    final ref = _firebaseStorage.ref().child("station_images/$fileName");
    await ref.putFile(selectedFile);
  }

  // Download image (existing)
  Future<String> downloadImage({required String fileName}) async {
    log("Downloading image URL...");
    final ref = _firebaseStorage.ref().child("station_images/$fileName");
    String url = await ref.getDownloadURL();
    return url;
  }

  // Clear old cached data
  Future<void> clearOldCache() async {
    await _dbHelper.deleteOldStations(daysOld: 7);
    log("🧹 Cleared old cached stations");
  }
}
