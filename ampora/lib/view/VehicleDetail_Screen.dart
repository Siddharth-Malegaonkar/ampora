import 'package:flutter/material.dart';

class VehicleDetailsScreen extends StatefulWidget {
  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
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

              // Vehicle Photo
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
                      onTap: () {},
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
                        child: Center(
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
                      value: "sedan",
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
                      onChanged: (v) {},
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
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "e.g., 50, 60, 75",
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

                    // Range
                    Text(
                      "Estimated Range (km)",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    TextField(
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Colors.white),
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

                    // Charging Type
                    Text(
                      "Charging Type",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: "standard",
                      items: [
                        DropdownMenuItem(
                          value: "standard",
                          child: Text("Standard AC"),
                        ),
                        DropdownMenuItem(value: "fast", child: Text("Fast DC")),
                      ],
                      onChanged: (v) {},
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
              Container(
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

              SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
