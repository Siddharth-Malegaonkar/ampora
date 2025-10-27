import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BookingConfirmationScreen extends StatelessWidget {
  final String bookingId;
  final int coinsEarned;

  const BookingConfirmationScreen({
    super.key,
    required this.bookingId,
    required this.coinsEarned,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('bookings')
              .doc(bookingId)
              .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            backgroundColor: Color(0xFF0C0C0E),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF9B5DE5)),
            ),
          );
        }

        final bookingData = snapshot.data!.data() as Map<String, dynamic>?;

        if (bookingData == null) {
          return Scaffold(
            backgroundColor: Color(0xFF0C0C0E),
            body: Center(
              child: Text(
                "Booking not found",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          );
        }

        // If the QR has been used or status changed
        if (bookingData['status'] == "confirmed") {
          return Scaffold(
            backgroundColor: Color(0xFF0C0C0E),
            body: Center(
              child: Text(
                "QR no longer valid",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }

        return _buildBookingUI(context, bookingData);
      },
    );
  }

  Widget _buildBookingUI(
    BuildContext context,
    Map<String, dynamic> bookingData,
  ) {
    return Scaffold(
      backgroundColor: Color(0xFF0C0C0E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              SizedBox(height: 20),

              // Success Indicator
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check_circle, color: Colors.green, size: 80),
              ),

              SizedBox(height: 20),

              Text(
                "Booking Confirmed!",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: 10),

              Text(
                "Your charging session is ready",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),

              SizedBox(height: 30),

              // QR Code
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: QrImageView(
                  data: bookingData['bookingId'],
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ),

              SizedBox(height: 10),

              Text(
                "Scan this QR at the station",
                style: TextStyle(color: Colors.white70),
              ),

              SizedBox(height: 30),

              // Booking Details Card
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _detailRow("Booking ID", bookingData['bookingId']),
                    Divider(color: Colors.white24),
                    _detailRow("Station", bookingData['stationName']),
                    Divider(color: Colors.white24),
                    _detailRow("Date", bookingData['date']),
                    Divider(color: Colors.white24),
                    _detailRow("Time", bookingData['timeSlot']),
                    Divider(color: Colors.white24),
                    _detailRow("Amount Paid", "₹${bookingData['totalAmount']}"),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Coins Earned
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stars, color: Colors.amber, size: 30),
                    SizedBox(width: 10),
                    Text(
                      "You earned $coinsEarned coins!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              // Back to Home Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF9B5DE5),
                    padding: EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Back to Home",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10),

              OutlinedButton(
                onPressed: () {
                  // Navigate to My Bookings screen
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Color(0xFF9B5DE5)),
                  padding: EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "View My Bookings",
                  style: TextStyle(color: Color(0xFF9B5DE5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white70)),
          Text(
            value,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
