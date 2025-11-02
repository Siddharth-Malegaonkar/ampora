// import 'dart:developer';
// import 'dart:io';
// import 'package:ampora/controller/Station_Controller.dart';
// import 'package:ampora/view/Login_Screen.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class AddStationScreen extends StatefulWidget {
//   const AddStationScreen({super.key});

//   @override
//   State<AddStationScreen> createState() => _AddStationScreenState();
// }

// class _AddStationScreenState extends State<AddStationScreen> {
//   // --- Text Controllers ---
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController priceController = TextEditingController();
//   final TextEditingController availableController = TextEditingController();
//   final TextEditingController typeController = TextEditingController();
//   final TextEditingController addressController = TextEditingController();
//   final TextEditingController ratingController = TextEditingController();
//   final TextEditingController totalController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController openingController = TextEditingController();
//   final TextEditingController closingController = TextEditingController();

//   final TextEditingController adminEmailController = TextEditingController();
//   final TextEditingController adminPasswordController = TextEditingController();
//   final TextEditingController markerIdController = TextEditingController();

//   final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
//   final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
//   ImagePicker imagePicker = ImagePicker();
//   StationController _stationController = StationController();

//   // Battery list controllers
//   List<Map<String, TextEditingController>> batteryControllers = [];

//   // --- Toggle switches ---
//   bool isCharging = true;
//   bool isSwapping = false;
//   bool isSolar = false;
//   XFile? selectedImageFile;
//   bool _isLoading = false;

//   // --- Connectors & Charger types ---
//   final List<String> connectors = [];
//   final List<String> chargerTypes = [];

//   final List<String> availableConnectors = [
//     "Type 2 (AC)",
//     "Bharat AC001",
//     "Bharat DC001",
//     "CCS Type 2",
//     "CHAdeMO",
//   ];

//   final List<String> availableChargerTypes = ["AC Slow", "AC Fast", "DC Fast"];

//   // --- Google Map Position ---
//   LatLng selectedPosition = const LatLng(18.5204, 73.8567);
//   GoogleMapController? _mapController;
//   bool _mapMoving = false;

//   // --- Methods for batteries ---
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
//     // dispose controllers to avoid memory leak
//     batteryControllers[index].forEach((_, ctrl) => ctrl.dispose());
//     batteryControllers.removeAt(index);
//     setState(() {});
//   }

//   // --- Submit Station (Firestore) ---
//   Future<void> addStationToFirebase() async {
//     setState(() => _isLoading = true);

//     final FirebaseAuth _auth = FirebaseAuth.instance;

//     UserCredential adminCredential;
//     try {
//       adminCredential = await _auth.createUserWithEmailAndPassword(
//         email: adminEmailController.text.trim(),
//         password: adminPasswordController.text.trim(),
//       );

//       // Save the role and UID in Firestore under 'users' collection
//       await _firebaseFirestore
//           .collection("users")
//           .doc(adminCredential.user!.uid)
//           .set({
//             "email": adminEmailController.text.trim(),
//             "role": "stationAdmin",
//             "createdAt": FieldValue.serverTimestamp(),
//           });

//       // Optionally, link the UID to your station document
//       // stationData['adminUID'] = adminCredential.user!.uid;
//     } on FirebaseAuthException catch (e) {
//       setState(() => _isLoading = false);
//       if (e.code == 'email-already-in-use') {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("This admin email already exists!")),
//         );
//         return;
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed to create admin: ${e.message}")),
//         );
//         return;
//       }
//     }

//     try {
//       // Prepare Battery list if swapping is enabled
//       List<Map<String, dynamic>> batteries = [];
//       if (isSwapping) {
//         for (var b in batteryControllers) {
//           batteries.add({
//             'vehicleName': b['vehicle']!.text,
//             'available': int.tryParse(b['available']!.text) ?? 0,
//             'total': int.tryParse(b['total']!.text) ?? 0,
//             'swapPrice': double.tryParse(b['swapPrice']!.text) ?? 0.0,
//             'estimatedTime': int.tryParse(b['estimatedTime']!.text) ?? 0,
//           });
//         }
//       }

//       String fileName =
//           "${DateTime.now().millisecondsSinceEpoch}_${selectedImageFile!.name}";

//       await _stationController.uploadImage(
//         fileName: fileName,
//         selectedFile: File(selectedImageFile!.path),
//       );
//       String generatedUrl = await _stationController.downloadImage(
//         fileName: fileName,
//       );
//       log("URL: $generatedUrl");

//       // Create the Station data map
//       Map<String, dynamic> stationData = {
//         'name': nameController.text.trim(),
//         'stationImage': generatedUrl,
//         'price': priceController.text.trim(),
//         'available': int.tryParse(availableController.text) ?? 0,
//         'type': typeController.text.trim(),
//         'address': addressController.text.trim(),
//         'rating': int.tryParse(ratingController.text) ?? 0,
//         'total': int.tryParse(totalController.text) ?? 0,
//         'phoneNumber': phoneController.text.trim(),
//         'openingTime': openingController.text.trim(),
//         'closingTime': closingController.text.trim(),
//         'connectors': connectors,
//         'chargerTypes': chargerTypes,
//         'isCharging': isCharging,
//         'isSwapping': isSwapping,
//         'isSolar': isSolar,
//         'latitude': selectedPosition.latitude,
//         'longitude': selectedPosition.longitude,
//         'batteries': batteries,
//         'createdAt': FieldValue.serverTimestamp(),
//         'status': false, // pending approval by super admin
//         'adminEmail': adminEmailController.text.trim().toLowerCase(),
//         // 'adminPassword': adminPasswordController.text.trim(),
//         'markerID': markerIdController.text.trim(),
//       };

//       // Save to Firestore
//       await _firebaseFirestore.collection("StationDetails").add(stationData);

//       setState(() => _isLoading = false);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: const Text('✅ Station added successfully!'),
//           backgroundColor: Colors.green,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );

//       clearFields();
//       Navigator.of(context).push(
//         MaterialPageRoute(
//           builder: (context) {
//             return const LoginPage();
//           },
//         ),
//       );
//     } catch (e) {
//       setState(() => _isLoading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('❌ Failed to add station: $e'),
//           backgroundColor: Colors.redAccent,
//         ),
//       );
//       log("$e");
//     }
//   }

//   void clearFields() {
//     nameController.clear();
//     priceController.clear();
//     availableController.clear();
//     typeController.clear();
//     addressController.clear();
//     ratingController.clear();
//     totalController.clear();
//     phoneController.clear();
//     openingController.clear();
//     closingController.clear();

//     adminEmailController.clear();
//     selectedImageFile = null;
//     adminPasswordController.clear();
//     markerIdController.clear();
//     // dispose battery controllers
//     for (var m in batteryControllers) {
//       m.forEach((_, ctrl) => ctrl.dispose());
//     }
//     batteryControllers.clear();
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     // dispose all controllers
//     nameController.dispose();
//     priceController.dispose();
//     availableController.dispose();
//     typeController.dispose();
//     addressController.dispose();
//     ratingController.dispose();
//     totalController.dispose();
//     phoneController.dispose();
//     openingController.dispose();
//     closingController.dispose();

//     adminEmailController.dispose();
//     adminPasswordController.dispose();
//     markerIdController.clear();
//     for (var m in batteryControllers) {
//       m.forEach((_, ctrl) => ctrl.dispose());
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     const primaryColor = Color(0xFF9B5DE5);

//     InputDecoration styledInput(String label) => InputDecoration(
//       labelText: label,
//       labelStyle: const TextStyle(color: Color(0xFFC4C4C4), fontSize: 14),
//       filled: true,
//       fillColor: const Color(0xFF1A1A1F),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(23),
//         borderSide: BorderSide(
//           color: const Color(0xFF9B5DE5).withOpacity(0.35),
//           width: 1.5,
//         ),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(23),
//         borderSide: const BorderSide(color: Color(0xFF9B5DE5), width: 2),
//       ),
//     );

//     return Stack(
//       children: [
//         Scaffold(
//           backgroundColor: const Color(0xFF0C0C0E),
//           appBar: AppBar(
//             backgroundColor: const Color(0xFF9B5DE5),
//             title: const Text(
//               'Add Station',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontFamily: "Arimo",
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             centerTitle: true,
//             elevation: 0,
//             iconTheme: const IconThemeData(color: Colors.white),
//           ),
//           body: SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             physics: _mapMoving ? const NeverScrollableScrollPhysics() : null,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Admin Info Card
//                 Container(
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1A1A1F),
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(
//                       color: const Color(0xFF9B5DE5).withOpacity(0.3),
//                       width: 1,
//                     ),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Column(
//                       children: [
//                         const Align(
//                           alignment: Alignment.centerLeft,
//                           child: Text(
//                             'Admin Info',
//                             style: TextStyle(
//                               fontSize: 18,
//                               color: Color(0xFF9B5DE5),
//                               fontWeight: FontWeight.bold,
//                               fontFamily: "Arimo",
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: adminEmailController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Admin Email'),
//                           keyboardType: TextInputType.emailAddress,
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: adminPasswordController,
//                           obscureText: true,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Admin Password'),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // Station Info Card
//                 Container(
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1A1A1F),
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(
//                       color: const Color(0xFF9B5DE5).withOpacity(0.3),
//                       width: 1,
//                     ),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Column(
//                       children: [
//                         const Align(
//                           alignment: Alignment.centerLeft,
//                           child: Text(
//                             'Station Details',
//                             style: TextStyle(
//                               fontSize: 18,
//                               color: Color(0xFF9B5DE5),
//                               fontWeight: FontWeight.bold,
//                               fontFamily: "Arimo",
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: nameController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Station Name'),
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: priceController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Price'),
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: availableController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Available Slots'),
//                           keyboardType: TextInputType.number,
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: typeController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Type'),
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: addressController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Address'),
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: ratingController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Rating'),
//                           keyboardType: TextInputType.number,
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: totalController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Total Slots'),
//                           keyboardType: TextInputType.number,
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: phoneController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Phone Number'),
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: openingController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Opening Time (HHMM)'),
//                           keyboardType: TextInputType.number,
//                         ),
//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: closingController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput('Closing Time (HHMM)'),
//                           keyboardType: TextInputType.number,
//                         ),
//                         const SizedBox(height: 16),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text(
//                               'Station Image',
//                               style: TextStyle(
//                                 color: Color(0xFFC4C4C4),
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 14,
//                               ),
//                             ),
//                             const SizedBox(height: 10),
//                             GestureDetector(
//                               onTap: () async {
//                                 selectedImageFile = await imagePicker.pickImage(
//                                   source: ImageSource.gallery,
//                                 );
//                                 setState(() {});
//                               },
//                               child: Container(
//                                 height: 150,
//                                 width: double.infinity,
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFF1A1A1F),
//                                   borderRadius: BorderRadius.circular(23),
//                                   border: Border.all(
//                                     color: const Color(
//                                       0xFF9B5DE5,
//                                     ).withOpacity(0.35),
//                                     width: 1.5,
//                                   ),
//                                 ),
//                                 child:
//                                     selectedImageFile != null
//                                         ? ClipRRect(
//                                           borderRadius: BorderRadius.circular(
//                                             23,
//                                           ),
//                                           child: Image.file(
//                                             File(selectedImageFile!.path),
//                                             fit: BoxFit.cover,
//                                           ),
//                                         )
//                                         : const Center(
//                                           child: Icon(
//                                             Icons.add_a_photo,
//                                             color: Color(0xFF9B5DE5),
//                                             size: 40,
//                                           ),
//                                         ),
//                               ),
//                             ),
//                           ],
//                         ),

//                         const SizedBox(height: 16),
//                         TextField(
//                           controller: markerIdController,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 14,
//                           ),
//                           decoration: styledInput("MarkerID Name"),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // Connectors Selection
//                 const Text(
//                   'Connectors',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                     fontSize: 16,
//                     fontFamily: "Arimo",
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Wrap(
//                   spacing: 8,
//                   runSpacing: 8,
//                   children:
//                       availableConnectors.map((e) {
//                         final selected = connectors.contains(e);
//                         return ChoiceChip(
//                           label: Text(e),
//                           selected: selected,
//                           selectedColor: const Color(0xFF9B5DE5),
//                           backgroundColor: const Color(0xFF1A1A1F),
//                           labelStyle: TextStyle(
//                             color:
//                                 selected
//                                     ? Colors.white
//                                     : const Color(0xFFC4C4C4),
//                             fontWeight:
//                                 selected ? FontWeight.bold : FontWeight.normal,
//                           ),
//                           side: BorderSide(
//                             color: const Color(0xFF9B5DE5).withOpacity(0.35),
//                           ),
//                           onSelected: (val) {
//                             setState(() {
//                               if (val)
//                                 connectors.add(e);
//                               else
//                                 connectors.remove(e);
//                             });
//                           },
//                         );
//                       }).toList(),
//                 ),

//                 const SizedBox(height: 20),

//                 // Charger Types
//                 const Text(
//                   'Charger Types',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                     fontSize: 16,
//                     fontFamily: "Arimo",
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Wrap(
//                   spacing: 8,
//                   runSpacing: 8,
//                   children:
//                       availableChargerTypes.map((e) {
//                         final selected = chargerTypes.contains(e);
//                         return ChoiceChip(
//                           label: Text(e),
//                           selected: selected,
//                           selectedColor: const Color(0xFF9B5DE5),
//                           backgroundColor: const Color(0xFF1A1A1F),
//                           labelStyle: TextStyle(
//                             color:
//                                 selected
//                                     ? Colors.white
//                                     : const Color(0xFFC4C4C4),
//                             fontWeight:
//                                 selected ? FontWeight.bold : FontWeight.normal,
//                           ),
//                           side: BorderSide(
//                             color: const Color(0xFF9B5DE5).withOpacity(0.35),
//                           ),
//                           onSelected: (val) {
//                             setState(() {
//                               if (val)
//                                 chargerTypes.add(e);
//                               else
//                                 chargerTypes.remove(e);
//                             });
//                           },
//                         );
//                       }).toList(),
//                 ),

//                 const SizedBox(height: 20),

//                 // Toggle Switches
//                 Container(
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1A1A1F),
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(
//                       color: const Color(0xFF9B5DE5).withOpacity(0.3),
//                       width: 1,
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       SwitchListTile(
//                         title: const Text(
//                           'Charging Available',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontFamily: "Arimo",
//                           ),
//                         ),
//                         value: isCharging,
//                         activeColor: const Color(0xFF9B5DE5),
//                         onChanged: (val) => setState(() => isCharging = val),
//                       ),
//                       Divider(
//                         color: const Color(0xFF9B5DE5).withOpacity(0.2),
//                         height: 1,
//                       ),
//                       SwitchListTile(
//                         title: const Text(
//                           'Swapping Available',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontFamily: "Arimo",
//                           ),
//                         ),
//                         value: isSwapping,
//                         activeColor: const Color(0xFF9B5DE5),
//                         onChanged: (val) => setState(() => isSwapping = val),
//                       ),
//                       Divider(
//                         color: const Color(0xFF9B5DE5).withOpacity(0.2),
//                         height: 1,
//                       ),
//                       SwitchListTile(
//                         title: const Text(
//                           'Solar Powered',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontFamily: "Arimo",
//                           ),
//                         ),
//                         value: isSolar,
//                         activeColor: const Color(0xFF9B5DE5),
//                         onChanged: (val) => setState(() => isSolar = val),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // Map Card (UNCHANGED)
//                 Card(
//                   color: Colors.blueGrey.shade800.withOpacity(0.6),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Column(
//                     children: [
//                       const Padding(
//                         padding: EdgeInsets.all(8.0),
//                         child: Align(
//                           alignment: Alignment.centerLeft,
//                           child: Text(
//                             'Select Station Location',
//                             style: TextStyle(
//                               color: Color(0xFF9B5DE5),
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(
//                         height: 300,
//                         child: Listener(
//                           onPointerDown:
//                               (_) => setState(() => _mapMoving = true),
//                           onPointerUp:
//                               (_) => setState(() => _mapMoving = false),
//                           child: GoogleMap(
//                             initialCameraPosition: CameraPosition(
//                               target: selectedPosition,
//                               zoom: 15,
//                             ),
//                             onMapCreated:
//                                 (controller) => _mapController = controller,
//                             markers: {
//                               Marker(
//                                 markerId: const MarkerId('selected'),
//                                 position: selectedPosition,
//                               ),
//                             },
//                             onTap: (latLng) {
//                               setState(() => selectedPosition = latLng);
//                               _mapController?.animateCamera(
//                                 CameraUpdate.newLatLngZoom(latLng, 16),
//                               );
//                             },
//                             myLocationEnabled: true,
//                             myLocationButtonEnabled: true,
//                             zoomControlsEnabled: true,
//                             gestureRecognizers:
//                                 <Factory<OneSequenceGestureRecognizer>>{
//                                   Factory<PanGestureRecognizer>(
//                                     () => PanGestureRecognizer(),
//                                   ),
//                                   Factory<ScaleGestureRecognizer>(
//                                     () => ScaleGestureRecognizer(),
//                                   ),
//                                   Factory<TapGestureRecognizer>(
//                                     () => TapGestureRecognizer(),
//                                   ),
//                                   Factory<VerticalDragGestureRecognizer>(
//                                     () => VerticalDragGestureRecognizer(),
//                                   ),
//                                 },
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Padding(
//                         padding: const EdgeInsets.only(bottom: 10),
//                         child: Text(
//                           'Lat: ${selectedPosition.latitude.toStringAsFixed(6)}, Lng: ${selectedPosition.longitude.toStringAsFixed(6)}',
//                           style: const TextStyle(color: Colors.white70),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // --- Battery Fields if swapping ---
//                 if (isSwapping)
//                   Container(
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF1A1A1F),
//                       borderRadius: BorderRadius.circular(16),
//                       border: Border.all(
//                         color: const Color(0xFF9B5DE5).withOpacity(0.3),
//                         width: 1,
//                       ),
//                     ),
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             'Batteries',
//                             style: TextStyle(
//                               color: Color(0xFF9B5DE5),
//                               fontWeight: FontWeight.bold,
//                               fontSize: 18,
//                               fontFamily: "Arimo",
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           ...batteryControllers.asMap().entries.map((entry) {
//                             int index = entry.key;
//                             var b = entry.value;
//                             return Container(
//                               margin: const EdgeInsets.only(bottom: 16),
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFF0C0C0E),
//                                 borderRadius: BorderRadius.circular(16),
//                                 border: Border.all(
//                                   color: const Color(
//                                     0xFF9B5DE5,
//                                   ).withOpacity(0.2),
//                                   width: 1,
//                                 ),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(16),
//                                 child: Column(
//                                   children: [
//                                     TextField(
//                                       controller: b['vehicle'],
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 14,
//                                       ),
//                                       decoration: styledInput('Vehicle Name'),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextField(
//                                       controller: b['available'],
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 14,
//                                       ),
//                                       decoration: styledInput('Available'),
//                                       keyboardType: TextInputType.number,
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextField(
//                                       controller: b['total'],
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 14,
//                                       ),
//                                       decoration: styledInput('Total'),
//                                       keyboardType: TextInputType.number,
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextField(
//                                       controller: b['swapPrice'],
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 14,
//                                       ),
//                                       decoration: styledInput('Swap Price'),
//                                       keyboardType: TextInputType.number,
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextField(
//                                       controller: b['estimatedTime'],
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 14,
//                                       ),
//                                       decoration: styledInput(
//                                         'Estimated Time (min)',
//                                       ),
//                                       keyboardType: TextInputType.number,
//                                     ),
//                                     const SizedBox(height: 12),
//                                     Align(
//                                       alignment: Alignment.centerRight,
//                                       child: TextButton.icon(
//                                         onPressed:
//                                             () => removeBatteryRow(index),
//                                         icon: const Icon(
//                                           Icons.delete,
//                                           color: Colors.redAccent,
//                                           size: 18,
//                                         ),
//                                         label: const Text(
//                                           'Remove',
//                                           style: TextStyle(
//                                             color: Colors.redAccent,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           }).toList(),
//                           const SizedBox(height: 12),
//                           Center(
//                             child: OutlinedButton.icon(
//                               onPressed: addBatteryRow,
//                               icon: const Icon(
//                                 Icons.add,
//                                 color: Color(0xFF9B5DE5),
//                               ),
//                               label: const Text(
//                                 'Add Battery',
//                                 style: TextStyle(
//                                   color: Color(0xFF9B5DE5),
//                                   fontWeight: FontWeight.bold,
//                                   fontFamily: "Arimo",
//                                 ),
//                               ),
//                               style: OutlinedButton.styleFrom(
//                                 side: const BorderSide(
//                                   color: Color(0xFF9B5DE5),
//                                 ),
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 24,
//                                   vertical: 12,
//                                 ),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(23),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                 const SizedBox(height: 30),

//                 Center(
//                   child: GestureDetector(
//                     onTap:
//                         _isLoading
//                             ? null
//                             : () {
//                               if (nameController.text.trim().isNotEmpty &&
//                                   priceController.text.trim().isNotEmpty &&
//                                   availableController.text.trim().isNotEmpty &&
//                                   typeController.text.trim().isNotEmpty &&
//                                   addressController.text.trim().isNotEmpty &&
//                                   ratingController.text.trim().isNotEmpty &&
//                                   totalController.text.trim().isNotEmpty &&
//                                   phoneController.text.trim().isNotEmpty &&
//                                   openingController.text.trim().isNotEmpty &&
//                                   adminEmailController.text.trim().isNotEmpty &&
//                                   adminPasswordController.text
//                                       .trim()
//                                       .isNotEmpty &&
//                                   closingController.text.trim().isNotEmpty &&
//                                   markerIdController.text.trim().isNotEmpty) {
//                                 // If swapping is enabled, ensure at least one battery row exists
//                                 if (isSwapping && batteryControllers.isEmpty) {
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                       content: Text(
//                                         '⚠️ Add at least one battery when swapping is enabled',
//                                       ),
//                                     ),
//                                   );
//                                   return;
//                                 }
//                                 addStationToFirebase();
//                               } else {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                     content: Text(
//                                       '⚠️ Fill all required fields',
//                                     ),
//                                   ),
//                                 );
//                               }
//                             },
//                     child: Container(
//                       width: double.infinity,
//                       height: 56,
//                       decoration: BoxDecoration(
//                         borderRadius: const BorderRadius.horizontal(
//                           left: Radius.circular(23),
//                           right: Radius.circular(23),
//                         ),
//                         gradient: LinearGradient(
//                           colors:
//                               _isLoading
//                                   ? [Colors.grey, Colors.grey]
//                                   : [Color(0xFF9B5DE5), Color(0xFFA259FF)],
//                           begin: Alignment.centerLeft,
//                           end: Alignment.centerRight,
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: const Color(0xFF9B5DE5).withOpacity(0.7),
//                             blurRadius: 16,
//                             spreadRadius: 3,
//                             offset: const Offset(0, 6),
//                           ),
//                         ],
//                       ),
//                       child: Center(
//                         child:
//                             _isLoading
//                                 ? const CircularProgressIndicator(
//                                   color: Colors.white,
//                                 )
//                                 : const Align(
//                                   alignment: Alignment.centerLeft,
//                                   child: Padding(
//                                     padding: EdgeInsets.only(left: 20),
//                                     child: Text(
//                                       "SUBMIT STATION",
//                                       style: TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 16,
//                                         letterSpacing: 0.4,
//                                         fontFamily: "Arimo",
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//               ],
//             ),
//           ),
//         ),

//         // Full-screen loader overlay
//         if (_isLoading)
//           Container(
//             color: Colors.black.withOpacity(0.7),
//             child: const Center(
//               child: CircularProgressIndicator(color: Color(0xFF9B5DE5)),
//             ),
//           ),
//       ],
//     );
//   }
// }

import 'dart:developer';
import 'dart:io';
import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/view/Login_Screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geocoding/geocoding.dart';

class AddStationScreen extends StatefulWidget {
  const AddStationScreen({super.key});

  @override
  State<AddStationScreen> createState() => _AddStationScreenState();
}

class _AddStationScreenState extends State<AddStationScreen> {
  // --- Text Controllers ---
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController availableController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController ratingController = TextEditingController();
  final TextEditingController totalController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController openingController = TextEditingController();
  final TextEditingController closingController = TextEditingController();

  final TextEditingController adminEmailController = TextEditingController();
  final TextEditingController adminPasswordController = TextEditingController();
  final TextEditingController markerIdController = TextEditingController();

  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseStorage _firebaseStorage = FirebaseStorage.instance;
  ImagePicker imagePicker = ImagePicker();
  StationController _stationController = StationController();

  // Battery list controllers
  List<Map<String, TextEditingController>> batteryControllers = [];

  // --- Toggle switches ---
  bool isCharging = true;
  bool isSwapping = false;
  bool isSolar = false;
  XFile? selectedImageFile;
  bool _isLoading = false;

  // after bool _isLoading = false;
  bool step1Expanded = true;
  bool step2Expanded = false;
  bool step3Expanded = false;
  bool step4Expanded = false;

  // --- Connectors & Charger types ---
  final List<String> connectors = [];
  final List<String> chargerTypes = [];

  final List<String> availableConnectors = [
    "Type 2 (AC)",
    "Bharat AC001",
    "Bharat DC001",
    "CCS Type 2",
    "CHAdeMO",
  ];

  final List<String> availableChargerTypes = ["AC Slow", "AC Fast", "DC Fast"];

  // --- Google Map Position ---
  LatLng selectedPosition = const LatLng(18.5204, 73.8567);
  GoogleMapController? _mapController;
  bool _mapMoving = false;

  // --- Methods for batteries ---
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
    // dispose controllers to avoid memory leak
    batteryControllers[index].forEach((_, ctrl) => ctrl.dispose());
    batteryControllers.removeAt(index);
    setState(() {});
  }

  // --- Submit Station (Firestore) ---
  Future<void> addStationToFirebase() async {
    setState(() => _isLoading = true);

    final FirebaseAuth _auth = FirebaseAuth.instance;

    UserCredential adminCredential;
    try {
      adminCredential = await _auth.createUserWithEmailAndPassword(
        email: adminEmailController.text.trim(),
        password: adminPasswordController.text.trim(),
      );

      // Save the role and UID in Firestore under 'users' collection
      await _firebaseFirestore
          .collection("users")
          .doc(adminCredential.user!.uid)
          .set({
            "email": adminEmailController.text.trim(),
            "role": "stationAdmin",
            "createdAt": FieldValue.serverTimestamp(),
          });

      // Optionally, link the UID to your station document
      // stationData['adminUID'] = adminCredential.user!.uid;
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      if (e.code == 'email-already-in-use') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("This admin email already exists!")),
        );
        return;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to create admin: ${e.message}")),
        );
        return;
      }
    }

    try {
      // Prepare Battery list if swapping is enabled
      List<Map<String, dynamic>> batteries = [];
      if (isSwapping) {
        for (var b in batteryControllers) {
          batteries.add({
            'vehicleName': b['vehicle']!.text,
            'available': int.tryParse(b['available']!.text) ?? 0,
            'total': int.tryParse(b['total']!.text) ?? 0,
            'swapPrice': double.tryParse(b['swapPrice']!.text) ?? 0.0,
            'estimatedTime': int.tryParse(b['estimatedTime']!.text) ?? 0,
          });
        }
      }

      String fileName =
          "${DateTime.now().millisecondsSinceEpoch}_${selectedImageFile!.name}";

      await _stationController.uploadImage(
        fileName: fileName,
        selectedFile: File(selectedImageFile!.path),
      );
      String generatedUrl = await _stationController.downloadImage(
        fileName: fileName,
      );
      log("URL: $generatedUrl");

      // Create the Station data map
      Map<String, dynamic> stationData = {
        'name': nameController.text.trim(),
        'stationImage': generatedUrl,
        'price': priceController.text.trim(),
        'available': int.tryParse(availableController.text) ?? 0,
        'type': typeController.text.trim(),
        'address': addressController.text.trim(),
        'rating': int.tryParse(ratingController.text) ?? 0,
        'total': int.tryParse(totalController.text) ?? 0,
        'phoneNumber': phoneController.text.trim(),
        'openingTime': openingController.text.trim(),
        'closingTime': closingController.text.trim(),
        'connectors': connectors,
        'chargerTypes': chargerTypes,
        'isCharging': isCharging,
        'isSwapping': isSwapping,
        'isSolar': isSolar,
        'latitude': selectedPosition.latitude,
        'longitude': selectedPosition.longitude,
        'batteries': batteries,
        'createdAt': FieldValue.serverTimestamp(),
        'status': false, // pending approval by super admin
        'adminEmail': adminEmailController.text.trim().toLowerCase(),
        // 'adminPassword': adminPasswordController.text.trim(),
        'markerID': markerIdController.text.trim(),
      };

      // Save to Firestore
      await _firebaseFirestore.collection("StationDetails").add(stationData);

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Station added successfully!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      clearFields();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) {
            return const LoginPage();
          },
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Failed to add station: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
      log("$e");
    }
  }

  void clearFields() {
    nameController.clear();
    priceController.clear();
    availableController.clear();
    typeController.clear();
    addressController.clear();
    ratingController.clear();
    totalController.clear();
    phoneController.clear();
    openingController.clear();
    closingController.clear();

    adminEmailController.clear();
    selectedImageFile = null;
    adminPasswordController.clear();
    markerIdController.clear();
    // dispose battery controllers
    for (var m in batteryControllers) {
      m.forEach((_, ctrl) => ctrl.dispose());
    }
    batteryControllers.clear();
    setState(() {});
  }

  @override
  void dispose() {
    // dispose all controllers
    nameController.dispose();
    priceController.dispose();
    availableController.dispose();
    typeController.dispose();
    addressController.dispose();
    ratingController.dispose();
    totalController.dispose();
    phoneController.dispose();
    openingController.dispose();
    closingController.dispose();

    adminEmailController.dispose();
    adminPasswordController.dispose();
    markerIdController.clear();
    for (var m in batteryControllers) {
      m.forEach((_, ctrl) => ctrl.dispose());
    }
    super.dispose();
  }

  Widget buildStepHeader(
    int stepNumber,
    String title,
    bool isExpanded,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF9B5DE5).withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9B5DE5).withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$stepNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: "Arimo",
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Arimo",
                ),
              ),
            ),
            Icon(
              isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: const Color(0xFF9B5DE5),
              size: 28,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDottedConnector() {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: CustomPaint(size: const Size(1, 20), painter: DottedLinePainter()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF9B5DE5);

    InputDecoration styledInput(String label) => InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFFC4C4C4), fontSize: 14),
      filled: true,
      fillColor: const Color(0xFF1A1A1F),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(23),
        borderSide: BorderSide(
          color: const Color(0xFF9B5DE5).withOpacity(0.35),
          width: 1.5,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(23),
        borderSide: const BorderSide(color: Color(0xFF9B5DE5), width: 2),
      ),
    );

    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFF0C0C0E),
          appBar: AppBar(
            backgroundColor: const Color(0xFF9B5DE5),
            title: const Text(
              'Add Station',
              style: TextStyle(
                color: Colors.white,
                fontFamily: "Arimo",
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            physics: _mapMoving ? const NeverScrollableScrollPhysics() : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // STEP 1 Admin Information
                buildStepHeader(1, 'Admin Information', step1Expanded, () {
                  setState(() => step1Expanded = !step1Expanded);
                }),
                if (step1Expanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1F).withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: adminEmailController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Admin Email'),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: adminPasswordController,
                            obscureText: true,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Admin Password'),
                          ),
                        ],
                      ),
                    ),
                  ),

                buildDottedConnector(),

                // STEP 2 Station Details
                buildStepHeader(2, 'Station Details', step2Expanded, () {
                  setState(() => step2Expanded = !step2Expanded);
                }),
                if (step2Expanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1F).withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: nameController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Station Name'),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: addressController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Address'),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: phoneController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Phone Number'),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value:
                                typeController.text.isNotEmpty
                                    ? typeController.text
                                    : null,
                            dropdownColor: const Color(0xFF1A1A1F),
                            decoration: styledInput('Type'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            items:
                                ['Charge', 'Hybrid'].map((type) {
                                  return DropdownMenuItem<String>(
                                    value: type,
                                    child: Text(
                                      type,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                }).toList(),
                            onChanged: (val) {
                              setState(() {
                                typeController.text = val!;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: openingController,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  decoration: styledInput('Opening (HHMM)'),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: closingController,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  decoration: styledInput('Closing (HHMM)'),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: ratingController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Rating'),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: markerIdController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Marker ID'),
                          ),
                          const SizedBox(height: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Station Image',
                                style: TextStyle(
                                  color: Color(0xFFC4C4C4),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () async {
                                  selectedImageFile = await imagePicker
                                      .pickImage(source: ImageSource.gallery);
                                  setState(() {});
                                },
                                child: Container(
                                  height: 150,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1A1A1F),
                                    borderRadius: BorderRadius.circular(23),
                                    border: Border.all(
                                      color: const Color(
                                        0xFF9B5DE5,
                                      ).withOpacity(0.35),
                                      width: 1.5,
                                    ),
                                  ),
                                  child:
                                      selectedImageFile != null
                                          ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              23,
                                            ),
                                            child: Image.file(
                                              File(selectedImageFile!.path),
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                          : const Center(
                                            child: Icon(
                                              Icons.add_a_photo,
                                              color: Color(0xFF9B5DE5),
                                              size: 40,
                                            ),
                                          ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                buildDottedConnector(),

                // STEP 3 Connectors & Pricing
                buildStepHeader(3, 'Connectors & Pricing', step3Expanded, () {
                  setState(() => step3Expanded = !step3Expanded);
                }),
                if (step3Expanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1F).withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: priceController,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: styledInput('Price per Unit'),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: availableController,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  decoration: styledInput('Available Slots'),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextField(
                                  controller: totalController,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  decoration: styledInput('Total Slots'),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Connectors',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF9B5DE5),
                              fontSize: 16,
                              fontFamily: "Arimo",
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                availableConnectors.map((e) {
                                  final selected = connectors.contains(e);
                                  return ChoiceChip(
                                    label: Text(e),
                                    selected: selected,
                                    selectedColor: const Color(0xFF9B5DE5),
                                    backgroundColor: const Color(0xFF1A1A1F),
                                    labelStyle: TextStyle(
                                      color:
                                          selected
                                              ? Colors.white
                                              : const Color(0xFFC4C4C4),
                                      fontWeight:
                                          selected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                    side: BorderSide(
                                      color: const Color(
                                        0xFF9B5DE5,
                                      ).withOpacity(0.35),
                                    ),
                                    onSelected: (val) {
                                      setState(() {
                                        if (val)
                                          connectors.add(e);
                                        else
                                          connectors.remove(e);
                                      });
                                    },
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Charger Types',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF9B5DE5),
                              fontSize: 16,
                              fontFamily: "Arimo",
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                availableChargerTypes.map((e) {
                                  final selected = chargerTypes.contains(e);
                                  return ChoiceChip(
                                    label: Text(e),
                                    selected: selected,
                                    selectedColor: const Color(0xFF9B5DE5),
                                    backgroundColor: const Color(0xFF1A1A1F),
                                    labelStyle: TextStyle(
                                      color:
                                          selected
                                              ? Colors.white
                                              : const Color(0xFFC4C4C4),
                                      fontWeight:
                                          selected
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                    side: BorderSide(
                                      color: const Color(
                                        0xFF9B5DE5,
                                      ).withOpacity(0.35),
                                    ),
                                    onSelected: (val) {
                                      setState(() {
                                        if (val)
                                          chargerTypes.add(e);
                                        else
                                          chargerTypes.remove(e);
                                      });
                                    },
                                  );
                                }).toList(),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF0C0C0E),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF9B5DE5).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                SwitchListTile(
                                  title: const Text(
                                    'Charging Available',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: "Arimo",
                                    ),
                                  ),
                                  value: isCharging,
                                  activeColor: const Color(0xFF9B5DE5),
                                  onChanged:
                                      (val) => setState(() => isCharging = val),
                                ),
                                Divider(
                                  color: const Color(
                                    0xFF9B5DE5,
                                  ).withOpacity(0.2),
                                  height: 1,
                                ),
                                SwitchListTile(
                                  title: const Text(
                                    'Swapping Available',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: "Arimo",
                                    ),
                                  ),
                                  value: isSwapping,
                                  activeColor: const Color(0xFF9B5DE5),
                                  onChanged:
                                      (val) => setState(() => isSwapping = val),
                                ),
                                Divider(
                                  color: const Color(
                                    0xFF9B5DE5,
                                  ).withOpacity(0.2),
                                  height: 1,
                                ),
                                SwitchListTile(
                                  title: const Text(
                                    'Solar Powered',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: "Arimo",
                                    ),
                                  ),
                                  value: isSolar,
                                  activeColor: const Color(0xFF9B5DE5),
                                  onChanged:
                                      (val) => setState(() => isSolar = val),
                                ),
                              ],
                            ),
                          ),
                          if (isSwapping) ...[
                            const SizedBox(height: 20),
                            const Text(
                              'Battery Swapping Details',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF9B5DE5),
                                fontSize: 16,
                                fontFamily: "Arimo",
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...batteryControllers.asMap().entries.map((entry) {
                              int index = entry.key;
                              var b = entry.value;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0C0C0E),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(
                                      0xFF9B5DE5,
                                    ).withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      TextField(
                                        controller: b['vehicle'],
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                        decoration: styledInput('Vehicle Name'),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: b['available'],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                              decoration: styledInput(
                                                'Available',
                                              ),
                                              keyboardType:
                                                  TextInputType.number,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextField(
                                              controller: b['total'],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                              decoration: styledInput('Total'),
                                              keyboardType:
                                                  TextInputType.number,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: b['swapPrice'],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                              decoration: styledInput(
                                                'Swap Price',
                                              ),
                                              keyboardType:
                                                  TextInputType.number,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextField(
                                              controller: b['estimatedTime'],
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                              decoration: styledInput(
                                                'Time (min)',
                                              ),
                                              keyboardType:
                                                  TextInputType.number,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton.icon(
                                          onPressed:
                                              () => removeBatteryRow(index),
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.redAccent,
                                            size: 18,
                                          ),
                                          label: const Text(
                                            'Remove',
                                            style: TextStyle(
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 12),
                            Center(
                              child: OutlinedButton.icon(
                                onPressed: addBatteryRow,
                                icon: const Icon(
                                  Icons.add,
                                  color: Color(0xFF9B5DE5),
                                ),
                                label: const Text(
                                  'Add Battery',
                                  style: TextStyle(
                                    color: Color(0xFF9B5DE5),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Arimo",
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFF9B5DE5),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                buildDottedConnector(),

                // STEP 4 Location & Map
                buildStepHeader(4, 'Location & Map', step4Expanded, () {
                  setState(() => step4Expanded = !step4Expanded);
                }),
                if (step4Expanded)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1F).withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Search Location',
                            style: TextStyle(
                              color: Color(0xFF9B5DE5),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: "Arimo",
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            decoration: InputDecoration(
                              hintText: "Search location...",
                              hintStyle: const TextStyle(color: Colors.white70),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: Color(0xFF9B5DE5),
                              ),
                              filled: true,
                              fillColor: const Color(0xFF0C0C0E),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(23),
                                borderSide: const BorderSide(
                                  color: Color(0xFF9B5DE5),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(23),
                                borderSide: BorderSide(
                                  color: const Color(
                                    0xFF9B5DE5,
                                  ).withOpacity(0.35),
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(23),
                                borderSide: const BorderSide(
                                  color: Color(0xFF9B5DE5),
                                  width: 2,
                                ),
                              ),
                            ),
                            style: const TextStyle(color: Colors.white),
                            onSubmitted: (query) async {
                              try {
                                List<Location> locations =
                                    await locationFromAddress(query);
                                if (locations.isNotEmpty) {
                                  final newPosition = LatLng(
                                    locations.first.latitude,
                                    locations.first.longitude,
                                  );
                                  setState(
                                    () => selectedPosition = newPosition,
                                  );
                                  _mapController?.animateCamera(
                                    CameraUpdate.newLatLngZoom(newPosition, 15),
                                  );
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Location not found: $query"),
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(height: 20),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF9B5DE5).withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                height: 300,
                                child: Listener(
                                  onPointerDown:
                                      (_) => setState(() => _mapMoving = true),
                                  onPointerUp:
                                      (_) => setState(() => _mapMoving = false),
                                  child: GoogleMap(
                                    initialCameraPosition: CameraPosition(
                                      target: selectedPosition,
                                      zoom: 15,
                                    ),
                                    onMapCreated:
                                        (controller) =>
                                            _mapController = controller,
                                    markers: {
                                      Marker(
                                        markerId: const MarkerId('selected'),
                                        position: selectedPosition,
                                      ),
                                    },
                                    onTap: (latLng) {
                                      setState(() => selectedPosition = latLng);
                                      _mapController?.animateCamera(
                                        CameraUpdate.newLatLngZoom(latLng, 16),
                                      );
                                    },
                                    myLocationEnabled: true,
                                    myLocationButtonEnabled: true,
                                    zoomControlsEnabled: true,
                                    gestureRecognizers: <
                                      Factory<OneSequenceGestureRecognizer>
                                    >{
                                      Factory<PanGestureRecognizer>(
                                        () => PanGestureRecognizer(),
                                      ),
                                      Factory<ScaleGestureRecognizer>(
                                        () => ScaleGestureRecognizer(),
                                      ),
                                      Factory<TapGestureRecognizer>(
                                        () => TapGestureRecognizer(),
                                      ),
                                      Factory<VerticalDragGestureRecognizer>(
                                        () => VerticalDragGestureRecognizer(),
                                      ),
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF9B5DE5).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Lat: ${selectedPosition.latitude.toStringAsFixed(6)}, Lng: ${selectedPosition.longitude.toStringAsFixed(6)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontFamily: "Arimo",
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 30),

                Center(
                  child: GestureDetector(
                    onTap:
                        _isLoading
                            ? null
                            : () {
                              if (nameController.text.trim().isNotEmpty &&
                                  priceController.text.trim().isNotEmpty &&
                                  availableController.text.trim().isNotEmpty &&
                                  typeController.text.trim().isNotEmpty &&
                                  addressController.text.trim().isNotEmpty &&
                                  ratingController.text.trim().isNotEmpty &&
                                  totalController.text.trim().isNotEmpty &&
                                  phoneController.text.trim().isNotEmpty &&
                                  openingController.text.trim().isNotEmpty &&
                                  adminEmailController.text.trim().isNotEmpty &&
                                  adminPasswordController.text
                                      .trim()
                                      .isNotEmpty &&
                                  closingController.text.trim().isNotEmpty &&
                                  markerIdController.text.trim().isNotEmpty) {
                                // If swapping is enabled, ensure at least one battery row exists
                                if (isSwapping && batteryControllers.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        ' Add at least one battery when swapping is enabled',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                addStationToFirebase();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Fill all required fields'),
                                  ),
                                );
                              }
                            },
                    child: Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(23),
                          right: Radius.circular(23),
                        ),
                        gradient: LinearGradient(
                          colors:
                              _isLoading
                                  ? [Colors.grey, Colors.grey]
                                  : [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF9B5DE5).withOpacity(0.7),
                            blurRadius: 16,
                            spreadRadius: 3,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child:
                            _isLoading
                                ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                                : const Align(
                                  alignment: Alignment.center,
                                  child: Padding(
                                    padding: EdgeInsets.only(left: 20),
                                    child: Text(
                                      "SUBMIT STATION",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        letterSpacing: 0.4,
                                        fontFamily: "Arimo",
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),

        // Full-screen loader overlay
        if (_isLoading)
          Container(
            color: Colors.black.withOpacity(0.7),
            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFF9B5DE5)),
            ),
          ),
      ],
    );
  }
}

class DottedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = const Color(0xFF9B5DE5).withOpacity(0.5)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    const dashHeight = 5.0;
    const dashSpace = 3.0;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashHeight),
        paint,
      );
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
