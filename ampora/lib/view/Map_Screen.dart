import 'dart:async';
import 'dart:developer';
import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/provider/MapStation_Provider.dart';
import 'package:ampora/view/BookingBattery_Screen.dart';
import 'package:ampora/view/Booking_Screen.dart';
import 'package:ampora/view/StationDetail_Screen.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final StationController _controller = StationController();
  MapStationProvider provider = MapStationProvider();
  GoogleMapController? _mapController;
  Position? _currentPosition;

  final PanelController _panelController = PanelController();

  bool tripStarted = false;
  LatLng? tripDestination;
  Station? _selectedStation;
  MarkerId? _highlightedMarkerId;

  String? routeDistance;
  String? routeDuration;

  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _requestLocation();
    _initializeMarkers();
    _loadStations();
  }

  Future<void> _loadStations() async {
    await _controller.loadStationsFromFirebase();
    setState(() {
      _initializeMarkers(); // now markers use Firebase data
    });
  }

  Future<void> _requestLocation() async {
    final pos = await _controller.requestLocationPermission();
    if (pos != null) {
      setState(() => _currentPosition = pos);
    }
  }

  void _initializeMarkers() {
    _markers =
        _controller.filteredStations.map((station) {
          final isHighlighted = station.markerID == _highlightedMarkerId;
          return Marker(
            markerId: station.markerID,
            position: station.position,
            infoWindow: InfoWindow(title: station.name, snippet: station.price),
            icon:
                isHighlighted
                    ? BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueAzure,
                    )
                    : BitmapDescriptor.defaultMarker,
            onTap: () async {
              setState(() => _selectedStation = station);
              await showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (_) => _buildSingleStationBottomSheet(station),
              );
              if (mounted) {
                setState(() {
                  _highlightedMarkerId = null;
                  // _selectedStation = null;
                  _initializeMarkers();
                });
              }
            },
          );
        }).toSet();
  }

  LatLngBounds _getBounds(List<LatLng> points) {
    double south = points.first.latitude;
    double north = points.first.latitude;
    double west = points.first.longitude;
    double east = points.first.longitude;

    for (var point in points) {
      if (point.latitude < south) south = point.latitude;
      if (point.latitude > north) north = point.latitude;
      if (point.longitude < west) west = point.longitude;
      if (point.longitude > east) east = point.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _filterStations(String query) {
    setState(() {
      _controller.filterStations(query);
      _initializeMarkers();
    });
  }

  Future<void> _goToStation(LatLng position, MarkerId markerId) async {
    if (_mapController == null) return;
    final station = _controller.filteredStations.firstWhere(
      (s) => s.markerID == markerId,
    );
    setState(() {
      _highlightedMarkerId = markerId;
      _selectedStation = station;
      _initializeMarkers();
    });

    await _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(position, 15),
    );
    await Future.delayed(const Duration(milliseconds: 300));
    _mapController!.showMarkerInfoWindow(markerId);

    _panelController.animatePanelToPosition(0.0);

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _buildSingleStationBottomSheet(station),
    );

    if (mounted) {
      setState(() {
        _highlightedMarkerId = null;
        // _selectedStation = null;
        _initializeMarkers();
      });
    }
  }

  Future<void> _startTrip(LatLng start, Station station) async {
    if (_mapController == null) return;

    setState(() {
      tripStarted = true;
      tripDestination = station.position;
      _selectedStation = station;
      routeDistance = '--';
      routeDuration = '--';
    });

    try {
      // Draw route
      await _controller.drawRoute(start, station.position);

      //  Rebuild UI immediately to show polyline
      setState(() {});

      // Debug: log polyline points
      if (_controller.polylineCoordinates.isEmpty) {
        log('⚠️ Route failed: No polyline points returned.');
      } else {
        log(' Route fetched: ${_controller.polylineCoordinates.length} points');

        //  Wait for UI to update
        await Future.delayed(const Duration(milliseconds: 500));

        //  Fit camera to show entire route
        final bounds = _getBounds(_controller.polylineCoordinates);
        await _mapController!.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, 160),
        );
      }

      // Get distance & duration
      final info = await _controller.getRouteInfo(start, station.position);
      setState(() {
        routeDistance = info['distance'] ?? '--';
        routeDuration = info['duration'] ?? '--';
      });

      // Start live ETA tracking
      _controller.startTrackingETA(station.position, (distance, duration) {
        setState(() {
          routeDistance = distance;
          routeDuration = duration;
        });
      });
    } catch (e) {
      log('❌ Error while starting trip: $e');
    }
  }

  void _endTrip() {
    _controller.stopTrackingETA();
    setState(() {
      tripStarted = false;
      tripDestination = null;
      _controller.polylines.clear();
      _selectedStation = null;
    });
  }

  @override
  void dispose() {
    _controller.stopTrackingETA();
    super.dispose();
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
              polylines: _controller.polylines,

              markers: _markers,
              myLocationEnabled: _currentPosition != null,
              myLocationButtonEnabled: _currentPosition != null,
              zoomControlsEnabled: true,
            ),
            Positioned(
              top: 15,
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
              minHeight: 225,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              color: const Color(0xFF0C0C0E),
              panelBuilder:
                  (scrollController) =>
                      tripStarted && tripDestination != null
                          ? _buildTripPanel(scrollController)
                          : _buildStationList(scrollController),
              parallaxEnabled: true,
              parallaxOffset: 0.4,
            ),
          ],
        ),
      ),
    );
  }

  // =================== UI Widgets ===================

  Widget _buildSearchBox() => Container(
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
            onChanged: _filterStations,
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
            _controller.charging,
            (v) {
              setState(() => _controller.charging = v);
              _filterStations('');
            },
          ),
          _buildFilter(
            "Swap",
            Icons.sync,
            const Color(0xFF00E5FF),
            _controller.swapping,
            (v) {
              setState(() => _controller.swapping = v);
              _filterStations('');
            },
          ),
          _buildFilter(
            "Solar",
            Icons.wb_sunny,
            const Color(0xFF4ADE80),
            _controller.solar,
            (v) {
              setState(() => _controller.solar = v);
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
        Switch(value: value, onChanged: onChanged, activeColor: color),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  Widget _buildStationList(
    ScrollController scrollController,
  ) => ListView.builder(
    controller: scrollController,
    padding: const EdgeInsets.all(16),
    itemCount: _controller.filteredStations.length,
    itemBuilder: (context, index) {
      final station = _controller.filteredStations[index];
      return _buildStationCard(
        station,
        _currentPosition != null
            ? "${_controller.getDistanceToStation(LatLng(_currentPosition!.latitude, _currentPosition!.longitude), station).toStringAsFixed(1)} km"
            : '',
        _selectedStation != null &&
            _selectedStation!.markerID == station.markerID,
      );
    },
  );

  Widget _buildTripPanel(ScrollController scrollController) => ListView(
    controller: scrollController,
    padding: const EdgeInsets.all(12),
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Trip to ${_selectedStation?.name ?? 'Destination'}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: _endTrip,
          ),
        ],
      ),
      if (routeDistance != null && routeDuration != null)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                const Icon(Icons.timer, color: Colors.blueAccent, size: 28),
                Text(
                  routeDuration!,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                const Text("Duration", style: TextStyle(color: Colors.grey)),
              ],
            ),

            Column(
              children: [
                const Icon(
                  Icons.route,
                  color: Colors.deepPurpleAccent,
                  size: 28,
                ),
                Text(
                  routeDistance!,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                const Text("Distance", style: TextStyle(color: Colors.grey)),
              ],
            ),

            SizedBox(height: 20),
          ],
        ),
      SizedBox(height: 30),
      ElevatedButton.icon(
        onPressed:
            _selectedStation != null && _selectedStation!.isOpenNow
                ? () {
                  final station = _selectedStation!;
                  if (station.isSwapping && station.isCharging) {
                    // hybrid station
                    showModalBottomSheet(
                      isScrollControlled: true,
                      context: context,
                      backgroundColor: const Color(0xFF1A1A1F),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      builder: (context) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: FractionallySizedBox(
                            heightFactor: 0.20,
                            widthFactor: 0.95,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  "Select Booking Type",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed:
                                      station.isOpenNow
                                          ? () {
                                            Navigator.pop(context);
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (context) => BookingScreen(
                                                      station: station,
                                                      isInstantBooking: false,
                                                    ),
                                              ),
                                            );
                                          }
                                          : null,
                                  icon: const Icon(
                                    Icons.bolt,
                                    color: Colors.black,
                                  ),
                                  label: const Text("Book Charging"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        station.isOpenNow
                                            ? Colors.greenAccent
                                            : Colors.greenAccent.withOpacity(
                                              0.4,
                                            ),
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ElevatedButton.icon(
                                  onPressed:
                                      station.isOpenNow
                                          ? () {
                                            Navigator.pop(context);
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        BookingBatteryScreen(
                                                          station: station,
                                                          controller:
                                                              _controller,
                                                        ),
                                              ),
                                            );
                                          }
                                          : null,
                                  icon: const Icon(
                                    Icons.battery_charging_full,
                                    color: Colors.black,
                                  ),
                                  label: const Text("Book Battery Swap"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        station.isOpenNow
                                            ? Colors.blueAccent
                                            : Colors.blueAccent.withOpacity(
                                              0.4,
                                            ),
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  } else if (station.isSwapping) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => BookingBatteryScreen(
                              station: station,
                              controller: _controller,
                            ),
                      ),
                    );
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => BookingScreen(
                              station: station,
                              isInstantBooking: false,
                            ),
                      ),
                    );
                  }
                }
                : null, // disables the main button if station is closed
        icon: const Icon(Icons.shopping_cart),
        label: const Text("Book Now"),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              _selectedStation != null && _selectedStation!.isOpenNow
                  ? Colors.greenAccent
                  : Colors.greenAccent.withOpacity(0.4),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    ],
  );

  Widget _buildStationCard(
    Station station,
    String distance,
    bool isHighlighted,
  ) => InkWell(
    onTap: () => _goToStation(station.position, station.markerID),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            isHighlighted
                ? Colors.blue.withOpacity(0.15)
                : const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: station.color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: station.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.bolt, color: station.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      station.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      station.isOpenNow ? "Open Now" : "Closed",

                      style: TextStyle(
                        color:
                            station.isOpenNow
                                ? Colors.greenAccent
                                : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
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
                      "Available Ports: ${station.available}",
                      style: const TextStyle(
                        color: Color(0xFF4ADE80),
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      " ₹ ${station.price} per kWh",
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

  //station detail bottomSheet
  Widget _buildSingleStationBottomSheet(Station station) {
    return DraggableScrollableSheet(
      initialChildSize: 0.50,
      minChildSize: 0.2,
      maxChildSize: 0.6,
      builder:
          (context, controller) => Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A1F),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ListView(
              controller: controller,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            _panelController.animatePanelToPosition(0.0);
                            _selectedStation = null;
                          },
                        ),
                        const SizedBox(width: 8),
                        Text(
                          station.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (context) => ChargingStationDetailsScreen(
                                  station: station,
                                ),
                          ),
                        );
                      },
                      child: Text(
                        "View Station",
                        style: const TextStyle(
                          color: Colors.purple,
                          decoration: TextDecoration.underline,
                          decorationThickness: 2,
                          decorationColor: Colors.purple,
                        ),
                      ),
                    ),
                  ],
                ),

                //  Solar-powered tag
                if (station.isSolar) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: const [
                      Icon(Icons.wb_sunny, color: Colors.amber, size: 18),
                      SizedBox(width: 4),
                      Text(
                        "Solar Powered",
                        style: TextStyle(
                          color: Colors.amberAccent,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: 5),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: station.color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.bolt, color: station.color),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      station.price,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const Spacer(),
                    if (_currentPosition != null)
                      Text(
                        "${_controller.getDistanceToStation(LatLng(_currentPosition!.latitude, _currentPosition!.longitude), station).toStringAsFixed(1)} km",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color:
                            station.available > 0
                                ? Colors.greenAccent
                                : Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "${station.available}/${station.total} ports",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                const Text(
                  "Charger Types",
                  style: TextStyle(color: Colors.greenAccent, fontSize: 16),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children:
                      station.chargerTypes.map((type) {
                        return Chip(
                          label: Text(
                            type,
                            style: const TextStyle(color: Colors.black),
                          ),
                          backgroundColor: Colors.greenAccent.withOpacity(0.2),
                        );
                      }).toList(),
                ),

                const SizedBox(height: 8),
                const Text(
                  "Connectors",
                  style: TextStyle(color: Colors.greenAccent, fontSize: 16),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children:
                      station.connectors.map((connector) {
                        return Chip(
                          label: Text(
                            connector,
                            style: const TextStyle(color: Colors.black),
                          ),
                          backgroundColor: Colors.greenAccent.withOpacity(0.2),
                        );
                      }).toList(),
                ),

                //  Battery swapping section (only if available)
                if (station.isSwapping && station.batteries.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    "Available Batteries",
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...station.batteries.map((battery) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.battery_charging_full,
                        color: Colors.greenAccent,
                      ),
                      title: Text(
                        battery.vehicleName,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        "${battery.available}/${battery.total} available ",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    );
                  }).toList(),
                ],

                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            _selectedStation != null &&
                                    _selectedStation!.isOpenNow
                                ? () {
                                  final station = _selectedStation!;
                                  if (station.isSwapping &&
                                      station.isCharging) {
                                    // hybrid station
                                    showModalBottomSheet(
                                      isScrollControlled: true,
                                      context: context,
                                      backgroundColor: const Color(0xFF1A1A1F),
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(24),
                                        ),
                                      ),
                                      builder: (context) {
                                        return Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: FractionallySizedBox(
                                            heightFactor: 0.20,
                                            widthFactor: 0.95,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                const Text(
                                                  "Select Booking Type",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                ElevatedButton.icon(
                                                  onPressed:
                                                      station.isOpenNow
                                                          ? () {
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                            Navigator.of(
                                                              context,
                                                            ).push(
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (
                                                                      context,
                                                                    ) => BookingScreen(
                                                                      station:
                                                                          station,
                                                                      isInstantBooking:
                                                                          false,
                                                                    ),
                                                              ),
                                                            );
                                                          }
                                                          : null,
                                                  icon: const Icon(
                                                    Icons.bolt,
                                                    color: Colors.black,
                                                  ),
                                                  label: const Text(
                                                    "Book Charging",
                                                  ),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        station.isOpenNow
                                                            ? Colors.greenAccent
                                                            : Colors.greenAccent
                                                                .withOpacity(
                                                                  0.4,
                                                                ),
                                                    foregroundColor:
                                                        Colors.black,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 14,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                ElevatedButton.icon(
                                                  onPressed:
                                                      station.isOpenNow
                                                          ? () {
                                                            Navigator.pop(
                                                              context,
                                                            );
                                                            Navigator.of(
                                                              context,
                                                            ).push(
                                                              MaterialPageRoute(
                                                                builder:
                                                                    (
                                                                      context,
                                                                    ) => BookingBatteryScreen(
                                                                      station:
                                                                          station,
                                                                      controller:
                                                                          _controller,
                                                                    ),
                                                              ),
                                                            );
                                                          }
                                                          : null,
                                                  icon: const Icon(
                                                    Icons.battery_charging_full,
                                                    color: Colors.black,
                                                  ),
                                                  label: const Text(
                                                    "Book Battery Swap",
                                                  ),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        station.isOpenNow
                                                            ? Colors.blueAccent
                                                            : Colors.blueAccent
                                                                .withOpacity(
                                                                  0.4,
                                                                ),
                                                    foregroundColor:
                                                        Colors.black,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 14,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  } else if (station.isSwapping) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder:
                                            (context) => BookingBatteryScreen(
                                              station: station,
                                              controller: _controller,
                                            ),
                                      ),
                                    );
                                  } else {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder:
                                            (context) => BookingScreen(
                                              station: station,
                                              isInstantBooking: false,
                                            ),
                                      ),
                                    );
                                  }
                                }
                                : null, // disables the main button if station is closed
                        icon: const Icon(Icons.shopping_cart),
                        label: const Text("Book Now"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _selectedStation != null &&
                                      _selectedStation!.isOpenNow
                                  ? Colors.greenAccent
                                  : Colors.greenAccent.withOpacity(0.4),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          if (_currentPosition != null) {
                            Navigator.of(context).pop();
                            await _startTrip(
                              LatLng(
                                _currentPosition!.latitude,
                                _currentPosition!.longitude,
                              ),
                              station,
                            );
                          }
                        },
                        icon: const Icon(Icons.navigation, color: Colors.black),
                        label: const Text(
                          "Start Navigation",
                          style: TextStyle(color: Colors.black),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: station.color,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
    );
  }
}
