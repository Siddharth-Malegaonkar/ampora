import 'dart:ui';
import 'package:ampora/provider/Vehicle_Provider.dart';
import 'package:ampora/view/VehicleDetail_Screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final vehicle = Provider.of<VehicleProvider>(context).vehicle;

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: Stack(
        children: [
          // Blurred Gradient Background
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
              // Profile Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: const DecorationImage(
                            image: AssetImage("assets/images/download.jpg"),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF9B5DE5).withOpacity(0.4),
                              blurRadius: 15,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.green,
                        ),
                        padding: const EdgeInsets.all(6),
                        child: const Icon(
                          Icons.edit,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      SizedBox(
                        width: 220,
                        height: 44,
                        child: Text(
                          "sharvil",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontFamily: "Arimo",
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(height: 6),
                      SizedBox(
                        width: 200,
                        height: 26,
                        child: Text(
                          "sharvil@ampora.com",
                          style: TextStyle(
                            color: Color(0xFFC4C4C4),
                            fontSize: 16,
                            fontFamily: "Arimo",
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Info Boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoBox(
                    Icons.bolt,
                    const Color(0xFF9B5DE5),
                    "24",
                    "Sessions",
                  ),
                  _buildInfoBox(
                    Icons.battery_charging_full,
                    Colors.green,
                    "8",
                    "Swaps",
                  ),
                  _buildInfoBox(
                    Icons.monetization_on,
                    Colors.lightBlueAccent,
                    "1200",
                    "Coins",
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // My Vehicle Section
              const Text(
                "My Vehicle",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontFamily: "Arimo",
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // AnimatedSwitcher for smooth transition
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder:
                    (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                child:
                    vehicle == null
                        ? _buildAddVehicleCard(context)
                        : _buildVehicleCard(vehicle),
              ),

              const SizedBox(height: 40),

              // Account Section
              const Text(
                "Account",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontFamily: "Arimo",
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Column(
                children: [
                  _buildAccountBox(
                    index: 1,
                    bgColor: const Color(0x339B5DE5),
                    icon: Icons.battery_charging_full,
                    iconColor: const Color(0xFF9B5DE5),
                    title: "Battery Swap & Wallet",
                  ),
                  const SizedBox(height: 12),
                  _buildAccountBox(
                    index: 2,
                    bgColor: const Color(0x3300E5FF),
                    icon: Icons.settings,
                    iconColor: const Color(0xFF00E5FF),
                    title: "Settings & Preferences",
                  ),
                  const SizedBox(height: 12),
                  _buildAccountBox(
                    index: 3,
                    bgColor: const Color(0x334ADE80),
                    icon: Icons.help_outline,
                    iconColor: const Color(0xFF4ADE80),
                    title: "Help & Support",
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Sign Out
              GestureDetector(
                onTap: () => setState(() => selectedIndex = 4),
                child: Container(
                  width: 366.8,
                  height: 51.2,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          selectedIndex == 4
                              ? const Color(0xFF9B5DE5).withOpacity(0.9)
                              : const Color(0xFF9B5DE5),
                      width: 1.6,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.logout, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "SIGN OUT",
                        style: TextStyle(
                          fontFamily: "Arimo",
                          fontSize: 16,
                          letterSpacing: 0.4,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Footer
              const Center(
                child: Column(
                  children: [
                    Text(
                      "AMPORA v1.0.0",
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: "Arimo",
                        color: Color(0xFFC4C4C4),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Powering the future of mobility",
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: "Arimo",
                        color: Color(0xFFC4C4C4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Add Vehicle Card
  Widget _buildAddVehicleCard(BuildContext context) {
    return Center(
      key: const ValueKey('addCard'),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.95 + (0.05 * value), child: child),
          );
        },
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => VehicleDetailsScreen()),
            );
          },
          child: AnimatedContainer(
            duration: const Duration(seconds: 2),
            curve: Curves.easeInOut,
            width: 366.8,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1A1F), Color(0xFF252530)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: _pulseColorAnimation(), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00E5FF).withOpacity(0.25),
                  blurRadius: 15,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder:
                      (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withOpacity(0.2),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00E5FF).withOpacity(0.4),
                          blurRadius: 15,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Color(0xFF00E5FF),
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Add Your Vehicle",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: "Arimo",
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Tap to add vehicle details",
                  style: TextStyle(
                    color: Color(0xFFC4C4C4),
                    fontSize: 13,
                    fontFamily: "Arimo",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Vehicle Card
  Widget _buildVehicleCard(vehicle) {
    return GestureDetector(
      key: const ValueKey('vehicleCard'),
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => VehicleDetailsScreen()));
      },
      child: Container(
        width: 366.8,
        height: 226.99,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF9B5DE5), Color(0xFFA259FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 12,
              spreadRadius: 2,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_car, color: Colors.white, size: 28),
                const SizedBox(width: 8),
                Text(
                  vehicle.make ?? "-",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontFamily: "Arimo",
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, color: Colors.white, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              "Reg: ${vehicle.registrationNumber ?? "-"}",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontFamily: "Arimo",
              ),
            ),
            const SizedBox(height: 4),
            // Text(
            //   "VIN: ${vehicle. ?? "-"}",
            //   style: const TextStyle(
            //     color: Colors.white70,
            //     fontSize: 14,
            //     fontFamily: "Arimo",
            //   ),
            // ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatBox(
                  "Battery Health",
                  "${vehicle.batteryEfficiency.toStringAsFixed(1)}%",
                ),
                _buildStatBox("Total Range", "${vehicle.currentRange} km"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Pulse Glow Effect
  Color _pulseColorAnimation() {
    final t = (DateTime.now().millisecondsSinceEpoch / 1000) % 2;
    final phase = (t <= 1 ? t : 2 - t);
    return Color.lerp(
      const Color(0xFF00E5FF).withOpacity(0.2),
      const Color(0xFF00E5FF).withOpacity(0.6),
      phase,
    )!;
  }

  // Info Box
  Widget _buildInfoBox(
    IconData icon,
    Color iconColor,
    String count,
    String label,
  ) {
    return Container(
      width: 110,
      height: 150,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF9B5DE5).withOpacity(0.3),
          width: 0.8,
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Icon(icon, color: iconColor, size: 35),
          const Spacer(),
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: "Arimo",
            ),
          ),
          const Spacer(),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFC4C4C4),
              fontSize: 13,
              fontFamily: "Arimo",
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // Stat Box
  Widget _buildStatBox(String title, String value) {
    return Container(
      width: 150,
      height: 68,
      padding: const EdgeInsets.only(top: 12, left: 12, right: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontFamily: "Arimo",
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: "Arimo",
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Account Box
  Widget _buildAccountBox({
    required int index,
    required Color bgColor,
    required IconData icon,
    required Color iconColor,
    required String title,
  }) {
    return GestureDetector(
      onTap: () => setState(() => selectedIndex = index),
      child: Container(
        width: 366.8,
        height: 69.6,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1F),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                selectedIndex == index
                    ? const Color(0xFF9B5DE5).withOpacity(0.9)
                    : const Color(0xFF9B5DE5).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(child: Icon(icon, size: 20, color: iconColor)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: "Arimo",
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }
}
