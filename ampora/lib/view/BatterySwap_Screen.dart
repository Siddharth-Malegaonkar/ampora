// import 'package:flutter/material.dart';
// import 'package:ampora/controller/Station_Controller.dart';
// import 'package:ampora/modal/StationModal.dart';
// import 'package:ampora/view/Bookingbattery_Screen.dart';

// class BatterySwapScreen extends StatefulWidget {
//   const BatterySwapScreen({super.key});

//   @override
//   State<BatterySwapScreen> createState() => _BatterySwapScreenState();
// }

// class _BatterySwapScreenState extends State<BatterySwapScreen> {
//   final StationController _controller = StationController();

//   // Empty for now
//   final List<Map<String, String>> recentSwaps = [];

//   @override
//   Widget build(BuildContext context) {
//     final List<Station> stations = _controller.allStations;

//     // Filter stations that support battery swap (or hybrid)
//     final swapStations =
//         stations.where((s) => s.isSwapping || s.isCharging).toList();

//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Back Button
//               Row(
//                 children: [
//                   IconButton(
//                     onPressed: () => Navigator.of(context).pop(),
//                     icon: const Icon(
//                       Icons.arrow_back_ios,
//                       color: Colors.purpleAccent,
//                     ),
//                   ),
//                   Text(
//                     "Back",
//                     style: TextStyle(
//                       color: Colors.purpleAccent.withOpacity(0.8),
//                       fontSize: 20,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 15),

//               // Header
//               const Text(
//                 "Battery Swap ⚡",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               const Text(
//                 "Find stations supporting battery swapping",
//                 style: TextStyle(color: Colors.grey),
//               ),
//               const SizedBox(height: 16),

//               // Stations List
//               if (swapStations.isEmpty)
//                 const Center(
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(vertical: 32),
//                     child: Text(
//                       "No stations currently support battery swapping.",
//                       style: TextStyle(color: Colors.grey),
//                     ),
//                   ),
//                 )
//               else
//                 Column(
//                   children:
//                       swapStations.map((station) {
//                         return Container(
//                           margin: const EdgeInsets.only(bottom: 16),
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.grey[900],
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(
//                               color: Colors.purple.withOpacity(0.3),
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.purple.withOpacity(0.2),
//                                 blurRadius: 10,
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Container(
//                                         padding: const EdgeInsets.all(12),
//                                         decoration: BoxDecoration(
//                                           gradient: const LinearGradient(
//                                             colors: [
//                                               Colors.purple,
//                                               Colors.deepPurpleAccent,
//                                             ],
//                                           ),
//                                           borderRadius: BorderRadius.circular(
//                                             12,
//                                           ),
//                                         ),
//                                         child: const Icon(
//                                           Icons.battery_charging_full,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                       const SizedBox(width: 12),
//                                       Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             station.name,
//                                             style: const TextStyle(
//                                               color: Colors.white,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                           const SizedBox(height: 4),
//                                           Container(
//                                             padding: const EdgeInsets.symmetric(
//                                               horizontal: 8,
//                                               vertical: 4,
//                                             ),
//                                             decoration: BoxDecoration(
//                                               color:
//                                                   station.isCharging
//                                                       ? Colors.greenAccent
//                                                           .withOpacity(0.2)
//                                                       : Colors.blueAccent
//                                                           .withOpacity(0.2),
//                                               borderRadius:
//                                                   BorderRadius.circular(12),
//                                             ),
//                                             child: Text(
//                                               station.isCharging
//                                                   ? "Hybrid (Charge + Swap)"
//                                                   : "Battery Swap",
//                                               style: TextStyle(
//                                                 color:
//                                                     station.isCharging
//                                                         ? Colors.greenAccent
//                                                         : Colors.blueAccent,
//                                                 fontWeight: FontWeight.bold,
//                                                 fontSize: 12,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                   ElevatedButton(
//                                     onPressed: () {
//                                       Navigator.of(context).push(
//                                         MaterialPageRoute(
//                                           builder:
//                                               (context) => BookingBatteryScreen(
//                                                 station: station,
//                                                 controller: _controller,
//                                               ),
//                                         ),
//                                       );
//                                     },
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: Colors.deepPurpleAccent,
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                     ),
//                                     child: const Text(
//                                       "Book",
//                                       style: TextStyle(color: Colors.white),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 16),
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     station.isOpenNow ? "Open Now" : "Closed",

//                                     style: TextStyle(
//                                       color:
//                                           station.isOpenNow
//                                               ? Colors.greenAccent
//                                               : Colors.redAccent,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   Expanded(
//                                     child: Text(
//                                       station.address,
//                                       textAlign: TextAlign.right,
//                                       style: const TextStyle(
//                                         color: Colors.grey,
//                                         fontSize: 12,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         );
//                       }).toList(),
//                 ),

//               const SizedBox(height: 24),

//               // Recent Swaps Section (empty for now)
//               const Text(
//                 "Recent Swaps",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Center(
//                 child: Text(
//                   "No recent swaps yet.",
//                   style: TextStyle(color: Colors.grey),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/view/Bookingbattery_Screen.dart';

class BatterySwapScreen extends StatefulWidget {
  const BatterySwapScreen({super.key});

  @override
  State<BatterySwapScreen> createState() => _BatterySwapScreenState();
}

class _BatterySwapScreenState extends State<BatterySwapScreen> {
  final StationController _controller = StationController();
  bool isLoading = true; // Loader state

  // Empty for now
  final List<Map<String, String>> recentSwaps = [];

  @override
  void initState() {
    super.initState();
    fetchStations();
  }

  Future<void> fetchStations() async {
    setState(() => isLoading = true);
    await _controller.loadStationsFromFirebase(onlyApproved: true);
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final List<Station> stations = _controller.allStations;

    // Filter stations that support battery swap (or hybrid)
    final swapStations = stations.where((s) => s.isSwapping).toList();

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
                    onPressed: () => Navigator.of(context).pop(),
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

              // Header
              const Text(
                "Battery Swap ⚡",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Find stations supporting battery swapping",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),

              // Loader or Stations List
              if (isLoading)
                const Center(
                  child: CircularProgressIndicator(color: Colors.purpleAccent),
                )
              else if (swapStations.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      "No stations currently support battery swapping.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                Column(
                  children:
                      swapStations.map((station) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[900],
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.purple.withOpacity(0.3),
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Colors.purple,
                                              Colors.deepPurpleAccent,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.battery_charging_full,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            station.name,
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
                                              color:
                                                  station.isCharging
                                                      ? Colors.greenAccent
                                                          .withOpacity(0.2)
                                                      : Colors.blueAccent
                                                          .withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              station.isCharging
                                                  ? "Hybrid (Charge + Swap)"
                                                  : "Battery Swap",
                                              style: TextStyle(
                                                color:
                                                    station.isCharging
                                                        ? Colors.greenAccent
                                                        : Colors.blueAccent,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) => BookingBatteryScreen(
                                                station: station,
                                                controller: _controller,
                                              ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.deepPurpleAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text(
                                      "Book",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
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
                                  Expanded(
                                    child: Text(
                                      station.address,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                ),

              const SizedBox(height: 24),

              // Recent Swaps Section (empty for now)
              const Text(
                "Recent Swaps",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  "No recent swaps yet.",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
