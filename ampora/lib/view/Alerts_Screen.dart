import 'dart:ui';
import 'package:flutter/material.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsScreen> {
  int _selectedIndex = 0; // 0 = All, 1 = Alerts, 2 = Payments

  // Dummy notification data
  final List<Map<String, dynamic>> notifications = [
    {
      "type": "alert",
      "icon":
          Icons
              .screen_lock_portrait, // 🔹 replace with screen recording-like icon
      "iconColor": Color(0xFFEF4444),
      "title": "Low Battery Alert",
      "message": "Battery at 20% - nearby station: EV Pulse Point (0.8km)",
      "time": "10 min ago",
    },
    {
      "type": "alert",
      "icon": Icons.warning,
      "iconColor": Colors.orange,
      "title": "Overheating Alert",
      "message": "Battery temperature reached 65°C, please slow down.",
      "time": "25 min ago",
    },
    {
      "type": "alert",
      "icon": Icons.charging_station,
      "iconColor": Colors.green,
      "title": "Charging Complete",
      "message": "Your Tesla Model 3 is fully charged at Ampora Station.",
      "time": "1 hr ago",
    },
    {
      "type": "payment",
      "icon": Icons.payment,
      "iconColor": Colors.blue,
      "title": "Payment Success",
      "message": "₹250 payment completed for battery swap.",
      "time": "2 hr ago",
    },
    {
      "type": "payment",
      "icon": Icons.receipt_long,
      "iconColor": Colors.purple,
      "title": "Invoice Generated",
      "message": "Download invoice for recent swap transaction.",
      "time": "5 hr ago",
    },
    {
      "type": "alert",
      "icon": Icons.security,
      "iconColor": Colors.redAccent,
      "title": "Unauthorized Access",
      "message": "Suspicious login detected on your account.",
      "time": "1 day ago",
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Filter notifications based on selected tab
    List<Map<String, dynamic>> filtered = notifications;
    if (_selectedIndex == 1) {
      filtered = notifications.where((n) => n["type"] == "alert").toList();
    } else if (_selectedIndex == 2) {
      filtered = notifications.where((n) => n["type"] == "payment").toList();
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: Stack(
        children: [
          // 🔹 Blurred Gradient Background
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

          // 🔹 Scrollable Content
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

              // 🔹 Tab Switcher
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
                              color: Color(0xFF9B5DE5).withOpacity(0.5),
                              blurRadius: 12,
                              spreadRadius: 2,
                              offset: Offset(0, 4),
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
                        _buildTabButton("Alerts", 1),
                        _buildTabButton("Payments", 2),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // 🔹 Notification Cards
              for (var n in filtered) _buildNotificationBox(n),
            ],
          ),
        ],
      ),
    );
  }

  // 🔹 Reusable Tab Button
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

  // 🔹 Notification Box
  // 🔹 Notification Box (fixed theme)
  Widget _buildNotificationBox(Map<String, dynamic> n) {
    return Container(
      width: 366.8,
      height: 125.59,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.only(left: 16, top: 16, right: 16, bottom: 12),
      decoration: BoxDecoration(
        color: const Color(
          0xFF1A1A1F,
        ), // solid dark background (same as other cards)
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(
            0xFF9B5DE5,
          ).withOpacity(0.4), // subtle violet stroke
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF9B5DE5).withOpacity(0.15), // soft glow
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
            height: 91.99,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0C0C0E), // darker inner box
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(n["icon"], size: 20, color: n["iconColor"]),
          ),
          const SizedBox(width: 12),

          // Right text content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n["title"],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: "Arimo",
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  n["message"],
                  style: const TextStyle(
                    color: Color(0xFFC4C4C4),
                    fontSize: 13,
                    fontFamily: "Arimo",
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Text(
                  n["time"],
                  style: const TextStyle(
                    color: Color(0xFF9B5DE5),
                    fontSize: 12,
                    fontFamily: "Arimo",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
