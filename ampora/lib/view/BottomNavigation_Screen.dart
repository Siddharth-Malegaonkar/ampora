import 'dart:developer';
import 'package:ampora/view/ChatBot_Screen.dart';
import 'package:ampora/view/Map_Screen.dart';
import 'package:ampora/view/Notification_Screen.dart';
import 'package:ampora/view/Profile_Screen.dart';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class BottomnavigationScreen extends StatefulWidget {
  const BottomnavigationScreen({super.key});

  @override
  State<BottomnavigationScreen> createState() => _BottomnavigationScreenState();
}

class _BottomnavigationScreenState extends State<BottomnavigationScreen> {
  int currentSelectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E), // dark background
      body: pages(currentSelectedIndex),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1F),
          border: Border(
            top: BorderSide(color: const Color(0xFF9B5DE5).withOpacity(0.2)),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9B5DE5).withOpacity(0.1),
              blurRadius: 40,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentSelectedIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          selectedItemColor: Colors.purpleAccent,
          unselectedItemColor: Colors.grey,
          onTap: (value) {
            log("index: $value");
            setState(() {
              currentSelectedIndex = value;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_filled),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_rounded),
              label: 'Map',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications),
              label: 'Alerts',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget pages(int currentSelectionIndex) {
    switch (currentSelectionIndex) {
      case 0:
        return HomeScreen();
      case 1:
        return MapScreen();
      case 2:
        return ChatbotScreen();
      case 3:
        return NotificationScreen();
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
}
