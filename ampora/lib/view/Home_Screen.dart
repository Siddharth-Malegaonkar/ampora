import 'package:ampora/view/BatterySwap_Screen.dart';
import 'package:ampora/view/ChargingStations_Screen.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart'; // For icons similar to lucide-react

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final List<Map<String, String>> upcomingBookings = [
    {
      'station': 'EV Pulse Point',
      'time': '2:30 PM Today',
      'status': 'confirmed',
      'type': 'Fast Charge',
    },
    {
      'station': 'Solar Hub Station',
      'time': 'Tomorrow 10:00 AM',
      'status': 'pending',
      'type': 'Battery Swap',
    },
  ];

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Color(0xFF0C0C0E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // hey NAME header
              Container(
                width: screenWidth,
                padding: EdgeInsets.fromLTRB(24, 32, 24, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1A1A1F), Colors.transparent],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hey Siddharth 👋',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Ready to charge your journey?',
                      style: TextStyle(color: Color(0xFFC4C4C4)),
                    ),
                  ],
                ),
              ),

              // hey NAME header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    SizedBox(height: 16),

                    // vehical Battery Status
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Color(0xFF1A1A1F),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Color(0xFF9B5DE5).withOpacity(0.2),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF9B5DE5).withOpacity(0.1),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Vehicle Battery',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 16),
                          Center(child: animatedBatteryGauge(45)),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF0C0C0E),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Range',
                                        style: TextStyle(
                                          color: Color(0xFFC4C4C4),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        '142 km',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF0C0C0E),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Health',
                                        style: TextStyle(
                                          color: Color(0xFFC4C4C4),
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Excellent',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF4ADE80),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // vehical Battery Status
                    SizedBox(height: 24),

                    // Quick Actions
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Actions',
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
                            // Book Charging
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) {
                                        return ChargingStationsScreen();
                                      },
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF9B5DE5),
                                        Color(0xFFA259FF),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color(
                                          0xFF9B5DE5,
                                        ).withOpacity(0.3),
                                        blurRadius: 20,
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        LucideIcons.battery,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Book Charging',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            // Swap Battery
                            Expanded(
                              child: GestureDetector(
                                onTap:
                                    () => {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return BatterySwapScreen();
                                          },
                                        ),
                                      ),
                                    },
                                child: Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFF00E5FF),
                                        Color(0xFF00B8D4),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        LucideIcons.refreshCw,
                                        color: Color(0xFF0C0C0E),
                                        size: 28,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Swap Battery',
                                        style: TextStyle(
                                          color: Color(0xFF0C0C0E),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),

                            // Find Station
                            Expanded(
                              child: GestureDetector(
                                onTap: () => {},
                                child: Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF1A1A1F),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Color(0xFF9B5DE5).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        LucideIcons.mapPin,
                                        color: Color(0xFF9B5DE5),
                                        size: 28,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Find Station',
                                        style: TextStyle(
                                          color: Colors.white,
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
                      ],
                    ),

                    // Quick Actions
                    SizedBox(height: 24),

                    // Mini Map
                    Container(
                      height: 160,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          colors: [Color(0xFF2A2A35), Color(0xFF1A1A1F)],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          LucideIcons.mapPin,
                          color: Color(0xFF9B5DE5),
                          size: 48,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '3 stations nearby',
                      style: TextStyle(color: Color(0xFFC4C4C4), fontSize: 12),
                    ),

                    // Mini Map
                    SizedBox(height: 24),

                    // Your Bookings
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Bookings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text(
                            'View All',
                            style: TextStyle(color: Color(0xFF9B5DE5)),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children:
                          upcomingBookings.map((booking) {
                            return Container(
                              margin: EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Color(0xFF1A1A1F),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Color(0xFF9B5DE5).withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        booking['station']!,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            LucideIcons.clock,
                                            size: 16,
                                            color: Color(0xFFC4C4C4),
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            booking['time']!,
                                            style: TextStyle(
                                              color: Color(0xFFC4C4C4),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 4),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Color(
                                            0xFF9B5DE5,
                                          ).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          booking['type']!,
                                          style: TextStyle(
                                            color: Color(0xFF9B5DE5),
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          booking['status'] == 'confirmed'
                                              ? Color(
                                                0xFF4ADE80,
                                              ).withOpacity(0.2)
                                              : Color(
                                                0xFF00E5FF,
                                              ).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      booking['status']!,
                                      style: TextStyle(
                                        color:
                                            booking['status'] == 'confirmed'
                                                ? Color(0xFF4ADE80)
                                                : Color(0xFF00E5FF),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                    ),

                    // Your Bookings
                    SizedBox(height: 24),

                    // AMPORA Coins Card
                    Container(
                      padding: EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF9B5DE5).withOpacity(0.3),
                            blurRadius: 30,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'AMPORA Coins',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '1,250',
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '= ₹125 worth',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.6),
                                    ),
                                  ),
                                ],
                              ),
                              Icon(
                                LucideIcons.coins,
                                size: 48,
                                color: Colors.white.withOpacity(0.4),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.white),
                              foregroundColor: Colors.white,
                              minimumSize: Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text('Convert to Wallet'),
                          ),
                        ],
                      ),
                    ),
                    // AMPORA Coins Card
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //  vehicle Battery widget
  Widget animatedBatteryGauge(double percentage, {double size = 120}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: percentage / 100),
      duration: Duration(seconds: 1),
      builder: (context, value, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                value: value,
                strokeWidth: 12,
                color: Color(0xFF9B5DE5),
                backgroundColor: Color(0xFF1A1A1F),
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      },
    );
  }

  // vehicle Battery widget
}
