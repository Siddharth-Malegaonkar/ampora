import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  bool _locationPermissionGranted = false;
  Position? _currentPosition;

  bool charging = true;
  bool swapping = true;
  bool solar = true;

  final PanelController _panelController = PanelController();

  final List<Map<String, dynamic>> allStations = [
    {
      'name': "EV Pulse Point",
      'position': const LatLng(18.5204, 73.8567),
      'price': "₹12/kWh",
      'available': "4/6",
      'type': "charge",
      'color': const Color(0xFF9B5DE5),
      'markerId': const MarkerId('charge1'),
    },
    {
      'name': "Solar Hub Station",
      'position': const LatLng(19.9975, 73.7898),
      'price': "₹10/kWh",
      'available': "2/4",
      'type': "solar",
      'color': const Color(0xFF4ADE80),
      'markerId': const MarkerId('solar1'),
    },
    {
      'name': "Quick Swap Center",
      'position': const LatLng(19.0760, 72.8777),
      'price': "₹150/swap",
      'available': "8/10",
      'type': "swap",
      'color': const Color(0xFF00E5FF),
      'markerId': const MarkerId('swap1'),
    },
    {
      'name': "Express Swap Station",
      'position': const LatLng(19.09, 72.88),
      'price': "₹140/swap",
      'available': "5/12",
      'type': "swap",
      'color': const Color(0xFF00E5FF),
      'markerId': const MarkerId('swap2'),
    },
  ];

  Set<Marker> _markers = {};
  List<Map<String, dynamic>> filteredStations = [];

  @override
  void initState() {
    super.initState();
    _initializeMarkers();
    filteredStations = List.from(allStations);
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    var status = await Permission.location.request();
    if (!status.isGranted) {
      log("Location permission denied!");
      return;
    }

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      log("Location services are disabled.");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        log("Location permission denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      log("Location permissions are permanently denied");
      return;
    }

    _locationPermissionGranted = true;
    _currentPosition = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() {});
  }

  void _initializeMarkers() {
    _markers =
        allStations.map((station) {
          return Marker(
            markerId: station['markerId'],
            position: station['position'],
            infoWindow: InfoWindow(
              title: station['name'],
              snippet: station['price'],
            ),
            onTap: () => _panelController.open(),
          );
        }).toSet();
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  double _distanceInKm(LatLng from, LatLng to) {
    final meters = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    return meters / 1000;
  }

  void _filterStations(String query) {
    setState(() {
      filteredStations =
          allStations.where((station) {
            final matchSearch = station['name'].toLowerCase().contains(
              query.toLowerCase(),
            );
            final matchType =
                (station['type'] == "charge" && charging) ||
                (station['type'] == "swap" && swapping) ||
                (station['type'] == "solar" && solar);
            return matchSearch && matchType;
          }).toList();
    });
  }

  void _goToStation(LatLng position, MarkerId markerId) async {
    if (_mapController == null) return;

    await _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(position, 15),
    );

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      await _mapController!.showMarkerInfoWindow(markerId);
    } catch (_) {}

    _panelController.close();
  }

  @override
  Widget build(BuildContext context) {
    final userLatLng =
        _currentPosition != null
            ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
            : null;

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: SafeArea(
        child: Stack(
          children: [
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: const CameraPosition(
                target: LatLng(18.5204, 73.8567),
                zoom: 7.2,
              ),
              markers: _markers,
              myLocationEnabled: _locationPermissionGranted,
              myLocationButtonEnabled: _locationPermissionGranted,
              zoomControlsEnabled: true,
            ),
            Positioned(
              top: 40,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  _buildSearchBox(),
                  const SizedBox(height: 16),
                  _buildFilterRow(),
                ],
              ),
            ),
            SlidingUpPanel(
              controller: _panelController,
              minHeight: 140,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              color: const Color(0xFF0C0C0E),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 40,
                  offset: Offset(0, -10),
                ),
              ],
              panelBuilder: (scrollController) {
                return ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredStations.length,
                  itemBuilder: (context, index) {
                    final station = filteredStations[index];
                    String distanceText = '';
                    if (userLatLng != null) {
                      final distanceKm = _distanceInKm(
                        userLatLng,
                        station['position'],
                      );
                      distanceText = "${distanceKm.toStringAsFixed(1)} km";
                    }

                    return _buildStationCard(
                      station['name'],
                      distanceText,
                      station['price'],
                      station['available'],
                      station['color'],
                      station['position'],
                      station['markerId'],
                    );
                  },
                );
              },
              parallaxEnabled: true,
              parallaxOffset: 0.4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF9B5DE5).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.search, color: Color(0xFF9B5DE5)),
          ),
          Expanded(
            child: TextField(
              style: const TextStyle(color: Colors.white),
              onChanged: (value) => _filterStations(value),
              decoration: const InputDecoration(
                hintText: 'Search for stations...',
                hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.mic, color: Color(0xFF00E5FF)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildFilter(
            "Charge",
            Icons.bolt,
            const Color(0xFF9B5DE5),
            charging,
            (v) {
              setState(() => charging = v);
              _filterStations('');
            },
          ),
          _buildFilter("Swap", Icons.sync, const Color(0xFF00E5FF), swapping, (
            v,
          ) {
            setState(() => swapping = v);
            _filterStations('');
          }),
          _buildFilter(
            "Solar",
            Icons.wb_sunny,
            const Color(0xFF4ADE80),
            solar,
            (v) {
              setState(() => solar = v);
              _filterStations('');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilter(
    String label,
    IconData icon,
    Color color,
    bool value,
    Function(bool) onChanged,
  ) {
    return Column(
      children: [
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: color,
          inactiveThumbColor: Colors.grey,
          inactiveTrackColor: const Color(0xFF2A2A35),
        ),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  Widget _buildStationCard(
    String name,
    String distance,
    String price,
    String available,
    Color color,
    LatLng position,
    MarkerId markerId,
  ) {
    return InkWell(
      onTap: () => _goToStation(position, markerId),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1F),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.bolt, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    distance,
                    style: const TextStyle(
                      color: Color(0xFFC4C4C4),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Available: $available",
                        style: const TextStyle(
                          color: Color(0xFF4ADE80),
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        price,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.navigation, color: Colors.white70, size: 20),
          ],
        ),
      ),
    );
  }
}
