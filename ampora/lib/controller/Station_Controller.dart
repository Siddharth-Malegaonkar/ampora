import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:ui';
import 'package:ampora/modal/BatteryModal.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;

class StationController {
  List<Station> allStations = [];
  List<Station> filteredStations = [];

  bool charging = true;
  bool swapping = true;
  bool solar = true;

  PolylinePoints polylinePoints = PolylinePoints(
    apiKey: 'REMOVED_GOOGLE_API_KEY',
  );
  List<LatLng> polylineCoordinates = [];
  Set<Polyline> polylines = {};

  StreamSubscription<Position>? positionStream;

  StationController() {
    allStations = [
      Station(
        name: "EV Pulse Point",
        position: const LatLng(18.5204, 73.8567),
        price: "₹12/kWh",
        available: 5,
        type: "charge",
        color: const Color(0xFF9B5DE5),
        markerId: const MarkerId('charge1'),
        address: "pune",
        chargerTypes: ["AC Slow", "AC fast", "DC fast"],
        connectors: [
          "Type 2 (AC)",
          "Bharat AC001",
          "Bharat DC001",
          "CCS Type 2",
          "CHAdeMO",
        ],
        rating: 3,
        total: 8,
      ),
      Station(
        name: "Solar Hub Station",
        position: const LatLng(19.9975, 73.7898),
        price: "₹10/kWh",
        available: 4,
        type: "solar",
        color: const Color(0xFF4ADE80),
        markerId: const MarkerId('solar1'),
        address: "mumbai",
        chargerTypes: ["AC Slow", "AC fast", "DC fast"],
        connectors: [
          "Type 2 (AC)",
          "Bharat AC001",
          "Bharat DC001",
          "CCS Type 2",
          "CHAdeMO",
        ],
        rating: 4,
        total: 7,
      ),
      Station(
        name: "Quick Swap Center",
        position: const LatLng(19.0760, 72.8777),
        price: "₹150/swap",
        available: 6,
        type: "hybrid",
        color: const Color(0xFF00E5FF),
        markerId: const MarkerId('swap1'),
        address: "mumbai",
        chargerTypes: ["AC Slow", "DC fast"],
        connectors: ["Type 2 (AC)", "Bharat AC001"],
        rating: 4,
        total: 9,
        isSwapping: true,
        isSolar: false,
        isCharging: true,
        batteries: [
          Battery(
            vehicleName: "Ather 450X",
            available: 5,
            total: 8,
            swapPrice: 140.0,
            estimatedTime: 8,
          ),
          Battery(
            vehicleName: "Okinawa iPraise",
            available: 3,
            total: 5,
            swapPrice: 130.0,
            estimatedTime: 11,
          ),
          Battery(
            vehicleName: "Bounce Infinity E1",
            available: 2,
            total: 4,
            swapPrice: 120.0,
            estimatedTime: 10,
          ),
        ],
      ),
      Station(
        name: "Express Swap Station",
        position: const LatLng(19.09, 72.88),
        price: "₹140/swap",
        available: 5,
        type: "hybrid",
        color: const Color(0xFF00E5FF),
        markerId: const MarkerId('swap2'),
        address: "nashik",
        chargerTypes: ["AC Slow", "AC fast", "DC fast"],
        connectors: [
          "Type 2 (AC)",
          "Bharat AC001",
          "Bharat DC001",
          "CCS Type 2",
          "CHAdeMO",
        ],
        rating: 5,
        total: 10,
        isSwapping: true,
        isSolar: false,
        isCharging: true,
        batteries: [
          Battery(
            vehicleName: "Ola S1 2.0",
            available: 4,
            total: 6,
            swapPrice: 150.0,
            estimatedTime: 10,
          ),
          Battery(
            vehicleName: "Revolt RV400",
            available: 3,
            total: 5,
            swapPrice: 160.0,
            estimatedTime: 12,
          ),
          Battery(
            vehicleName: "Ather 450X",
            available: 2,
            total: 3,
            swapPrice: 155.0,
            estimatedTime: 9,
          ),
        ],
      ),
    ];

    filteredStations = List.from(allStations);
  }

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

  // ---------------- Route & Polyline ----------------
  Future<void> drawRoute(LatLng start, LatLng end) async {
    final result = await polylinePoints.getRouteBetweenCoordinates(
      request: PolylineRequest(
        origin: PointLatLng(start.latitude, start.longitude),
        destination: PointLatLng(end.latitude, end.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      polylineCoordinates =
          result.points.map((p) => LatLng(p.latitude, p.longitude)).toList();
      polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: polylineCoordinates,
          width: 6,
          color: const Color(0xFF00E5FF),
        ),
      };
    } else {
      log("No points found for route");
    }
  }

  // ---------------- Route Info ----------------
  Future<Map<String, String>> getRouteInfo(
    LatLng origin,
    LatLng destination,
  ) async {
    final apiKey = "REMOVED_GOOGLE_API_KEY";
    final url =
        "https://maps.googleapis.com/maps/api/directions/json?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data["routes"].isNotEmpty) {
        final leg = data["routes"][0]["legs"][0];
        return {
          'distance': leg["distance"]["text"],
          'duration': leg["duration"]["text"],
        };
      }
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

  //----------------distance---------------------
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
    if (!distanceCache.containsKey(station.markerId)) {
      distanceCache[station.markerId] = distanceInKm(
        userPosition,
        station.position,
      );
    }
    return distanceCache[station.markerId]!;
  }

  void clearDistanceCache() {
    distanceCache.clear();
  }
}
