import 'package:ampora/view/StationDetail_Screen.dart';
import 'package:flutter/material.dart';

class ChargingStationsScreen extends StatefulWidget {
  const ChargingStationsScreen({super.key});

  @override
  State<ChargingStationsScreen> createState() => _ChargingStationsScreenState();
}

class _ChargingStationsScreenState extends State<ChargingStationsScreen> {
  String filter = 'all';

  final List<Map<String, dynamic>> stations = [
    {
      "id": 1,
      "name": "EV Pulse Point",
      "distance": "0.8 km",
      "type": "fast",
      "chargerTypes": ["CCS", "CHAdeMO", "Type 2"],
      "available": 4,
      "total": 6,
      "price": "₹12/kWh",
      "rating": 4.5,
      "address": "Sector 18, Noida",
      "estimatedTime": "45 min",
    },
    {
      "id": 2,
      "name": "Solar Hub Station",
      "distance": "1.2 km",
      "type": "solar",
      "chargerTypes": ["Type 2", "CCS"],
      "available": 2,
      "total": 4,
      "price": "₹10/kWh",
      "rating": 4.8,
      "address": "Green Park, Delhi",
      "estimatedTime": "1 hour",
    },
    {
      "id": 3,
      "name": "City Center Charging",
      "distance": "1.5 km",
      "type": "fast",
      "chargerTypes": ["CCS", "Type 2"],
      "available": 6,
      "total": 8,
      "price": "₹13/kWh",
      "rating": 4.6,
      "address": "Connaught Place, Delhi",
      "estimatedTime": "40 min",
    },
    {
      "id": 4,
      "name": "Metro Station Hub",
      "distance": "2.0 km",
      "type": "standard",
      "chargerTypes": ["Type 2"],
      "available": 3,
      "total": 5,
      "price": "₹8/kWh",
      "rating": 4.3,
      "address": "Rajiv Chowk Metro",
      "estimatedTime": "2 hours",
    },
  ];

  List<Map<String, dynamic>> get filteredStations {
    if (filter == 'all') return stations;
    return stations.where((s) => s['type'] == filter).toList();
  }

  Color getTypeColor(String type) {
    switch (type) {
      case 'fast':
        return Colors.purpleAccent;
      case 'solar':
        return Colors.greenAccent;
      case 'standard':
        return Colors.cyanAccent;
      default:
        return Colors.white;
    }
  }

  String getTypeLabel(String type) {
    switch (type) {
      case 'fast':
        return "Fast Charging";
      case 'solar':
        return "Solar Powered";
      case 'standard':
        return "Standard";
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.purpleAccent,
                    ),
                  ),
                  Text(
                    "Back",
                    style: TextStyle(
                      color: Colors.purpleAccent.withOpacity(0.8),
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              // Title
              Text(
                "Charging Stations ⚡",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Find and book your charging spot",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),

              // Filters
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    filterButton("All", "all"),
                    filterButton("Fast", "fast"),
                    filterButton("Solar", "solar"),
                    filterButton("Standard", "standard"),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Stations List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredStations.length,
                itemBuilder: (context, index) {
                  final s = filteredStations[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  ChargingStationDetailsScreen(station: s),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.purple.withOpacity(0.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purple.withOpacity(0.2),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: getTypeColor(
                                        s['type'],
                                      ).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.electric_bolt,
                                      color: getTypeColor(s['type']),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s['name'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: getTypeColor(
                                            s['type'],
                                          ).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          getTypeLabel(s['type']),
                                          style: TextStyle(
                                            color: getTypeColor(s['type']),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    s['distance'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "${s['available']}/${s['total']} available",
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Charger Types
                          Row(
                            children:
                                s['chargerTypes']
                                    .map<Widget>(
                                      (c) => Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[850],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          c,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),
                          const SizedBox(height: 12),

                          // Price & Estimated Time
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                s['price'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                "Est. ${s['estimatedTime']}",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget filterButton(String label, String value) {
    final isSelected = filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => filter = value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.purpleAccent : Colors.grey[850],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(color: isSelected ? Colors.white : Colors.grey),
          ),
        ),
      ),
    );
  }
}
