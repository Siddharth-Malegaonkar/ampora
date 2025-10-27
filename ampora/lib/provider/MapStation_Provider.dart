import 'package:ampora/controller/Station_Controller.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../modal/StationModal.dart';

class MapStationProvider extends ChangeNotifier {
  final StationController _controller = StationController();

  List<Station> get stations => _controller.filteredStations;

  LatLng? _userPosition;

  LatLng? get userPosition => _userPosition;

  Future<void> updateUserLocation() async {
    final position = await _controller.requestLocationPermission();
    if (position != null) {
      _userPosition = LatLng(position.latitude, position.longitude);
      notifyListeners();
    }
  }

  Future<Map<String, String>> getRouteInfo(LatLng origin, LatLng destination) {
    return _controller.getRouteInfo(origin, destination);
  }

  double getDistanceToStation(Station station) {
    if (_userPosition == null) return 0;
    return _controller.getDistanceToStation(_userPosition!, station);
  }

  Future<Position?> requestLocationPermission() {
    return _controller.requestLocationPermission();
  }

  void filterStations(String query) {
    _controller.filterStations(query);
    notifyListeners();
  }

  void clearDistanceCache() {
    _controller.clearDistanceCache();
  }

  // optional access if you need route drawing later
  Future<void> drawRoute(LatLng start, LatLng end) async {
    await _controller.drawRoute(start, end);
    notifyListeners();
  }

  Set<Polyline> get polylines => _controller.polylines;
}
