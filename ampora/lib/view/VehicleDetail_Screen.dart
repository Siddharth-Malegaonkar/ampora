import 'package:ampora/modal/VehicleDetailsModal.dart';
import 'package:ampora/provider/Vehicle_Provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class VehicleDetailsScreen extends StatefulWidget {
  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  // Controllers
  TextEditingController makeController = TextEditingController();
  TextEditingController modelController = TextEditingController();
  TextEditingController yearController = TextEditingController();
  TextEditingController batteryCapacityController = TextEditingController();
  TextEditingController originalRangeController = TextEditingController();
  TextEditingController currentRangeController = TextEditingController();
  TextEditingController batteryAgeController = TextEditingController();
  TextEditingController chargingCyclesController = TextEditingController();
  TextEditingController batterySwapsController = TextEditingController();
  TextEditingController registrationNumberController = TextEditingController();

  File? _vehicleImage;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _vehicleImage = File(pickedFile.path);
      });
    }
  }

  String vehicleType = "sedan";
  String chargingType = "standard";
  double batteryEfficiency = 0.0;

  void calculateEfficiency() {
    double originalRange = double.tryParse(originalRangeController.text) ?? 0;
    double currentRange = double.tryParse(currentRangeController.text) ?? 0;
    double age = double.tryParse(batteryAgeController.text) ?? 0;
    double cycles = double.tryParse(chargingCyclesController.text) ?? 0;
    double swaps = double.tryParse(batterySwapsController.text) ?? 0;

    if (originalRange > 0) {
      double efficiency = (currentRange / originalRange) * 100;
      efficiency -= cycles * 0.05;
      efficiency -= (age / 12) * 1.0;
      efficiency -= swaps * 0.02;

      if (efficiency < 0) efficiency = 0;
      if (efficiency > 100) efficiency = 100;

      setState(() {
        batteryEfficiency = efficiency;
      });
    }
  }

  Future<String> _uploadVehicleImage(String userId) async {
    if (_vehicleImage == null) return '';

    final ref = FirebaseStorage.instance
        .ref()
        .child('vehicles')
        .child(userId)
        .child('vehicle_photo.jpg');

    await ref.putFile(_vehicleImage!);
    return await ref.getDownloadURL();
  }

  Future<void> _saveVehicleToFirestore(Vehicle vehicle) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String imageUrl = await _uploadVehicleImage(user.uid);

    await FirebaseFirestore.instance.collection('vehicles').doc(user.uid).set({
      'make': vehicle.make,
      'model': vehicle.model,
      'year': vehicle.year,
      'vehicletype': vehicle.vehicletype,
      'batteryCapacity': vehicle.batteryCapacity,
      'originalRange': vehicle.originalRange,
      'currentRange': vehicle.currentRange,
      'batteryAge': vehicle.batteryAge,
      'chargingCycles': vehicle.chargingCycles,
      'batterySwaps': vehicle.batterySwaps,
      'chargingType': vehicle.chargingType,
      'registrationNumber': vehicle.registrationNumber,
      'batteryEfficiency': vehicle.batteryEfficiency,
      'imageUrl': imageUrl,
      'userId': user.uid,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  void initState() {
    super.initState();
    //  Load existing vehicle data after first frame render
    // Using addPostFrameCallback to safely access context
    // Fetch data from VehicleProvider and prefill all text fields
    // If vehicle exists, populate controllers and dropdowns, then rebuild UI
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vehicle =
          Provider.of<VehicleProvider>(context, listen: false).vehicle;
      if (vehicle != null) {
        makeController.text = vehicle.make;
        modelController.text = vehicle.model;
        yearController.text = vehicle.year.toString();
        batteryCapacityController.text = vehicle.batteryCapacity.toString();
        originalRangeController.text = vehicle.originalRange.toString();
        currentRangeController.text = vehicle.currentRange.toString();
        batteryAgeController.text = vehicle.batteryAge.toString();
        chargingCyclesController.text = vehicle.chargingCycles.toString();
        batterySwapsController.text = vehicle.batterySwaps.toString();
        registrationNumberController.text = vehicle.registrationNumber;
        vehicleType = vehicle.vehicletype;
        chargingType = vehicle.chargingType;
        batteryEfficiency = vehicle.batteryEfficiency;
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0C0C0E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Color(0xFF9B5DE5).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.arrow_back, color: Color(0xFF9B5DE5)),
                      ),
                    ),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Add Vehicle",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "Enter your vehicle details",
                          style: TextStyle(
                            color: Color(0xFFC4C4C4),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16),

              //Vehicle Photo
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      "Vehicle Photo",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 150,
                        decoration: BoxDecoration(
                          color: Color(0xFF252530),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child:
                            _vehicleImage == null
                                ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.camera_alt,
                                        color: Color(0xFF9B5DE5),
                                        size: 40,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "Upload Vehicle Photo",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        "Tap to select from gallery",
                                        style: TextStyle(
                                          color: Color(0xFFC4C4C4),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                                : ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.file(
                                    _vehicleImage!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16),

              // Basic Information
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Color(0xFF00E5FF).withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.directions_car, color: Color(0xFF00E5FF)),
                        SizedBox(width: 8),
                        Text(
                          "Basic Information",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Make
                    Text("Make", style: TextStyle(color: Colors.white)),
                    SizedBox(height: 4),
                    TextField(
                      controller: makeController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "e.g., Tesla, Tata, MG",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Model
                    Text("Model", style: TextStyle(color: Colors.white)),
                    SizedBox(height: 4),
                    TextField(
                      controller: modelController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "e.g., Model 3, Nexon EV",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Year
                    Text("Year", style: TextStyle(color: Colors.white)),
                    SizedBox(height: 4),
                    TextField(
                      controller: yearController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "2024",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Vehicle Type
                    Text("Vehicle Type", style: TextStyle(color: Colors.white)),
                    SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: vehicleType,
                      items: [
                        DropdownMenuItem(value: "sedan", child: Text("Sedan")),
                        DropdownMenuItem(value: "suv", child: Text("SUV")),
                        DropdownMenuItem(
                          value: "hatchback",
                          child: Text("Hatchback"),
                        ),
                        DropdownMenuItem(value: "coupe", child: Text("Coupe")),
                        DropdownMenuItem(value: "truck", child: Text("Truck")),
                        DropdownMenuItem(
                          value: "bike",
                          child: Text("Electric Bike"),
                        ),
                        DropdownMenuItem(
                          value: "scooter",
                          child: Text("Electric Scooter"),
                        ),
                      ],
                      onChanged: (v) {
                        setState(() {
                          vehicleType = v!;
                        });
                      },
                      dropdownColor: Color(0xFF1A1A1F),
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16),

              // Battery Details
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Color.fromARGB(255, 58, 190, 78).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.battery_full,
                          color: Color.fromARGB(255, 58, 190, 78),
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Battery & Range",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Battery Capacity
                    Text(
                      "Battery Capacity (kWh)",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: batteryCapacityController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "e.g., 5, 6, 7",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Original Range
                    Text(
                      "Original Range (km)",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: originalRangeController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      onChanged: (_) => calculateEfficiency(),
                      decoration: InputDecoration(
                        hintText: "e.g., 300, 400, 500",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Current Range
                    Text(
                      "Current Range (km)",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: currentRangeController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      onChanged: (_) => calculateEfficiency(),
                      decoration: InputDecoration(
                        hintText: "e.g., 160, 200, 250",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Battery Age
                    Text(
                      "Battery Age (Months)",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: batteryAgeController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      onChanged: (_) => calculateEfficiency(),
                      decoration: InputDecoration(
                        hintText: "e.g., 4, 6, 12, 18",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Charging Cycles
                    Text(
                      "Approx charging cycles",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: chargingCyclesController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      onChanged: (_) => calculateEfficiency(),
                      decoration: InputDecoration(
                        hintText: "e.g., 15, 20, 30",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Battery Swaps
                    Text(
                      "Battery Swaps",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      controller: batterySwapsController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      onChanged: (_) => calculateEfficiency(),
                      decoration: InputDecoration(
                        hintText: "e.g., 15, 20, 30",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),

                    // Charging Type
                    Text(
                      "Charging Type",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: chargingType,
                      items: [
                        DropdownMenuItem(
                          value: "standard",
                          child: Text("Standard AC"),
                        ),
                        DropdownMenuItem(value: "fast", child: Text("Fast DC")),
                      ],
                      onChanged: (v) {
                        setState(() {
                          chargingType = v!;
                        });
                      },
                      dropdownColor: Color(0xFF1A1A1F),
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    SizedBox(height: 16),
                    // Battery Efficiency Display
                    Text(
                      "Battery Efficiency: ${batteryEfficiency.toStringAsFixed(1)}%",
                      style: TextStyle(
                        color:
                            batteryEfficiency > 70
                                ? Colors.green
                                : batteryEfficiency > 40
                                ? Colors.orange
                                : Colors.red,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 12),

              // Registration Details
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Color.fromARGB(255, 239, 232, 25).withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.credit_card_outlined,
                          color: Color.fromARGB(255, 239, 232, 25),
                        ),
                        SizedBox(width: 10),
                        Text(
                          "Registration Number",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    TextField(
                      controller: registrationNumberController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "MH 12 AB 1234",
                        hintStyle: TextStyle(color: Color(0xFFC4C4C4)),
                        filled: true,
                        fillColor: Color(0xFF0C0C0E),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF4ADE80).withOpacity(0.3),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Save Button
              GestureDetector(
                onTap: () async {
                  if (makeController.text.isEmpty ||
                      modelController.text.isEmpty ||
                      yearController.text.isEmpty ||
                      batteryCapacityController.text.isEmpty ||
                      originalRangeController.text.isEmpty ||
                      currentRangeController.text.isEmpty ||
                      batteryAgeController.text.isEmpty ||
                      chargingCyclesController.text.isEmpty ||
                      batterySwapsController.text.isEmpty ||
                      registrationNumberController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Please fill all fields")),
                    );
                    return;
                  }
                  Vehicle vehicle = Vehicle(
                    make: makeController.text,
                    model: modelController.text,
                    year: yearController.text.toString(),
                    vehicletype: vehicleType,
                    batteryCapacity: int.parse(batteryCapacityController.text),
                    originalRange: int.parse(originalRangeController.text),
                    currentRange: int.parse(currentRangeController.text),
                    batteryAge: int.parse(batteryAgeController.text),
                    chargingCycles: int.parse(chargingCyclesController.text),
                    batterySwaps: int.parse(batterySwapsController.text),
                    chargingType: chargingType,
                    registrationNumber: registrationNumberController.text,
                    batteryEfficiency: 0,
                  );

                  //save to provider
                  Provider.of<VehicleProvider>(
                    context,
                    listen: false,
                  ).setVehicle(vehicle);
                  await _saveVehicleToFirestore(vehicle);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Vehicle Saved Successfully")),
                  );
                  Navigator.of(context).pop();
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Color(0xFF9B5DE5),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: Text(
                      "Save Vehicle",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
