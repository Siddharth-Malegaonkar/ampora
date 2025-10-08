import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController _mapController;
  bool _locationPermissionGranted = false;

  bool charging = true;
  bool swapping = true;
  bool solar = true;

  final Set<Marker> _markers = {};
  final PanelController _panelController = PanelController();

  @override
  void initState() {
    super.initState();
    _addMarkers();
    _requestLocationPermission();
  }

  Future<void> _requestLocationPermission() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      setState(() => _locationPermissionGranted = true);
    } else {
      print("Location permission denied!");
    }
  }

  void _addMarkers() {
    _markers.addAll([
      Marker(
        markerId: const MarkerId('charge1'),
        position: const LatLng(18.5204, 73.8567),
        infoWindow: const InfoWindow(
          title: "EV Pulse Point",
          snippet: "₹12/kWh",
        ),
        onTap: () => _panelController.open(),
      ),
      Marker(
        markerId: const MarkerId('swap1'),
        position: const LatLng(19.0760, 72.8777),
        infoWindow: const InfoWindow(
          title: "Quick Swap Center",
          snippet: "₹150/swap",
        ),
        onTap: () => _panelController.open(),
      ),
      Marker(
        markerId: const MarkerId('solar1'),
        position: const LatLng(19.9975, 73.7898),
        infoWindow: const InfoWindow(
          title: "Solar Hub Station",
          snippet: "₹10/kWh",
        ),
        onTap: () => _panelController.open(),
      ),
    ]);
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  @override
  Widget build(BuildContext context) {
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
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1F),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF9B5DE5).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.search, color: Color(0xFF9B5DE5)),
                        ),
                        const Expanded(
                          child: TextField(
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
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
                  ),
                  const SizedBox(height: 16),

                  //  Filter Switches
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1F),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        buildFilter(
                          "Charge",
                          Icons.bolt,
                          const Color(0xFF9B5DE5),
                          charging,
                          (v) => setState(() => charging = v),
                        ),
                        buildFilter(
                          "Swap",
                          Icons.sync,
                          const Color(0xFF00E5FF),
                          swapping,
                          (v) => setState(() => swapping = v),
                        ),
                        buildFilter(
                          "Solar",
                          Icons.wb_sunny,
                          const Color(0xFF4ADE80),
                          solar,
                          (v) => setState(() => solar = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Sliding Up Panel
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
              panelBuilder: (scrollController) => _buildPanel(scrollController),
              parallaxEnabled: true,
              parallaxOffset: 0.4,
            ),
          ],
        ),
      ),
    );
  }

  //  Panel UI
  Widget _buildPanel(ScrollController scrollController) {
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Container(
            width: 50,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A35),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 16),

        buildSectionTitle(
          Icons.bolt,
          "Charging Stations",
          "3 nearby",
          const Color(0xFF9B5DE5),
        ),
        const SizedBox(height: 8),
        buildStationCard(
          "EV Pulse Point",
          "0.8 km",
          "₹12/kWh",
          "4/6",
          const Color(0xFF9B5DE5),
        ),
        buildStationCard(
          "Solar Hub Station",
          "1.2 km",
          "₹10/kWh",
          "2/4",
          const Color(0xFF4ADE80),
        ),

        const SizedBox(height: 20),
        buildSectionTitle(
          Icons.sync,
          "Battery Swap Stations",
          "2 nearby",
          const Color(0xFF00E5FF),
        ),
        const SizedBox(height: 8),
        buildStationCard(
          "Quick Swap Center",
          "2.1 km",
          "₹150/swap",
          "8/10",
          const Color(0xFF00E5FF),
        ),
        buildStationCard(
          "Express Swap Station",
          "1.8 km",
          "₹140/swap",
          "5/12",
          const Color(0xFF00E5FF),
        ),
      ],
    );
  }

  // Reusable Components
  Widget buildFilter(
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

  Widget buildSectionTitle(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFFC4C4C4), fontSize: 12),
        ),
      ],
    );
  }

  Widget buildStationCard(
    String name,
    String distance,
    String price,
    String available,
    Color color,
  ) {
    return Container(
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
    );
  }
}
