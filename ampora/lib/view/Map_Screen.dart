import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  bool charging = true;
  bool swapping = true;
  bool solar = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0C0C0E),
      body: SafeArea(
        child: Column(
          children: [
            //  Search bar
            Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Color(0xFF1A1A1F),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF9B5DE5).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.search, color: Color(0xFF9B5DE5)),
                        ),
                        Expanded(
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
                          icon: Icon(Icons.mic, color: Color(0xFF00E5FF)),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Filters
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,

                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFF1A1A1F),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          buildFilter(
                            "Charge",
                            Icons.bolt,
                            Color(0xFF9B5DE5),
                            charging,
                            (v) {
                              setState(() => charging = v);
                            },
                          ),
                          buildFilter(
                            "Swap",
                            Icons.sync,
                            Color(0xFF00E5FF),
                            swapping,
                            (v) {
                              setState(() => swapping = v);
                            },
                          ),
                          buildFilter(
                            "Solar",
                            Icons.wb_sunny,
                            Color(0xFF4ADE80),
                            solar,
                            (v) {
                              setState(() => solar = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Stack(
                children: [
                  Container(color: const Color(0xFF0C0C0E).withOpacity(0.6)),

                  //  User location marker
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFF00E5FF),
                        border: Border.all(color: Colors.white, width: 4),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E5FF).withOpacity(0.6),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_pin,
                        color: Color(0xFF0C0C0E),
                        size: 30,
                      ),
                    ),
                  ),

                  //  Station list bottom sheet
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF0C0C0E),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 40,
                            offset: Offset(0, -10),
                          ),
                        ],
                      ),
                      height: MediaQuery.of(context).size.height * 0.45,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: ListView(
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
                            SizedBox(height: 16),
                            buildSectionTitle(
                              Icons.bolt,
                              "Charging Stations",
                              "3 nearby",
                              const Color(0xFF9B5DE5),
                            ),
                            SizedBox(height: 8),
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
                            SizedBox(height: 20),
                            buildSectionTitle(
                              Icons.sync,
                              "Battery Swap Stations",
                              "2 nearby",
                              const Color(0xFF00E5FF),
                            ),
                            SizedBox(height: 8),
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
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFilter(
    String label,
    IconData icon,
    Color color,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
        Switch(value: value, onChanged: onChanged, activeColor: color),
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
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
        Text(
          subtitle,
          style: TextStyle(color: Color(0xFFC4C4C4), fontSize: 12),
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
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.bolt, color: color),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  distance,
                  style: const TextStyle(
                    color: Color(0xFFC4C4C4),
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Available: $available",
                      style: TextStyle(color: Color(0xFF4ADE80), fontSize: 13),
                    ),
                    Text(
                      price,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.navigation, color: Colors.white70, size: 20),
        ],
      ),
    );
  }
}
