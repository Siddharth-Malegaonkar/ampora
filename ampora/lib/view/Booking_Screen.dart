import 'package:flutter/material.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> station;
  const BookingScreen({super.key, required this.station});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String selectedDate = "Today";
  String? selectedSlot;
  String paymentMethod = "upi";
  int estimatedCharge = 25;
  bool showConfirmation = false;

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
  }

  @override
  Widget build(BuildContext context) {
    final station = widget.station;
    final pricePerKwh = int.parse(
      station['price'].replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final totalPrice = pricePerKwh * estimatedCharge;
    final platformFee = 10;
    final finalTotal = totalPrice + platformFee;
    final coinsEarned = (finalTotal * 0.1).floor();

    if (showConfirmation) {
      return Scaffold(
        backgroundColor: Color(0xFF0C0C0E),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4ADE80), Color(0xFF3BC770)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.greenAccent.withOpacity(0.5),
                      blurRadius: 40,
                    ),
                  ],
                ),
                width: 96,
                height: 96,
                child: Icon(Icons.check_circle, color: Colors.white, size: 48),
              ),
              SizedBox(height: 16),
              Text(
                "Booking Confirmed!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                "Your charging slot has been successfully booked",
                style: TextStyle(color: Color(0xFFC4C4C4)),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Station",
                          style: TextStyle(color: Color(0xFFC4C4C4)),
                        ),
                        Text(
                          "${station['name']}",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Date & Time",
                          style: TextStyle(color: Color(0xFFC4C4C4)),
                        ),
                        Text(
                          "$selectedDate, $selectedSlot",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Amount Paid",
                          style: TextStyle(color: Color(0xFFC4C4C4)),
                        ),
                        Text(
                          "₹$finalTotal",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4ADE80),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Coins Earned",
                          style: TextStyle(color: Color(0xFFC4C4C4)),
                        ),
                        Text(
                          "+$coinsEarned Coins",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.yellow,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Text(
                "Redirecting to home...",
                style: TextStyle(color: Color(0xFFC4C4C4)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFF0C0C0E),
      // appBar: AppBar(
      //   backgroundColor: Colors.black,
      //   title: Text("Book Charging Slot"),
      //   leading: IconButton(
      //     icon: Icon(Icons.arrow_back, color: Color(0xFF9B5DE5)),
      //     onPressed: () => Navigator.pop(context),
      //   ),
      // ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                      color: Colors.purpleAccent.withOpacity(0.2),

                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Text(
                      "Book Charging Slot",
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

              // Station summary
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
                            "${station['name']}",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "${station['address']}",
                            style: TextStyle(color: Colors.white70),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Distance: ${station['distance']} • Price: ${station['price']}",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),

              // Date selection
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
                              color:
                                  selected
                                      ? Color(0xFF9B5DE5)
                                      : Colors.grey[850],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              date,
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ),
              SizedBox(height: 16),

              // Time slot selection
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
                      bool selected = slot['time'] == selectedSlot;
                      return GestureDetector(
                        onTap:
                            slot['available']
                                ? () =>
                                    setState(() => selectedSlot = slot['time'])
                                : null,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color:
                                selected
                                    ? Color(0xFF9B5DE5)
                                    : slot['available']
                                    ? Colors.grey[850]
                                    : Colors.grey[700],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            slot['time'],
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    }).toList(),
              ),
              SizedBox(height: 16),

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

              // Payment Method Selection
              SizedBox(height: 16),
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
              // Price Breakdown
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Price Breakdown",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Charging ($estimatedCharge kWh × ${station["price"]})",
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          "₹$totalPrice",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Platform Fee",
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          "₹$platformFee",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Divider(color: Colors.grey[700]),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total Amount",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          "₹$finalTotal",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF9B5DE5),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFD700).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Color(0xFFFFD700).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "You'll earn AMPORA Coins",
                            style: TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "+$coinsEarned",
                            style: TextStyle(
                              color: Color(0xFFFFD700),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),

              // Confirm Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: selectedSlot != null ? handleConfirmBooking : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF9B5DE5),
                    padding: EdgeInsets.all(16),
                  ),
                  child: Text(
                    "Confirm Booking - ₹$finalTotal",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
}
