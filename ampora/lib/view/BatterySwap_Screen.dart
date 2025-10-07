import 'package:flutter/material.dart';

class BatterySwapScreen extends StatefulWidget {
  const BatterySwapScreen({super.key});

  @override
  State<BatterySwapScreen> createState() => _BatterySwapScreenState();
}

class _BatterySwapScreenState extends State<BatterySwapScreen> {
  String filter = 'all';

  final List<Map<String, dynamic>> batteries = [
    {
      "id": "BAT-2401",
      "charge": 95,
      "health": 98,
      "temperature": 24,
      "status": "available",
    },
    {
      "id": "BAT-2402",
      "charge": 88,
      "health": 96,
      "temperature": 25,
      "status": "available",
    },
    {
      "id": "BAT-2403",
      "charge": 100,
      "health": 99,
      "temperature": 23,
      "status": "available",
    },
    {
      "id": "BAT-2404",
      "charge": 45,
      "health": 85,
      "temperature": 28,
      "status": "maintenance",
    },
    {
      "id": "BAT-2405",
      "charge": 92,
      "health": 97,
      "temperature": 24,
      "status": "reserved",
    },
  ];

  final List<Map<String, String>> recentSwaps = [
    {
      "date": "Today, 2:30 PM",
      "battery": "BAT-2398",
      "station": "Quick Swap Center",
    },
    {
      "date": "Yesterday, 5:15 PM",
      "battery": "BAT-2385",
      "station": "EV Pulse Point",
    },
  ];

  List<Map<String, dynamic>> get filteredBatteries {
    if (filter == 'all') return batteries;
    return batteries.where((b) => b['status'] == filter).toList();
  }

  Color getHealthColor(int health) {
    if (health >= 95) return Colors.greenAccent;
    if (health >= 85) return Colors.purpleAccent;
    return Colors.orangeAccent;
  }

  Color getChargeColor(int charge) {
    if (charge >= 80) return Colors.greenAccent;
    if (charge >= 50) return Colors.purpleAccent;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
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
              SizedBox(height: 15),

              // Header
              Text(
                "Battery Swap ⚡",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Select a battery to swap",
                style: TextStyle(color: Colors.grey),
              ),
              SizedBox(height: 16),

              // Filters
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    filterButton("All", "all"),
                    filterButton("Available", "available"),
                    filterButton("Maintenance", "maintenance"),
                    filterButton("Reserved", "reserved"),
                  ],
                ),
              ),
              SizedBox(height: 16),

              // Battery Cards
              Column(
                children:
                    filteredBatteries
                        .map((battery) => batteryCard(battery))
                        .toList(),
              ),

              SizedBox(height: 16),
              Text(
                "Recent Swaps",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),

              // Recent Swap Cards
              Column(
                children: recentSwaps.map((swap) => swapCard(swap)).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Filter Button Widget
  Widget filterButton(String label, String value) {
    final isSelected = filter == value;
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => filter = value),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient:
                isSelected
                    ? LinearGradient(
                      colors: [Colors.purple, Colors.deepPurpleAccent],
                    )
                    : null,
            color: isSelected ? null : Colors.grey[900],
            border: Border.all(color: Colors.purple.withOpacity(0.2)),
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

  // Battery Card Widget
  Widget batteryCard(Map<String, dynamic> battery) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
        boxShadow:
            battery['status'] == 'available'
                ? [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.2),
                    blurRadius: 10,
                  ),
                ]
                : null,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.purple, Colors.deepPurpleAccent],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.battery_charging_full,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        battery['id'],
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              battery['status'] == 'available'
                                  ? Colors.greenAccent.withOpacity(0.2)
                                  : battery['status'] == 'maintenance'
                                  ? Colors.orangeAccent.withOpacity(0.2)
                                  : Colors.purpleAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          battery['status'],
                          style: TextStyle(
                            color:
                                battery['status'] == 'available'
                                    ? Colors.greenAccent
                                    : battery['status'] == 'maintenance'
                                    ? Colors.orangeAccent
                                    : Colors.purpleAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (battery['status'] == 'available')
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text("Reserve", style: TextStyle(color: Colors.white)),
                ),
            ],
          ),
          SizedBox(height: 16),

          // Metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              metricWidget(
                "Charge",
                "${battery['charge']}%",
                getChargeColor(battery['charge']),
              ),
              SizedBox(width: 10),
              metricWidget(
                "Health",
                "${battery['health']}%",
                getHealthColor(battery['health']),
              ),
              SizedBox(width: 10),
              metricWidget(
                "Temp",
                "${battery['temperature']}°C",
                Colors.grey,
                labelSmall: "Normal",
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Metric Widget
  Widget metricWidget(
    String label,
    String value,
    Color color, {
    String? labelSmall,
  }) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[850],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: Colors.grey, fontSize: 12)),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
            if (labelSmall != null)
              Text(
                labelSmall,
                style: TextStyle(color: Colors.greenAccent, fontSize: 10),
              ),
          ],
        ),
      ),
    );
  }

  // Swap Card Widget
  Widget swapCard(Map<String, String> swap) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.purple.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                swap["battery"]!,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                swap["station"]!,
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          Text(
            swap["date"]!,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
