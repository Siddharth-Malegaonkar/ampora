import 'package:ampora/controller/Station_Controller.dart';
import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/provider/MapStation_Provider.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:ampora/view/EVChargingGuide_Screen.dart';


class BookingScreen extends StatefulWidget {
  final Station station;
  final bool isInstantBooking;

  const BookingScreen({
    super.key,
    required this.station,
    this.isInstantBooking = true,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String selectedDate = "Today";
  String? selectedSlot;
  String paymentMethod = "upi";
  int estimatedCharge = 25;
  bool showConfirmation = false;

  String distance = "--";
  String duration = "--";
  StationController stationController = StationController();

  @override
  void initState() {
    super.initState();
    _loadDistance();
  }

  Future<void> _loadDistance() async {
    final mapController = context.read<MapStationProvider>();
    final userPos = await mapController.requestLocationPermission();
    if (userPos == null) return;

    final info = await mapController.getRouteInfo(
      LatLng(userPos.latitude, userPos.longitude),
      widget.station.position,
    );

    setState(() {
      distance = info['distance']!;
      duration = info['duration']!;
    });
  }

  String selectedChargingType = "AC Slow (Level 1/2)";

  String selectedConnector = "Type 2 (Mennekes)";

  final List<String> dates = ["Today", "Tomorrow", "Oct 08", "Oct 09"];
  final List<Map<String, dynamic>> timeSlots = [
    {"time": "09:00 AM", "available": true},
    {"time": "10:00 AM", "available": true},
    {"time": "11:00 AM", "available": false},
    {"time": "12:00 PM", "available": true},
    {"time": "01:00 PM", "available": true},
    {"time": "02:00 PM", "available": true},
    {"time": "03:00 PM", "available": false},
    {"time": "04:00 PM", "available": true},
    {"time": "05:00 PM", "available": true},
    {"time": "06:00 PM", "available": true},
    {"time": "07:00 PM", "available": false},
    {"time": "08:00 PM", "available": true},
  ];

  void handleConfirmBooking() {
    setState(() => showConfirmation = true);
    Future.delayed(Duration(seconds: 3), () {
      Navigator.popUntil(context, (route) => route.isFirst); // back to home
    });

    // // Here you can send booking data to admin or backend
    // Map<String, dynamic> bookingData = {
    //   "stationName": widget.station.name,
    //   "stationAddress": widget.station.address,
    //   "date": selectedDate,
    //   "slot": selectedSlot,
    //   "estimatedCharge": estimatedCharge,
    //   "paymentMethod": paymentMethod,
    //   "totalAmount": calculateTotal(),
    // };
  }

  int calculateTotal() {
    final pricePerKwh = int.parse(
      widget.station.price.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final totalPrice = pricePerKwh * estimatedCharge;
    final platformFee = 10;
    return totalPrice + platformFee;
  }

  @override
  Widget build(BuildContext context) {
    final station = widget.station;
    final finalTotal = calculateTotal();
    final coinsEarned = (finalTotal * 0.1).floor();
    final instantBooking = widget.isInstantBooking;

    return Scaffold(
      backgroundColor: Color(0xFF0C0C0E),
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
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.purpleAccent,
                    ),
                  ),
                  Text(
                    "Back",
                    style: TextStyle(color: Colors.purpleAccent, fontSize: 20),
                  ),
                ],
              ),
              SizedBox(height: 8),

              // Header
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Book Charging ",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "Select your preferred time and payment",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),

              // Station Summary
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.bolt, color: Colors.white),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${station.name}",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "${station.address}",
                            style: TextStyle(color: Colors.white70),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Distance: ${distance} • Price: ${station.price}",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),

              if (widget.isInstantBooking) ...[dateTimeSelection()],

              SizedBox(height: 20),

              // Charging Type
              Text(
                "Select Charging Type",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      station.chargerTypes.map((type) {
                        bool selected = type == selectedChargingType;
                        return GestureDetector(
                          onTap:
                              () => setState(() => selectedChargingType = type),
                          child: Container(
                            margin: EdgeInsets.only(right: 8),
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  selected
                                      ? Color(0xFF9B5DE5)
                                      : Colors.grey[850],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              type,
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
              SizedBox(height: 16),

              //Connector
              Text(
                "Select Connector",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    station.connectors.map((conn) {
                      bool selected = conn == selectedConnector;
                      return GestureDetector(
                        onTap: () => setState(() => selectedConnector = conn),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color:
                                selected ? Color(0xFF9B5DE5) : Colors.grey[850],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            conn,
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    }).toList(),
              ),
              SizedBox(height: 16),

              //ev charging guide 
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A1A1F),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EVChargingGuideScreen()),
                    );
                  },
                  child: const Text(
                    "Don't know which type?",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),


              // Estimated Charge
              Text(
                "Estimated Charge (kWh)",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    onPressed:
                        () => setState(
                          () =>
                              estimatedCharge = (estimatedCharge - 5).clamp(
                                5,
                                100,
                              ),
                        ),
                    icon: Icon(Icons.remove),
                    color: Colors.white,
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "$estimatedCharge kWh",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        () => setState(
                          () =>
                              estimatedCharge = (estimatedCharge + 5).clamp(
                                5,
                                100,
                              ),
                        ),
                    icon: Icon(Icons.add),
                    color: Colors.white,
                  ),
                ],
              ),
              SizedBox(height: 16),

              // Payment Selection
              Text(
                "Payment Method",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8),
              Column(
                children: [
                  paymentOption(
                    "UPI Payment",
                    "Google Pay, PhonePe, Paytm",
                    "upi",
                    Colors.purple,
                    Icons.payment,
                  ),
                  SizedBox(height: 8),
                  paymentOption(
                    "AMPORA Wallet",
                    "Balance: ₹2,450",
                    "wallet",
                    Colors.cyan,
                    Icons.account_balance_wallet,
                  ),
                  SizedBox(height: 8),
                  paymentOption(
                    "Credit/Debit Card",
                    "Visa, Mastercard, Rupay",
                    "card",
                    Colors.green,
                    Icons.credit_card,
                  ),
                ],
              ),

              SizedBox(height: 20),

              // Booking Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF9B5DE5).withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Booking Summary",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    summaryRow("Station", station.name),
                    summaryRow("Date", selectedDate),
                    summaryRow("charging Type", selectedChargingType),
                    summaryRow("Connector", selectedConnector),
                    summaryRow("Time Slot", selectedSlot ?? "--"),
                    summaryRow("Charge", "$estimatedCharge kWh"),
                    summaryRow("Payment", paymentMethod.toUpperCase()),
                    summaryRow("Total", "₹$finalTotal"),
                  ],
                ),
              ),
              SizedBox(height: 15),

              // Confirm Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      (!widget.isInstantBooking || selectedSlot != null)
                          ? handleConfirmBooking
                          : null,

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF9B5DE5),
                    padding: EdgeInsets.all(16),
                  ),
                  child: Text(
                    "Confirm Booking - ₹$finalTotal",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget dateTimeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date Selection
        Text(
          "Select Date",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children:
                dates.map((date) {
                  bool selected = date == selectedDate;
                  return GestureDetector(
                    onTap: () => setState(() => selectedDate = date),
                    child: Container(
                      margin: EdgeInsets.only(right: 8),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? Color(0xFF9B5DE5) : Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(date, style: TextStyle(color: Colors.white)),
                    ),
                  );
                }).toList(),
          ),
        ),
        SizedBox(height: 16),

        // Time Slot Selection
        Text(
          "Select Time Slot",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              timeSlots.map((slot) {
                bool isSelected = slot['time'] == selectedSlot;
                bool isAvailable = slot['available'];

                return GestureDetector(
                  onTap:
                      isAvailable
                          ? () => setState(() => selectedSlot = slot['time'])
                          : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isAvailable
                              ? (isSelected
                                  ? Color(0xFF9B5DE5)
                                  : Colors.grey[850])
                              : Colors.grey[700],
                      borderRadius: BorderRadius.circular(12),
                      border:
                          isSelected
                              ? Border.all(color: Color(0xFF9B5DE5), width: 2)
                              : null,
                      boxShadow:
                          isSelected
                              ? [
                                BoxShadow(
                                  color: Color(0xFF9B5DE5).withOpacity(0.4),
                                  blurRadius: 8,
                                ),
                              ]
                              : [],
                    ),
                    child: Text(
                      slot['time'],
                      style: TextStyle(
                        color: isAvailable ? Colors.white : Colors.white38,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  // ---------------- Payment Option Widget ----------------
  Widget paymentOption(
    String title,
    String subtitle,
    String type,
    Color color,
    IconData icon,
  ) {
    bool selected = paymentMethod == type;
    return GestureDetector(
      onTap: () => setState(() => paymentMethod = type),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[850],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : Colors.grey[700]!,
            width: selected ? 2 : 1,
          ),
          boxShadow:
              selected
                  ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10)]
                  : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            if (selected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(Icons.check, color: Colors.white, size: 16),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- Booking Summary Row ----------------
  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white70)),
          Text(
            value,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
