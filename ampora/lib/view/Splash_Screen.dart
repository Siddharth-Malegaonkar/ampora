import 'dart:math';
import 'package:ampora/controller/User_Controller.dart';
import 'package:ampora/view/BottomNavigation_Screen.dart';
import 'package:ampora/view/Login_Screen.dart';
import 'package:ampora/view/home_screen.dart';
import 'package:flutter/material.dart';

class AmporaSplashScreen extends StatefulWidget {
  const AmporaSplashScreen({super.key});

  @override
  State<AmporaSplashScreen> createState() => _AmporaSplashScreenState();
}

class _AmporaSplashScreenState extends State<AmporaSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  late List<AnimationController> _lineControllers;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();

    // Logo animation (scale + rotate)
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    _rotationAnimation = Tween<double>(
      begin: -pi,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));

    _logoController.forward();

    // Circuit line animations
    _lineControllers = List.generate(5, (i) {
      final controller = AnimationController(
        vsync: this,
        duration: Duration(seconds: 3 + i),
      )..repeat();
      return controller;
    });

    // Start splash delay + navigation
    _startSplash();
  }

  Future<void> _startSplash() async {
    // Animate progress bar for 5 seconds
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(_progressController);

    _progressController.forward();

    // Wait 5 seconds
    await Future.delayed(const Duration(seconds: 5));

    // Navigate to HomeScreen
    if (mounted) {
      UserController userController = UserController();
      await userController.getSharedPrefData();
      if (userController.isUserLoggedIn) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) {
              return BottomnavigationScreen();
            },
          ),
        );
      } else {
        await Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (_) => LoginPage()));
      }
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _progressController.dispose();
    for (var c in _lineControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _buildFlowingLine(int index, double screenWidth, double screenHeight) {
    return AnimatedBuilder(
      animation: _lineControllers[index],
      builder: (context, child) {
        final progress = _lineControllers[index].value;
        final opacity = 0.25 + 0.2 * sin(progress * 2 * pi);

        return Positioned(
          top: screenHeight * (0.15 + index * 0.12),
          left: 0,
          child: Container(
            width: screenWidth,
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,

                  Colors.purpleAccent.withOpacity(opacity),
                  Colors.transparent,
                ],
                stops: [
                  (progress - 0.1).clamp(0.0, 1.0),
                  progress.clamp(0.0, 1.0),
                  (progress + 0.1).clamp(0.0, 1.0),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A35),
        borderRadius: BorderRadius.circular(50),
      ),
      child: AnimatedBuilder(
        animation: _progressAnimation,
        builder: (context, child) {
          return FractionallySizedBox(
            widthFactor: _progressAnimation.value,
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF9B5DE5), Color(0xFF00E5FF)],
                ),
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogo(double screenWidth, double screenHeight) {
    // Determine a responsive size
    final minSide = min(screenWidth, screenHeight);
    final logoSize = minSide * 0.2; // 20% of smaller side

    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              width: logoSize,
              height: logoSize,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/logoimg.png"),
                  fit: BoxFit.contain,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(
                      255,
                      242,
                      175,
                      255,
                    ).withOpacity(0.2),
                    blurRadius: 12,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final minSide = min(screenWidth, screenHeight);

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: Stack(
        children: [
          // Background circuit lines
          Positioned.fill(
            child: Stack(
              children: List.generate(
                5,
                (i) => _buildFlowingLine(i, screenWidth, screenHeight),
              ),
            ),
          ),

          // Centered content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLogo(screenHeight, screenWidth),
                SizedBox(height: screenHeight * 0.03),
                Text(
                  "AMPORA",
                  style: TextStyle(
                    fontSize: minSide * 0.08,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 3,
                    shadows: [
                      Shadow(blurRadius: 20, color: Colors.purpleAccent),
                      Shadow(
                        blurRadius: 40,
                        color: Colors.purpleAccent.withOpacity(0.4),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: screenHeight * 0.01),
                Text(
                  "Powering the Future of Mobility",
                  style: TextStyle(
                    fontSize: minSide * 0.04,
                    color: const Color(0xFFC4C4C4),
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),
                _buildProgressBar(screenWidth * 0.45, screenHeight * 0.008),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
