import 'dart:math' as math;
import 'package:flutter/material.dart';

// Import your actual AMPORA screens
import 'package:ampora/view/home_screen.dart';
import 'package:ampora/view/Map_Screen.dart';
import 'package:ampora/view/ChatBot_Screen.dart';
import 'package:ampora/view/Alerts_Screen.dart';
import 'package:ampora/view/Profile_Screen.dart';

class BottomnavigationScreen extends StatefulWidget {
  const BottomnavigationScreen({super.key});

  @override
  State<BottomnavigationScreen> createState() => _BottomnavigationScreenState();
}

class _BottomnavigationScreenState extends State<BottomnavigationScreen>
    with TickerProviderStateMixin {
  int currentIndex = 0;
  late final List<AnimationController> _controllers;
  late final AnimationController _lightController;

  @override
  void initState() {
    super.initState();

    //  Icon animation controllers
    _controllers = List.generate(
      5,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1800), // smoother
      ),
    );

    // Light animation controller for the horizontal line
    _lightController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    _lightController.dispose();
    super.dispose();
  }

  void onItemTapped(int index) {
    setState(() => currentIndex = index);
    _controllers[index].forward(from: 0);
    _lightController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    const neonPurple = Color(0xFFE040FB); // AMPORA purple
    const neonBlue = Color(0xFF00BFFF); // Blue for line glow

    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      body: pages(currentIndex),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1F),
        
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(5, (index) {
            bool isActive = currentIndex == index;
            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => onItemTapped(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    //  Top Blue Line with Animated Glow
                    AnimatedBuilder(
                      animation: _lightController,
                      builder: (context, child) {
                        double progress = Curves.easeOut.transform(_lightController.value);
                        return Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            // Fixed horizontal line
                            Container(
                              height: 3,
                              width: 28,
                              decoration: BoxDecoration(
                                color: isActive ? neonBlue : Colors.transparent,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            // Glow going down
                            if (isActive)
                              Positioned(
                                top: 3, // start just below the line
                                child: Container(
                                  height: 20, // glow height
                                  width: 28,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        neonBlue.withOpacity(0.15 * (1 - progress)), // subtle fading
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),


                    const SizedBox(height: 6),
                    _buildAnimatedIcon(index, isActive, neonPurple),
                    const SizedBox(height: 4),
                    Text(
                      _labelText(index),
                      style: TextStyle(
                        color: neonPurple,
                        fontSize: 11,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  /// Return your actual screen based on tab
  Widget pages(int currentSelectionIndex) {
    switch (currentSelectionIndex) {
      case 0:
        return HomeScreen();
      case 1:
        return MapScreen();
      case 2:
        return ChatbotScreen();
      case 3:
        return AlertsScreen();
      case 4:
        return ProfileScreen();
      default:
        return const Center(
          child: Text(
            'Error: Screen not found',
            style: TextStyle(color: Colors.white),
          ),
        );
    }
  }

  /// Tab Labels
  String _labelText(int index) {
    switch (index) {
      case 0:
        return 'Home';
      case 1:
        return 'Map';
      case 2:
        return 'Chat';
      case 3:
        return 'Alerts';
      case 4:
        return 'Profile';
      default:
        return '';
    }
  }

  /// Icon animations with new chat dots animation
  Widget _buildAnimatedIcon(int index, bool isActive, Color neonPurple) {
    final controller = _controllers[index];
    double size = 22;
    Color iconColor = neonPurple;

    switch (index) {
      case 0:
        // Home open-door zoom
        return ScaleTransition(
          scale: Tween<double>(begin: 1, end: 1.25).animate(
            CurvedAnimation(parent: controller, curve: Curves.easeInOutCubic),
          ),
          child: Icon(Icons.home_filled, color: iconColor, size: size),
        );

      case 1:
        // Map pin bounce
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            double t = math.sin(controller.value * math.pi) * -6;
            return Transform.translate(
              offset: Offset(0, t),
              child: Icon(Icons.location_on, color: iconColor, size: size),
            );
          },
        );

      case 2:
        // Chat icon with bouncing dots animation
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            double t = math.sin(controller.value * math.pi * 3) * 3;
            return Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.chat_bubble_outline_rounded,
                    color: iconColor, size: size),
                Positioned(
                  bottom: 10,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (dotIndex) {
                      double phase = dotIndex * 0.4;
                      double dy = math.sin(controller.value * math.pi * 2 + phase) * 2;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Transform.translate(
                          offset: Offset(0, dy),
                          child: Container(
                            width: 2.2,
                            height: 2.2,
                            decoration: BoxDecoration(
                              color: neonPurple,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        );

      case 3:
        // Notification bell shake
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            double angle = math.sin(controller.value * math.pi * 5) * 0.2;
            return Transform.rotate(
              angle: angle,
              child: Icon(Icons.notifications, color: iconColor, size: size),
            );
          },
        );

      case 4:
        //  Profile tilt
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            double angle = math.sin(controller.value * math.pi) * 0.25;
            return Transform.rotate(
              angle: angle,
              child: Icon(Icons.person, color: iconColor, size: size),
            );
          },
        );

      default:
        return Icon(Icons.circle, color: Colors.grey, size: size);
    }
  }
}
