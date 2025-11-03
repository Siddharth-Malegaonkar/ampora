import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "About Ampora ⚡",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22,
            fontFamily: "Arimo",
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Ampora Logo
            FadeInDown(
              duration: const Duration(milliseconds: 800),
              child: Column(
                children: [
                  Container(
                    height: 110,
                    width: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purpleAccent.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Image.asset('assets/images/logoimg.png'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Ampora EV Charging App",
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Arimo",
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Smart. Seamless. Sustainable.",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // App Description
            FadeInUp(
              duration: const Duration(milliseconds: 900),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.purpleAccent.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: const Text(
                  "Ampora revolutionizes EV experiences by merging charging, booking, battery swapping, and navigation into one unified app. "
                  "With its AI-powered Ampora Assistant 🤖, users can discover stations, book slots, and explore eco-friendly routes. "
                  "Ampora bridges the gap between EV owners and energy companies — creating a smarter, greener future ⚡.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.5,
                    fontFamily: "Arimo",
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Tribute to Shashi Sir
            FadeInUp(
              duration: const Duration(milliseconds: 1000),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.withOpacity(0.3),
                      Colors.deepPurpleAccent.withOpacity(0.2),
                      Colors.transparent,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Colors.purpleAccent.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(60),
                      child: Transform.translate(
                        offset: const Offset(0, 0.05),
                        child: Image.asset(
                          'assets/images/shashisir.jpg',
                          height: 120, // slightly larger
                          width: 120,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      "Guided by wisdom, inspired by passion 💫",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        fontFamily: "Arimo",
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "- Shashi Sir (Core2Web)",
                      style: TextStyle(
                        color: Colors.purpleAccent,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Developer Credits
            FadeInUp(
              duration: const Duration(milliseconds: 1100),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.purpleAccent.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: const Column(
                  children: [
                    Text(
                      "Developed with ❤ by",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Siddharth Malegaonkar & Sharvil Pawar",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Core2Web | 2025",
                      style: TextStyle(
                        color: Colors.purpleAccent,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Version Info
            FadeInUp(
              duration: const Duration(milliseconds: 1200),
              child: const Text(
                "Version 1.0.0 • © Ampora 2025",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
