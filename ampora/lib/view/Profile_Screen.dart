import 'dart:ui';
import 'package:ampora/controller/Recycler_Controller.dart';
import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/modal/VehicleDetailsModal.dart';
import 'package:ampora/provider/Vehicle_Provider.dart';
import 'package:ampora/view/AboutUs_Screen.dart';
import 'package:ampora/view/Login_Screen.dart';
import 'package:ampora/view/VehicleDetail_Screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  int? selectedIndex;
  UserController userController = UserController();
  late VehicleProvider vehicleProvider;

  // User data variables
  String userName = "";
  String userEmail = "";
  String userRole = "";
  String profileImageUrl = "";
  bool isLoadingImage = true;
  Vehicle? vehicle;

  @override
  void initState() {
    super.initState();
    vehicleProvider = Provider.of<VehicleProvider>(context, listen: false);
    getData();
    _loadVehicle();
  }

  void getData() async {
    await userController.getSharedPrefData();

    // Fetch from Firestore if SharedPref is missing the image URL
    if (userController.profileImageUrl.isEmpty) {
      final doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(userController.uid)
              .get();

      if (doc.exists && doc.data()?['profile_image_url'] != null) {
        userController.profileImageUrl = doc.data()?['profile_image_url'];
        // Save in SharedPreferences for next app launch
        await userController.setSharedPrefData({
          'profile_image_url': userController.profileImageUrl,
        });
      }
    }

    setState(() {
      userName =
          "${userController.firstName} ${userController.lastName}".trim();
      if (userName.isEmpty) userName = "User";
      userEmail = userController.email;
      userRole = userController.role;
      profileImageUrl = userController.profileImageUrl;
      isLoadingImage = false;
    });
  }

  Future<void> _loadVehicle() async {
    final fetchedVehicle = await vehicleProvider.fetchVehicle();
    setState(() => vehicle = fetchedVehicle);
  }

  // Service names - change these to the EV companies you want
  final List<String> _serviceNames = [
    "Ather Energy Service",
    "Ola Electric Service",
    "Tata EV Service",
    "Mahindra EV Service",
    "Tesla Service",
  ];

  @override
  Widget build(BuildContext context) {
    final vehicle = Provider.of<VehicleProvider>(context).vehicle;
    final User? user = FirebaseAuth.instance.currentUser;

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
            padding: const EdgeInsets.fromLTRB(
              20,
              80,
              20,
              30,
            ), // reduced bottom padding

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
                          image: DecorationImage(
                            image:
                                user?.photoURL != null
                                    ? NetworkImage(user!.photoURL!)
                                    : const AssetImage(
                                          "assets/images/download.jpg",
                                        )
                                        as ImageProvider,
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
                        child: ClipOval(
                          child:
                              isLoadingImage
                                  ? Container(
                                    color: const Color(0xFF1A1A1F),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: Color(0xFF9B5DE5),
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                  : profileImageUrl.isNotEmpty
                                  ? Image.network(
                                    profileImageUrl,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (
                                      context,
                                      child,
                                      loadingProgress,
                                    ) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        color: const Color(0xFF1A1A1F),
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            color: Color(0xFF9B5DE5),
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      );
                                    },
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              color: const Color(0xFF1A1A1F),
                                              child: const Icon(
                                                Icons.person,
                                                color: Color(0xFF9B5DE5),
                                                size: 50,
                                              ),
                                            ),
                                  )
                                  : Container(
                                    color: const Color(0xFF1A1A1F),
                                    child: const Icon(
                                      Icons.person,
                                      color: Color(0xFF9B5DE5),
                                      size: 50,
                                    ),
                                  ),
                        ),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF9B5DE5),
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
                    children: [
                      SizedBox(
                        width: 220,
                        height: 44,
                        child: Text(
                          userName ?? "User",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontFamily: "Arimo",
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 200,
                        height: 26,
                        child: Text(
                          user?.email ?? "example@email.com",
                          style: const TextStyle(
                            color: Color(0xFFC4C4C4),
                            fontSize: 13,
                            fontFamily: "Arimo",
                          ),
                        ),
                      ),

                      if (userRole.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF9B5DE5).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF9B5DE5).withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            userRole == 'stationAdmin'
                                ? 'Station Admin'
                                : userRole == 'superAdmin'
                                ? 'Super Admin'
                                : 'User',
                            style: const TextStyle(
                              color: Color(0xFF9B5DE5),
                              fontSize: 12,
                              fontFamily: "Arimo",
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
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
                    "${userController.sessions}",
                    "Sessions",
                  ),
                  _buildInfoBox(
                    Icons.battery_charging_full,
                    Colors.green,
                    "${userController.swaps}",
                    "Swaps",
                  ),
                  _buildInfoBox(
                    Icons.monetization_on,
                    Colors.lightBlueAccent,
                    "${userController.coins}",
                    "Coins",
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // My Vehicle Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "My Vehicle",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontFamily: "Arimo",
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (vehicle != null)
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => VehicleDetailsScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Edit",
                        style: TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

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
                        : _buildStyledVehicleCard(vehicle),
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
                    destination: const AboutScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildAccountBox(
                    index: 2,
                    bgColor: const Color(0x3300E5FF),
                    icon: Icons.settings,
                    iconColor: const Color(0xFF00E5FF),
                    title: "About Us",
                    destination: const AboutScreen(),
                  ),
                  const SizedBox(height: 12),
                  _buildAccountBox(
                    index: 3,
                    bgColor: const Color(0x334ADE80),
                    icon: Icons.help_outline,
                    iconColor: const Color(0xFF4ADE80),
                    title: "Help & Support",
                    destination: const AboutScreen(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              //  EV Service Centers Section
              const Text(
                "EV Service Centers",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: "Arimo",
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Outer container (big box)
              Container(
                width: 366.8,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1F),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(
                      0xFF9B5DE5,
                    ).withOpacity(0.3), // subtle purple border
                    width: 1.4,
                  ),
                ),
                child: Column(
                  children: List.generate(_serviceNames.length, (i) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: i == _serviceNames.length - 1 ? 0 : 10,
                      ),
                      child: _buildServiceBox(
                        title: _serviceNames[i],
                        index: i,
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 40),

              // Sign Out
              GestureDetector(
                onTap: () async {
                  SharedPreferences sharedPreferences =
                      await SharedPreferences.getInstance();
                  sharedPreferences.clear();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) {
                        return LoginPage();
                      },
                    ),
                  );
                },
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

  // Styled Vehicle Card
  // Styled Vehicle Card
  Widget _buildStyledVehicleCard(vehicle) {
    return Container(
      key: const ValueKey('vehicleCardStyled'),
      width: 366.8,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1A1F), // 0%
            Color(0xFF252530), // 100%
          ],
        ),
        border: Border.all(
          color: const Color(
            0xFF00E5FF,
          ).withOpacity(0.3), // Main outer border stroke 30%
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withOpacity(0.25),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Glowing Car Icon + Make + >
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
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
                  Icons.directions_car,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  vehicle.make ?? "-",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white, size: 28),
            ],
          ),
          const SizedBox(height: 12),

          // Reg No Row
          Row(
            children: [
              Text(
                "Reg No.: ",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              Text(
                vehicle.registrationNumber ?? "-",
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Year Row
          Row(
            children: [
              Text(
                "Year: ",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              Text(
                vehicle.year?.toString() ?? "-",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Bottom Stats: Battery & Range
          Row(
            children: [
              // Battery Health Box
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF4ADE80).withOpacity(0.2),
                      width: 1.0,
                    ), // border #4ADE80 20%
                    borderRadius: BorderRadius.circular(16),
                    color: const Color(
                      0xFF4ADE80,
                    ).withOpacity(0.1), // inner 10%
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Battery Health",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${vehicle.batteryEfficiency.toStringAsFixed(1)}%",
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Range Box
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF00E5FF).withOpacity(0.2),
                      width: 1.0,
                    ), // border #00E5FF 20%
                    borderRadius: BorderRadius.circular(16),
                    color: const Color(
                      0xFF00E5FF,
                    ).withOpacity(0.1), // inner 10%
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Range",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${vehicle.currentRange} km",
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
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
    required Widget destination,
  }) {
    return GestureDetector(
      onTap:
          () => {
            setState(() => selectedIndex = index),
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => destination),
            ),
          },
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

  // EV Service Box builder with expandable details
  Widget _buildServiceBox({required String title, required int index}) {
    bool isExpanded = selectedIndex == 100 + index;

    // Data per company
    final Map<String, Map<String, String>> serviceData = {
      "Ather Energy Service": {
        "location": "Pune Service Center",
        "address": "Plot 12, Hinjewadi Phase 1, Pune, Maharashtra 411057",
        "phone": "+91 98765 43210",
        "url": "https://www.atherenergy.com/service",
      },
      "Ola Electric Service": {
        "location": "Bangalore Service Center",
        "address": "Ola HQ, Indiranagar, Bangalore, Karnataka 560038",
        "phone": "+91 98222 33445",
        "url": "https://www.olaelectric.com/service",
      },
      "Tata EV Service": {
        "location": "Mumbai Service Center",
        "address": "Tata Motors EV Hub, Andheri East, Mumbai 400069",
        "phone": "+91 97643 21890",
        "url": "https://ev.tatamotors.com/service",
      },
      "Mahindra EV Service": {
        "location": "Hyderabad Service Center",
        "address": "Mahindra EV Care, Banjara Hills, Hyderabad 500034",
        "phone": "+91 98219 67890",
        "url": "https://mahindraelectricsuv.com/service",
      },
      "Tesla Service": {
        "location": "Delhi Service Center",
        "address": "Tesla EV Hub, Vasant Kunj, New Delhi 110070",
        "phone": "+91 98111 22334",
        "url": "https://www.tesla.com/service",
      },
    };

    // Different icon background colors per company
    final Map<String, Color> iconColors = {
      "Ather Energy Service": const Color(0xFF00E5FF),
      "Ola Electric Service": const Color(0xFFFFD166),
      "Tata EV Service": const Color(0xFF06D6A0),
      "Mahindra EV Service": const Color(0xFF118AB2),
      "Tesla Service": const Color(0xFFEF476F),
    };

    final info = serviceData[title]!;
    final Color bgColor = iconColors[title]!;

    // Function to open the URL
    Future<void> _launchURL(String url) async {
      final Uri uri = Uri.parse(url);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw 'Could not launch $url';
      }
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      width: 365.2,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color:
            isExpanded
                ? const Color(0xFF2A2A2F) // highlighted color when expanded
                : const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                selectedIndex = isExpanded ? null : 100 + index;
              });
            },
            child: Row(
              children: [
                // Left circular icon (building)
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: bgColor.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.apartment, color: bgColor, size: 18),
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
                AnimatedRotation(
                  turns: isExpanded ? 0.5 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),

          // Expanded Info Section
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(
                top: 12,
                left: 8,
                right: 8,
                bottom: 4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location row
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.blueAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          info["location"]!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 24),
                    child: Text(
                      info["address"]!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Phone row
                  Row(
                    children: [
                      const Icon(
                        Icons.phone,
                        color: Colors.greenAccent,
                        size: 15,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          info["phone"]!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Website row (clickable)
                  GestureDetector(
                    onTap: () => _launchURL(info["url"]!),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.open_in_new,
                          color: Color(0xFF9B5DE5),
                          size: 15,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            info["url"]!,
                            style: const TextStyle(
                              color: Color(0xFF9B5DE5),
                              fontSize: 13,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState:
                isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 400),
          ),
        ],
      ),
    );
  }
}
