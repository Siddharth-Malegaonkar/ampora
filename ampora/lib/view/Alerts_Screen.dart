import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ampora/controller/User_Controller.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsScreen> {
  int _selectedIndex = 0; // 0 = All, 1 = Active, 2 = History
  final UserController _userController = UserController();
  String userId = '';
  List<Map<String, dynamic>> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    await _userController.getSharedPrefData();
    userId = _userController.uid;
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    if (userId.isEmpty) return;

    final snapshot =
        await FirebaseFirestore.instance
            .collection('bookings')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .get();

    setState(() {
      _bookings = snapshot.docs.map((d) => d.data()).toList();
    });
  }

  List<Map<String, dynamic>> get filtered {
    if (_selectedIndex == 1) {
      return _bookings
          .where((b) => b['status'] == 'pending' || b['status'] == 'confirmed')
          .toList();
    } else if (_selectedIndex == 2) {
      return _bookings
          .where(
            (b) => b['status'] == 'completed' || b['status'] == 'cancelled',
          )
          .toList();
    }
    return _bookings;
  }

  IconData _getIcon(String status, String bookingType) {
    if (status == 'pending') {
      return Icons.schedule;
    } else if (status == 'confirmed') {
      return bookingType == 'charging'
          ? Icons.charging_station
          : Icons.battery_charging_full;
    } else if (status == 'completed') {
      return Icons.check_circle;
    } else if (status == 'cancelled') {
      return Icons.cancel;
    }
    return Icons.notifications;
  }

  Color _getIconColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return const Color(0xFF9B5DE5);
    }
  }

  String _getMessage(Map<String, dynamic> booking) {
    final status = booking['status'] ?? 'pending';
    final bookingType = booking['bookingType'] ?? 'charging';
    final stationName = booking['stationName'] ?? 'Station';
    final date = booking['date'] ?? '';
    final timeSlot = booking['timeSlot'] ?? '';
    final amount = booking['totalAmount'] ?? 0;

    if (status == 'pending') {
      return 'Booking at $stationName for $date at $timeSlot is awaiting confirmation.';
    } else if (status == 'confirmed') {
      return 'Your ${bookingType == 'charging' ? 'charging' : 'battery swap'} at $stationName is confirmed for $date at $timeSlot.';
    } else if (status == 'completed') {
      return 'Your ${bookingType == 'charging' ? 'charging' : 'battery swap'} at $stationName is complete. Amount paid: ₹$amount';
    } else if (status == 'cancelled') {
      return 'Booking at $stationName for $date at $timeSlot has been cancelled.';
    }
    return 'Booking update';
  }

  String _getTitle(String status, String bookingType) {
    if (status == 'pending') {
      return 'Booking Pending';
    } else if (status == 'confirmed') {
      return '${bookingType == 'charging' ? 'Charging' : 'Battery Swap'} Confirmed';
    } else if (status == 'completed') {
      return 'Booking Completed';
    } else if (status == 'cancelled') {
      return 'Booking Cancelled';
    }
    return 'Booking Update';
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return 'Just now';

    DateTime time;

    if (timestamp is Timestamp) {
      time = timestamp.toDate();
    } else if (timestamp is String) {
      time = DateTime.parse(timestamp);
    } else {
      return 'Just now';
    }

    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks > 1 ? 's' : ''} ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: Stack(
        children: [
          Center(
            child: Container(
              width: 500,
              height: 800,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26843500),
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF9B5DE5).withOpacity(0.25),
                    Colors.transparent,
                  ],
                  radius: 1.2,
                  center: Alignment.center,
                ),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 120, sigmaY: 120),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
            children: [
              const Text(
                "Notifications",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontFamily: "Arimo",
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Stay tuned with your EV journey",
                style: TextStyle(
                  color: Color(0xFFC4C4C4),
                  fontSize: 16,
                  fontFamily: "Arimo",
                ),
              ),
              const SizedBox(height: 30),

              // Tabs
              Container(
                width: 366.8,
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      alignment:
                          _selectedIndex == 0
                              ? Alignment.centerLeft
                              : _selectedIndex == 1
                              ? Alignment.center
                              : Alignment.centerRight,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: Container(
                        width: 130,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildTabButton("All", 0),
                        _buildTabButton("Active", 1),
                        _buildTabButton("History", 2),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Notifications
              if (filtered.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 100),
                    child: Text(
                      "No notifications yet",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                )
              else
                for (var n in filtered) _buildNotificationBox(n),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: "Arimo",
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationBox(Map<String, dynamic> booking) {
    final status = booking['status'] ?? 'pending';
    final bookingType = booking['bookingType'] ?? 'charging';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF9B5DE5).withOpacity(0.4),
          width: 0.8,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0C0C0E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getIcon(status, bookingType),
              size: 20,
              color: _getIconColor(status),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _getTitle(status, bookingType),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Arimo",
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getIconColor(status).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          color: _getIconColor(status),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _getMessage(booking),
                  style: const TextStyle(
                    color: Color(0xFFC4C4C4),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatTime(booking['createdAt']),
                      style: const TextStyle(
                        color: Color(0xFF9B5DE5),
                        fontSize: 12,
                      ),
                    ),
                    if (booking['bookingId'] != null)
                      Text(
                        'ID: ${booking['bookingId'].toString().substring(booking['bookingId'].length - 6)}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
