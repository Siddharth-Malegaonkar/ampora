// import 'dart:developer';

// import 'package:ampora/controller/User_Controller.dart';
// import 'package:ampora/view/Login_Screen.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:ampora/modal/StationModal.dart';
// import 'package:ampora/modal/BatteryModal.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';

// class StationAdminScreen extends StatefulWidget {
//   const StationAdminScreen({super.key});

//   @override
//   State<StationAdminScreen> createState() => _StationAdminScreenState();
// }

// class _StationAdminScreenState extends State<StationAdminScreen> {
//   bool isLoading = true;
//   Station? station;

//   // Controllers for Station Info
//   late TextEditingController nameController;
//   late TextEditingController addressController;
//   late TextEditingController openingController;
//   late TextEditingController closingController;
//   late TextEditingController latController;
//   late TextEditingController lngController;
//   late TextEditingController priceController;
//   late TextEditingController availableController;
//   late TextEditingController totalController;
//   late TextEditingController markerIDController;
//   late TextEditingController chargingTypeController;
//   late TextEditingController connectorsController;

//   late List<Map<String, TextEditingController>> batteryControllers;

//   bool isCharging = false;
//   bool isSwapping = false;
//   bool isSolar = false;

//   @override
//   void initState() {
//     super.initState();
//     fetchStationForAdmin();
//   }

//   String? stationDocId;
//   String? stationName;

//   Future<void> fetchStationForAdmin() async {
//     try {
//       final email = FirebaseAuth.instance.currentUser!.email;
//       final query =
//           await FirebaseFirestore.instance
//               .collection('StationDetails')
//               .where('adminEmail', isEqualTo: email?.toLowerCase())
//               .limit(1)
//               .get();

//       if (query.docs.isEmpty) {
//         log("No station found for email: $email");
//         setState(() {
//           isLoading = false;
//           station = null;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("No station found for this admin"),
//             backgroundColor: Colors.red,
//           ),
//         );
//         return;
//       }

//       final doc = query.docs.first;
//       stationDocId = doc.id;

//       bool isApproved = doc['status'] == true;

//       if (!isApproved) {
//         setState(() {
//           isLoading = false;
//           station = null;
//         });
//         return;
//       }

//       Station parsedStation = Station.fromMap(doc.data());
//       stationName = parsedStation.name;

//       // Initialize controllers
//       nameController = TextEditingController(text: parsedStation.name);
//       addressController = TextEditingController(text: parsedStation.address);
//       priceController = TextEditingController(text: "${parsedStation.price}");
//       markerIDController = TextEditingController(
//         text: parsedStation.markerID.toString(),
//       );
//       availableController = TextEditingController(
//         text: parsedStation.available.toString(),
//       );
//       totalController = TextEditingController(
//         text: parsedStation.total.toString(),
//       );
//       openingController = TextEditingController(
//         text: parsedStation.openingTime.toString(),
//       );
//       closingController = TextEditingController(
//         text: parsedStation.closingTime.toString(),
//       );
//       latController = TextEditingController(
//         text: parsedStation.position.latitude.toString(),
//       );
//       lngController = TextEditingController(
//         text: parsedStation.position.longitude.toString(),
//       );

//       chargingTypeController = TextEditingController(
//         text: parsedStation.chargerTypes.toString(),
//       );
//       connectorsController = TextEditingController(
//         text: parsedStation.connectors.toString(),
//       );

//       isCharging = parsedStation.isCharging;
//       isSwapping = parsedStation.isSwapping;
//       isSolar = parsedStation.isSolar;

//       batteryControllers =
//           parsedStation.batteries
//               .map(
//                 (b) => {
//                   'vehicle': TextEditingController(text: b.vehicleName),
//                   'available': TextEditingController(
//                     text: b.available.toString(),
//                   ),
//                   'total': TextEditingController(text: b.total.toString()),
//                   'swapPrice': TextEditingController(
//                     text: b.swapPrice.toString(),
//                   ),
//                   'estimatedTime': TextEditingController(
//                     text: b.estimatedTime.toString(),
//                   ),
//                 },
//               )
//               .toList();

//       setState(() {
//         station = parsedStation;
//         isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         isLoading = false;
//         station = null;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Error fetching station: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void addBatteryRow() {
//     batteryControllers.add({
//       'vehicle': TextEditingController(),
//       'available': TextEditingController(),
//       'total': TextEditingController(),
//       'swapPrice': TextEditingController(),
//       'estimatedTime': TextEditingController(),
//     });
//     setState(() {});
//   }

//   void removeBatteryRow(int index) {
//     for (var ctrl in batteryControllers[index].values) {
//       ctrl.dispose();
//     }
//     batteryControllers.removeAt(index);
//     setState(() {});
//   }

//   Future<void> saveStationUpdates() async {
//     if (station == null) return;

//     try {
//       List<Battery> updatedBatteries =
//           batteryControllers.map((b) {
//             return Battery(
//               vehicleName: b['vehicle']!.text,
//               available: int.tryParse(b['available']!.text) ?? 0,
//               total: int.tryParse(b['total']!.text) ?? 0,
//               swapPrice: double.tryParse(b['swapPrice']!.text) ?? 0.0,
//               estimatedTime: int.tryParse(b['estimatedTime']!.text) ?? 0,
//             );
//           }).toList();

//       final stationRef = FirebaseFirestore.instance
//           .collection('StationDetails')
//           .doc(stationDocId);

//       await stationRef.update({
//         'name': nameController.text.trim(),
//         'address': addressController.text.trim(),
//         'openingTime': openingController.text.trim(),
//         'closingTime': closingController.text.trim(),
//         'latitude': double.tryParse(latController.text) ?? 0.0,
//         'longitude': double.tryParse(lngController.text) ?? 0.0,
//         'price': priceController.text.trim(),
//         'available': int.tryParse(availableController.text) ?? 0,
//         'total': int.tryParse(totalController.text) ?? 0,
//         'isCharging': isCharging,
//         'isSwapping': isSwapping,
//         'isSolar': isSolar,
//         'chargingType': chargingTypeController.text.trim(),
//         'connectors': connectorsController.text.trim(),
//         'batteries': updatedBatteries.map((b) => b.toMap()).toList(),
//         "markerID": markerIDController.text.trim(),
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Station details updated successfully!"),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Failed to update station: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   // QR Scanner Function
//   void openQRScanner() {
//     Navigator.of(context).push(
//       MaterialPageRoute(
//         builder:
//             (context) => QRScannerScreen(
//               stationName: stationName ?? '',
//               onScanSuccess: (bookingId) async {
//                 await confirmBooking(bookingId);
//               },
//             ),
//       ),
//     );
//   }

//   // Confirm booking after QR scan
//   Future<void> confirmBooking(String bookingId) async {
//     try {
//       log("🔍 Attempting to confirm booking: $bookingId");

//       // Update in main bookings collection
//       await FirebaseFirestore.instance
//           .collection('bookings')
//           .doc(bookingId)
//           .update({
//             'status': 'confirmed',
//             'confirmedAt': FieldValue.serverTimestamp(),
//           });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("✅ Booking confirmed successfully!"),
//           backgroundColor: Colors.green,
//         ),
//       );

//       log("✅ Booking $bookingId confirmed");
//     } catch (e) {
//       log("❌ Error confirming booking: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Failed to confirm booking: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     nameController.dispose();
//     addressController.dispose();
//     openingController.dispose();
//     closingController.dispose();
//     latController.dispose();
//     lngController.dispose();
//     priceController.dispose();
//     availableController.dispose();
//     totalController.dispose();
//     chargingTypeController.dispose();
//     connectorsController.dispose();
//     markerIDController.dispose();

//     for (var b in batteryControllers) {
//       b.forEach((_, ctrl) => ctrl.dispose());
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     if (station == null) {
//       return Scaffold(
//         backgroundColor: const Color(0xFF0C0C0E),
//         appBar: AppBar(
//           backgroundColor: const Color(0xFF1A1A1F),
//           title: const Text(
//             "Station Admin",
//             style: TextStyle(color: Colors.white),
//           ),
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.logout, color: Colors.white),
//               onPressed: () async {
//                 await FirebaseAuth.instance.signOut();
//                 Navigator.of(context).pushReplacement(
//                   MaterialPageRoute(builder: (_) => LoginPage()),
//                 );
//               },
//             ),
//           ],
//         ),
//         body: const Center(
//           child: Text(
//             "❌ Your station is not approved by SuperAdmin yet.",
//             style: TextStyle(color: Colors.white, fontSize: 18),
//             textAlign: TextAlign.center,
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: const Color(0xFF0C0C0E),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF1A1A1F),
//         title: Text(station!.name, style: const TextStyle(color: Colors.white)),
//         actions: [
//           // QR Scanner Button
//           IconButton(
//             icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
//             onPressed: openQRScanner,
//             tooltip: "Scan User QR",
//           ),
//           IconButton(
//             icon: const Icon(Icons.logout, color: Colors.white),
//             onPressed: () async {
//               await FirebaseAuth.instance.signOut();
//               Navigator.of(
//                 context,
//               ).pushReplacement(MaterialPageRoute(builder: (_) => LoginPage()));
//             },
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Station Info (keeping existing code)
//             const Text(
//               "Station Info",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 8),

//             // Add this code right after:
//             // const SizedBox(height: 8),
//             // Replace the line: // ... (keep all your existing station info fields)
//             _buildTextField("Station Name", nameController),
//             _buildTextField("Address", addressController),
//             _buildTextField("Opening Time", openingController),
//             _buildTextField("Closing Time", closingController),
//             _buildTextField("Latitude", latController),
//             _buildTextField("Longitude", lngController),
//             _buildTextField("Price", priceController),
//             _buildTextField("Available Slots", availableController),
//             _buildTextField("Total Slots", totalController),
//             _buildTextField("Marker ID", markerIDController),
//             _buildTextField("Charging Type", chargingTypeController),
//             _buildTextField("Connectors", connectorsController),

//             const SizedBox(height: 16),

//             // Checkboxes for features
//             CheckboxListTile(
//               title: const Text(
//                 "Charging Available",
//                 style: TextStyle(color: Colors.white),
//               ),
//               value: isCharging,
//               onChanged: (val) => setState(() => isCharging = val ?? false),
//               activeColor: const Color(0xFF9B5DE5),
//             ),
//             CheckboxListTile(
//               title: const Text(
//                 "Swapping Available",
//                 style: TextStyle(color: Colors.white),
//               ),
//               value: isSwapping,
//               onChanged: (val) => setState(() => isSwapping = val ?? false),
//               activeColor: const Color(0xFF9B5DE5),
//             ),
//             CheckboxListTile(
//               title: const Text(
//                 "Solar Powered",
//                 style: TextStyle(color: Colors.white),
//               ),
//               value: isSolar,
//               onChanged: (val) => setState(() => isSolar = val ?? false),
//               activeColor: const Color(0xFF9B5DE5),
//             ),

//             const SizedBox(height: 16),

//             // Battery Management Section
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   "Battery Management",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.add_circle, color: Color(0xFF9B5DE5)),
//                   onPressed: addBatteryRow,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),

//             ...batteryControllers.asMap().entries.map((entry) {
//               int index = entry.key;
//               var controllers = entry.value;

//               return Card(
//                 color: const Color(0xFF1A1A1F),
//                 margin: const EdgeInsets.only(bottom: 12),
//                 child: Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Column(
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             "Battery ${index + 1}",
//                             style: const TextStyle(
//                               color: Color(0xFF9B5DE5),
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.delete, color: Colors.red),
//                             onPressed: () => removeBatteryRow(index),
//                           ),
//                         ],
//                       ),
//                       _buildTextField("Vehicle Name", controllers['vehicle']!),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildTextField(
//                               "Available",
//                               controllers['available']!,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: _buildTextField(
//                               "Total",
//                               controllers['total']!,
//                             ),
//                           ),
//                         ],
//                       ),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: _buildTextField(
//                               "Swap Price",
//                               controllers['swapPrice']!,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: _buildTextField(
//                               "Est. Time (min)",
//                               controllers['estimatedTime']!,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }).toList(),

//             // ... (keep all your existing station info fields)
//             const SizedBox(height: 24),

//             // Updated Bookings Section
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   "Current Bookings",
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: openQRScanner,
//                   icon: const Icon(Icons.qr_code_scanner, size: 20),
//                   label: const Text("Scan QR"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF9B5DE5),
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 8,
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),

//             // Stream bookings from main 'bookings' collection filtered by station name
//             StreamBuilder<QuerySnapshot>(
//               stream:
//                   FirebaseFirestore.instance
//                       .collection('bookings')
//                       .where(
//                         'stationName',
//                         isEqualTo: stationName,
//                       ) // ✅ Changed to 'stationName'
//                       .orderBy('createdAt', descending: true)
//                       .snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting &&
//                     !snapshot.hasData) {
//                   return const Center(
//                     child: Padding(
//                       padding: EdgeInsets.all(24),
//                       child: CircularProgressIndicator(
//                         color: Color(0xFF9B5DE5),
//                       ),
//                     ),
//                   );
//                 }

//                 if (snapshot.hasError) {
//                   return Card(
//                     color: const Color(0xFF1A1A1F),
//                     child: Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Text(
//                         "Error loading bookings: ${snapshot.error}",
//                         style: const TextStyle(color: Colors.red),
//                       ),
//                     ),
//                   );
//                 }

//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return Card(
//                     color: const Color(0xFF1A1A1F),
//                     child: Padding(
//                       padding: const EdgeInsets.all(24),
//                       child: Column(
//                         children: const [
//                           Icon(
//                             Icons.event_busy,
//                             color: Colors.white54,
//                             size: 48,
//                           ),
//                           SizedBox(height: 12),
//                           Text(
//                             "No bookings yet for this station.",
//                             style: TextStyle(
//                               color: Colors.white70,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }

//                 final bookings = snapshot.data!.docs;
//                 log(
//                   "📋 Found ${bookings.length} bookings for station: $stationName",
//                 );

//                 return Column(
//                   children:
//                       bookings.map((doc) {
//                         final data = doc.data() as Map<String, dynamic>;
//                         final bookingId = doc.id;
//                         final userName =
//                             data['userName']?.toString() ?? 'Unknown User';
//                         final userEmail = data['userEmail']?.toString() ?? '';
//                         final time =
//                             '${data['date'] ?? ''} ${data['timeSlot'] ?? ''}'; // ✅ Combine date + timeSlot
//                         final status =
//                             data['status']?.toString().toLowerCase() ??
//                             'pending';
//                         final userPhone = data['phone']?.toString() ?? '';

//                         final type =
//                             data['bookingType']?.toString() ??
//                             'charging'; // ✅ Use bookingType
//                         return Card(
//                           color: const Color(0xFF1A1A1F),
//                           margin: const EdgeInsets.only(bottom: 12),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                             side: BorderSide(
//                               color:
//                                   status == 'confirmed'
//                                       ? Colors.green.withOpacity(0.5)
//                                       : Colors.orange.withOpacity(0.5),
//                               width: 2,
//                             ),
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             userName,
//                                             style: const TextStyle(
//                                               color: Colors.white,
//                                               fontSize: 16,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                           if (userPhone.isNotEmpty)
//                                             Text(
//                                               userPhone,
//                                               style: const TextStyle(
//                                                 color: Colors.white70,
//                                                 fontSize: 12,
//                                               ),
//                                             ),
//                                           const SizedBox(height: 4),
//                                           Text(
//                                             "Time: $time",
//                                             style: const TextStyle(
//                                               color: Colors.white70,
//                                               fontSize: 14,
//                                             ),
//                                           ),
//                                           const SizedBox(height: 4),
//                                           Text(
//                                             "Type: ${type.toUpperCase()}",
//                                             style: const TextStyle(
//                                               color: Color(0xFF9B5DE5),
//                                               fontSize: 12,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     Container(
//                                       padding: const EdgeInsets.symmetric(
//                                         horizontal: 12,
//                                         vertical: 6,
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color:
//                                             status == 'confirmed'
//                                                 ? Colors.green.withOpacity(0.2)
//                                                 : status == 'cancelled'
//                                                 ? Colors.red.withOpacity(0.2)
//                                                 : Colors.orange.withOpacity(
//                                                   0.2,
//                                                 ),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       child: Text(
//                                         status.toUpperCase(),
//                                         style: TextStyle(
//                                           color:
//                                               status == 'confirmed'
//                                                   ? Colors.green
//                                                   : status == 'cancelled'
//                                                   ? Colors.red
//                                                   : Colors.orange,
//                                           fontSize: 12,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 if (status == 'pending')
//                                   Padding(
//                                     padding: const EdgeInsets.only(top: 12),
//                                     child: Row(
//                                       children: [
//                                         Expanded(
//                                           child: OutlinedButton.icon(
//                                             onPressed: () => openQRScanner(),
//                                             icon: const Icon(
//                                               Icons.qr_code_scanner,
//                                             ),
//                                             label: const Text(
//                                               "Scan to Confirm",
//                                             ),
//                                             style: OutlinedButton.styleFrom(
//                                               foregroundColor: const Color(
//                                                 0xFF9B5DE5,
//                                               ),
//                                               side: const BorderSide(
//                                                 color: Color(0xFF9B5DE5),
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                         const SizedBox(width: 8),
//                                         Expanded(
//                                           child: ElevatedButton(
//                                             onPressed:
//                                                 () => confirmBooking(bookingId),
//                                             style: ElevatedButton.styleFrom(
//                                               backgroundColor: Colors.green,
//                                             ),
//                                             child: const Text("Manual Confirm"),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                 );
//               },
//             ),
//             const SizedBox(height: 24),

//             // Save Button
//             Center(
//               child: ElevatedButton(
//                 onPressed: saveStationUpdates,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF9B5DE5),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 40,
//                     vertical: 16,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                 ),
//                 child: const Text(
//                   "Save All Updates",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//   // Add this method inside _StationAdminScreenState class (before the closing brace)

//   // Add this method inside _StationAdminScreenState class (before the closing brace)

//   Widget _buildTextField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextFormField(
//         controller: controller,
//         style: const TextStyle(color: Colors.white),
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: const TextStyle(color: Colors.white70),
//           filled: true,
//           fillColor: const Color(0xFF1A1A1F),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Color(0xFF9B5DE5)),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Color(0xFF9B5DE5), width: 1),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: Color(0xFF9B5DE5), width: 2),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // QR Scanner Screen
// class QRScannerScreen extends StatefulWidget {
//   final String stationName;
//   final Function(String bookingId) onScanSuccess;

//   const QRScannerScreen({
//     super.key,
//     required this.stationName,
//     required this.onScanSuccess,
//   });

//   @override
//   State<QRScannerScreen> createState() => _QRScannerScreenState();
// }

// class _QRScannerScreenState extends State<QRScannerScreen> {
//   MobileScannerController cameraController = MobileScannerController();
//   bool isProcessing = false;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         title: const Text("Scan User QR Code"),
//         backgroundColor: const Color(0xFF1A1A1F),
//         actions: [
//           IconButton(
//             icon: ValueListenableBuilder<MobileScannerState>(
//               valueListenable: cameraController,
//               builder: (context, state, child) {
//                 final torchState = state.torchState;
//                 return Icon(
//                   torchState == TorchState.on
//                       ? Icons.flash_on
//                       : Icons.flash_off,
//                   color:
//                       torchState == TorchState.on ? Colors.yellow : Colors.grey,
//                 );
//               },
//             ),
//             onPressed: () => cameraController.toggleTorch(),
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           MobileScanner(
//             controller: cameraController,
//             onDetect: (capture) async {
//               if (isProcessing) return;

//               final List<Barcode> barcodes = capture.barcodes;
//               for (final barcode in barcodes) {
//                 if (barcode.rawValue != null) {
//                   setState(() => isProcessing = true);

//                   final bookingId = barcode.rawValue!;
//                   log("📱 Scanned QR: $bookingId");

//                   // Validate booking
//                   final isValid = await validateBooking(bookingId);

//                   if (isValid) {
//                     await widget.onScanSuccess(bookingId);
//                     Navigator.pop(context);
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text("❌ Invalid or already confirmed booking"),
//                         backgroundColor: Colors.red,
//                       ),
//                     );
//                     setState(() => isProcessing = false);
//                   }
//                   break;
//                 }
//               }
//             },
//           ),
//           // Scanning overlay
//           Center(
//             child: Container(
//               width: 250,
//               height: 250,
//               decoration: BoxDecoration(
//                 border: Border.all(color: const Color(0xFF9B5DE5), width: 3),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: 40,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.black54,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Text(
//                   "Align QR code within the frame",
//                   style: TextStyle(color: Colors.white, fontSize: 16),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<bool> validateBooking(String bookingId) async {
//     try {
//       final bookingDoc =
//           await FirebaseFirestore.instance
//               .collection('bookings')
//               .doc(bookingId)
//               .get();

//       if (!bookingDoc.exists) {
//         log("❌ Booking not found");
//         return false;
//       }

//       final data = bookingDoc.data()!;
//       final station = data['stationName']?.toString() ?? '';
//       final status = data['status']?.toString().toLowerCase() ?? '';

//       // Check if booking is for this station and not already confirmed
//       if (station != widget.stationName) {
//         log("❌ Booking is for different station: $station");
//         return false;
//       }

//       if (status == 'confirmed') {
//         log("❌ Booking already confirmed");
//         return false;
//       }

//       return true;
//     } catch (e) {
//       log("❌ Error validating booking: $e");
//       return false;
//     }
//   }

//   @override
//   void dispose() {
//     cameraController.dispose();
//     super.dispose();
//   }
// }

import 'dart:developer';

import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/view/Login_Screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/modal/BatteryModal.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class StationAdminScreen extends StatefulWidget {
  const StationAdminScreen({super.key});

  @override
  State<StationAdminScreen> createState() => _StationAdminScreenState();
}

class _StationAdminScreenState extends State<StationAdminScreen> {
  bool isLoading = true;
  Station? station;

  // Controllers for Station Info
  late TextEditingController nameController;
  late TextEditingController addressController;
  late TextEditingController openingController;
  late TextEditingController closingController;
  late TextEditingController latController;
  late TextEditingController lngController;
  late TextEditingController priceController;
  late TextEditingController availableController;
  late TextEditingController totalController;
  late TextEditingController markerIDController;
  late TextEditingController chargingTypeController;
  late TextEditingController connectorsController;

  late List<Map<String, TextEditingController>> batteryControllers;

  bool isCharging = false;
  bool isSwapping = false;
  bool isSolar = false;

  @override
  void initState() {
    super.initState();
    fetchStationForAdmin();
  }

  String? stationDocId;
  String? stationName;

  Future<void> fetchStationForAdmin() async {
    try {
      final email = FirebaseAuth.instance.currentUser!.email;
      final query =
          await FirebaseFirestore.instance
              .collection('StationDetails')
              .where('adminEmail', isEqualTo: email?.toLowerCase())
              .limit(1)
              .get();

      if (query.docs.isEmpty) {
        log("No station found for email: $email");
        setState(() {
          isLoading = false;
          station = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No station found for this admin"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final doc = query.docs.first;
      stationDocId = doc.id;

      bool isApproved = doc['status'] == true;

      if (!isApproved) {
        setState(() {
          isLoading = false;
          station = null;
        });
        return;
      }

      Station parsedStation = Station.fromMap(doc.data());
      stationName = parsedStation.name;

      // Initialize controllers
      nameController = TextEditingController(text: parsedStation.name);
      addressController = TextEditingController(text: parsedStation.address);
      priceController = TextEditingController(text: parsedStation.price);
      markerIDController = TextEditingController(
        text: parsedStation.markerID.toString(),
      );
      availableController = TextEditingController(
        text: parsedStation.available.toString(),
      );
      totalController = TextEditingController(
        text: parsedStation.total.toString(),
      );
      openingController = TextEditingController(
        text: parsedStation.openingTime.toString(),
      );
      closingController = TextEditingController(
        text: parsedStation.closingTime.toString(),
      );
      latController = TextEditingController(
        text: parsedStation.position.latitude.toString(),
      );
      lngController = TextEditingController(
        text: parsedStation.position.longitude.toString(),
      );

      chargingTypeController = TextEditingController(
        text: parsedStation.chargerTypes.toString(),
      );
      connectorsController = TextEditingController(
        text: parsedStation.connectors.toString(),
      );

      isCharging = parsedStation.isCharging;
      isSwapping = parsedStation.isSwapping;
      isSolar = parsedStation.isSolar;

      batteryControllers =
          parsedStation.batteries
              .map(
                (b) => {
                  'vehicle': TextEditingController(text: b.vehicleName),
                  'available': TextEditingController(
                    text: b.available.toString(),
                  ),
                  'total': TextEditingController(text: b.total.toString()),
                  'swapPrice': TextEditingController(
                    text: b.swapPrice.toString(),
                  ),
                  'estimatedTime': TextEditingController(
                    text: b.estimatedTime.toString(),
                  ),
                },
              )
              .toList();

      setState(() {
        station = parsedStation;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        station = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error fetching station: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void addBatteryRow() {
    batteryControllers.add({
      'vehicle': TextEditingController(),
      'available': TextEditingController(),
      'total': TextEditingController(),
      'swapPrice': TextEditingController(),
      'estimatedTime': TextEditingController(),
    });
    setState(() {});
  }

  void removeBatteryRow(int index) {
    for (var ctrl in batteryControllers[index].values) {
      ctrl.dispose();
    }
    batteryControllers.removeAt(index);
    setState(() {});
  }

  Future<void> saveStationUpdates() async {
    if (station == null) return;

    try {
      List<Battery> updatedBatteries =
          batteryControllers.map((b) {
            return Battery(
              vehicleName: b['vehicle']!.text,
              available: int.tryParse(b['available']!.text) ?? 0,
              total: int.tryParse(b['total']!.text) ?? 0,
              swapPrice: double.tryParse(b['swapPrice']!.text) ?? 0.0,
              estimatedTime: int.tryParse(b['estimatedTime']!.text) ?? 0,
            );
          }).toList();

      final stationRef = FirebaseFirestore.instance
          .collection('StationDetails')
          .doc(stationDocId);

      await stationRef.update({
        'name': nameController.text.trim(),
        'address': addressController.text.trim(),
        'openingTime': openingController.text.trim(),
        'closingTime': closingController.text.trim(),
        'latitude': double.tryParse(latController.text) ?? 0.0,
        'longitude': double.tryParse(lngController.text) ?? 0.0,
        'price': priceController.text.trim(),
        'available': int.tryParse(availableController.text) ?? 0,
        'total': int.tryParse(totalController.text) ?? 0,
        'isCharging': isCharging,
        'isSwapping': isSwapping,
        'isSolar': isSolar,
        'chargingType': chargingTypeController.text.trim(),
        'connectors': connectorsController.text.trim(),
        'batteries': updatedBatteries.map((b) => b.toMap()).toList(),
        "markerID": markerIDController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Station details updated successfully!"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update station: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // QR Scanner Function
  void openQRScanner() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => QRScannerScreen(
              stationName: stationName ?? '',
              onScanSuccess: (bookingId) async {
                await confirmBooking(bookingId);
              },
            ),
      ),
    );
  }

  // Confirm booking after QR scan
  Future<void> confirmBooking(String bookingId) async {
    try {
      log("🔍 Attempting to confirm booking: $bookingId");

      // Update in main bookings collection
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(bookingId)
          .update({
            'status': 'confirmed',
            'confirmedAt': FieldValue.serverTimestamp(),
          });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Booking confirmed successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      log("✅ Booking $bookingId confirmed");
    } catch (e) {
      log("❌ Error confirming booking: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to confirm booking: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    openingController.dispose();
    closingController.dispose();
    latController.dispose();
    lngController.dispose();
    priceController.dispose();
    availableController.dispose();
    totalController.dispose();
    chargingTypeController.dispose();
    connectorsController.dispose();
    markerIDController.dispose();

    for (var b in batteryControllers) {
      b.forEach((_, ctrl) => ctrl.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (station == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF0C0C0E),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1A1A1F),
          title: const Text(
            "Station Admin",
            style: TextStyle(color: Colors.white),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => LoginPage()),
                );
              },
            ),
          ],
        ),
        body: const Center(
          child: Text(
            "❌ Your station is not approved by SuperAdmin yet.",
            style: TextStyle(color: Colors.white, fontSize: 18),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1F),
        title: Text(station!.name, style: const TextStyle(color: Colors.white)),
        actions: [
          // QR Scanner Button
          IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
            onPressed: openQRScanner,
            tooltip: "Scan User QR",
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.of(
                context,
              ).pushReplacement(MaterialPageRoute(builder: (_) => LoginPage()));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Station Info (keeping existing code)
            // 🟣 Station Information Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.purpleAccent.withOpacity(0.4),
                    ),
                  ),
                  child: Icon(
                    Icons.business,
                    color: Colors.purpleAccent.withOpacity(0.6),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Station Information",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Update your station details",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 🟣 Box Container for all textfields
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1F),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCustomField(
                    label: "Station Name",
                    hint: "eg. Ampora Station",
                    icon: Icons.business,
                    controller: nameController,
                  ),
                  _buildCustomField(
                    label: "Address",
                    hint: "eg. 221B Baker Street, Mumbai",
                    icon: Icons.location_on,
                    controller: addressController,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCustomDropdown(
                          label: "Opening Time",
                          icon: Icons.access_time,
                          options: _generateTimeOptions(),
                          controller: openingController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildCustomDropdown(
                          label: "Closing Time",
                          icon: Icons.access_time_filled,
                          options: _generateTimeOptions(),
                          controller: closingController,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCustomField(
                          label: "Latitude",
                          hint: "eg. 19.0760",
                          icon: Icons.pin_drop,
                          controller: latController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildCustomField(
                          label: "Longitude",
                          hint: "eg. 72.8777",
                          icon: Icons.pin_drop_outlined,
                          controller: lngController,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCustomField(
                          label: "Price (₹/kWh)",
                          hint: "eg. 15",
                          icon: Icons.currency_rupee,
                          controller: priceController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildCustomField(
                          label: "Marker ID",
                          hint: "eg. MK123",
                          icon: Icons.location_searching,
                          controller: markerIDController,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCustomField(
                          label: "Available Slots",
                          hint: "eg. 4",
                          icon: Icons.ev_station,
                          controller: availableController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildCustomField(
                          label: "Total Slots",
                          hint: "eg. 6",
                          icon: Icons.battery_charging_full,
                          controller: totalController,
                        ),
                      ),
                    ],
                  ),
                  _buildMultiSelectField(
                    label: "Charging Type",
                    hint: "Select charging types",
                    icon: Icons.electric_bolt,
                    controller: chargingTypeController,
                    options: const ["AC Slow", "AC Fast", "DC Fast"],
                  ),
                  _buildMultiSelectField(
                    label: "Connectors",
                    hint: "Select connector types",
                    icon: Icons.power,
                    controller: connectorsController,
                    options: const [
                      "Type 2 (AC)",
                      "Bharat AC001",
                      "Bharat DC001",
                      "CCS Type 2",
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Checkboxes for features
            CheckboxListTile(
              title: const Text(
                "Charging Available",
                style: TextStyle(color: Colors.white),
              ),
              value: isCharging,
              onChanged: (val) => setState(() => isCharging = val ?? false),
              activeColor: const Color(0xFF9B5DE5),
            ),
            CheckboxListTile(
              title: const Text(
                "Swapping Available",
                style: TextStyle(color: Colors.white),
              ),
              value: isSwapping,
              onChanged: (val) => setState(() => isSwapping = val ?? false),
              activeColor: const Color(0xFF9B5DE5),
            ),
            CheckboxListTile(
              title: const Text(
                "Solar Powered",
                style: TextStyle(color: Colors.white),
              ),
              value: isSolar,
              onChanged: (val) => setState(() => isSolar = val ?? false),
              activeColor: const Color(0xFF9B5DE5),
            ),

            const SizedBox(height: 16),

            // Battery Management Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Battery Management",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Color(0xFF9B5DE5)),
                  onPressed: addBatteryRow,
                ),
              ],
            ),
            const SizedBox(height: 8),

            ...batteryControllers.asMap().entries.map((entry) {
              int index = entry.key;
              var controllers = entry.value;

              return Card(
                color: const Color(0xFF1A1A1F),
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Battery ${index + 1}",
                            style: const TextStyle(
                              color: Color(0xFF9B5DE5),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => removeBatteryRow(index),
                          ),
                        ],
                      ),
                      _buildTextField("Vehicle Name", controllers['vehicle']!),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              "Available",
                              controllers['available']!,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              "Total",
                              controllers['total']!,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              "Swap Price",
                              controllers['swapPrice']!,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              "Est. Time (min)",
                              controllers['estimatedTime']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),

            // ... (keep all your existing station info fields)
            const SizedBox(height: 24),

            // Updated Bookings Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Current Bookings",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: openQRScanner,
                  icon: const Icon(Icons.qr_code_scanner, size: 20),
                  label: const Text("Scan QR"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9B5DE5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Stream bookings from main 'bookings' collection filtered by station name
            StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('bookings')
                      .where(
                        'stationName',
                        isEqualTo: stationName,
                      ) // ✅ Changed to 'stationName'
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: Color(0xFF9B5DE5),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Card(
                    color: const Color(0xFF1A1A1F),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        "Error loading bookings: ${snapshot.error}",
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Card(
                    color: const Color(0xFF1A1A1F),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: const [
                          Icon(
                            Icons.event_busy,
                            color: Colors.white54,
                            size: 48,
                          ),
                          SizedBox(height: 12),
                          Text(
                            "No bookings yet for this station.",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final bookings = snapshot.data!.docs;
                log(
                  "📋 Found ${bookings.length} bookings for station: $stationName",
                );

                return Column(
                  children:
                      bookings.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final bookingId = doc.id;
                        final userName =
                            data['userName']?.toString() ?? 'Unknown User';
                        final userEmail = data['userEmail']?.toString() ?? '';
                        final time =
                            '${data['date'] ?? ''} ${data['timeSlot'] ?? ''}'; // ✅ Combine date + timeSlot
                        final status =
                            data['status']?.toString().toLowerCase() ??
                            'pending';
                        final userPhone = data['phone']?.toString() ?? '';

                        final type =
                            data['bookingType']?.toString() ??
                            'charging'; // ✅ Use bookingType
                        return Card(
                          color: const Color(0xFF1A1A1F),
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color:
                                  status == 'confirmed'
                                      ? Colors.green.withOpacity(0.5)
                                      : Colors.orange.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            userName,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (userPhone.isNotEmpty)
                                            Text(
                                              userPhone,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12,
                                              ),
                                            ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Time: $time",
                                            style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Type: ${type.toUpperCase()}",
                                            style: const TextStyle(
                                              color: Color(0xFF9B5DE5),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            status == 'confirmed'
                                                ? Colors.green.withOpacity(0.2)
                                                : status == 'cancelled'
                                                ? Colors.red.withOpacity(0.2)
                                                : Colors.orange.withOpacity(
                                                  0.2,
                                                ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                          color:
                                              status == 'confirmed'
                                                  ? Colors.green
                                                  : status == 'cancelled'
                                                  ? Colors.red
                                                  : Colors.orange,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (status == 'pending')
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => openQRScanner(),
                                            icon: const Icon(
                                              Icons.qr_code_scanner,
                                            ),
                                            label: const Text(
                                              "Scan to Confirm",
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(
                                                0xFF9B5DE5,
                                              ),
                                              side: const BorderSide(
                                                color: Color(0xFF9B5DE5),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed:
                                                () => confirmBooking(bookingId),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                            ),
                                            child: const Text("Manual Confirm"),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),

            // Save Button
            Center(
              child: ElevatedButton(
                onPressed: saveStationUpdates,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9B5DE5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  "Save All Updates",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // Add this method inside _StationAdminScreenState class (before the closing brace)

  // Add this method inside _StationAdminScreenState class (before the closing brace)

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: const Color(0xFF1A1A1F),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF9B5DE5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF9B5DE5), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF9B5DE5), width: 2),
          ),
        ),
      ),
    );
  }

  // Styled textfield with icon + hint
  Widget _buildCustomField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: Colors.purpleAccent.withOpacity(0.5),
              ),
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF121216),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.purpleAccent.withOpacity(0.3),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Colors.purpleAccent,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  //  Dropdown time selector
  Widget _buildCustomDropdown({
    required String label,
    required IconData icon,
    required List<String> options,
    required TextEditingController controller,
  }) {
    String? currentValue =
        options.contains(controller.text)
            ? controller.text
            : null; // avoid crash if not in list

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF141416),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.purpleAccent.withOpacity(0.6)),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentValue,
                    hint: Text(
                      "Select $label",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                      ),
                    ),
                    dropdownColor: const Color(0xFF1A1A1F),
                    isExpanded: true,
                    menuMaxHeight: 150, //  Limit dropdown height here
                    borderRadius: BorderRadius.circular(10),
                    items:
                        options
                            .map(
                              (option) => DropdownMenuItem<String>(
                                value: option,
                                child: Text(
                                  option,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) {
                      setState(() {
                        controller.text = value ?? '';
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  //  Multi-select dropdowns (for charging type & connectors)
  Widget _buildMultiSelectField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required List<String> options,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () async {
              final selected = await showDialog<List<String>>(
                context: context,
                builder: (context) {
                  final selectedItems =
                      controller.text
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toSet();

                  return AlertDialog(
                    backgroundColor: const Color(0xFF1A1A1F),
                    title: Text(
                      label,
                      style: const TextStyle(color: Colors.white),
                    ),
                    content: SingleChildScrollView(
                      child: Column(
                        children:
                            options
                                .map(
                                  (opt) => CheckboxListTile(
                                    activeColor: Colors.purpleAccent,
                                    checkColor: Colors.black,
                                    title: Text(
                                      opt,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    value: selectedItems.contains(opt),
                                    onChanged: (checked) {
                                      if (checked == true) {
                                        selectedItems.add(opt);
                                      } else {
                                        selectedItems.remove(opt);
                                      }
                                      setState(() {});
                                    },
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed:
                            () =>
                                Navigator.pop(context, selectedItems.toList()),
                        child: const Text(
                          "Done",
                          style: TextStyle(color: Colors.purpleAccent),
                        ),
                      ),
                    ],
                  );
                },
              );
              if (selected != null) {
                controller.text = selected.join(', ');
                setState(() {});
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF121216),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.purpleAccent.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, color: Colors.purpleAccent.withOpacity(0.5)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      controller.text.isEmpty ? hint : controller.text,
                      style: TextStyle(
                        color:
                            controller.text.isEmpty
                                ? Colors.white38
                                : Colors.white,
                      ),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🕒 Generate dropdown time list
  List<String> _generateTimeOptions() {
    final times = <String>[];
    for (int hour = 0; hour < 24; hour++) {
      final time = '${hour.toString().padLeft(2, '0')}:00';
      times.add(time);
    }
    return times;
  }
}

// QR Scanner Screen
class QRScannerScreen extends StatefulWidget {
  final String stationName;
  final Function(String bookingId) onScanSuccess;

  const QRScannerScreen({
    super.key,
    required this.stationName,
    required this.onScanSuccess,
  });

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Scan User QR Code"),
        backgroundColor: const Color(0xFF1A1A1F),
        actions: [
          IconButton(
            icon: ValueListenableBuilder<MobileScannerState>(
              valueListenable: cameraController,
              builder: (context, state, child) {
                final torchState = state.torchState;
                return Icon(
                  torchState == TorchState.on
                      ? Icons.flash_on
                      : Icons.flash_off,
                  color:
                      torchState == TorchState.on ? Colors.yellow : Colors.grey,
                );
              },
            ),
            onPressed: () => cameraController.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) async {
              if (isProcessing) return;

              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  setState(() => isProcessing = true);

                  final bookingId = barcode.rawValue!;
                  log("📱 Scanned QR: $bookingId");

                  // Validate booking
                  final isValid = await validateBooking(bookingId);

                  if (isValid) {
                    await widget.onScanSuccess(bookingId);
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("❌ Invalid or already confirmed booking"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    setState(() => isProcessing = false);
                  }
                  break;
                }
              }
            },
          ),
          // Scanning overlay
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF9B5DE5), width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "Align QR code within the frame",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> validateBooking(String bookingId) async {
    try {
      final bookingDoc =
          await FirebaseFirestore.instance
              .collection('bookings')
              .doc(bookingId)
              .get();

      if (!bookingDoc.exists) {
        log("❌ Booking not found");
        return false;
      }

      final data = bookingDoc.data()!;
      final station = data['stationName']?.toString() ?? '';
      final status = data['status']?.toString().toLowerCase() ?? '';

      // Check if booking is for this station and not already confirmed
      if (station != widget.stationName) {
        log("❌ Booking is for different station: $station");
        return false;
      }

      if (status == 'confirmed') {
        log("❌ Booking already confirmed");
        return false;
      }

      return true;
    } catch (e) {
      log("❌ Error validating booking: $e");
      return false;
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}
