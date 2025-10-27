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
  int _selectedIndex = 0; // 0 = All, 1 = Bookings, 2 = Status
  final UserController _userController = UserController();
  String userId = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    await _userController.getSharedPrefData();
    setState(() {
      userId = _userController.uid;
    });
  }

  // Get icon based on booking status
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

  // Get icon color based on status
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

  // Generate notification message based on booking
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

  // Generate title based on booking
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

  // Format timestamp to relative time
  String _formatTime(Timestamp? timestamp) {
    if (timestamp == null) return 'Just now';

    final now = DateTime.now();
    final time = timestamp.toDate();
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
      return '${(difference.inDays / 7).floor()} week${(difference.inDays / 7).floor() > 1 ? 's' : ''} ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: Stack(
        children: [
          //  Blurred Gradient Background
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

          // Scrollable Content
          ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
            children: [
              // Title
              const SizedBox(
                width: 366.8,
                height: 36,
                child: Text(
                  "Notifications",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontFamily: "Arimo",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const SizedBox(
                width: 366.8,
                height: 24,
                child: Text(
                  "Stay tuned with your EV journey",
                  style: TextStyle(
                    color: Color(0xFFC4C4C4),
                    fontSize: 16,
                    fontFamily: "Arimo",
                  ),
                ),
              ),

              const SizedBox(height: 30),

              //  Tab Switcher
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
                    // Moving Gradient Pill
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
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF9B5DE5).withOpacity(0.5),
                              blurRadius: 12,
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Buttons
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

<<<<<<< HEAD
              //  Notification Cards
              for (var n in filtered) _buildNotificationBox(n),
=======
              // 🔹 Live Bookings Stream
              if (userId.isNotEmpty)
                StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection('bookings')
                          .where('userId', isEqualTo: userId)
                          .orderBy('createdAt', descending: true)
                          .limit(50)
                          .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: Color(0xFF9B5DE5),
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            'Error loading bookings',
                            style: TextStyle(color: Colors.red, fontSize: 16),
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return _buildEmptyState();
                    }

                    // Filter based on selected tab
                    var docs = snapshot.data!.docs;
                    if (_selectedIndex == 1) {
                      // Active bookings (pending or confirmed)
                      docs =
                          docs.where((doc) {
                            final status = doc['status'] ?? '';
                            return status == 'pending' || status == 'confirmed';
                          }).toList();
                    } else if (_selectedIndex == 2) {
                      // History (completed or cancelled)
                      docs =
                          docs.where((doc) {
                            final status = doc['status'] ?? '';
                            return status == 'completed' ||
                                status == 'cancelled';
                          }).toList();
                    }

                    if (docs.isEmpty) {
                      return _buildEmptyState();
                    }

                    return Column(
                      children:
                          docs.map((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            return _buildNotificationBox(data);
                          }).toList(),
                    );
                  },
                )
              else
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(color: Color(0xFF9B5DE5)),
                  ),
                ),
>>>>>>> 103ca37 (firestore admin side)
            ],
          ),
        ],
      ),
    );
  }

<<<<<<< HEAD
  //  Reusable Tab Button
=======
  // 🔹 Empty State
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            _selectedIndex == 1
                ? Icons.event_available
                : _selectedIndex == 2
                ? Icons.history
                : Icons.notifications_none,
            size: 80,
            color: Colors.white.withOpacity(0.3),
          ),
          const SizedBox(height: 20),
          Text(
            _selectedIndex == 0
                ? 'No bookings yet'
                : _selectedIndex == 1
                ? 'No active bookings'
                : 'No booking history',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedIndex == 1
                ? 'Book a charging or swap session to get started!'
                : 'Your completed bookings will appear here',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // 🔹 Reusable Tab Button
>>>>>>> 103ca37 (firestore admin side)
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

<<<<<<< HEAD
  
  //  Notification Box (fixed theme)
  Widget _buildNotificationBox(Map<String, dynamic> n) {
=======
  // 🔹 Notification Box (from booking data)
  Widget _buildNotificationBox(Map<String, dynamic> booking) {
    final status = booking['status'] ?? 'pending';
    final bookingType = booking['bookingType'] ?? 'charging';

>>>>>>> 103ca37 (firestore admin side)
    return Container(
      width: 366.8,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.only(left: 16, top: 16, right: 16, bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF9B5DE5).withOpacity(0.4),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9B5DE5).withOpacity(0.15),
            blurRadius: 12,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left mini box with icon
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

          // Right text content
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
                          fontFamily: "Arimo",
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Status badge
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
                    fontFamily: "Arimo",
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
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
                        fontFamily: "Arimo",
                      ),
                    ),
                    Text(
                      'ID: ${booking['bookingId']?.substring(booking['bookingId'].length - 6)}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 11,
                        fontFamily: "Arimo",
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
