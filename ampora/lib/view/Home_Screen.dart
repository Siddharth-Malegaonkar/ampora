import 'dart:async';
import 'dart:developer';

import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/provider/Vehicle_Provider.dart';
import 'package:ampora/view/AddCoin_Screen.dart';
import 'package:ampora/view/BatterySwap_Screen.dart';
import 'package:ampora/view/BookingConfirmation_Screen.dart';
import 'package:ampora/view/BottomNavigation_Screen.dart';
import 'package:ampora/view/ChargingStations_Screen.dart';
import 'package:ampora/view/Map_Screen.dart';
import 'package:ampora/view/RecyclerConnect_Screen.dart';
import 'package:ampora/view/VehicleDetail_Screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // Animation controllers and states
  bool _isCharging = false;
  bool _isSwapping = false;
  bool _isFinding = false;

  late AnimationController _swapController;
  late AnimationController _findController;
  late Animation<double> _find3DRotation;
  late Animation<double> _findScale;
  late AnimationController _headerController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  final PageController _pageController = PageController();

  double _currentBannerIndex = 0;
  String uid = "";
  Stream<QuerySnapshot>? _bookingsStream;

  //double _currentBannerPosition = 0.0;

  List<String> bannerImages = [
    "assets/images/be6.jpg",
    "assets/images/ather3.webp",
    "assets/images/lotus_eletre.jpg",
    "assets/images/ola.jpeg",
    "assets/images/iqube.jpg",
  ];

  List<String> bannerUrls = [
    "https://www.mahindraelectricsuv.com/esuv/be-6/MBE6.html",
    "https://www.atherenergy.com/",
    "https://www.lotuscars.com/en-IN/eletre/",
    "https://www.olaelectric.com/",
    "https://www.chetak.com/",
  ];
  UserController userController = UserController();
  // User data variables
  int coins = 0;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _swapController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _findController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _find3DRotation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _findController, curve: Curves.easeInOut),
    );

    _findScale = Tween<double>(begin: 1, end: 1.2).animate(
      CurvedAnimation(parent: _findController, curve: Curves.easeInOut),
    );

    // Auto-scroll banner
    Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_pageController.hasClients) {
        int nextPage = (_currentBannerIndex.toInt() + 1) % bannerImages.length;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });

    // Header animation setup
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(-1.5, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _headerController,
        curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
      ),
    );

    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      // Load from UserController
      await userController.getSharedPrefData();

      // Load from SharedPreferences (for first name)
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        _firstName =
            userController.firstName.isNotEmpty
                ? userController.firstName
                : prefs.getString('first_Name') ?? 'User';
        coins = userController.coins;
        uid = userController.uid;
      });

      // Start animation AFTER data is loaded
      _headerController.forward();

      log("✅ User loaded: $_firstName, Coins: $coins, UID: $uid");
    } catch (e) {
      log("❌ Error loading user data: $e");
      setState(() {
        _firstName = 'User';
      });
      _headerController.forward();
    }
  }

  getData() async {
    await userController.getSharedPrefData();
    setState(() {
      coins = userController.coins;
      uid = userController.uid;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _swapController.dispose();
    _findController.dispose();
    _headerController.dispose();

    super.dispose();
  }

  String? _firstName;

  @override
  Widget build(BuildContext context) {
    final vehicle = Provider.of<VehicleProvider>(context).vehicle;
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
                    SlideTransition(
                      position: _slideAnimation,
                      child: Text(
                        'Hey ${_firstName ?? "User"} 👋',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: const Text(
                        'Ready to charge your journey?',
                        style: TextStyle(color: Color(0xFFC4C4C4)),
                      ),
                    ),
                  ],
                ),
              ),

              // hey NAME header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  children: [
                    SizedBox(height: 16),

                    //ad banners
                    SizedBox(
                      height: 200,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: bannerImages.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentBannerIndex = index.toDouble();
                          });
                        },
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 6.0,
                            ),
                            child: InkWell(
                              onTap: () async {
                                final Uri url = Uri.parse(bannerUrls[index]);
                                try {
                                  await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                } catch (e) {
                                  debugPrint('Could not launch $url: $e');
                                }
                              },

                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.grey[900],
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    // Background image
                                    Image.asset(
                                      bannerImages[index],
                                      fit: BoxFit.cover,
                                    ),

                                    // Optional dark overlay for better text visibility
                                    Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.transparent,
                                            Colors.black.withOpacity(0.5),
                                          ],
                                        ),
                                      ),
                                    ),

                                    // Banner text
                                    Positioned(
                                      top: 18, // Distance from top
                                      left: 16, // Fully left-aligned
                                      right:
                                          16, // Optional: prevents text from going off the screen
                                      child: Text(
                                        _getBannerTitle(index),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.1,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black87,
                                              blurRadius: 8,
                                              offset: Offset(1, 2),
                                            ),
                                          ],
                                        ),
                                        textAlign:
                                            TextAlign
                                                .start, // ensures left alignment
                                        maxLines: 3, // allow up to 3 lines
                                        overflow:
                                            TextOverflow
                                                .visible, // wrap words to next line
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Indicator
                    AnimatedSmoothIndicator(
                      activeIndex: _currentBannerIndex.toInt(),
                      count: bannerImages.length,
                      effect: const WormEffect(
                        dotHeight: 8,
                        dotWidth: 8,
                        spacing: 8,
                        dotColor: Colors.white24,
                        activeDotColor: Color(0xFF9B5DE5),
                      ),
                    ),

                    SizedBox(height: 16),
                    //ad banners

                    // vehical Battery Status
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 600),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder:
                          (child, animation) => FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          ),
                      child:
                          vehicle == null
                              ? _buildAddBatteryStatusCard(context)
                              : _buildBatteryStatusCard(vehicle),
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
                            //  BOOK CHARGING BUTTON
                            Expanded(
                              child: GestureDetector(
                                onTap: () async {
                                  setState(() => _isCharging = true);
                                  await Future.delayed(
                                    const Duration(milliseconds: 900),
                                  );
                                  setState(() => _isCharging = false);

                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => ChargingStationsScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF9B5DE5),
                                        Color(0xFFA259FF),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF9B5DE5,
                                        ).withOpacity(0.3),
                                        blurRadius: 20,
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 40,
                                        height: 28,
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            // Charging fill
                                            Positioned(
                                              bottom: 8.4, // animation position
                                              left: 5,
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 900,
                                                  ),
                                                  width: _isCharging ? 24 : 2,
                                                  height: 12,
                                                  decoration: BoxDecoration(
                                                    gradient:
                                                        const LinearGradient(
                                                          colors: [
                                                            Color(0xFF00FFAA),
                                                            Color(0xFF00E676),
                                                          ],
                                                          begin:
                                                              Alignment
                                                                  .centerLeft,
                                                          end:
                                                              Alignment
                                                                  .centerRight,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          3,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ),

                                            // Battery outline
                                            Positioned(
                                              top: -6, // to shift icon position
                                              left: 0,
                                              right: 0,
                                              child: Icon(
                                                LucideIcons.battery,
                                                color: Colors.white,
                                                size: 40,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'Charging',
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
                                onTap: () async {
                                  await _swapController.forward(from: 0);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => BatterySwapScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF00FFAA),
                                        Color(0xFF00B8D4),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    children: [
                                      AnimatedBuilder(
                                        animation: _swapController,
                                        builder: (context, child) {
                                          return Transform.rotate(
                                            angle:
                                                _swapController.value *
                                                6.28, // anticlockwise rotation
                                            child: child,
                                          );
                                        },
                                        child: const Icon(
                                          LucideIcons.refreshCw,
                                          color: Color(0xFF0C0C0E),
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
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
                                onTap: () async {
                                  // Load user data first
                                  UserController userController =
                                      UserController();
                                  await userController.getSharedPrefData();

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => RecyclerConnectScreen(
                                            userId: userController.uid,
                                            userName:
                                                '${userController.firstName} ${userController.lastName}',
                                          ),
                                    ),
                                  );
                                },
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
                                        LucideIcons.recycle,
                                        color: Color(0xFF9B5DE5),
                                        size: 28,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Find Recyclers',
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
                    GestureDetector(
                      onTap: () {
                        final bottomNavState = BottomnavigationScreen.of(
                          context,
                        );
                        bottomNavState?.navigateToTab(1);
                      },
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2A2A35), Color(0xFF1A1A1F)],
                          ),
                        ),
                        child: Center(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Main pin icon
                              const Icon(
                                LucideIcons.mapPin,
                                color: Color(0xFF9B5DE5),
                                size: 54,
                              ),

                              // On-off blinking blue light
                              Positioned(
                                right: 5,
                                top: -1,
                                child: _BlinkingDot(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Map feature',
                      style: TextStyle(color: Color(0xFFC4C4C4), fontSize: 12),
                    ),
                    const SizedBox(height: 24),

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

                    StreamBuilder<QuerySnapshot>(
                      stream:
                          FirebaseFirestore.instance
                              .collection('bookings')
                              .where('userId', isEqualTo: userController.uid)
                              .orderBy('createdAt', descending: true)
                              .snapshots(),
                      builder: (context, snapshot) {
                        // Handle errors first
                        if (snapshot.hasError) {
                          log("❌ StreamBuilder Error: ${snapshot.error}");
                          return Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Color(0xFF1A1A1F),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              'Error loading bookings',
                              style: TextStyle(color: Colors.red),
                            ),
                          );
                        }

                        // Only show loading on initial load (not on updates)
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(
                                color: Color(0xFF9B5DE5),
                              ),
                            ),
                          );
                        }

                        // Show "no bookings" message
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return Container(
                            padding: EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Color(0xFF1A1A1F),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Color(0xFF9B5DE5).withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  LucideIcons.calendar,
                                  color: Color(0xFF9B5DE5),
                                  size: 48,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No bookings yet.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Book a charging station to see it here',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final bookings = snapshot.data!.docs;

                        return Column(
                          children:
                              bookings.map((doc) {
                                final booking =
                                    doc.data() as Map<String, dynamic>;

                                // Safely extract values with null checks and type conversion
                                final station =
                                    booking['stationName']?.toString() ??
                                    'Unknown Station';
                                final time =
                                    booking['timeSlot']?.toString() ??
                                    'No time specified';
                                final status =
                                    booking['status']
                                        ?.toString()
                                        .toLowerCase() ??
                                    'pending';

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => BookingConfirmationScreen(
                                              bookingId: doc.id,
                                              coinsEarned: coins,
                                            ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(bottom: 12),
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF1A1A1F),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Color(
                                          0xFF9B5DE5,
                                        ).withOpacity(0.2),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                station,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                time,
                                                style: TextStyle(
                                                  color: Color(0xFFC4C4C4),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                status == 'confirmed'
                                                    ? Colors.green.withOpacity(
                                                      0.2,
                                                    )
                                                    : status == 'cancelled'
                                                    ? Colors.red.withOpacity(
                                                      0.2,
                                                    )
                                                    : Colors.orange.withOpacity(
                                                      0.2,
                                                    ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            status.toUpperCase(),
                                            style: TextStyle(
                                              color:
                                                  status == 'confirmed'
                                                      ? Colors.green
                                                      : status == 'cancelled'
                                                      ? Colors.red
                                                      : Colors.orange,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                        );
                      },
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
                                    coins.toString(),
                                    style: TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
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
                            onPressed: () async {
                              // Navigate to Add Coins Screen
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => AddCoinsScreen(
                                        userController:
                                            userController, // Pass your UserController instance
                                      ),
                                ),
                              );

                              // Refresh UI if payment was successful
                              if (result == true) {
                                setState(() {
                                  // This will refresh the coins display
                                });
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: Colors.white),
                              foregroundColor: Colors.white,
                              minimumSize: Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text('Add Coins?'),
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

  Widget _buildBatteryStatusCard(vehicle) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Color(0xFF9B5DE5).withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: Color(0xFF9B5DE5).withOpacity(0.1), blurRadius: 30),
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
          Center(child: animatedBatteryGauge(vehicle.batteryEfficiency)),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Range', style: TextStyle(color: Color(0xFFC4C4C4))),
                      SizedBox(height: 4),
                      Text(
                        vehicle.currentRange.toString(),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Health',
                        style: TextStyle(color: Color(0xFFC4C4C4)),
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
    );
  }

  Widget _buildAddBatteryStatusCard(BuildContext context) {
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
                  "Add Your Vehicle for battery details",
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

  Color _pulseColorAnimation() {
    final t = (DateTime.now().millisecondsSinceEpoch / 1000) % 2;
    final phase = (t <= 1 ? t : 2 - t);
    return Color.lerp(
      const Color(0xFF00E5FF).withOpacity(0.2),
      const Color(0xFF00E5FF).withOpacity(0.6),
      phase,
    )!;
  }
}

Color _pulseColorAnimation() {
  final t = (DateTime.now().millisecondsSinceEpoch / 1000) % 2;
  final phase = (t <= 1 ? t : 2 - t);
  return Color.lerp(
    const Color(0xFF00E5FF).withOpacity(0.2),
    const Color(0xFF00E5FF).withOpacity(0.6),
    phase,
  )!;
}

String _getBannerTitle(int index) {
  final titles = [
    "Mahindra BE6 SUV",
    "Ather Accessories",
    "Lotus Eletre Super EV",
    "Ola Electric Offers",
    "Chetak EV Specials",
  ];
  return titles[index % titles.length];
}

// Blinking Dot Widget for Map Pin
class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value,
          child: Container(
            width: 9.5,
            height: 9.5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.lightBlueAccent,
              boxShadow: [
                BoxShadow(
                  color: Colors.lightBlueAccent.withOpacity(_controller.value),
                  blurRadius: 14 * _controller.value,
                  spreadRadius: 8 * _controller.value,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
