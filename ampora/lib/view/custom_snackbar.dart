import 'package:flutter/material.dart';

class CustomSnackbar {
  static void show(
    BuildContext context,
    String message, {
    bool isSuccess = true,
  }) {
    final Color bgColor = const Color.fromARGB(255, 64, 63, 63); // dark background
    final IconData icon = isSuccess ? Icons.check : Icons.close;

    // Gradient similar to your Ampora logo (blue–cyan–purple)
    final Gradient gradient = const LinearGradient(
      colors: [
        Color(0xFF0061FF), // blue
        Color(0xFF60EFFF), // cyan
        Color(0xFF9B00FF), // purple
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
      elevation: 14,
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      duration: const Duration(seconds: 3),
      content: Row(
        children: [
          // Gradient circle for icon
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isSuccess
                  ? gradient
                  : const LinearGradient(
                      colors: [Colors.redAccent, Colors.red],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                icon,
                color: isSuccess ? const Color.fromARGB(255, 0, 0, 0) : Colors.white,
                // green tick for success
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}
